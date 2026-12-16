class_name ClassSys
extends RefCounted
## 직업 고유 시스템과 성전사·네크로맨서·마법사 원소 구 무기, 궁극기 신의 심판·사령의 군단.
##   전사  분노  : 피해를 받거나 가까이서 처치하면 쌓임 → 공격력, 공격 속도, 이동속도 증가. 대지 분쇄가 분노를 모두 써서 강해짐
##   마법사 원소 : 원소 구(불→얼음→번개), 화염구(불), 서리 고리(얼음), 유물(화염 구슬, 서리 결정, 번개 구체)이 적에게 원소를 남기고 다른 원소로 맞히면 반응
##   엘프  집중  : 멈춰 있으면 빨리, 움직이면 천천히 쌓임 → 가득 차면 관통 사격. 오래 달리면 이동속도 증가
##   성전사 신앙  : 처치로 쌓임 → 공격을 받는 순간 30을 써서 피해를 막음. 신성 망치, 심판의 오라, 축복의 빛
##   네크로맨서 시체: 적이 죽은 자리에 시체가 남음 → 해골 병사 소환, 시체 폭발. 뼈 창
## 그림은 skills.gd의 SPRITES(정식 → 임시)로 고르고, skills.render()가 이 파일의 draw()를 부른다.

## 이 파일이 처리하는 무기 (skills.gd의 무기 루프는 이 무기를 건너뛴다)
const OWN := ["orb", "hammer", "aura", "sanctuary", "bonespear", "skeleton", "corpse"]
const FIRE := 1
const ICE := 2
const SHOCK := 3
const ELEM_COL := [Color.WHITE, Color(1.0, 0.55, 0.25), Color(0.45, 0.8, 1.0), Color(1.0, 0.92, 0.35)]
const GOLD := Color(1.0, 0.86, 0.35)
const SOUL := Color(0.55, 1.0, 0.55)
const BONE := Color(0.92, 0.88, 0.75)
const CORPSE_CAP := 80
const MINION_CAP := 30  # 2026-12-11 특수기 시체 대군으로 늘 꽉 차서 40 → 30 (성능)
const STATUS_MAX := 60  # 원소 표식 최대 개수
const REACT_PER_SEC := 5.0  # 원소 반응은 초당 이만큼만 터진다
const REACT_MAX := 4.0

var g
var id := ""
var t := 0.0

# 전사
var rage := 0.0
var rage_idle := 0.0
# 마법사
var orb_i := 0
var orbs: Array = []  # {pos, vel, life, e, dmg, r}
var react_budget := 0.0
# 엘프
var focus := 0.0
var move_t := 0.0
# 성전사
var faith := 0.0
var block_cd := 0.0  # 신앙 막기 사이 최소 간격
var hammers: Array = []  # {pos, vel, out, back, dmg, hit, evo}
var sancts: Array = []  # {pos, life, r, tick}
var aura_t := 0.0
var pillar_t := 0.0
# 네크로맨서
var corpse_pos := PackedVector2Array()
var corpse_life := PackedFloat32Array()
var spears: Array = []  # {pos, vel, life, pierce, dmg, hit}
var minions: Array = []  # {pos, vel, cd, life, lord, face}
var legion_t := 0.0
var legion_spawn := 0.0
var cds := {}
## 시체 일으키기 쿨타임 표시용(HUD): 전체 시간
var raise_max := 1.0
## 되살린 해골 등급(2026-12-11 사용자 요청: 레벨에 따라 진화). 시체 일으키기 Lv3 전사, Lv5 기사, Lv8(진화) 군주
const SKEL_TIER_NAME := ["해골 병사", "해골 전사", "해골 기사", "해골 군주"]
const SKEL_TIER_DMG := [1.0, 1.4, 1.9, 2.2]
const SKEL_TIER_LIFE := [0.0, 3.0, 6.0, 8.0]
const SKEL_TIER_SCALE := [1.0, 1.1, 1.2, 1.0]
const SKEL_TIER_TINT := [Color(1, 1, 1), Color(1.0, 0.93, 0.72), Color(0.72, 1.0, 0.78), Color(1, 1, 1)]
var skel_tier_seen := 0
var _mpos := PackedVector2Array()
var focus_shots: Array = []  # 집중 사격 화살 그림 {pos, dir, life}
var fx_t := {}  # 자주 터지는 작은 이펙트의 재생 간격
var qlist := PackedInt32Array()


func _init(game) -> void:
	g = game


func reset(char_id: String) -> void:
	id = char_id
	t = 0.0
	rage = 0.0
	rage_idle = 0.0
	orb_i = 0
	focus = 0.0
	move_t = 0.0
	faith = 0.0
	block_cd = 0.0
	aura_t = 0.0
	pillar_t = 0.0
	legion_t = 0.0
	corpse_pos.clear()
	corpse_life.clear()
	cds.clear()
	for a in [orbs, hammers, sancts, spears, minions]:
		a.clear()
	elem_charge = 0.0
	volley = 0.0
	fury_t = 0.0
	skel_tier_seen = 0
	special_cd = 0.0


# ---------- main.gd가 부르는 연결 지점 ----------
## 능력치 배율 (main._simulate가 매 프레임 기본값에 곱한다)
func might_mult() -> float:
	return 1.0 + 0.5 * maxf(rage, 100.0 if fury_t > 0.0 else 0.0) / 100.0 if id == "warrior" else 1.0


func cdr_mult() -> float:
	return 1.0 - 0.3 * maxf(rage, 100.0 if fury_t > 0.0 else 0.0) / 100.0 if id == "warrior" else 1.0


func speed_mult() -> float:
	match id:
		"warrior":
			return 1.0 + 0.1 * rage / 100.0
		"elf":
			return 1.0 + 0.25 * clampf(move_t / 2.0, 0.0, 1.0)
	return 1.0


## 시체 일으키기 쿨타임 [남은 비율 0~1(0 = 준비), 내 해골 수, 최대]. 네크로맨서가 아니거나 시체 일으키기가 없으면 빈 배열
func raise_info() -> Array:
	if id != "necromancer" or g.weapons.level("skeleton") <= 0:
		return []
	var l: int = g.weapons.level("skeleton")
	var evo: bool = g.weapons.is_evolved("skeleton")
	var cap: int = ((4 + l / 3) if evo else (3 + l / 3)) + g.lv_extra()
	var mine := 0
	for mn in minions:
		if mn["life"] < 100.0 and not mn.get("ult", false):
			mine += 1
	var left: float = maxf(0.0, float(cds.get("skeleton", 0.0)))
	return [clampf(left / maxf(raise_max, 0.1), 0.0, 1.0), mine, cap]


## 게이지 [이름, 0~1, 색, 숫자 표시]. 고유 시스템이 없으면 이름이 ""
func gauge() -> Array:
	var sys: Dictionary = Data.CLASS_SYSTEM.get(id, {})
	if sys.is_empty():
		return ["", 0.0, Color.WHITE, ""]
	match id:
		"warrior":
			return [TranslationServer.translate(sys["name"]), rage / 100.0, sys["color"], "%d" % int(rage)]
		"mage":
			var e := (orb_i % 3) + 1
			return [TranslationServer.translate(sys["name"]), elem_charge / 100.0, ELEM_COL[e], TranslationServer.translate("다음: ") + TranslationServer.translate(["", "불", "얼음", "번개"][e])]
		"elf":
			return [TranslationServer.translate(sys["name"]), volley / 100.0, sys["color"], "%d%%" % int(volley)]
		"paladin":
			return [TranslationServer.translate(sys["name"]), faith / 100.0, sys["color"], TranslationServer.translate("막기 %d회") % int(faith / 30.0)]
		_:
			return [TranslationServer.translate(sys["name"]), minf(1.0, corpse_pos.size() / NEC_SPECIAL), sys["color"], "%d" % corpse_pos.size()]


func on_kill(p: Vector2, elite: bool, boss: bool) -> void:
	match id:
		"warrior":
			if p.distance_squared_to(g.ppos) < 170.0 * 170.0:
				_add_rage(4.0 if elite else 1.2)
		"paladin":
			faith = minf(100.0, faith + (40.0 if boss else (10.0 if elite else 1.5)))
			if faith < 100.0:
				_fx_every("faith", 0.3, true, [["fx_faith_gain"]], g.ppos + Vector2(randf_range(-10, 10), -22.0), 50.0)
		"necromancer":
			if corpse_pos.size() >= CORPSE_CAP:
				corpse_pos.remove_at(0)
				corpse_life.remove_at(0)
			corpse_pos.append(p)
			corpse_life.append(12.0)


