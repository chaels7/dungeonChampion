class_name Fun
extends RefCounted
## 판을 더 재미있게(2026-12-13 사용자 선택: 네 가지 모두)
## 1) 연속 처치 콤보: 쉬지 않고 잡으면 콤보가 오르고 단계마다 공격력·경험치 덤. 맞거나 COMBO_GAP초 동안 못 잡으면 끊긴다.
## 2) 깜짝 사건: EVT_FIRST초 뒤부터 EVT_GAP초마다 무작위 사건(대군 돌격, 황금 비, 보물 소나기, 광폭화, 축복의 샘, 정예 습격).
## 3) 운명의 갈림길: FATE_AT초에 카드 2장 중 하나(위험과 보상). 판이 끝날 때까지 간다(main._recalc가 f_*를 곱한다).
## 4) 기술 조합 시너지: 직업 무기·기술을 함께 가지면 숨은 효과(SYNERGIES). 처음 켜질 때 알림.
## 보스가 있는 동안에는 사건·갈림길이 나오지 않는다.

# ---------- 콤보 ----------
const COMBO_GAP := 3.0
## [필요 콤보, 이름, 색]. 단계마다 공격력 +COMBO_DMG, 경험치 +COMBO_XP
const COMBO_TIERS := [
	[30, "좋아!", Color(0.6, 0.95, 1.0)],
	[80, "멋져!", Color(0.55, 1.0, 0.55)],
	[150, "학살!", Color(1.0, 0.85, 0.3)],
	[300, "광란!", Color(1.0, 0.5, 0.25)],
	[600, "전설!", Color(1.0, 0.35, 0.8)],
]
const COMBO_DMG := 0.02
const COMBO_XP := 0.04

# ---------- 사건 ----------
const EVT_FIRST := Vector2(70.0, 100.0)
const EVT_GAP := Vector2(95.0, 135.0)
const EVT_WARN := 2.5
const EVENTS := {
	"horde": {"name": "대군 돌격!", "sub": "몬스터 무리가 사방에서 몰려온다. 버티면 경험치 1.5배", "col": Color(1.0, 0.45, 0.35), "dur": 25.0},
	"gold": {"name": "황금 비!", "sub": "잡는 몬스터마다 동전이 쏟아진다", "col": Color(1.0, 0.85, 0.3), "dur": 22.0},
	"treasure": {"name": "보물 소나기!", "sub": "주변에 보물 상자가 떨어졌다", "col": Color(1.0, 0.75, 0.4), "dur": 0.0},
	"frenzy": {"name": "광폭화!", "sub": "몬스터가 빨라진다. 대신 경험치 2배, 콤보 2배", "col": Color(1.0, 0.3, 0.3), "dur": 20.0},
	"spring": {"name": "축복의 샘!", "sub": "회복 물약과 기술 물약이 솟아났다", "col": Color(0.5, 1.0, 0.7), "dur": 0.0},
	"elites": {"name": "정예 습격!", "sub": "정예 몬스터 셋이 나타났다. 잡으면 상자", "col": Color(0.85, 0.5, 1.0), "dur": 0.0},
}