## 받는 피해를 직업 시스템으로 바꾼다. 0이면 막았다.
func on_damage(dmg: float) -> float:
	match id:
		"warrior":
			_add_rage(12.0)
		"paladin":
			if faith >= 30.0 and block_cd <= 0.0:
				faith -= 30.0
				block_cd = 2.0
				g.fx_play(true, [["fx_faith_block"], ["fx_guard", 1.8, GOLD]], g.ppos - Vector2(0, 8), 45.0, 0.0, g.pface, 0.0, 0.0, 1, true)
				g.skills.rings.add(g.ppos, 12.0, 70.0, 0.3, GOLD, 6.0)
				g.sfx.play("holy", -6.0, 200)
				return 0.0
			for s in sancts:
				if (g.ppos - (s["pos"] as Vector2)).length() < float(s["r"]):
					return dmg * 0.7
		"necromancer":
			# 뼈 방패: 가장 가까운 해골이 부서지며 피해를 대신 받는다 (시체를 남긴다)
			var best := -1
			var bd := 220.0 * 220.0
			for k in minions.size():
				if minions[k].get("ult", false):
					continue
				var d: float = (minions[k]["pos"] as Vector2).distance_squared_to(g.ppos)
				if d < bd:
					bd = d
					best = k
			if best >= 0:
				var mp: Vector2 = minions[best]["pos"]
				minions.remove_at(best)
				g.fx_play(true, [["fx_bone_shield", 0.5], ["fx_death_bone", 0.8]], mp, 45.0)
				g.skills.rings.add(g.ppos, 10.0, 55.0, 0.25, SOUL, 5.0)
				if corpse_pos.size() < CORPSE_CAP:
					corpse_pos.append(mp)
					corpse_life.append(12.0)
				return 0.0
	return dmg


## 이펙트를 key마다 gap초에 한 번만 재생한다 (분노, 신앙 불티처럼 자주 생기는 것)
func _fx_every(key: String, gap: float, over: bool, cands: Array, p: Vector2, ms: float, r: float = 0.0) -> void:
	if t < float(fx_t.get(key, -1.0)):
		return
	fx_t[key] = t + gap
	g.fx_play(over, cands, p, ms, r)


func _add_rage(v: float) -> void:
	_fx_every("rage", 0.2, true, [["fx_rage_gain"]], g.ppos + Vector2(randf_range(-10, 10), -16.0), 50.0)
	var was := rage < 100.0
	rage = minf(100.0, rage + v)
	rage_idle = 0.0
	if was and rage >= 100.0:
		# 분노가 가득 차면 특수기 버튼이 빛난다(cast_special)
		g.toast(TranslationServer.translate("분노 가득! 특수기 준비"), Color(1.0, 0.35, 0.25))
		g.sfx.play("roar", -8.0)
## 대지 분쇄 위력 배율. 분노를 모두 쓴다.
func use_rage_for_quake() -> float:
	if id != "warrior":
		return 1.0
	var k := 1.0 + 1.5 * rage / 100.0
	rage = 0.0
	return k


# ---------- 직업 특수기 (2026-12-11) ----------
## 체력바 아래 직업 게이지가 가득 차면 특수기 버튼이 빛나고, 누르면 쓴다(main → cast_special).
## 전사 분노 100, 마법사 원소 반응 충전 100, 엘프 집중 사격 10번, 성전사 신앙 100, 네크로맨서 시체 NEC_SPECIAL구
## 네크로맨서 특수기 시체 대군은 2026-12-16에 뺐다(사용자: 시체가 해골을 강화하는 쪽으로). 남는 시체는 해골 레벨을 올린다(_skel_feed)
const SPECIAL := {"warrior": "분노 폭발", "mage": "원소 폭풍", "elf": "일제 사격", "paladin": "신성 폭발"}
## 특수기 버튼 아이콘: 정식 `icon_special_<직업>`(docs/atlas/64 시트 5)이 있으면 그것, 없으면 아래 공용 아이콘
const SPECIAL_ICON := {"warrior": "icon_might", "mage": "icon_spirit_fire", "elf": "icon_arrow", "paladin": "icon_heart", "necromancer": "icon_kills"}


func special_icon() -> String:
	var formal := "icon_special_" + id
	return formal if g.atlas.has_frame(formal) else String(SPECIAL_ICON.get(id, "icon_might"))
const NEC_SPECIAL := 12.0
var elem_charge := 0.0
var volley := 0.0
## 분노 폭발 뒤 분노 최대 효과가 이어지는 시간
var fury_t := 0.0
## 특수기 최소 재사용 대기(시체가 금방 쌓이는 네크로맨서가 연타하지 않게)
const SPECIAL_CD := 10.0
var special_cd := 0.0


func special_ratio() -> float:
	match id:
		"warrior":
			return rage / 100.0
		"mage":
			return elem_charge / 100.0
		"elf":
			return volley / 100.0
		"paladin":
			return faith / 100.0
		"necromancer":
			return minf(minf(1.0, corpse_pos.size() / NEC_SPECIAL), 1.0 - special_cd / SPECIAL_CD)
	return 0.0


func special_ready() -> bool:
	return SPECIAL.has(id) and special_cd <= 0.0 and special_ratio() >= 1.0


func cast_special() -> bool:
	if not special_ready() or g.state != Main.State.PLAYING or g.actives.spinning():
		return false
	special_cd = SPECIAL_CD
	var pp: Vector2 = g.ppos
	var a: float = g.area
	match id:
		"warrior":
			# 분노 폭발: 큰 포효 충격파 세 겹 + 8초간 분노 최대 효과
			rage = 0.0
			fury_t = 8.0
			var dmg: float = (60.0 + 6.0 * g.plevel) * g.might
			g.skills._aoe(pp, 270.0 * a, dmg, 650.0)
			for k in 3:
				g.skills.rings.add(pp, 20.0, (180.0 + 90.0 * k) * a, 0.45, Color(1.0, 0.3 + 0.15 * k, 0.2, 0.95), 9.0 - k * 2.0, 0.08 * k)
			g.fx_play(true, [["fx_rage_burst", 1.6], ["fx_hit_ring", 3.4, Color(1.0, 0.35, 0.25)]], pp - Vector2(0, 14), 45.0, 0.0, 1.0, 0.0, 0.0, 1, true)
			g.sfx.play("roar", -1.0)
		"mage":
			# 원소 폭풍: 적이 모인 곳 여섯 군데에서 세 가지 반응이 차례로 터진다
			elem_charge = 0.0
			var m: Monsters = g.monsters
			var c := m.query(pp.x, pp.y, 460.0)
			var spots: Array[Vector2] = []
			for k in 6:
				spots.append(m.pos[m.qbuf[randi() % c]] if c > 0 else pp + Vector2.from_angle(TAU * k / 6.0) * 160.0)
			for k in spots.size():
				var q: Vector2 = spots[k]
				var sum := 3 + k % 3
				g.actives.later.append({"t": g.actives.t + 0.12 * k, "f": func(): _react(q, sum, false)})
			g.skills.rings.add(pp, 20.0, 300.0 * a, 0.5, Color(0.8, 0.6, 1.0), 8.0)
			g.sfx.play("magic", -1.0)
		"elf":
			# 일제 사격: 사방 16줄 집중 사격
			volley = 0.0
			var dmg: float = (45.0 + 5.0 * g.plevel) * g.might * 1.2
			for k in 16:
				_focus_line(Vector2.from_angle(TAU * k / 16.0 + t), dmg)
			g.skills.rings.add(pp, 20.0, 240.0 * a, 0.4, Color(0.75, 0.95, 1.0), 7.0)
			g.sfx.play("snipe", -1.0)
		"paladin":
			# 신성 폭발: 체력 30% 회복, 2초 무적, 주변에 신성 피해
			faith = 0.0
			g.php = minf(g.max_hp, g.php + g.max_hp * 0.3)
			g.iframes = maxf(g.iframes, 2.0)
			g.skills._aoe(pp, 250.0 * a, (55.0 + 5.5 * g.plevel) * g.might, 500.0)
			for k in 2:
				g.skills.rings.add(pp, 20.0, (220.0 + 60.0 * k) * a, 0.5, GOLD, 8.0, 0.1 * k)
			g.fx_play(true, [["fx_faith_block", 2.0], ["fx_guard", 3.0, GOLD]], pp - Vector2(0, 10), 45.0, 0.0, 1.0, 0.0, 0.0, 1, true)
			g.sfx.play("holy", -1.0)
		"necromancer":
			# 시체 대군: 둘레 시체를 한꺼번에 해골로 일으킨다(최대 12, 해골 군주 셋)
			var n := 0
			while n < 12:
				var k := _take_corpse_near(pp, 640.0)
				if k < 0:
					break
				var cp := _remove_corpse(k)
				g.skills.rings.add_line(pp - Vector2(0, 14), cp - Vector2(0, 8), 0.4, SOUL, 3.0)
				_raise(cp, n < 3, 16.0)
				n += 1
			g.skills.rings.add(pp, 20.0, 320.0 * a, 0.5, SOUL, 8.0)
			g.sfx.play("dark", -1.0)
	if id != "warrior":
		# 직업 특수기 발동 그림(docs/atlas/64 시트 4). 없으면 직업 색 고리
		var sc_col: Color = {"mage": Color(0.7, 0.6, 1.0), "elf": Color(0.6, 1.0, 0.6), "paladin": GOLD, "necromancer": SOUL}.get(id, Color.WHITE)
		g.fx_play(true, [["fx_special_" + id, 2.2], ["fx_hit_ring", 3.4, sc_col]], pp - Vector2(0, 14), 50.0, 0.0, 1.0, 0.0, 0.0, 1, true)
	g.toast(TranslationServer.translate(SPECIAL[id]) + "!", Color(1.0, 0.86, 0.3))
	g.fx.skill_shake(0.8)
	g.vibrate(220, 1.0)
	g.hero_play("levelup" if g.hatlas.has_anim(g.hero_base + "_levelup") else "atk")
	if g.log_on:
		print("  SPECIAL %s t=%ds" % [id, int(g.time)])
	return true