# ---------- 갈림길 ----------
const FATE_AT := [150.0, 330.0, 540.0]
## 카드: 판 끝까지 가는 배율. might 공격력, hp 최대 체력, taken 받는 피해, speed 이동, xp 경험치, crit 치명타(더함), luck 행운(더함), spawn 몬스터 수, heal 처치 회복(최대 체력 비율)
const FATES := {
	"blood": {"name": "피의 계약", "desc": "공격력 +30%\n최대 체력 -25%", "icon": "icon_might", "col": Color(1.0, 0.35, 0.35), "might": 1.3, "hp": 0.75},
	"greed": {"name": "탐욕", "desc": "행운 +35\n몬스터 +40%", "icon": "icon_gold", "col": Color(1.0, 0.85, 0.3), "luck": 35.0, "spawn": 1.4},
	"rush": {"name": "질주", "desc": "이동 속도 +20%\n받는 피해 +20%", "icon": "icon_swift", "col": Color(0.6, 0.95, 1.0), "speed": 1.2, "taken": 1.2},
	"scholar": {"name": "학자", "desc": "경험치 +40%\n공격력 -10%", "icon": "icon_time", "col": Color(0.7, 0.8, 1.0), "xp": 1.4, "might": 0.9},
	"glass": {"name": "유리 대포", "desc": "치명타 +15%\n받는 피해 +35%", "icon": "icon_crit", "col": Color(1.0, 0.6, 0.3), "crit": 0.15, "taken": 1.35},
	"wall": {"name": "철벽", "desc": "받는 피해 -25%\n이동 속도 -15%", "icon": "icon_shield", "col": Color(0.75, 0.8, 0.9), "taken": 0.75, "speed": 0.85},
	"vamp": {"name": "흡혈", "desc": "처치할 때 체력 회복\n최대 체력 -15%", "icon": "icon_heal", "col": Color(0.9, 0.25, 0.45), "heal": 0.004, "hp": 0.85},
	"horde": {"name": "전쟁광", "desc": "공격력 +20%, 경험치 +20%\n몬스터 +60%", "icon": "icon_kills", "col": Color(1.0, 0.45, 0.25), "might": 1.2, "xp": 1.2, "spawn": 1.6},
}

# ---------- 시너지 ----------
## need: 무기 id(weapons.level > 0) 또는 기술 id(기술 칸에 있음). kind: nova(주기 충격파), boom(처치 폭발 확률), heal(처치 회복), dmg(공격력), res(처치 자원)
const SYNERGIES := [
	{"id": "earthaxe", "cls": "warrior", "need": ["axe", "fissure"], "name": "대지 도끼", "desc": "5초마다 발밑 땅이 갈라져 주변을 친다", "kind": "nova", "cd": 5.0, "r": 170.0, "dmg": 34.0, "col": Color(1.0, 0.7, 0.4), "fx": [["fx_ground_crack", 2.2, Color(1.0, 0.7, 0.4)], ["fx_hit_ring", 2.4, Color(1.0, 0.7, 0.4)]]},
	{"id": "bloodstorm", "cls": "warrior", "need": ["whirl", "bloodlust"], "name": "피의 회오리", "desc": "처치할 때 체력 회복", "kind": "heal", "v": 0.003},
	{"id": "warlord", "cls": "warrior", "need": ["warcry", "banner"], "name": "전장의 군주", "desc": "공격력 +15%", "kind": "dmg", "v": 0.15},
	{"id": "steam", "cls": "mage", "need": ["fireball", "frost"], "name": "증기 폭발", "desc": "처치한 적이 10% 확률로 증기 폭발", "kind": "boom", "p": 0.1, "r": 90.0, "dmg": 26.0, "col": Color(0.9, 0.95, 1.0), "fx": [["fx_fire_burst", 1.4, Color(0.9, 0.95, 1.0)], ["fx_hit_ring", 1.6, Color(0.9, 0.95, 1.0)]]},
	{"id": "elemstorm", "cls": "mage", "need": ["orb", "chain"], "name": "원소 폭풍", "desc": "4초마다 주변에 번개가 친다", "kind": "nova", "cd": 4.0, "r": 200.0, "dmg": 30.0, "col": Color(0.7, 0.8, 1.0), "fx": [["fx_bolt_strike", 2.0], ["fx_hit_ring", 2.6, Color(0.7, 0.8, 1.0)]]},
	{"id": "manaloop", "cls": "mage", "need": ["manashield", "overload"], "name": "마력 순환", "desc": "처치할 때 마나 회복", "kind": "res", "v": 0.6},
	{"id": "pack", "cls": "elf", "need": ["wolf", "wolfking"], "name": "사냥 무리", "desc": "공격력 +15%", "kind": "dmg", "v": 0.15},
	{"id": "trapper", "cls": "elf", "need": ["trap", "bombtrap"], "name": "덫 사냥꾼", "desc": "처치한 적이 10% 확률로 터진다", "kind": "boom", "p": 0.1, "r": 90.0, "dmg": 26.0, "col": Color(0.6, 1.0, 0.5), "fx": [["fx_fire_burst", 1.3, Color(0.7, 1.0, 0.5)], ["fx_hit_ring", 1.5, Color(0.6, 1.0, 0.5)]]},
	{"id": "venomrain", "cls": "elf", "need": ["poisonarrow", "arrowrain"], "name": "독화살 비", "desc": "4초마다 주변에 독이 퍼진다", "kind": "nova", "cd": 4.0, "r": 180.0, "dmg": 26.0, "col": Color(0.5, 1.0, 0.4), "fx": [["fx_dot", 2.4, Color(0.5, 1.0, 0.4)], ["fx_hit_ring", 2.4, Color(0.5, 1.0, 0.4)]]},
	{"id": "holyhammer", "cls": "paladin", "need": ["hammer", "hammerthrow"], "name": "신성 망치", "desc": "5초마다 빛의 충격파", "kind": "nova", "cd": 5.0, "r": 180.0, "dmg": 34.0, "col": Color(1.0, 0.95, 0.6), "fx": [["fx_levelup_ring", 1.8, Color(1.0, 0.95, 0.6)], ["fx_hit_ring", 2.4, Color(1.0, 0.95, 0.6)]]},
	{"id": "holyground", "cls": "paladin", "need": ["sanctuary", "sanctum"], "name": "빛의 성역", "desc": "처치할 때 체력 회복", "kind": "heal", "v": 0.003},
	{"id": "judgechain", "cls": "paladin", "need": ["lightchain", "judgment"], "name": "심판의 사슬", "desc": "처치한 적이 10% 확률로 빛으로 터진다", "kind": "boom", "p": 0.1, "r": 90.0, "dmg": 28.0, "col": Color(1.0, 0.9, 0.5), "fx": [["fx_spirit_heal", 1.2, Color(1.0, 0.9, 0.5)], ["fx_hit_ring", 1.6, Color(1.0, 0.9, 0.5)]]},
	{"id": "bonestorm", "cls": "necromancer", "need": ["bonespear", "bonevolley"], "name": "뼈의 폭풍", "desc": "4초마다 뼈 조각이 사방으로 튄다", "kind": "nova", "cd": 4.0, "r": 190.0, "dmg": 30.0, "col": Color(0.9, 0.9, 0.8), "fx": [["fx_death_bone", 2.0], ["fx_hit_ring", 2.4, Color(0.9, 0.9, 0.8)]]},
	{"id": "chainboom", "cls": "necromancer", "need": ["corpse", "corpseboom"], "name": "시체 연쇄", "desc": "처치한 적이 12% 확률로 터진다", "kind": "boom", "p": 0.12, "r": 95.0, "dmg": 28.0, "col": Color(0.6, 1.0, 0.6), "fx": [["fx_death_soul", 1.4], ["fx_hit_ring", 1.6, Color(0.6, 1.0, 0.6)]]},
	{"id": "deathlord", "cls": "necromancer", "need": ["skeleton", "lich"], "name": "죽음의 군주", "desc": "공격력 +15%", "kind": "dmg", "v": 0.15},
]

var g
# 콤보
var combo := 0
var combo_t := 0.0
var combo_best := 0
var tier := 0
# 사건
var evt_next := 0.0
var evt := ""
var evt_t := 0.0
var warn_t := 0.0
var warn_id := ""
var horde_left := 0
var horde_t := 0.0
var evt_count := 0
# 갈림길
var fate_i := 0
var fates: Array = []
var f_might := 1.0
var f_hp := 1.0
var f_taken := 1.0
var f_speed := 1.0
var f_xp := 1.0
var f_crit := 0.0
var f_luck := 0.0
var f_spawn := 1.0
var f_heal := 0.0
# 시너지
var syn_on: Array = []
var syn_cd := {}
var syn_check_t := 0.0
var syn_dmg := 1.0