# ---------- 마법사 원소 ----------
## 몬스터 i에게 원소 e를 남긴다. 다른 원소가 남아 있으면 반응이 터진다. 마법사만 동작한다.
func elem_hit(i: int, e: int) -> void:
	if id != "mage" or e == 0:
		return
	var m: Monsters = g.monsters
	if i < 0 or i >= m.n or m.hp[i] <= 0.0:
		return
	var cur := int(m.elem[i]) if m.elem_t[i] > 0.0 else 0
	if cur == 0 or cur == e:
		m.elem[i] = e
		m.elem_t[i] = 4.0
		return
	m.elem[i] = 0
	m.elem_t[i] = 0.0
	if react_budget < 1.0:
		return
	react_budget -= 1.0
	_react(m.pos[i], cur + e)


## a+b 합으로 반응을 고른다: 불(1)+얼음(2)=3 증기, 불(1)+번개(3)=4 과부하, 얼음(2)+번개(3)=5 초전도
func _react(p: Vector2, sum: int, charge: bool = true) -> void:
	if charge:
		elem_charge = minf(100.0, elem_charge + 4.0)
	var dmg: float = (25.0 + 3.0 * minf(g.plevel, 50.0)) * g.might
	var a: float = g.area
	match sum:
		3:
			g.skills._aoe(p, 85.0 * a, dmg, 300.0)
			g.fx_play(true, [["fx_react_steam"], ["fx_death_smoke", 2.2, Color(1, 1, 1, 0.9)]], p - Vector2(0, 10), 45.0)
			g.skills.rings.add(p, 10.0, 85.0 * a, 0.35, Color(1.0, 0.9, 0.8), 6.0)
		4:
			g.skills._aoe(p, 95.0 * a, dmg * 0.8, 650.0)
			g.fx_play(true, [["fx_react_overload"], ["fx_death_fire", 1.6]], p, 40.0)
			g.skills.rings.add(p, 10.0, 95.0 * a, 0.3, Color(1.0, 0.75, 0.3), 7.0)
		_:
			var m: Monsters = g.monsters
			var cnt := m.query(p.x, p.y, 105.0 * a)
			qlist.resize(cnt)
			for k in cnt:
				qlist[k] = m.qbuf[k]
			for i in qlist:
				g.hit(i, dmg * 0.5, 0.0, 0.0, 0.0)
				m.slow(i, 0.35, 3.0)
			g.fx_play(true, [["fx_react_supercond"], ["fx_bolt_node", 2.0, Color(0.6, 0.85, 1.0)]], p, 45.0)
			g.skills.rings.add(p, 105.0 * a, 10.0, 0.4, Color(0.5, 0.8, 1.0), 6.0)
	g.sfx.play("magic", -8.0, 120)


func _fire_orbs(l: int, evo: bool) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var tgt := m.nearest(pp.x, pp.y, 440.0)
	if tgt < 0:
		cds["orb"] = 0.25
		return
	var count: int = (5 if evo else 1 + l / 3) + g.lv_extra()
	var base := (m.pos[tgt] - pp).angle()
	for k in count:
		var e := (orb_i % 3) + 1
		orb_i += 1
		var a := base + (k - (count - 1) * 0.5) * 0.22
		orbs.append({"pos": pp - Vector2(0, 16), "vel": Vector2.from_angle(a) * 400.0, "life": 1.3, "e": e,
			"dmg": (14.0 + 5.0 * l) * g.might * (1.3 if evo else 1.0), "r": (30.0 + 3.0 * l) * g.area * g.lv_area()})
	g.hero_play("shoot")
	g.sfx.play("fire", -8.0, 120)
	# 마지막에 쏜 원소에 맞는 소리를 겹친다(불, 얼음, 번개)
	g.sfx.layer(["ba_orbfire", "ba_orbice", "ba_orbzap"][(orb_i + 2) % 3], -7.0, 110, true)


func _update_orbs(dt: float) -> void:
	var m: Monsters = g.monsters
	var w := 0
	for o in orbs:
		o["life"] -= dt
		o["pos"] += o["vel"] * dt
		var p: Vector2 = o["pos"]
		if o["life"] > 0.0 and m.query(p.x, p.y, 11.0) == 0:
			orbs[w] = o
			w += 1
			continue
		if o["life"] > 0.0:
			var e: int = o["e"]
			g.skills._aoe(p, o["r"], o["dmg"], 160.0, Vector2.ZERO, e)
			var pop: Array = [["fx_orb_pop_fire"], ["fx_death_fire", 0.8]] if e == FIRE else ([["fx_orb_pop_ice"], ["fx_hit_ring", 1.2, ELEM_COL[ICE]]] if e == ICE else [["fx_orb_pop_shock", 0.7], ["fx_bolt_node", 1.2]])
			g.fx_play(true, pop, p, 40.0)
	orbs.resize(w)


# ---------- 엘프 집중 ----------
func _update_focus(dt: float) -> void:
	var moving: bool = g.pmoving
	move_t = move_t + dt if moving else maxf(0.0, move_t - dt * 3.0)
	if moving and move_t >= 2.0:
		_fx_every("momentum", 0.15, false, [["fx_momentum"]], g.ppos + Vector2(-14.0 * g.pface, 14.0), 50.0)
	if focus < 100.0:
		focus = minf(100.0, focus + (22.0 if moving else 85.0) * dt)
		return
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var tgt := m.nearest(pp.x, pp.y, 650.0)
	if tgt < 0:
		return
	focus = 0.0
	volley = minf(100.0, volley + 10.0)
	_focus_line((m.pos[tgt] - pp).normalized(), (45.0 + 5.0 * g.plevel) * g.might)


## 집중 사격 한 줄: 주인공에서 dir로 720 길이를 꿰뚫는다
func _focus_line(dir: Vector2, dmg: float) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var seen := {}
	var a := pp - Vector2(0, 14)
	var b := a + dir * 720.0
	var step := 24.0
	var d := 0.0
	while d <= 720.0:
		var q := a + dir * d
		var cnt := m.query(q.x, q.y, 22.0)
		for k in cnt:
			var i := m.qbuf[k]
			if seen.has(m.uid[i]):
				continue
			seen[m.uid[i]] = true
			g.hit(i, dmg, dir.x, dir.y, 380.0)
		d += step
	g.skills.rings.add_line(a, b, 0.22, Color(0.75, 0.95, 1.0), 6.0)
	focus_shots.append({"pos": a, "dir": dir, "life": 0.18})
	g.fx_play(true, [["fx_focus_hit"], ["fx_arrow_hit_evo", 1.4]], a + dir * 60.0, 40.0, dir.angle())
	g.hero_play("shoot")
	g.sfx.arrow()
	if seen.size() >= 3:
		g.fx.add_hitstop(0.05)


# ---------- 성전사 ----------
func _throw_hammers(l: int, evo: bool) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var tgt := m.nearest(pp.x, pp.y, 420.0)
	if tgt < 0:
		cds["hammer"] = 0.3
		return
	var count: int = (5 if evo else 1 + l / 3) + (g.lv_extra() + 1) / 2
	var base := (m.pos[tgt] - pp).angle()
	for k in count:
		var a := base + (k - (count - 1) * 0.5) * 0.5
		hammers.append({"pos": pp - Vector2(0, 14), "vel": Vector2.from_angle(a) * 520.0, "out": (260.0 + 12.0 * l) / 520.0,
			"back": false, "dmg": (22.0 + 8.0 * l) * g.might * (1.6 if evo else 1.0), "hit": [], "evo": evo})
	g.face_to(cos(base))
	g.hero_play("atk")
	g.sfx.play("heavy", -6.0, 120)
	g.sfx.layer("ba_hammer", -5.0, 120)


func _update_hammers(dt: float) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var w := 0
	for h in hammers:
		if not h["back"]:
			h["out"] -= dt
			if h["out"] <= 0.0:
				h["back"] = true
				h["hit"] = []
		else:
			var to: Vector2 = pp - (h["pos"] as Vector2)
			if to.length() < 26.0:
				if h["evo"]:
					g.skills._aoe(h["pos"], 90.0 * g.area, float(h["dmg"]), 320.0)
					g.fx_play(true, [["fx_hammer_burst"], ["fx_levelup_ring", 1.4, GOLD]], h["pos"], 45.0)
					g.skills.rings.add(h["pos"], 10.0, 90.0 * g.area, 0.3, GOLD, 6.0)
				continue
			h["vel"] = to.normalized() * 620.0
		h["pos"] += h["vel"] * dt
		var p: Vector2 = h["pos"]
		var cnt := m.query(p.x, p.y, 18.0)
		var hl: Array = h["hit"]
		for k in cnt:
			var i := m.qbuf[k]
			if hl.has(m.uid[i]):
				continue
			hl.append(m.uid[i])
			var d: Vector2 = (h["vel"] as Vector2).normalized()
			if k == 0:
				g.fx_play(true, [["fx_hammer_hit"]], m.pos[i] - Vector2(0, 10), 40.0)
			g.hit(i, h["dmg"], d.x, d.y, 300.0)
		hammers[w] = h
		w += 1
	hammers.resize(w)


func _aura(dt: float, l: int) -> void:
	aura_t -= dt
	if aura_t > 0.0:
		return
	aura_t = 0.5
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var r: float = (80.0 + 8.0 * l) * g.area
	var cnt := m.query(pp.x, pp.y, r)
	qlist.resize(cnt)
	for k in cnt:
		qlist[k] = m.qbuf[k]
	for i in qlist:
		var d := (m.pos[i] - pp).normalized()
		g.hit(i, (4.0 + 2.0 * l) * g.might, d.x, d.y, 60.0)
	if cnt > 0:
		g.php = minf(g.max_hp, g.php + mini(cnt, 4) * (0.5 + 0.08 * l))
		g.skills.rings.add(pp, r * 0.6, r, 0.3, Color(GOLD.r, GOLD.g, GOLD.b, 0.7), 3.0)


func _place_sanctuary(l: int) -> void:
	sancts.append({"pos": g.ppos, "life": 4.0 + 0.3 * l, "r": (100.0 + 6.0 * l) * g.area, "tick": 0.0})
	g.fx_play(false, [["skill_sanctuary"], ["fx_levelup_ring", 1.6, GOLD]], g.ppos + Vector2(0, 10), 60.0)
	# Lv3·6: 둘레에 작은 성역이 하나씩 더 생긴다
	for k in l / 3:
		var q: Vector2 = g.ppos + Vector2.from_angle(randf() * TAU) * randf_range(130.0, 220.0)
		sancts.append({"pos": q, "life": 3.0 + 0.2 * l, "r": (60.0 + 4.0 * l) * g.area, "tick": 0.0})
		g.fx_play(false, [["skill_sanctuary", 0.6], ["fx_levelup_ring", 1.0, GOLD]], q + Vector2(0, 10), 60.0)
	while sancts.size() > 3 + l / 3 * 2:
		sancts.pop_front()
	g.sfx.play("holy", -6.0)


func _update_sancts(dt: float) -> void:
	var m: Monsters = g.monsters
	var w := 0
	for s in sancts:
		s["life"] -= dt
		if s["life"] <= 0.0:
			continue
		s["tick"] -= dt
		if s["tick"] <= 0.0:
			s["tick"] = 0.25
			var p: Vector2 = s["pos"]
			var cnt := m.query(p.x, p.y, s["r"])
			for k in cnt:
				m.slow(m.qbuf[k], 0.5, 0.4)
		sancts[w] = s
		w += 1
	sancts.resize(w)


# ---------- 네크로맨서 ----------
func _update_corpses(dt: float) -> void:
	var w := 0
	for k in corpse_pos.size():
		var l := corpse_life[k] - dt
		if l <= 0.0:
			continue
		corpse_pos[w] = corpse_pos[k]
		corpse_life[w] = l
		w += 1
	corpse_pos.resize(w)
	corpse_life.resize(w)


func _take_corpse_near(p: Vector2, r: float) -> int:
	var best := -1
	var bd := r * r
	for k in corpse_pos.size():
		var d := corpse_pos[k].distance_squared_to(p)
		if d < bd:
			bd = d
			best = k
	return best


func _remove_corpse(k: int) -> Vector2:
	var p := corpse_pos[k]
	corpse_pos.remove_at(k)
	corpse_life.remove_at(k)
	return p


func _fire_spears(l: int) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var tgt := m.nearest(pp.x, pp.y, 480.0)
	if tgt < 0:
		cds["bonespear"] = 0.25
		return
	var count: int = 1 + l / 3 + g.lv_extra()
	var base := (m.pos[tgt] - pp).angle()
	for k in count:
		var a := base + (k - (count - 1) * 0.5) * 0.16
		var np: bool = g.w_no_pierce > 0.0
		spears.append({"pos": pp - Vector2(0, 14), "vel": Vector2.from_angle(a) * 560.0, "life": 1.2,
			"pierce": 1 if np else 2 + l / 2 + g.w_pierce, "dmg": (12.0 + 5.0 * l) * g.might * (1.0 + g.w_no_pierce if np else 1.0), "hit": []})
	g.hero_play("shoot")
	g.sfx.play("dark", -8.0, 150)
	g.sfx.layer("ba_bone", -7.0, 120, true)


func _update_spears(dt: float) -> void:
	var m: Monsters = g.monsters
	var w := 0
	for s in spears:
		s["life"] -= dt
		if s["life"] <= 0.0:
			continue
		s["pos"] += s["vel"] * dt
		var p: Vector2 = s["pos"]
		var cnt := m.query(p.x, p.y, 10.0)
		var hl: Array = s["hit"]
		var dead := false
		for k in cnt:
			var i := m.qbuf[k]
			if hl.has(m.uid[i]):
				continue
			hl.append(m.uid[i])
			var d: Vector2 = (s["vel"] as Vector2).normalized()
			g.hit(i, s["dmg"], d.x, d.y, 220.0)
			s["pierce"] -= 1
			if s["pierce"] <= 0:
				dead = true
				break
		if dead:
			g.fx_play(true, [["fx_bone_hit", 0.5], ["fx_death_bone", 0.6]], p, 40.0)
			continue
		spears[w] = s
		w += 1
	spears.resize(w)


static func skel_tier(l: int) -> int:
	return 3 if l >= 8 else (2 if l >= 5 else (1 if l >= 3 else 0))


## 해골 레벨과 기술(2026-12-16 "시체가 부활할 때 레벨이 오르면 해골도 기술이 있게"):
## 일어날 때 네크로맨서 판 레벨 SKEL_LV_STEP마다 +1(최대 SKEL_LV_MAX), 남는 시체를 먹으면 +1(_skel_feed).
## 레벨마다 피해 +12%, 기술: Lv3 뼈 던지기, Lv5 회전 베기, Lv7 공포의 울음, Lv10 무너질 때 죽음의 폭발
const SKEL_LV_STEP := 5
const SKEL_LV_MAX := 10
const SKEL_LV_DMG := 0.12
const SKEL_SK_LV := [3, 5, 7, 10]
const SKEL_SK_CD := [2.8, 5.0, 8.0]
func skel_lv_start() -> int:
	return clampi(1 + g.plevel / SKEL_LV_STEP, 1, SKEL_LV_MAX)


func skel_mult(mn: Dictionary) -> float:
	return 1.0 + SKEL_LV_DMG * float(int(mn.get("slv", 1)) - 1)


## 해골이 꽉 찼을 때 남는 시체: 가장 낮은 레벨의 해골이 흡수해 레벨 +1, 수명 회복
func _skel_feed() -> bool:
	var best := -1
	var bl := SKEL_LV_MAX
	for k in minions.size():
		var mn: Dictionary = minions[k]
		if mn.get("ult", false) or mn.get("golem", false):
			continue
		var lv := int(mn.get("slv", 1))
		if lv < bl:
			bl = lv
			best = k
	if best < 0:
		return false
	var mp: Vector2 = minions[best]["pos"]
	var kc := _take_corpse_near(mp, 420.0)
	if kc < 0:
		return false
	var cp := _remove_corpse(kc)
	var mn2: Dictionary = minions[best]
	mn2["slv"] = bl + 1
	mn2["life"] = maxf(float(mn2["life"]), 18.0)
	g.skills.rings.add_line(cp - Vector2(0, 8), mp - Vector2(0, 12), 0.35, SOUL, 3.0)
	g.skills.rings.add(mp, 6.0, 40.0, 0.35, SOUL, 4.0)
	g.fx_play(true, [["fx_soul_wisp", 1.2], ["fx_spawn", 0.7, SOUL]], mp - Vector2(0, 14), 60.0)
	for sl in SKEL_SK_LV:
		if bl + 1 == sl:
			g.toast(TranslationServer.translate("해골이 새 기술을 익혔다: %s") % TranslationServer.translate(SKEL_SK_NAME[SKEL_SK_LV.find(sl)]), SOUL)
	return true