func _init(game) -> void:
	g = game


func reset() -> void:
	combo = 0
	combo_t = 0.0
	combo_best = 0
	tier = 0
	evt_next = randf_range(EVT_FIRST.x, EVT_FIRST.y)
	evt = ""
	evt_t = 0.0
	warn_t = 0.0
	horde_left = 0
	evt_count = 0
	fate_i = 0
	fates.clear()
	f_might = 1.0
	f_hp = 1.0
	f_taken = 1.0
	f_speed = 1.0
	f_xp = 1.0
	f_crit = 0.0
	f_luck = 0.0
	f_spawn = 1.0
	f_heal = 0.0
	syn_on.clear()
	syn_cd.clear()
	syn_check_t = 0.0
	syn_dmg = 1.0


# ---------- main이 곱하는 값 ----------
## 공격력: 콤보 단계 × 시너지 (갈림길 공격력은 _recalc의 might에)
func dmg_k() -> float:
	return (1.0 + COMBO_DMG * tier) * syn_dmg


## 경험치: 콤보 단계 × 사건(대군 1.5, 광폭화 2)
func xp_k() -> float:
	var k := 1.0 + COMBO_XP * tier
	if evt == "horde":
		k *= 1.5
	elif evt == "frenzy":
		k *= 2.0
	return k


func spawn_k() -> float:
	return f_spawn


func speed_k() -> float:
	return 1.35 if evt == "frenzy" else 1.0


# ---------- 콤보 ----------
func on_kill(p: Vector2, elite: bool) -> void:
	var add := (3 if elite else 1) * (2 if evt == "frenzy" else 1)
	combo += add
	combo_t = 0.0
	combo_best = maxi(combo_best, combo)
	var nt := 0
	for k in COMBO_TIERS.size():
		if combo >= int(COMBO_TIERS[k][0]):
			nt = k + 1
	if nt > tier:
		tier = nt
		_tier_up()
	if evt == "gold" and not elite and randf() < 0.06:
		g.loot.coins(p, 1 + g.stage / 3, 1)
	if f_heal > 0.0:
		g.php = minf(g.max_hp, g.php + g.max_hp * f_heal * (4.0 if elite else 1.0))
	_syn_kill(p, elite)


func _tier_up() -> void:
	var td: Array = COMBO_TIERS[tier - 1]
	var col: Color = td[2]
	if not g.bot:
		g.ui.combo_pop(tr_(td[1]), col)
	g.skills.rings.add(g.ppos, 20.0, 120.0 + 20.0 * tier, 0.35, col, 5.0)
	g.fx_play(true, [["fx_levelup_ring", 1.2 + 0.2 * tier, col], ["fx_hit_ring", 2.0, col]], g.ppos, 50.0)
	g.sfx.skill("evo", "levelup", -6.0 + tier, 300)


func on_hurt() -> void:
	if combo >= 10 and not g.bot:
		g.ui.combo_break(combo)
	combo = 0
	tier = 0


func _update_combo(dt: float) -> void:
	if combo <= 0:
		return
	combo_t += dt
	if combo_t > COMBO_GAP:
		if combo >= 30 and not g.bot:
			g.ui.combo_break(combo)
		combo = 0
		tier = 0