const SKEL_SK_NAME := ["뼈 던지기", "회전 베기", "공포의 울음", "죽음의 폭발"]


## 해골 기술 (레벨에 따라). mn은 살아 있는 해골, l은 해골 무기 레벨
func _skel_skills(mn: Dictionary, dt: float, l: int) -> void:
	var lv := int(mn.get("slv", 1))
	if lv < SKEL_SK_LV[0]:
		return
	var m: Monsters = g.monsters
	var p: Vector2 = mn["pos"]
	var base: float = (10.0 + 5.0 * l) * g.might * skel_mult(mn)
	mn["s1"] = float(mn.get("s1", 0.0)) - dt
	if mn["s1"] <= 0.0:
		mn["s1"] = SKEL_SK_CD[0]
		var i := m.nearest(p.x, p.y, 230.0)
		if i >= 0:
			var q: Vector2 = m.pos[i]
			var d := (q - p).normalized()
			g.hit(i, base * 0.8, d.x, d.y, 120.0)
			# 돌며 날아가는 뼈(그림이 있으면) → 부딪혀 부서짐. 그림이 없으면 뼈빛 선
			if not g.fx_play(true, [["skx_bone_proj", 0.55]], (p + q) * 0.5 - Vector2(0, 10), 30.0, d.angle()):
				g.skills.rings.add_line(p - Vector2(0, 12), q - Vector2(0, 8), 0.2, BONE, 3.0)
			g.fx_play(true, [["skx_bone_hit", 0.65], ["fx_bone_hit", 0.6], ["fx_death_bone", 0.5]], q - Vector2(0, 6), 45.0, 0.0, 1.0, 0.0, 0.08)
	if lv >= SKEL_SK_LV[1]:
		mn["s2"] = float(mn.get("s2", 0.0)) - dt
		if mn["s2"] <= 0.0 and m.nearest(p.x, p.y, 60.0) >= 0:
			mn["s2"] = SKEL_SK_CD[1]
			g.skills._aoe(p, 62.0, base * 1.3, 200.0)
			g.skills.rings.add(p, 14.0, 62.0, 0.25, BONE, 5.0)
			g.fx_play(true, [["skx_spin", 1.2, Color.WHITE, false], ["fx_slash_hit", 1.2, SOUL]], p - Vector2(0, 10), 40.0, randf() * TAU)
	if lv >= SKEL_SK_LV[2]:
		mn["s3"] = float(mn.get("s3", 0.0)) - dt
		if mn["s3"] <= 0.0 and m.nearest(p.x, p.y, 110.0) >= 0:
			mn["s3"] = SKEL_SK_CD[2]
			var c := m.query(p.x, p.y, 110.0)
			for k in c:
				m.status(m.qbuf[k], Monsters.ST_FEAR, 1.5)
			g.skills.rings.add(p, 10.0, 110.0, 0.4, Color(SOUL, 0.8), 4.0)
			g.fx_play(true, [["skx_howl", 1.5], ["fx_soul_wisp", 1.0]], p - Vector2(0, 22), 50.0)


## Lv10 해골이 무너질 때: 죽음의 폭발
func _skel_burst(mn: Dictionary, l: int) -> void:
	if int(mn.get("slv", 1)) < SKEL_SK_LV[3] or mn.get("ult", false):
		return
	var p: Vector2 = mn["pos"]
	g.skills._aoe(p, 90.0 * g.area, (10.0 + 5.0 * l) * g.might * skel_mult(mn) * 3.0, 320.0)
	g.skills.rings.add(p, 10.0, 90.0 * g.area, 0.35, SOUL, 6.0)
	g.fx_play(true, [["skx_burst", 1.4], ["fx_corpse_explode", 1.2], ["fx_hit_ring", 1.6, SOUL]], p - Vector2(0, 14), 45.0)


func _raise(p: Vector2, lord: bool, life: float) -> void:
	if minions.size() >= MINION_CAP:
		return
	var tier := 3 if lord else mini(2, skel_tier(g.weapons.level("skeleton")))
	minions.append({"pos": p, "vel": Vector2.ZERO, "cd": 0.3, "life": life + SKEL_TIER_LIFE[tier], "lord": lord, "tier": tier,
		"face": 1.0, "age": 0.0, "ph": randf() * 4.0, "wind": 0.0, "slv": skel_lv_start(), "s1": randf() * 2.0, "s2": randf() * 3.0, "s3": randf() * 4.0})
	g.fx_play(false, [["ally_skeleton_rise"], ["fx_spawn", 0.8, SOUL]], p, 60.0)


## 네크로맨서 기본 공격: 시체 일으키기 (2026-12-11). 쿨타임마다 가까운 시체를 1 + 레벨/2 구 일으킨다.
## 시체가 없으면 주인 둘레 땅에서 짧게 사는 해골을 하나 불러낸다(판 시작에도 싸울 수 있게)
func _summon(l: int, evo: bool) -> void:
	var cap := (4 + l / 3) if evo else (3 + l / 3)
	var mine := 0
	for mn in minions:
		if mn["life"] < 100.0 and not mn.get("ult", false):
			mine += 1
	var tr_ := skel_tier(l)
	if tr_ > skel_tier_seen:
		skel_tier_seen = tr_
		g.toast(TranslationServer.translate("해골 진화: %s") % TranslationServer.translate(SKEL_TIER_NAME[tr_]), Color(0.6, 1.0, 0.6))
		g.skills.rings.add(g.ppos, 20.0, 260.0, 0.6, SOUL, 6.0)
	var n := mini(1 + l / 3 + g.lv_extra() / 2, cap - mine)
	if n <= 0:
		# 해골이 꽉 찼다: 남는 시체로 해골을 강화한다
		_skel_feed()
		cds["skeleton"] = 0.3
		return
	var raised := 0
	for j in n:
		var k := _take_corpse_near(g.ppos, 420.0)
		if k < 0:
			break
		var cp := _remove_corpse(k)
		g.fx_play(true, [["fx_soul_wisp"]], cp - Vector2(0, 10), 80.0)
		# 주인이 영혼을 불어넣는다: 네크로맨서 손에서 시체로 초록 빛줄기
		g.skills.rings.add_line(g.ppos - Vector2(0, 14), cp - Vector2(0, 8), 0.35, SOUL, 3.0)
		g.skills.rings.add(cp, 6.0, 46.0, 0.35, SOUL, 4.0)
		_raise(cp, evo, 18.0)
		raised += 1
	if raised == 0:
		var q: Vector2 = g.ppos + Vector2.from_angle(randf() * TAU) * randf_range(50.0, 90.0)
		g.skills.rings.add_line(g.ppos - Vector2(0, 14), q - Vector2(0, 8), 0.35, SOUL, 3.0)
		g.skills.rings.add(q, 6.0, 46.0, 0.35, SOUL, 4.0)
		_raise(q, evo, 10.0)
	g.sfx.play("dark", -8.0, 200)
	g.sfx.layer("ba_raise", -5.0, 400)


func _explode_corpses(l: int) -> void:
	var n := 1 + l / 3
	var done := 0
	while done < n:
		var k := _take_corpse_near(g.ppos, 340.0)
		if k < 0:
			break
		var p := _remove_corpse(k)
		g.skills._aoe(p, 75.0 * g.area, (24.0 + 9.0 * l) * g.might, 420.0)
		g.fx_play(true, [["fx_corpse_explode"], ["fx_death_bone", 1.6]], p, 45.0)
		g.skills.rings.add(p, 8.0, 75.0 * g.area, 0.3, SOUL, 6.0)
		done += 1
	if done == 0:
		cds["corpse"] = 0.4
	else:
		g.sfx.play("explode", -2.0 if done >= 3 else -6.0, 120)


## 해골: 땅에서 일어나는 동안은 움직이지 않고(0.5초), 비틀거리며 걷는다(걸음마다 속도가 출렁이고 몸이 좌우로 흔들림).
## 따라갈 때는 주인공 뒤에 무리 지어 서고, 적 앞에서는 팔을 뒤로 젖혔다가(0.15초) 내려친다. 서로 겹치지 않게 밀어낸다.
const SKEL_RISE_T := 0.5
const SKEL_WIND_T := 0.15
## 일어난 뒤 주인에게 인사하는 시간
const SKEL_BOW_T := 0.45