# ---------- 매 프레임 ----------
func update(dt: float) -> void:
	_update_combo(dt)
	_update_events(dt)
	_update_fate()
	_update_syn(dt)
	var col: Color = COMBO_TIERS[tier - 1][2] if tier > 0 else Color(0.9, 0.9, 0.9)
	var tname: String = tr_(COMBO_TIERS[tier - 1][1]) if tier > 0 else ""
	var bonus := (tr_("공격 +%d%%") % int(round(COMBO_DMG * tier * 100.0))) if tier > 0 else ""
	var etxt := ""
	if evt != "" and evt_t > 0.0:
		etxt = "%s %d" % [tr_(EVENTS[evt]["name"]), int(ceil(evt_t))]
	g.ui.set_combo(combo, tname, col, bonus, etxt, EVENTS[evt]["col"] if evt != "" else Color.WHITE)


func _quiet() -> bool:
	return g.boss.active or g.boss_done or g.events.cursed() or g.state != Main.State.PLAYING


# ---------- 사건 ----------
func _update_events(dt: float) -> void:
	if horde_left > 0:
		horde_t -= dt
		if horde_t <= 0.0:
			horde_t = 3.0
			horde_left -= 1
			g._spawn_ring(mini(160, 50 + int(g.time / 5.0)), true)
	if evt != "":
		evt_t -= dt
		if evt_t <= 0.0:
			evt = ""
	if warn_t > 0.0:
		warn_t -= dt
		if warn_t <= 0.0:
			_start(warn_id)
		return
	if g.time < evt_next or _quiet():
		return
	evt_next = g.time + randf_range(EVT_GAP.x, EVT_GAP.y)
	var ids: Array = EVENTS.keys()
	ids.erase(evt)
	warn_id = ids[randi() % ids.size()]
	warn_t = EVT_WARN
	var d: Dictionary = EVENTS[warn_id]
	if not g.bot:
		g.ui.big_banner(tr_(d["name"]), tr_(d["sub"]), d["col"])
	g.sfx.skill("boss", "boss", -6.0, 500)


func _start(id: String) -> void:
	var d: Dictionary = EVENTS[id]
	evt = id if float(d["dur"]) > 0.0 else ""
	evt_t = float(d["dur"])
	evt_count += 1
	var pp: Vector2 = g.ppos
	match id:
		"horde":
			horde_left = 3
			horde_t = 0.0
		"treasure":
			for k in 3:
				var a := randf() * TAU
				g._drop_chest(pp + Vector2.from_angle(a) * randf_range(150.0, 280.0), g._roll_tier(1 + k / 2))
		"spring":
			for k in 4:
				var a := TAU * k / 4.0 + randf() * 0.4
				g.loot.drop("heal" if k < 3 else ("potion" if g.actives.res_kind != "" else "heal"), pp + Vector2.from_angle(a) * 110.0)
		"elites":
			var elig: Array = g._stage_mons().filter(func(e): return not MobAI.SHOOTERS.has(e))
			if elig.is_empty():
				elig = g._stage_mons()
			for k in 3:
				var a := TAU * k / 3.0 + randf()
				g.monsters.spawn(elig[randi() % elig.size()], pp + Vector2.from_angle(a) * (g.view_radius() + 10.0), g.hp_mult(), true)
	g.skills.rings.add(pp, 20.0, 260.0, 0.5, d["col"], 6.0)


# ---------- 갈림길 ----------
func _update_fate() -> void:
	if fate_i >= FATE_AT.size() or g.time < float(FATE_AT[fate_i]) or _quiet():
		return
	fate_i += 1
	var ids: Array = FATES.keys()
	for f in fates:
		ids.erase(f)
	ids.shuffle()
	var cards: Array = []
	for k in mini(2, ids.size()):
		var fd: Dictionary = FATES[ids[k]]
		cards.append({"kind": "fate", "id": ids[k], "icon": fd["icon"] if g.atlas.has_frame(fd["icon"]) else "icon_might", "color": fd["col"],
			"title": tr_(fd["name"]), "desc": tr_(fd["desc"]), "foot": tr_("판이 끝날 때까지")})
	if cards.is_empty():
		return
	g.state = Main.State.LEVELUP
	g.actives.asking = true
	g.sfx.skill("card_open", "levelup", -3.0)
	g.ui.level_up(cards, func(c: Dictionary):
		g.actives.asking = false
		_take_fate(String(c["id"]))
		g.state = Main.State.PLAYING
		g.iframes = maxf(g.iframes, 1.0), tr_("운명의 갈림길"))