var _sk_pp := Vector2.ZERO
var _sk_pv := Vector2.ZERO
var _sk_back := Vector2.LEFT


func _update_minions(dt: float, l: int) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	if dt > 0.0:
		_sk_pv = _sk_pv.lerp((pp - _sk_pp) / dt, 1.0 - exp(-5.0 * dt))
	_sk_pp = pp
	if _sk_pv.length() > 40.0:
		_sk_back = -_sk_pv.normalized()
	# 보스가 있으면 해골이 보스를 노린다
	var boss_i: int = g.boss.find() if g.boss.active else -1
	var w := 0
	var nn := minions.size()
	# 서로 밀어내기용 위치(사전 조회를 n×n번 하지 않게 한 번 모은다)
	_mpos.resize(nn)
	for k in nn:
		_mpos[k] = minions[k]["pos"]
	for mn in minions:
		mn["life"] -= dt
		var lord: bool = mn["lord"]
		var golem: bool = mn.get("golem", false)
		if mn["life"] <= 0.0:
			# 무너지며 뼈가 흩어진다
			g.fx_play(true, [["ally_skeleton_lord_die" if lord else "ally_skeleton_die", 1.0], ["fx_death_bone", 0.6]], mn["pos"], 40.0)
			_skel_burst(mn, l)
			# 영혼이 주인에게 돌아간다
			if ((mn["pos"] as Vector2) - pp).length() < 500.0:
				g.skills.rings.add_line(mn["pos"] - Vector2(0, 12), pp - Vector2(0, 14), 0.3, SOUL, 2.0)
			continue
		mn["age"] = float(mn.get("age", 9.0)) + dt
		var p: Vector2 = mn["pos"]
		mn["cd"] -= dt
		mn["atk"] = maxf(0.0, float(mn.get("atk", 0.0)) - dt)
		if float(mn["age"]) < SKEL_RISE_T:
			minions[w] = mn
			w += 1
			continue
		_skel_skills(mn, dt, l)
		var on_boss := boss_i >= 0 and (m.pos[boss_i] - pp).length() < 900.0
		var tgt := -1
		if on_boss:
			tgt = boss_i
		else:
			# 대상 찾기는 0.15초마다만 (해골 수십 마리가 매 프레임 찾으면 느리다)
			tgt = int(mn.get("tgt", -1))
			var rt: float = float(mn.get("rt", 0.0)) - dt
			if tgt >= m.n or tgt < 0 or m.uid[tgt] != int(mn.get("tuid", -1)) or m.hp[tgt] <= 0.0 or rt <= 0.0:
				tgt = m.nearest(p.x, p.y, 280.0)
				rt = 0.15
				mn["tuid"] = m.uid[tgt] if tgt >= 0 else -1
			mn["tgt"] = tgt
			mn["rt"] = rt
		var reach := 48.0 if golem else (34.0 if lord else 26.0)
		# 내려치기 직전: 멈춰서 팔을 젖힌다
		if float(mn.get("wind", 0.0)) > 0.0:
			mn["wind"] = float(mn["wind"]) - dt
			mn["vel"] = (mn["vel"] as Vector2) * exp(-16.0 * dt)
			mn["pos"] = p + mn["vel"] * dt
			if mn["wind"] <= 0.0:
				mn["atk"] = Skills.ATK_T
				if tgt >= 0 and (m.pos[tgt] - p).length() < reach + 14.0:
					var goal_: Vector2 = m.pos[tgt]
					var d := (goal_ - p).normalized()
					var tier: int = int(mn.get("tier", 3 if lord else 0))
					var dmg: float = (10.0 + 5.0 * l) * g.might * SKEL_TIER_DMG[tier] * (2.5 if golem else 1.0) * skel_mult(mn)
					if golem:
						g.skills._aoe(goal_, 75.0 * g.area, dmg, 380.0)
						g.skills.rings.add(goal_, 10.0, 75.0 * g.area, 0.25, SOUL, 5.0)
					elif lord:
						g.skills._aoe(goal_, 40.0, dmg, 260.0)
					elif tier >= 2:
						# 해골 기사: 내려치면 둘레도 맞는다
						g.skills._aoe(goal_, 30.0, dmg, 220.0)
					else:
						g.hit(tgt, dmg, d.x, d.y, 180.0)
					mn["vel"] = d * 40.0
			minions[w] = mn
			w += 1
			continue
		var goal: Vector2
		var top := 230.0 if not lord else 200.0
		if golem:
			top = 160.0
		if tgt >= 0 and (on_boss or (m.pos[tgt] - pp).length() < 500.0):
			goal = m.pos[tgt]
			if (goal - p).length() < reach and mn["cd"] <= 0.0:
				mn["cd"] = 0.9 if golem else 0.6
				mn["wind"] = SKEL_WIND_T * (1.6 if golem else 1.0)
				mn["face"] = signf(goal.x - p.x) if absf(goal.x - p.x) > 2.0 else mn["face"]
		else:
			# 주인공 뒤에 무리 지어 선다(줄마다 7마리, 뒤로 갈수록 넓게)
			var row := w / 7
			var col := float(w % 7) - 3.0
			var perp := Vector2(-_sk_back.y, _sk_back.x)
			goal = pp + _sk_back * (62.0 + 34.0 * row) + perp * col * (32.0 + 4.0 * row) + Vector2(sin(t * 0.5 + w), cos(t * 0.7 + w * 1.3)) * 4.0
			var gd := (goal - p).length()
			top *= clampf(gd / 120.0, 0.35, 1.0)
			if gd < 10.0:
				goal = p
		# 비틀걸음: 걸음 주기마다 속도가 출렁인다
		var gait := 0.55 + 0.45 * absf(sin(float(mn["ph"]) * PI * 0.5))
		var dv := goal - p
		var v: Vector2 = dv.normalized() * minf(top * gait, dv.length() * 6.0) if dv.length() > 0.5 else Vector2.ZERO
		# 서로 밀어낸다 (해골은 많아야 MINION_CAP)
		var rad := 52.0 if golem else (38.0 if lord else 30.0)
		var rad2 := rad * rad
		for q in _mpos:
			var o: Vector2 = q - p
			var d2 := o.length_squared()
			if d2 < rad2 and d2 > 0.0001:
				var dd := sqrt(d2)
				v -= o / dd * (rad - dd) * 7.0
		mn["vel"] = (mn["vel"] as Vector2).lerp(v, 1.0 - exp(-8.0 * dt))
		mn["pos"] = p + mn["vel"] * dt
		var spd: float = (mn["vel"] as Vector2).length()
		mn["ph"] = float(mn["ph"]) + dt * spd / (24.0 if golem else 16.0)
		if absf(mn["vel"].x) > 30.0:
			mn["face"] = signf(mn["vel"].x)
		minions[w] = mn
		w += 1
	minions.resize(w)


# ---------- 궁극기 (skills.try_cast가 부른다) ----------
func cast_ult(u: String) -> float:
	match u:
		"divine":
			# 진화(신의 강림): 5초 무적, 빛기둥 2배, 끝날 때 체력 50% + 신앙 가득
			var ev: bool = g.skills.ult_evo
			g.iframes = maxf(g.iframes, 5.0 if ev else 3.0)
			pillar_t = 4.6 if ev else 2.6
			if ev:
				g.fx_play(true, [["ux_descent", 2.0]], g.ppos - Vector2(0, 20), 70.0, 0.0, 1.0, 0.0, 0.0, 1, true)
				g.actives.later.append({"t": g.actives.t + 4.6, "f": _descent_end})
				g.sfx.ult_skill("ult_divine", "holy")
				return 5.0
			g.fx_play(true, [["ult_divine_shield"], ["fx_levelup_pillar", 1.6, GOLD]], g.ppos, 60.0, 0.0, 1.0, 0.0, 0.0, 1, true)
			g.sfx.ult_skill("ult_divine", "holy")
			return 3.0
		"legion":
			# 진화(죽음의 군주): 12초, 뼈 골렘 2기, 군단이 처치한 적도 해골로(actives.on_kill)
			var lev: bool = g.skills.ult_evo
			legion_t = 12.0 if lev else 8.0
			legion_spawn = 0.0
			if lev:
				for k in 2:
					_raise(g.ppos + Vector2((k * 2 - 1) * 70.0, 10.0), true, 12.5)
					var gm: Dictionary = minions[minions.size() - 1]
					gm["ult"] = true
					gm["golem"] = true
				g.fx_play(false, [["ux_deathlord", 2.0]], g.ppos + Vector2(0, 10), 70.0, 0.0, 1.0, 0.0, 0.0, 1, true)
			for k in 10:
				_raise(g.ppos + Vector2.from_angle(TAU * k / 10.0) * 70.0, k % 3 == 0, 8.5)
				minions[minions.size() - 1]["ult"] = true
			g.fx_play(false, [["ult_legion_rift"], ["fx_summon_portal", 2.0, SOUL]], g.ppos + Vector2(0, 10), 70.0, 0.0, 1.0, 0.0, 0.0, 1, true)
			g.sfx.ult_skill("ult_legion", "dark")
			return 8.0
	return 0.0