func _take_fate(id: String) -> void:
	var fd: Dictionary = FATES[id]
	fates.append(id)
	f_might *= float(fd.get("might", 1.0))
	f_hp *= float(fd.get("hp", 1.0))
	f_taken *= float(fd.get("taken", 1.0))
	f_speed *= float(fd.get("speed", 1.0))
	f_xp *= float(fd.get("xp", 1.0))
	f_crit += float(fd.get("crit", 0.0))
	f_luck += float(fd.get("luck", 0.0))
	f_spawn *= float(fd.get("spawn", 1.0))
	f_heal += float(fd.get("heal", 0.0))
	g._recalc()
	g.loadout_dirty = true
	g.toast(tr_("운명: %s") % tr_(fd["name"]), fd["col"])
	g.fx_play(true, [["fx_evolve", 1.8]], g.ppos - Vector2(0, 14), 90.0)


# ---------- 시너지 ----------
func _has(id: String) -> bool:
	if g.weapons.level(id) > 0:
		return true
	for d in g.actives.defs:
		if String(d["id"]) == id:
			return true
	return false


func _update_syn(dt: float) -> void:
	syn_check_t -= dt
	if syn_check_t <= 0.0:
		syn_check_t = 1.0
		for s in SYNERGIES:
			if s["cls"] != g.char_id or syn_on.has(s):
				continue
			var ok := true
			for n in s["need"]:
				if not _has(n):
					ok = false
			if ok:
				syn_on.append(s)
				syn_cd[s["id"]] = 1.0
				if s["kind"] == "dmg":
					syn_dmg *= 1.0 + float(s["v"])
				g.loadout_dirty = true
				if not g.bot:
					g.ui.big_banner(tr_("시너지! %s") % tr_(s["name"]), tr_(s["desc"]), Color(1.0, 0.85, 0.4))
				g.sfx.skill("evo", "levelup", -2.0)
				g.fx_play(true, [["fx_evolve", 2.0]], g.ppos - Vector2(0, 14), 90.0)
	for s in syn_on:
		if s["kind"] != "nova":
			continue
		var left: float = float(syn_cd[s["id"]]) - dt
		if left > 0.0:
			syn_cd[s["id"]] = left
			continue
		syn_cd[s["id"]] = float(s["cd"]) * g.cdr
		var pp: Vector2 = g.ppos
		var r: float = float(s["r"]) * g.area
		g.skills._aoe(pp, r, float(s["dmg"]) * g.might, 220.0)
		g.fx_play(true, s["fx"], pp, 50.0)
		g.skills.rings.add(pp, 20.0, r, 0.3, s["col"], 5.0)


func _syn_kill(p: Vector2, elite: bool) -> void:
	for s in syn_on:
		match String(s["kind"]):
			"boom":
				if randf() < float(s["p"]) * (3.0 if elite else 1.0):
					var r: float = float(s["r"]) * g.area
					g.skills._aoe(p, r, float(s["dmg"]) * g.might, 180.0)
					g.fx_play(true, s["fx"], p, 45.0)
			"heal":
				g.php = minf(g.max_hp, g.php + g.max_hp * float(s["v"]))
			"res":
				g.actives.gain(float(s["v"]))


## 무기·장비 창 요약에 붙는 줄
func lines() -> Array:
	var out: Array = []
	for s in syn_on:
		out.append("✦ " + tr_(s["name"]))
	for f in fates:
		out.append("◆ " + tr_(FATES[f]["name"]))
	return out


static func tr_(s: String) -> String:
	return TranslationServer.translate(s)