func _descent_end() -> void:
	g.actives._heal(g.max_hp * 0.5)
	faith = 100.0


func _update_ults(dt: float) -> void:
	if pillar_t > 0.0:
		pillar_t -= dt
		var m: Monsters = g.monsters
		var c := m.query(g.ppos.x, g.ppos.y, 460.0)
		if c > 0 and int(pillar_t * 1000.0) % 150 < int(dt * 1000.0) + 1:
			for k in mini(2, c):
				var p: Vector2 = m.pos[m.qbuf[randi() % c]]
				g.skills._aoe(p, 55.0 * g.area, (45.0 + 4.0 * g.plevel) * g.might * g.skills.upow(), 280.0)
				if g.skills.ult_evo:
					var p2: Vector2 = m.pos[m.qbuf[randi() % c]]
					g.skills._aoe(p2, 55.0 * g.area, (45.0 + 4.0 * g.plevel) * g.might * g.skills.upow(), 280.0)
					g.fx_play(true, [["ult_divine_pillar"], ["fx_bolt_strike", 1.2, GOLD]], p2, 45.0)
				g.fx_play(true, [["ult_divine_pillar"], ["fx_bolt_strike", 1.2, GOLD]], p, 45.0)
				g.skills.rings.add(p, 8.0, 55.0 * g.area, 0.3, GOLD, 5.0)
	if legion_t > 0.0:
		legion_t -= dt
		legion_spawn -= dt
		if legion_spawn <= 0.0:
			legion_spawn = 1.0
			for k in 3:
				_raise(g.ppos + Vector2.from_angle(randf() * TAU) * 90.0, false, 8.0)
				minions[minions.size() - 1]["ult"] = true


# ---------- 매 프레임 ----------
func update(dt: float) -> void:
	t += dt
	special_cd = maxf(0.0, special_cd - dt)
	react_budget = minf(REACT_MAX, react_budget + REACT_PER_SEC * dt)
	block_cd -= dt
	fury_t = maxf(0.0, fury_t - dt)
	if id == "warrior":
		rage_idle += dt
		if rage_idle > 2.5:
			rage = maxf(0.0, rage - 10.0 * dt)
	elif id == "elf":
		_update_focus(dt)
	elif id == "necromancer":
		_update_corpses(dt)
	for w in g.weapons.owned:
		var wid: String = w["id"]
		if not OWN.has(wid):
			continue
		var l: int = w["lvl"]
		var evo: bool = w["evo"]
		if wid == "aura":
			_aura(dt, l)
			continue
		cds[wid] = float(cds.get(wid, 0.3)) - dt
		if cds[wid] > 0.0:
			continue
		match wid:
			"orb":
				cds[wid] = 0.8 * g.cdr
				_fire_orbs(l, evo)
			"hammer":
				cds[wid] = 2.0 * g.cdr
				_throw_hammers(l, evo)
			"sanctuary":
				cds[wid] = (7.0 - 0.3 * l) * g.cdr
				_place_sanctuary(l)
			"bonespear":
				cds[wid] = 0.9 * g.cdr
				_fire_spears(l)
			"skeleton":
				cds[wid] = (5.0 - 0.2 * l) * g.cdr  # 2026-12-11 너무 빠르다는 피드백: 2.6-0.15l → 5.0-0.2l
				raise_max = cds[wid]
				_summon(l, evo)
			"corpse":
				cds[wid] = (3.0 - 0.12 * l) * g.cdr
				_explode_corpses(l)
	_update_orbs(dt)
	_update_hammers(dt)
	_update_sancts(dt)
	_update_spears(dt)
	_update_minions(dt, maxi(1, g.weapons.level("skeleton")))
	var fw := 0
	for s in focus_shots:
		s["life"] -= dt
		if s["life"] <= 0.0:
			continue
		s["pos"] += (s["dir"] as Vector2) * 4000.0 * dt
		focus_shots[fw] = s
		fw += 1
	focus_shots.resize(fw)
	_update_ults(dt)


# ---------- 그리기 (skills.render가 부른다) ----------
func draw(sk) -> void:
	var r: Skills.RingNode = sk.rings
	# 바닥: 시체, 성역, 오라, 분노/집중 표시
	var cs: Skills.Spr = sk.spr["corpse"]
	if cs.ok():
		for k in corpse_pos.size():
			var a := 1.0 if corpse_life[k] > 2.0 else corpse_life[k] / 2.0
			sk._ground(cs, corpse_pos[k].x, corpse_pos[k].y + 6.0, 1.0, 1.0, 0, a * 0.85)
	for s in sancts:
		var pulse := 0.85 + 0.15 * sin(t * 4.0)
		r.circle(s["pos"], float(s["r"]), Color(GOLD.r, GOLD.g, GOLD.b, 0.45 * pulse), 3.0)
		r.circle(s["pos"], float(s["r"]) * 0.7, Color(GOLD.r, GOLD.g, GOLD.b, 0.2 * pulse), 2.0)
	if g.weapons.level("aura") > 0:
		var ar: float = (80.0 + 8.0 * g.weapons.level("aura")) * g.area
		var ha: Skills.Spr = sk.spr["holy_aura"]
		if ha.ok():
			var sc := ar * 2.0 / (ha.sz[0].x * ha.k)
			sk._ground(ha, g.ppos.x, g.ppos.y + 10.0, sc, sc, ha.fi(t, 8.0), 0.75)
		else:
			r.circle(g.ppos, ar, Color(GOLD.r, GOLD.g, GOLD.b, 0.3), 2.0)
	if id == "warrior" and rage >= 100.0:
		var ra: Skills.Spr = sk.spr["rage_aura"]
		if ra.ok():
			sk._ground(ra, g.ppos.x, g.ppos.y + 4.0, 1.0, 1.0, ra.fi(t, 11.0), 0.9)
		else:
			r.circle(g.ppos + Vector2(0, 8), 22.0 + 3.0 * sin(t * 14.0), Color(1.0, 0.3, 0.2, 0.8), 3.0)
	if id == "elf" and focus >= 100.0:
		var fr: Skills.Spr = sk.spr["focus_ready"]
		if fr.ok():
			sk._ground(fr, g.ppos.x, g.ppos.y + 10.0, 1.2, 1.2, fr.fi(t, 10.0), 0.95)
		else:
			r.circle(g.ppos + Vector2(0, 10), 18.0 + 2.0 * sin(t * 10.0), Color(0.6, 0.9, 1.0, 0.9), 2.0)
	# 마법사 수호 원소 구슬(칼날 자리에)
	var wp = g.weapons
	if wp.guard_elem > 0 and wp.guard_lv > 0 and wp.blade_count > 0:
		var gsp: Skills.Spr = sk.spr[["", "orb_fire", "orb_ice", "orb_shock"][wp.guard_elem]]
		var gr: float = wp._orbit_radius()
		for b in wp.blade_count:
			var a: float = wp.orbit_angle + b * TAU / wp.blade_count
			var p: Vector2 = g.ppos + Vector2(cos(a), sin(a)) * gr
			if gsp.ok():
				var s := 1.25 + 0.12 * sin(t * 18.0 + b)
				sk._air(gsp, p.x, p.y, s, s, 0.0, gsp.fi(t + b * 0.1, 12.0))
			else:
				r.circle(p, 10.0, [Color.WHITE, Color(1.0, 0.5, 0.2), Color(0.5, 0.8, 1.0), Color(1.0, 0.9, 0.3)][wp.guard_elem], 4.0)
	# 공중: 구, 망치, 창, 해골
	for o in orbs:
		var sp: Skills.Spr = sk.spr[["", "orb_fire", "orb_ice", "orb_shock"][o["e"]]]
		if sp.ok():
			var p: Vector2 = o["pos"]
			sk._air(sp, p.x, p.y, 1.0 + 0.1 * sin(t * 20.0), 1.0 + 0.1 * sin(t * 20.0), 0.0, sp.fi(t, 12.0))
	for h in hammers:
		var sp: Skills.Spr = sk.spr["hammer_evo" if h["evo"] else "hammer"]
		if sp.ok():
			var p: Vector2 = h["pos"]
			sk._air(sp, p.x, p.y, 1.0, 1.0, t * 16.0 if sp.spin else 0.0, sp.fi(t, 16.0))
	var ss: Skills.Spr = sk.spr["spear"]
	if ss.ok():
		for s in spears:
			var p: Vector2 = s["pos"]
			sk._air(ss, p.x, p.y, 1.0, 1.0, (s["vel"] as Vector2).angle(), ss.fi(t, 10.0))
	# 내 해골 표시(2026-12-09 사용자 요청): 발밑 영혼 고리, 주인과 잇는 영혼 실, 일어나면 주인에게 인사, 쉴 때 주인을 바라본다
	var rr: Skills.RingNode = sk.rings
	var pp: Vector2 = g.ppos
	var tethers := 0
	for mn in minions:
		if float(mn.get("age", 9.0)) < SKEL_RISE_T * 0.8:
			continue
		var p0: Vector2 = mn["pos"]
		var tier0: int = int(mn.get("tier", 3 if mn["lord"] else 0))
		var s0: float = 1.8 if mn.get("golem", false) else (1.25 if mn["lord"] else SKEL_TIER_SCALE[tier0])
		var a0 := 1.0 if mn["life"] > 1.0 else float(mn["life"])
		# 발밑 영혼 고리(납작한 타원, 천천히 숨쉬듯)
		var br := 1.0 + 0.08 * sin(t * 4.0 + float(mn["ph"]))
		rr.ellipse(p0 + Vector2(0, 22.0 * s0), 15.0 * s0 * br, 5.5 * s0 * br, Color(SOUL, 0.95 * a0), 3.0)
		rr.ellipse(p0 + Vector2(0, 22.0 * s0), 9.0 * s0 * br, 3.2 * s0 * br, Color(0.85, 1.0, 0.85, 0.6 * a0), 2.0)
		# 내 소환수 표시(2026-12-11): 머리 위 초록 영혼 표식(아래를 가리키는 작은 삼각형, 둥실 떠 있다)
		var hy := p0.y - 30.0 * s0 - 3.0 * sin(t * 3.0 + float(mn["ph"]))
		var hx := p0.x
		var mc := Color(0.55, 1.0, 0.55, 0.95 * a0)
		# 등급만큼 표식이 겹쳐 쌓인다(병사 1, 전사 2, 기사 3, 군주 금색 3)
		if tier0 == 3:
			mc = Color(1.0, 0.85, 0.35, 0.95 * a0)
		for kk in mini(tier0, 2) + 1:
			var yy := hy - 6.0 * kk
			rr.seg(Vector2(hx - 5.0, yy - 4.0), Vector2(hx + 5.0, yy - 4.0), mc, 2.5)
			rr.seg(Vector2(hx - 5.0, yy - 4.0), Vector2(hx, yy + 3.0), mc, 2.5)
			rr.seg(Vector2(hx + 5.0, yy - 4.0), Vector2(hx, yy + 3.0), mc, 2.5)
		# 영혼 실: 주인 가까운 해골만(최대 14), 가는 물결선 + 흐르는 빛
		var d0 := p0 - pp
		if tethers < 14 and d0.length() < 360.0 and d0.length() > 24.0:
			tethers += 1
			var a := pp - Vector2(0, 14)
			var b := p0 - Vector2(0, 14.0 * s0)
			var side := Vector2(-(b - a).y, (b - a).x).normalized() * 5.0
			var w := sin(t * 5.0 + float(mn["ph"]))
			var mid := (a + b) * 0.5 + side * w
			var tc := Color(SOUL, 0.22 * a0)
			rr.seg(a, mid, tc, 1.5)
			rr.seg(mid, b, tc, 1.5)
			var k := fmod(t * 0.9 + float(mn["ph"]) * 0.25, 1.0)
			var q := a.lerp(mid, k * 2.0) if k < 0.5 else mid.lerp(b, k * 2.0 - 1.0)
			rr.circle(q, 1.5, Color(0.8, 1.0, 0.8, 0.7 * a0), 2.5)
	for mn in minions:
		var lord: bool = mn["lord"]
		var sp: Skills.Spr = sk.spr["skel_lord" if lord else "skel"]
		var at: float = mn.get("atk", 0.0)
		var sa: Skills.Spr = sk.spr["skel_lord_atk" if lord else "skel_atk"]
		var si: Skills.Spr = sk.spr["skel_lord_idle" if lord else "skel_idle"]
		if not sp.ok() or float(mn.get("age", 9.0)) < SKEL_RISE_T * 0.8:
			continue  # 일어나는 동안은 땅에서 솟는 그림(ally_skeleton_rise)이 대신 보인다
		var p: Vector2 = mn["pos"]
		var a := 1.0 if mn["life"] > 1.0 else float(mn["life"])
		# 뼈 골렘(직업 기술)은 해골 군주 그림을 크게 그린다
		var tier: int = int(mn.get("tier", 3 if lord else 0))
		var s: float = (1.8 if mn.get("golem", false) else SKEL_TIER_SCALE[tier]) * (1.0 + 0.025 * float(int(mn.get("slv", 1)) - 1))
		var tc: Color = SKEL_TIER_TINT[tier]
		if tier == 1 or tier == 2:
			# 등급 정식 그림이 있으면 그것을(색·크기는 그림에 맡긴다)
			var tsp: Skills.Spr = sk.spr["skel_t%d" % tier]
			if tsp.ok():
				sp = tsp
				var tsa: Skills.Spr = sk.spr["skel_t%d_atk" % tier]
				var tsi: Skills.Spr = sk.spr["skel_t%d_idle" % tier]
				if tsa.ok():
					sa = tsa
				if tsi.ok():
					si = tsi
				s = 1.2 if tier == 1 else 1.3  # 정식 그림이 기본 해골보다 작게 잘려서 키운다
				tc = Color.WHITE
		var fc: float = mn["face"]
		var ph: float = mn["ph"]
		var spd: float = (mn["vel"] as Vector2).length()
		var y := p.y - 4.0 * s
		var age: float = float(mn.get("age", 9.0))
		var bow_t := age - SKEL_RISE_T
		if spd < 14.0 and int(mn.get("tgt", -1)) < 0:
			fc = 1.0 if pp.x > p.x else -1.0  # 쉴 때는 주인을 바라본다
		if bow_t >= 0.0 and bow_t < SKEL_BOW_T:
			# 일어나자마자 주인 쪽으로 고개 숙여 인사
			var bk := sin(bow_t / SKEL_BOW_T * PI)
			var fm := 1.0 if pp.x > p.x else -1.0
			sk._air(sp, p.x, y + 2.0 * bk, fm * s, s * (1.0 - 0.12 * bk), fm * 0.45 * bk, 0, a, tc)
			continue
		if float(mn.get("wind", 0.0)) > 0.0:
			# 팔을 뒤로 젖힌다: 뒤로 기울고 몸을 편다
			sk._air(sp, p.x, y - 1.0, fc * s, s * 1.04, -fc * 0.18, 0, a, tc)
		elif at > 0.0 and sa.ok():
			sk._air(sa, p.x, y, fc * s, s, fc * 0.08, sk.atk_frame(sa, at), a, tc)
		elif spd < 14.0:
			# 서 있을 때: 해골이 덜그럭거리며 천천히 흔들린다
			if si.ok():
				sk._air(si, p.x, y, fc * s, s, 0.0, si.fi(t + p.x * 0.01, 5.0), a, tc)
			else:
				sk._air(sp, p.x, y, fc * s, s, sin(t * 2.2 + p.x * 0.05) * 0.04, 0, a, tc)
		else:
			# 비틀걸음: 이동 거리에 맞춘 다리 + 걸음마다 좌우로 기우뚱, 살짝 튐
			var f := int(ph) % sp.uvs.size()
			var sway := sin(ph * PI * 0.5) * (0.09 if not lord else 0.06)
			var bob := absf(sin(ph * PI * 0.5)) * 2.0
			sk._air(sp, p.x, y - bob, fc * s, s, sway, f, a, tc)
	var fa: Skills.Spr = sk.spr["focus_arrow"]
	if fa.ok():
		for s in focus_shots:
			var p: Vector2 = s["pos"]
			sk._air(fa, p.x, p.y, 1.6, 1.6, (s["dir"] as Vector2).angle(), fa.fi(t, 20.0))
	# 마법사: 원소가 남은 적 머리 위 표식 (화면 가까운 것만, 최대 STATUS_MAX개)
	if id == "mage":
		var m: Monsters = g.monsters
		var shown := 0
		var view: float = g.view_radius()
		for i in m.n:
			if m.elem_t[i] <= 0.0:
				continue
			var p: Vector2 = m.pos[i]
			if absf(p.x - g.ppos.x) > view or absf(p.y - g.ppos.y) > view * 0.7:
				continue
			var st: Skills.Spr = sk.spr.get("status_%d" % int(m.elem[i]))
			if st == null or not st.ok():
				continue
			sk._air(st, p.x, p.y - 30.0, 1.0, 1.0, 0.0, st.fi(t + i * 0.13, 8.0), minf(1.0, m.elem_t[i]))
			shown += 1
			if shown >= STATUS_MAX:
				break
