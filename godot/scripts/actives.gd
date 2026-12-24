class_name Actives
extends RefCounted
## 직업 기술: 직업마다 칸 3개(Q, E, R / 1, 2, 3, 화면 버튼). 칸마다 후보 4개(Data.SKILL_SLOTS, 정의 Data.SKILL_DEFS).
## 칸이 열리는 레벨(Data.SKILL_LV.open)에 이르면 카드가 나오고(후보 4개 중 무작위 3장) 하나를 고른다.
## 진화 레벨(evo)에는 그 칸 기술이 한 번 진화하고, 한참 뒤(ult) 궁극기가 진화한다(skills.ult_evo). 모두 판마다 처음부터.
## main이 next_card()로 고를 카드를 묻고, choose(k, id) / evolve(k) / evolve_ult()로 결과를 알린다.
## 대상이 없어서 못 쓰면 쿨타임을 쓰지 않는다(false). 쿨타임은 쓸 때의 기술 가속(g.scdr)으로 정한다.
## 매 프레임 몬스터 전체를 돌지 않는다. 범위 판정은 공간 해시(query)만 쓴다.
## 공용 장치: 버프(buffs), 지속 지역(zones), 투사체(shots), 소환수(pets), 지연 실행(later).

const ICE := Color(0.55, 0.85, 1.0)
const GOLD := Color(1.0, 0.86, 0.35)
const VINE := Color(0.45, 1.0, 0.4)
const PLAGUE := Color(0.7, 0.95, 0.3)
const RAGE := Color(1.0, 0.35, 0.25)
const SHOCK := Color(1.0, 0.92, 0.4)
const FIRE := Color(1.0, 0.55, 0.25)
const ARCANE := Color(0.75, 0.5, 1.0)
const SOULC := Color(0.6, 1.0, 0.6)
const BLOOD := Color(1.0, 0.3, 0.35)
const BONE := Color(0.95, 0.92, 0.82)
const LOCKED := {"id": "", "name": "", "cd": 1.0, "tmp": "ui_lock", "color": Color(0.6, 0.6, 0.7)}

var g
var id := ""
## 마법사 타고난 마나 방패: 받는 피해 35%를 마나로(피해 1당 마나 1.2). 마나 방패 기술을 쓰는 동안은 기술이 모두 막는다
const MAGE_SHIELD := 0.35
const MAGE_SHIELD_COST := 1.2
var defs: Array = []  # 칸마다 고른 기술 정의 (안 골랐으면 LOCKED)
var slots: Array = []  # 칸마다 후보 id 목록
var evo := [false, false, false]
## 각성(2단계 진화, 2026-12-09 사용자 요청): 진화한 기술이 SKILL_LV.awk 레벨에 한 번 더 깨어난다.
## 위력 AWK_POW배, 쿨타임 AWK_CD배, 쓸 때마다 각성 여진(주인공 둘레 충격파 두 번, 기술 색)
var awk := [false, false, false]
const AWK_POW := 1.35
const AWK_CD := 0.75
const AWK_COL := Color(0.75, 0.55, 1.0)
var ult_evo := false
## 기술 레벨(2026-12-10 사용자 요청: 레벨업 때 기술을 골라 올리며 진화). 칸이 열리면 Lv1, 레벨업 강화 카드로 하나씩 오른다.
## Lv2 위력, Lv3 범위·쿨타임, Lv4 진화, Lv5 메아리(한 번 더 시전) 또는 쿨타임, Lv6 위력·쿨타임, Lv7 각성
var slv := [0, 0, 0]
const SLV_MAX := 7
const SLV_EVO := 4
## 메아리를 붙이지 않는 기술(이동, 자기 강화, 소환, 연사): Lv5에 쿨타임 -20%를 대신 준다
const NO_ECHO := ["bash", "parry", "whirl", "bloodlust", "warcry", "berserk", "banner", "blink", "manashield", "iceslide", "overload",
	"vault", "windwalk", "shadowroll", "snipe", "poisonarrow", "wolfking", "hawkeye", "holydash", "reflect", "guardian", "release",
	"martyr", "sanctum", "corpsestep", "golem", "lich", "deadgate", "bonewall", "grove", "taunt"]
const ECHO_DELAY := 0.4
const ECHO_POW := 0.5
var lv: Dictionary = {}
var asking := false
var cd := PackedFloat32Array()  # 남은 쿨타임
var cd_max := PackedFloat32Array()  # 마지막으로 쓸 때의 전체 쿨타임 (버튼 표시용)
var t := 0.0
var qlist := PackedInt32Array()
var rng := RandomNumberGenerator.new()

# 이동기: 시작점 → 끝점을 move_dur 동안 이동
var move_t := 0.0
var move_dur := 0.0
var move_from := Vector2.ZERO
var move_to := Vector2.ZERO
var move_kind := ""
var move_hit := {}
var move_dmg := 0.0
# 받는 피해 감소
var guard_t := 0.0
var guard_k := 1.0
var whirl_t := 0.0
var whirl_tick := 0.0
# 엘프 저격 연사
var snipe_left := 0
var snipe_t := 0.0
var snipe_uid := -1
var balls: Array = []  # 번개 구체 {pos, vel, life, tick}
var zones: Array = []  # 지속 지역 {kind, pos, r, life, tick, gap, ...}
var shots: Array = []  # 투사체 {kind, pos, vel, life, dmg, r, pierce, hit, home}
var pets: Array = []  # 소환수 {kind, pos, life, tick, sc, face}
var later: Array = []  # 지연 실행 {t, f: Callable}
var links: Array = []  # 생명 흡수 {uid, life, tick}
var buffs := {}  # 이름 -> 남은 시간
## 표시 중인 회복 오라
var heal_fx_t := 0.0
## 피의 군주 보호막 (체력보다 먼저 깎인다)
var shield := 0.0
## 두 번 쓰기(번개 이동, 영혼 도약): 칸 → 남은 두 번째 사용
var second := {}
## 표식: uid -> 끝나는 시각 (연쇄 폭발, 사신의 낫)
var boom_mark := {}
var reap_mark := {}
var boom_chain := 0
## 지금까지 열린 칸 수 (main 안내용)
var opened := 0
var _in_hit := false
var _spr := {}

# ---------- 기술 자원 (Data.RESOURCES): 투기, 마나, 영혼 ----------
var res_kind := ""
var res := 0.0
var res_max := Data.RES_MAX
var res_gain := 1.0
var mana_regen := MANA_REGEN
## 게이지 수급(2026-12-24 "쿨타임이 지나도 게이지가 없으면 못 써야"): 기술 셋을 쿨타임마다 쓰면 초당 약 5가 든다.
## 기본 수급은 그 절반쯤이라 골라 써야 하고, 장비·무기(게이지 회복, 게이지 최대)·기의 그릇·기술 물약으로 늘린다.
const MANA_REGEN := 2.4
const STAMINA_MOVE := 3.0
const STAMINA_STILL := 1.0
## 처치로 얻는 양의 초당 한도 (투기, 신성력, 영혼). 정예는 한도와 따로
const KILL_RATE := {"fury": 3.0, "holy": 2.6, "soul": 3.0}
## 장비·무기의 게이지 최대 (main._recalc가 넣는다)
var max_add := 0.0
var potions := 0
var fight_t := -99.0
var fury_budget := 0.0
var poor_t := 0.0
var casts := 0
## 측정(--log): 기술이 준비됐는데 자원이 모자라 못 쓴 시간 / 열린 기술이 있던 시간
var starve_t := 0.0
var open_t := 0.0
var full := false
var empowered := false
var boost := 1.0
var full_t := 0.0
const FULL_BOOST := 1.3


func _init(game) -> void:
	g = game


func reset(char_id: String) -> void:
	hooks.clear()
	id = char_id
	rng.randomize()
	lv = Data.skill_lv(char_id)
	var off: Array[String] = g.dbg_skill_off
	slots = []
	defs = []
	if not off.has("*"):
		for ids in Data.SKILL_SLOTS.get(char_id, []):
			var list: Array = []
			for sid in ids:
				if not off.has(String(sid)):
					list.append(String(sid))
			slots.append(list)
			defs.append(LOCKED)
	evo = [false, false, false]
	awk = [false, false, false]
	slv = [0, 0, 0]
	bone_armor_t = 0.0
	ult_evo = false
	asking = false
	cd.resize(defs.size())
	cd_max.resize(defs.size())
	for k in defs.size():
		cd[k] = 0.0
		cd_max[k] = 1.0
	t = 0.0
	opened = 0
	move_t = 0.0
	guard_t = 0.0
	whirl_t = 0.0
	snipe_left = 0
	for a in [balls, zones, shots, pets, later, links]:
		a.clear()
	buffs.clear()
	second.clear()
	boom_mark.clear()
	reap_mark.clear()
	_spr.clear()
	heal_fx_t = 0.0
	shield = 0.0
	res_kind = Data.CLASS_RES.get(char_id, "")
	res_max = Data.RES_MAX + 10.0 * Save.level("res") + max_add
	mana_regen = MANA_REGEN
	res = res_max * 0.6 if res_kind == "mana" or res_kind == "stamina" else (res_max * 0.2 if res_kind == "soul" else 30.0)
	full = false
	empowered = false
	boost = 1.0
	full_t = 0.0
	potions = 0
	fight_t = -99.0
	fury_budget = 0.0
	poor_t = 0.0
	casts = 0
	starve_t = 0.0
	open_t = 0.0
	# 확인용: --sk=id,id,id 로 칸을 바로 고르고, --skills/--evo는 칸마다 무작위로 연다. --skevo는 모두 진화
	for k in defs.size():
		var forced: String = ""
		for sid in g.dbg_sk:
			if (slots[k] as Array).has(sid):
				forced = sid
		if forced != "":
			choose(k, forced, true)
		elif g.dbg_skills_open and not (slots[k] as Array).is_empty():
			choose(k, slots[k][rng.randi() % (slots[k] as Array).size()], true)
		if g.dbg_skevo and defs[k]["id"] != "":
			evo[k] = true
			awk[k] = true
			slv[k] = SLV_MAX
	if g.dbg_skevo:
		ult_evo = true
	g.skills.ult_evo = ult_evo


# ---------- 고르기·진화 ----------
## 다음에 보여 줄 카드: {"kind": "pick"|"evo"|"uevo", "k": 칸, "ids": 후보}. 없으면 빈 사전.
func next_card() -> Dictionary:
	if asking:
		return {}
	var pl: int = g.plevel
	var op: Array = lv["open"]
	for k in defs.size():
		if defs[k]["id"] == "" and pl >= int(op[k]) and not (slots[k] as Array).is_empty():
			var ids: Array = (slots[k] as Array).duplicate()
			ids.shuffle()
			return {"kind": "pick", "k": k, "ids": ids.slice(0, mini(3, ids.size()))}
	# 진화·각성은 강화 점수로 기술 레벨을 올려서 한다(slv). 궁극기 진화는 궁극기 Lv5(main.sp_apply)
	return {}


func choose(k: int, sid: String, quiet: bool = false) -> void:
	defs[k] = Data.skill_def(sid)
	slv[k] = maxi(slv[k], 1)
	cd[k] = 0.0
	cd_max[k] = float(defs[k]["cd"])
	opened += 1
	# 고른 기술은 바로 쓸 수 있어야 한다(2026-12-16 "쓸 수 있을 때 떠야"): 자원이 비용보다 적으면 채운다
	if res_kind != "":
		res = minf(res_max, maxf(res, cost(k) + 5.0))
	if not quiet:
		g.toast(TranslationServer.translate("새 기술: %s") % TranslationServer.translate(defs[k]["name"]), defs[k].get("color", Color.WHITE))
		g.sfx.skill("card_pick", "levelup", -3.0)


func evolve(k: int) -> void:
	evo[k] = true
	slv[k] = maxi(slv[k], SLV_EVO)
	cd[k] = 0.0
	g.toast(TranslationServer.translate("기술 진화! %s") % TranslationServer.translate(defs[k]["evo"]), Color(1.0, 0.86, 0.3))
	g.sfx.skill("evo", "levelup", -2.0)


func awaken(k: int) -> void:
	awk[k] = true
	slv[k] = SLV_MAX
	cd[k] = 0.0
	if g.log_on:
		print("  AWAKEN %s t=%ds" % [defs[k]["id"], int(g.time)])
	g.toast(TranslationServer.translate("기술 각성! %s") % awk_name(k), AWK_COL)
	g.sfx.skill("evo", "levelup", -1.0)


## 각성한 기술 이름: "각성 <진화 이름>"
func awk_name(k: int) -> String:
	return TranslationServer.translate("각성 %s") % TranslationServer.translate(defs[k]["evo"])


# ---------- 기술 레벨 ----------
func echo_ok(k: int) -> bool:
	return not NO_ECHO.has(String(defs[k]["id"]))


## 칸 k 기술의 레벨 효과
func slot_pow(k: int) -> float:
	return 1.0 + (0.25 if slv[k] >= 2 else 0.0) + (0.25 if slv[k] >= 6 else 0.0)


func slot_cd(k: int) -> float:
	var c := 1.0
	if slv[k] >= 3:
		c *= 0.9
	if slv[k] >= 5 and not echo_ok(k):
		c *= 0.8
	if slv[k] >= 6:
		c *= 0.9
	return c


func slot_area(k: int) -> float:
	return SKILL_SCALE * (1.2 if slv[k] >= 3 else 1.0)


## 다음 레벨(nl)에 얻는 것 (카드 설명)
func level_desc(k: int, nl: int) -> String:
	var tr_ := TranslationServer
	var d: Dictionary = defs[k]
	match nl:
		2:
			return tr_.translate("위력 +25%")
		3:
			return tr_.translate("범위 +20%, 쿨타임 -10%")
		4:
			return tr_.translate("★ 진화: %s") % tr_.translate(d["evo"]) + "\n" + tr_.translate(d["evo_desc"])
		5:
			return tr_.translate("메아리: 잠시 뒤 한 번 더 시전한다(위력 50%)") if echo_ok(k) else tr_.translate("쿨타임 -20%")
		6:
			return tr_.translate("위력 +25%, 쿨타임 -10%")
		7:
			return tr_.translate("★★ 각성: %s") % awk_name(k) + "\n" + tr_.translate("위력 +35%, 쿨타임 -25%, 쓸 때마다 각성 여진(주변 충격파 2번)")
	return ""


## 레벨업 강화 카드로 한 단계 올린다. 4에서 진화, 7에서 각성
func level_up(k: int) -> void:
	var nl: int = slv[k] + 1
	if nl == SLV_EVO:
		evolve(k)
	elif nl >= SLV_MAX:
		awaken(k)
	else:
		slv[k] = nl
		cd[k] = minf(cd[k], 0.5)
		g.toast(TranslationServer.translate("%s Lv%d") % [TranslationServer.translate(skill_name(k)), nl], defs[k].get("color", Color.WHITE))


func evolve_ult() -> void:
	ult_evo = true
	g.skills.ult_evo = true
	var u: Dictionary = Data.ULT_EVO.get(g.skills.ult, {})
	g.toast(TranslationServer.translate("궁극기 진화! %s") % TranslationServer.translate(u.get("name", "")), Color(1.0, 0.6, 0.3))
	g.sfx.skill("evo", "levelup", -2.0)


func is_evo(sid: String) -> bool:
	for k in defs.size():
		if defs[k]["id"] == sid:
			return evo[k]
	return false


func skill_name(k: int) -> String:
	var d: Dictionary = defs[k]
	if awk[k]:
		return awk_name(k)
	return String(d["evo"]) if evo[k] else String(d["name"])


## 기술 k에 드는 자원
func cost(k: int) -> float:
	if res_kind == "" or g.dbg_free_skill or empowered or (has("overload") and res_kind == "mana"):
		return 0.0
	return Data.SKILL_COST[mini(k, Data.SKILL_COST.size() - 1)]


func affordable(k: int) -> bool:
	return res + 0.001 >= cost(k)


## 쿨타임은 끝났는데 게이지가 모자라 못 쓰는 기술이 있다 (HUD 게이지가 붉게 깜빡인다)
func starving() -> bool:
	for k in cd.size():
		if is_ready(k) and not affordable(k):
			return true
	return false


## 게이지 최대치: 기본 + 기의 그릇 + 장비·무기
func set_max(add: float) -> void:
	max_add = add
	res_max = Data.RES_MAX + 10.0 * Save.level("res") + add
	res = minf(res, res_max)


func gain(v: float) -> void:
	res = minf(res_max, res + v * res_gain)


func drink(v: float) -> void:
	gain(v)
	g.fx_play(true, [["fx_pick_flash", 1.6, Data.RESOURCES["mana"]["color"]]], g.ppos - Vector2(0, 20), 40.0)


## main._on_death가 부른다. i: 죽는 몬스터 (아직 배열에 있다)
func on_kill(p: Vector2, elite: bool, i: int = -1) -> void:
	var m: Monsters = g.monsters
	var cursed := i >= 0 and m.vul_t[i] > 0.0 and id == "necromancer"
	match res_kind:
		"fury", "holy":
			fight_t = t
			var v := (10.0 if res_kind == "fury" else 8.0) if elite else minf(fury_budget, 1.2 if res_kind == "fury" else 0.9)
			if not elite:
				fury_budget -= v
			gain(v)
		"soul":
			# 2026-12-09: 1스테이지 네크로맨서가 3~4분에 죽었다(기술을 40초에 한 번꼴로만 씀). 1.5 → 2.5, 반경 280 → 340
			if (p - g.ppos).length_squared() < SOUL_R * SOUL_R or cursed:
				var sv := (14.0 if elite else minf(fury_budget, SOUL_KILL)) * (2.0 if cursed else 1.0)
				if not elite:
					fury_budget -= minf(fury_budget, SOUL_KILL)
				gain(sv)
	if i < 0:
		return
	var u: int = m.uid[i]
	if cursed and is_evo("curse") and rng.randf() < 0.5:
		for j in _list(p, 90.0):
			m.status(j, Monsters.ST_CURSE, 4.0)
	if boom_mark.has(u) and float(boom_mark[u]) > t and boom_chain < 25:
		boom_chain += 1
		later.append({"t": t + 0.08, "f": func(): _corpse_blast(p, 0.6)})
	if reap_mark.has(u) and float(reap_mark[u]) > t:
		g.cls._raise(p, false, 8.0)
	# 죽음의 군주: 군단이 도는 동안 처치한 적도 해골로 일어난다
	if id == "necromancer" and g.skills.ult_evo and g.cls.legion_t > 0.0 and rng.randf() < 0.25:
		var before: int = g.cls.minions.size()
		g.cls._raise(p, false, 6.0)
		if g.cls.minions.size() > before:
			g.cls.minions[before]["ult"] = true
	for z in zones:
		if z["kind"] == "plague" and z.get("evo", false) and int(z.get("kids", 0)) < 3 and p.distance_squared_to(z["pos"]) < float(z["r"]) * float(z["r"]):
			z["kids"] = int(z.get("kids", 0)) + 1
			later.append({"t": t + 0.05, "f": func(): _plague_at(p, 3.0, false)})
			break


func on_hurt(dmg: float) -> void:
	if res_kind == "fury" or res_kind == "holy":
		fight_t = t
		gain((3.0 + dmg * 0.3) * (1.5 if res_kind == "holy" else 1.0))


func res_name() -> String:
	return String(Data.RESOURCES[res_kind]["name"]) if res_kind != "" else ""


func count() -> int:
	return defs.size()


## 잠겨 있으면 열리는 레벨, 열렸으면 0
func lock_level(k: int) -> int:
	if k < defs.size() and defs[k]["id"] != "":
		return 0
	return int((lv.get("open", [3, 8, 15]) as Array)[mini(k, 2)])


func is_ready(k: int) -> bool:
	return k >= 0 and k < defs.size() and cd[k] <= 0.0 and lock_level(k) == 0


func remain(k: int) -> float:
	if lock_level(k) > 0:
		return 1.0
	return clampf(cd[k] / maxf(cd_max[k], 0.01), 0.0, 1.0)


func has(b: String) -> bool:
	return float(buffs.get(b, 0.0)) > 0.0


func _buff(b: String, dur: float) -> void:
	buffs[b] = maxf(float(buffs.get(b, 0.0)), dur)


# ---------- main.gd가 부르는 연결 지점 ----------
func taken_mult() -> float:
	var k := guard_k if guard_t > 0.0 else 1.0
	if bone_armor_t > 0.0:
		k *= BONE_ARMOR_K
	if has("berserk") and not is_evo("berserk"):
		k *= 1.2
	if has("lich"):
		k *= 0.6
	return k


func speed_mult() -> float:
	var k := (1.2 if whirl_t > 0.0 else 1.0) * speed_full()
	if has("berserk"):
		k *= 1.2
	if has("windwalk"):
		k *= 1.5
	return k


## 공격 속도(무기 쿨타임 배율): 광전사
func cdr_mult() -> float:
	return 1.0 / 1.5 if has("berserk") else 1.0


## 모든 피해 배율: 전쟁 깃발(안에 있을 때), 순교자의 결의, 리치
func dmg_mult() -> float:
	var k := 1.0
	if has("martyr"):
		k *= 1.6
	if has("lich"):
		k *= 1.4
	for z in zones:
		if z["kind"] == "banner" and g.ppos.distance_squared_to(z["pos"]) < float(z["r"]) * float(z["r"]):
			k *= 1.3
			break
	return k


func crit_full() -> float:
	var c := 0.1 if full and res_kind == "stamina" else 0.0
	if has("hawkeye"):
		c += 1.0
	return c


## 몬스터를 때릴 때 (main.hit)
func on_hit(i: int, dmg: float) -> void:
	if _in_hit:
		return
	_in_hit = true
	if has("bloodlust"):
		var k: float = (0.03 + 0.04 * g.cls.rage / 100.0) * (2.0 if is_evo("bloodlust") else 1.0)
		var heal: float = minf(dmg * k, g.max_hp * 0.02)
		var over: float = g.php + heal - g.max_hp
		g.php = minf(g.max_hp, g.php + heal)
		if over > 0.0 and is_evo("bloodlust"):
			shield = minf(g.max_hp * 0.3, shield + over)
		heal_fx_t = maxf(heal_fx_t, 0.2)
	if has("poisonarrow"):
		var dps: float = (4.0 + 0.5 * _lv()) * g.might
		if is_evo("poisonarrow"):
			g.monsters.dot_add(i, dps, 4.0, dps * 5.0)
		else:
			g.monsters.status(i, Monsters.ST_POISON, 4.0, dps)
	if has("overload") and rng.randf() < 0.5:
		if is_evo("overload"):
			for e in [ClassSys.FIRE, ClassSys.ICE, ClassSys.SHOCK]:
				g.cls.elem_hit(i, e)
		else:
			g.cls.elem_hit(i, 1 + rng.randi() % 3)
	_in_hit = false


## 주인공이 맞을 때 (main._damage_player, 피해 배율을 곱한 뒤). 돌려준 값만큼 받는다.
func on_player_hit(dmg: float) -> float:
	if has("windwalk"):
		g.fx_play(true, [["mv_roll", 0.8], ["fx_run_dust", 1.2, Color(0.7, 1.0, 0.8)]], g.ppos, 30.0)
		return 0.0
	if shield > 0.0:
		var a := minf(shield, dmg)
		shield -= a
		dmg -= a
		if dmg <= 0.0:
			g.fx_play(true, [["au_shield", 0.8], ["fx_guard", 1.0, BLOOD]], g.ppos - Vector2(0, 16), 40.0)
			return 0.0
	if has("parry"):
		var r: float = 110.0 * g.area * (2.0 if is_evo("parry") else 1.0)
		g.skills._aoe(g.ppos, r, (30.0 + 3.0 * _lv()) * g.might * POWER, 420.0)
		g.cls._add_rage(15.0)
		g.fx_play(true, [["sx_parry", 1.0], ["fx_guard", 1.6, Color(0.9, 0.9, 1.0)]], g.ppos - Vector2(0, 14), 45.0, 0.0, g.pface)
		g.skills.rings.add(g.ppos, 20.0, r, 0.25, Color(0.95, 0.95, 1.0), 6.0)
		g.sfx.skill("au_shield", "heavy", -3.0, 150)
		if is_evo("parry"):
			return 0.0
		return dmg * 0.2
	if has("manashield") and res > 1.0:
		var absorb := minf(dmg, res / 1.5)
		res -= absorb * 1.5
		if is_evo("manashield"):
			for k in 3:
				_shot("missile", g.ppos - Vector2(0, 16), Vector2.from_angle(rng.randf() * TAU) * 260.0, (12.0 + 1.2 * _lv()) * g.might, 2.5, true)
		g.fx_play(true, [["au_mana", 0.9], ["fx_hit_ring", 1.4, ARCANE]], g.ppos - Vector2(0, 16), 40.0)
		dmg -= absorb
	elif id == "mage" and res > 2.0:
		# 마법사 타고난 마나 방패(2026-12-13 사용자 요청): 받는 피해의 MAGE_SHIELD만큼 마나로 막는다(피해 1 = 마나 MAGE_SHIELD_COST)
		var ab := minf(dmg * MAGE_SHIELD, res / MAGE_SHIELD_COST)
		res -= ab * MAGE_SHIELD_COST
		dmg -= ab
		g.skills.rings.add(g.ppos - Vector2(0, 14), 18.0, 34.0, 0.2, Color(ARCANE.r, ARCANE.g, ARCANE.b, 0.8), 3.0)
		g.fx_play(true, [["au_mana", 0.6], ["fx_hit_ring", 1.0, ARCANE]], g.ppos - Vector2(0, 16), 40.0)
		g.sfx.skill("au_shield", "magic", -8.0, 200)
	if has("reflect"):
		var k := 6.0 * (2.0 if is_evo("reflect") else 1.0)
		var n: int = g.skills._aoe(g.ppos, 140.0 * g.area, maxf(dmg, 5.0) * k * g.might, 260.0)
		if n > 0:
			g.fx_play(true, [["sx_reflect", 1.0], ["au_reflect", 1.0]], g.ppos - Vector2(0, 16), 45.0)
	if dmg >= g.php:
		if has("guardian"):
			buffs.erase("guardian")
			var ev := is_evo("guardian")
			g.php = maxf(g.php, g.max_hp * (0.6 if ev else 0.3))
			g.iframes = maxf(g.iframes, 1.5)
			heal_fx_t = 1.0
			g.fx_play(true, [["sx_guardian", 1.4], ["fx_levelup_pillar", 1.6, GOLD]], g.ppos, 50.0, 0.0, 1.0, 0.0, 0.0, 1, true)
			if ev:
				g.skills._aoe(g.ppos, 220.0 * g.area, (60.0 + 6.0 * _lv()) * g.might * POWER, 500.0)
				g.skills.rings.add(g.ppos, 20.0, 220.0 * g.area, 0.4, GOLD, 9.0)
			g.toast("수호 천사!", GOLD)
			g.sfx.skill("au_heal", "holy", -2.0)
			return 0.0
		if has("berserk") and is_evo("berserk"):
			return maxf(0.0, g.php - 1.0)
	return dmg


## 기술 k를 쓴다. 성공하면 true. manual: 직접 눌렀는지 (자동 사용이면 안내 문구를 띄우지 않는다)
var manual := true


## 기술마다 손맛(사용자 요청 2026-12-09): [화면 흔들림, 진동 ms, 진동 세기]. 진화하면 1.25배.
## 강 = 땅 강타·폭발·거대한 일격, 중 = 돌진·일제 사격·넓은 범위, 나머지(버프·이동·소환)는 짧은 진동만.
## (2026-12-10 "쓴 티가 안 난다": 흔들림·진동을 키우고 시전 충격파 고리와 겹치는 타격음 sfx_skx_<id>를 더했다)
const FEEL_HEAVY := [0.78, 200, 1.0]
const FEEL_MID := [0.52, 120, 0.8]
const FEEL_LIGHT := [0.0, 45, 0.4]
## 기술 크기 기본 배율 (모든 기술이 예전보다 크게)
const SKILL_SCALE := 1.2
const SKILL_FEEL := {
	"slam": FEEL_HEAVY,
	"rift": FEEL_HEAVY,
	"combo": FEEL_HEAVY,
	"warcry": FEEL_HEAVY,
	"execute": FEEL_HEAVY,
	"pillar": FEEL_HEAVY,
	"gravity": FEEL_HEAVY,
	"prison": FEEL_HEAVY,
	"judgment": FEEL_HEAVY,
	"release": FEEL_HEAVY,
	"hammerthrow": FEEL_HEAVY,
	"corpseboom": FEEL_HEAVY,
	"golem": FEEL_HEAVY,
	"scythe": FEEL_HEAVY,
	"bigarrow": FEEL_HEAVY,
	"deadgate": FEEL_HEAVY,
	"bash": FEEL_MID,
	"hook": FEEL_MID,
	"vault": FEEL_MID,
	"snipe": FEEL_MID,
	"arrowrain": FEEL_MID,
	"chain": FEEL_MID,
	"blizzard": FEEL_MID,
	"bonevolley": FEEL_MID,
	"holydash": FEEL_MID,
	"taunt": FEEL_MID,
	"martyr": FEEL_MID,
	"lich": FEEL_MID,
	"berserk": FEEL_MID,
	"banner": FEEL_MID,
	"nova": FEEL_MID,
	"bombtrap": FEEL_MID,
	"missile": FEEL_MID,
	"vines": FEEL_MID,
	"plague": FEEL_MID,
	"firewall": FEEL_MID,
	"purge": FEEL_MID,
}


## 방향 기술(2026-12-11): 버튼을 누른 채 끌면 주인공에서 나가는 방향과 범위가 보이고, 놓으면 그 방향으로 쓴다(main._aim_*).
## [길이, 폭] (g.area를 곱해 그린다). 여기 없는 기술은 누르면 바로 쓴다
const AIM_SHAPE := {
	"rift": [620.0, 56.0], "combo": [130.0, 100.0], "firewall": [100.0, 440.0, "wall"], "vault": [420.0, 36.0],
	"bigarrow": [620.0, 68.0], "hammerthrow": [520.0, 52.0], "bonewall": [110.0, 210.0], "scythe": [150.0, 150.0],
	"bash": [300.0, 56.0], "iceslide": [260.0, 52.0], "shadowroll": [200.0, 50.0], "holydash": [240.0, 60.0],
	# 2026-12-18: 셋째 값이 모양. "wall" = [벽까지 거리, 벽 길이] 직선 벽, "ring" = [반경, 0] 둘레 원,
	# "point" = [사거리, 반경] 끌어서 고른 자리에 쓴다(덜 끌면 적이 가장 많은 곳)
	"pillar": [460.0, 110.0, "point"], "judgment": [420.0, 150.0, "point"],
}
## 끌어서 고른 방향 (쓰는 동안만, 아니면 ZERO)
var aim_dir := Vector2.ZERO
## 끌어서 고른 자리("point" 기술, 쓰는 동안만, 아니면 INF)
var aim_pt := Vector2.INF


func aim_shape(k: int) -> Array:
	var sid := String(defs[k]["id"])
	if sid == "firewall" and evo[k]:
		return [160.0, 0.0, "ring"]  # 진화한 화염 장벽은 주인공 둘레 원
	return AIM_SHAPE.get(sid, [])


## "point" 기술을 끌지 않았을 때 고를 자리: 적이 가장 많은 곳(없으면 앞쪽)
func auto_point(k: int) -> Vector2:
	var sh := aim_shape(k)
	var c := _cluster(float(sh[0]))
	return c if c != Vector2.INF else g.ppos + _dir() * float(sh[0]) * 0.5


func try_cast(k: int, by_hand: bool = true, dir: Vector2 = Vector2.ZERO, pt: Vector2 = Vector2.INF) -> bool:
	aim_dir = dir.normalized() if dir != Vector2.ZERO else Vector2.ZERO
	aim_pt = pt
	var ok_ := _try_cast(k, by_hand)
	aim_dir = Vector2.ZERO
	aim_pt = Vector2.INF
	return ok_


func _try_cast(k: int, by_hand: bool) -> bool:
	if not is_ready(k) or g.state != Main.State.PLAYING or spinning():
		return false
	manual = by_hand
	var need := cost(k)
	if res < need and potions > 0:
		potions -= 1
		drink(Data.POTION_MANA)
		if by_hand:
			g.toast(TranslationServer.translate("기술 물약! (남은 %d)") % potions, Data.RESOURCES[res_kind]["color"])
	if res < need:
		if by_hand and t - poor_t > 1.0:
			poor_t = t
			g.toast(TranslationServer.translate("%s 부족 (%d 필요)") % [TranslationServer.translate(res_name()), int(need)], Data.RESOURCES[res_kind]["color"])
		return false
	boost = FULL_BOOST if empowered else 1.0
	var sid := String(defs[k]["id"])
	var e: bool = evo[k]
	var aw: bool = awk[k]
	if aw:
		boost *= AWK_POW
	boost *= slot_pow(k)
	var area0: float = g.area
	g.area = area0 * slot_area(k)
	cast_sid = sid
	posed = false
	var ok: bool = _cast(sid, e)
	if ok and not posed and not spinning():
		_pose("cast")
	cast_sid = ""
	g.area = area0
	if not ok:
		boost = 1.0
		return false
	if empowered:
		empowered = false
		boost = 1.0
		g.fx_play(true, [["fx_hit_ring", 2.2, Data.RESOURCES[res_kind]["color"]]], g.ppos - Vector2(0, 20), 40.0)
	res -= need
	casts += 1
	g.sfx.cast()
	if id == "necromancer":
		bone_armor_t = BONE_ARMOR_T
		g.fx_play(true, [["fx_death_bone", 0.9], ["fx_hit_ring", 1.4, BONE]], g.ppos - Vector2(0, 12), 40.0)
	if CAST_SND.has(sid):
		g.sfx.skill("sk_" + sid, CAST_SND[sid], -2.0)
	# 소리 층(2026-12-13 "효과음이 부족하다"): 직업 시전음 + 가끔 기합(전사·엘프) + 0.12초 뒤 직업 타격음
	# 2026-12-14 기술마다 맞는 녹음 두 개를 섞은 층(tools/make_sfx_skr.py)이 주인공 소리. 직업 층은 뒤로 물린다
	g.sfx.layer("skr_" + sid, -1.0, 100)
	g.sfx.layer("cl_" + id, -9.0, 80)
	if (id == "warrior" or id == "elf") and randf() < 0.45:
		g.sfx.layer("vo_" + id, -5.0, 900)
	later.append({"t": t + 0.12, "f": func(): g.sfx.layer("imp_" + id, -8.0, 80)})
	if g.log_on:
		print("  SKILL %s%s t=%ds" % [sid, "+" if e else "", int(g.time)])
	var base := float(defs[k]["cd"])
	if sid == "guardian" and e:
		base = 45.0
	# 두 번 쓰기: 진화한 점멸·시체 걸음은 곧바로 한 번 더 쓸 수 있다
	if e and (sid == "blink" or sid == "corpsestep") and not second.get(k, false):
		second[k] = true
		cd_max[k] = 0.6
	else:
		second[k] = false
		cd_max[k] = base * g.scdr * (AWK_CD if aw else 1.0) * slot_cd(k)
	cd[k] = cd_max[k]
	if slv[k] >= 5 and echo_ok(k):
		_echo(k, sid, e)
	if aw:
		_awk_shock(k)
	var feel: Array = SKILL_FEEL.get(sid, FEEL_LIGHT)
	var fk := (1.45 if aw else 1.25) if e else 1.0
	g.vibrate(int(float(feel[1]) * fk), minf(1.0, float(feel[2]) * fk))
	if float(feel[0]) > 0.0:
		g.fx.skill_shake(float(feel[0]) * fk)
		# 시전 충격파: 기술 색 고리 두 겹 + 겹치는 타격음(있으면)
		var col: Color = defs[k].get("color", Color.WHITE)
		var big := float(feel[0]) >= float(FEEL_HEAVY[0])
		var rr: float = (210.0 if big else 150.0) * g.area * fk
		g.skills.rings.add(g.ppos, 18.0, rr, 0.35, col, 7.0 if big else 5.0)
		g.skills.rings.add(g.ppos, 10.0, rr * 0.6, 0.45, Color(1, 1, 1, 0.75), 3.0, 0.06)
		if big:
			g.fx_play(true, [["fx_hit_ring", 2.6 * fk, col]], g.ppos - Vector2(0, 10), 50.0)
	_skill_layer(sid, feel, fk)
	g.sfx.skill("skx_" + sid, "", -1.0, 100)
	return true


## 기술 공용 층(2026-12-16 docs/atlas/66 skl_<직업>): 모든 기술에 시전 섬광, 큰 기술은 충격·파동·파편·잔상,
## 방향 기술은 꼬리. 그림이 없으면 아무것도 그리지 않는다(지금 이펙트만)
func _skill_layer(sid: String, feel: Array, fk: float) -> void:
	var c := "skl_" + id + "_"
	var pp: Vector2 = g.ppos
	var dir: Vector2 = aim_dir if aim_dir != Vector2.ZERO else Vector2(signf(g.pface) if g.pface != 0.0 else 1.0, 0.0)
	g.fx_play(true, [[c + "cast", 1.1 * fk]], pp + dir * 18.0 - Vector2(0, 20), 40.0, 0.0, 1.0 if dir.x >= 0.0 else -1.0)
	if AIM_SHAPE.has(sid):
		g.fx_play(true, [[c + "trail", 1.3 * fk, Color.WHITE, true]], pp + dir * 70.0 - Vector2(0, 14), 40.0, dir.angle(), 1.0, 0.0, 0.04)
	var heavy := float(feel[0]) >= float(FEEL_HEAVY[0])
	if float(feel[0]) <= 0.0:
		return
	var at: Vector2 = pp + dir * (110.0 * g.area if AIM_SHAPE.has(sid) else 0.0)
	g.fx_play(false, [[c + "wave", (2.6 if heavy else 1.9) * fk * g.area]], at + Vector2(0, 10), 45.0, 0.0, 1.0, 0.0, 0.08)
	if heavy:
		g.fx_play(true, [[c + "impact", 1.8 * fk]], at - Vector2(0, 16), 45.0, 0.0, 1.0, 0.0, 0.04)
		g.fx_play(true, [[c + "debris", 1.5 * fk]], at - Vector2(0, 10), 50.0, 0.0, 1.0, 0.0, 0.12)
		g.fx_play(false, [[c + "linger", 1.8 * fk * g.area]], at + Vector2(0, 10), 110.0, 0.0, 1.0, 0.6, 0.3)


## 메아리(기술 Lv5): ECHO_DELAY초 뒤 같은 기술을 위력 ECHO_POW로 한 번 더. 자원·쿨타임은 쓰지 않는다
func _echo(k: int, sid: String, e: bool) -> void:
	var pw := ECHO_POW * slot_pow(k) * (AWK_POW if awk[k] else 1.0)
	var ak := slot_area(k)
	var ad := aim_dir
	later.append({"t": t + ECHO_DELAY, "f": func():
		if g.state != Main.State.PLAYING or defs[k]["id"] != sid:
			return
		boost = pw
		var a0: float = g.area
		g.area = a0 * ak
		aim_dir = ad
		_cast(sid, e)
		aim_dir = Vector2.ZERO
		g.area = a0
		boost = 1.0
		g.skills.rings.add(g.ppos, 10.0, 70.0, 0.3, defs[k].get("color", Color.WHITE), 3.0)})


## 각성 여진: 주인공 둘레로 기술 색 충격파 두 번(0.0초, 0.35초). 피해는 기술 위력에 비례
func _awk_shock(k: int) -> void:
	var col: Color = defs[k].get("color", AWK_COL)
	var dmg: float = (18.0 + 1.8 * _lv()) * g.might * POWER
	for j in 2:
		var dl := 0.35 * j
		var r: float = (130.0 + 40.0 * j) * g.area
		later.append({"t": t + dl, "f": func():
			var pp: Vector2 = g.ppos
			g.skills._aoe(pp, r, dmg, 260.0)
			g.skills.rings.add(pp, 14.0, r, 0.4, col, 7.0)
			g.skills.rings.add(pp, 10.0, r * 0.7, 0.35, AWK_COL, 4.0, 0.05)
			g.fx_play(false, [["fx_levelup_ring", 1.6, col], ["fx_hit_ring", 2.0, col]], pp + Vector2(0, 14), 40.0)})
	g.sfx.skill("awk", "magic", -6.0)


func _cast(sid: String, e: bool) -> bool:
	match sid:
		"bash": return _bash(e)
		"hook": return _hook(e)
		"rift": return _rift(e)
		"parry": return _parry(e)
		"whirl": return _whirl(e)
		"slam": return _slam(e)
		"bloodlust": return _self_buff("bloodlust", 6.0, "au_rage", "au_rage", "power")
		"combo": return _combo(e)
		"warcry": return _warcry(e)
		"berserk": return _self_buff("berserk", 8.0, "au_berserk", "au_rage", "power")
		"execute": return _execute(e)
		"banner": return _banner(e)
		"blink": return _blink(e)
		"firewall": return _firewall(e)
		"manashield": return _self_buff("manashield", 3.0, "au_mana", "au_shield", "guard")
		"iceslide": return _iceslide(e)
		"ball": return _ball(e)
		"chain": return _chain(e)
		"pillar": return _pillar(e)
		"missile": return _missile(e)
		"prison": return _prison(e)
		"blizzard": return _blizzard(e)
		"overload": return _self_buff("overload", 12.0 if e else 8.0, "au_power", "au_power", "power")
		"gravity": return _gravity(e)
		"vault": return _vault(e)
		"windwalk": return _windwalk(e)
		"bombtrap": return _bombtrap(e)
		"shadowroll": return _shadowroll(e)
		"snipe": return _snipe(e)
		"arrowrain": return _arrowrain(e)
		"poisonarrow": return _self_buff("poisonarrow", 5.0, "au_curse", "st_poison", "cast")
		"bigarrow": return _bigarrow(e)
		"vines": return _vines(e)
		"wolfking": return _wolfking(e)
		"hawkeye": return _self_buff("hawkeye", 12.0 if e else 8.0, "au_power", "au_power", "cast")
		"grove": return _grove(e)
		"nova": return _nova(e)
		"holydash": return _holydash(e)
		"lightchain": return _lightchain(e)
		"hammerthrow": return _hammerthrow(e)
		"taunt": return _taunt(e)
		"judgment": return _judgment(e)
		"reflect": return _self_buff("reflect", 5.0, "au_reflect", "au_shield", "guard")
		"purge": return _purge(e)
		"release": return _release(e)
		"guardian": return _self_buff("guardian", 60.0, "au_shield", "au_heal", "power")
		"sanctum": return _sanctum(e)
		"martyr": return _martyr(e)
		"harvest": return _harvest(e)
		"corpseboom": return _corpseboom(e)
		"bonewall": return _bonewall(e)
		"corpsestep": return _corpsestep(e)
		"plague": return _plague(e)
		"bonevolley": return _bonevolley(e)
		"drain": return _drain(e)
		"curse": return _curse(e)
		"golem": return _golem(e)
		"scythe": return _scythe(e)
		"lich": return _self_buff("lich", 15.0 if e else 10.0, "au_lich", "au_curse", "power")
		"deadgate": return _deadgate(e)
	return false


func update(dt: float) -> void:
	t += dt
	if bone_armor_t > 0.0:
		bone_armor_t -= dt
	for k in cd.size():
		if cd[k] > 0.0:
			cd[k] = maxf(0.0, cd[k] - dt)
	match res_kind:
		"mana":
			gain(mana_regen * dt)
		"stamina":
			gain((STAMINA_MOVE if g.pmoving else STAMINA_STILL) * dt)
		"soul":
			fury_budget = minf(6.0, fury_budget + float(KILL_RATE["soul"]) * dt)
		"fury", "holy":
			fury_budget = minf(3.0, fury_budget + float(KILL_RATE[res_kind]) * dt)
			if res_kind == "fury" and t - fight_t > 4.0:
				res = maxf(0.0, res - 6.0 * dt)
	_update_full(dt)
	_update_hooks(dt)
	if opened > 0 and res_kind != "":
		open_t += dt
		if starving():
			starve_t += dt
	if g.bot or bool(Save.settings.get("skill_auto", false)):
		for k in cd.size():
			if is_ready(k) and (affordable(k) or potions > 0) and _auto_ok(k):
				try_cast(k, false)
	guard_t -= dt
	heal_fx_t -= dt
	for b in buffs.keys():
		var left: float = float(buffs[b]) - dt
		if left <= 0.0:
			buffs.erase(b)
			_buff_end(String(b))
		else:
			buffs[b] = left
	_update_buffs(dt)
	_update_move(dt)
	_update_whirl(dt)
	_update_snipe(dt)
	_update_balls(dt)
	_update_zones(dt)
	_update_shots(dt)
	_update_pets(dt)
	_update_links(dt)
	if not later.is_empty():
		var keep: Array = []
		var due: Array = []
		for l in later:
			if float(l["t"]) <= t:
				due.append(l)
			else:
				keep.append(l)
		later = keep
		for l in due:
			(l["f"] as Callable).call()
	if boom_mark.size() > 400:
		boom_mark.clear()
	if reap_mark.size() > 400:
		reap_mark.clear()


## 자동 사용할 때 너무 아깝게 쓰지 않도록 조건을 건다 (적이 가까이 있을 때만 등)
func _auto_ok(k: int) -> bool:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	match String(defs[k]["id"]):
		"warcry", "taunt", "prison", "whirl", "nova", "slam", "berserk", "bloodlust", "purge", "lich", "martyr", "sanctum", "blizzard", "overload", "hawkeye", "poisonarrow", "curse", "banner":
			return m.query(pp.x, pp.y, 160.0) >= 6
		"blink", "vault", "iceslide", "shadowroll", "windwalk", "corpsestep", "holydash", "parry", "manashield", "reflect", "bombtrap", "firewall", "bonewall":
			return m.query(pp.x, pp.y, 70.0) >= 3
		"bash":
			return m.query(pp.x, pp.y, 120.0) >= 4
		"guardian":
			return g.php < g.max_hp * 0.6
		"release":
			return g.cls.faith >= 60.0 and m.query(pp.x, pp.y, 220.0) >= 6
		"harvest", "corpseboom":
			return g.cls.corpse_pos.size() >= 6
		"execute":
			return m.query(pp.x, pp.y, 260.0) >= 8
	return m.query(pp.x, pp.y, 380.0) > 0


# ---------- 공용 도우미 ----------
func _lv() -> float:
	return float(g.plevel)


const POWER := 1.5
## 직업마다 기술 위력 배율 (네크로맨서는 초반 생존이 약해서 올림, 2026-12-09)
const CLASS_POW := {"necromancer": 1.25}
## 네크로맨서 영혼: 가까이 죽은 적 하나에 얻는 양, 거두는 반경
const SOUL_KILL := 2.5
const SOUL_R := 340.0
## 네크로맨서 뼈 갑옷: 기술을 쓰면 BONE_ARMOR_T초 동안 받는 피해 ×BONE_ARMOR_K (뼈가 몸을 감싼다)
const BONE_ARMOR_T := 4.0
const BONE_ARMOR_K := 0.65
var bone_armor_t := 0.0


func _pow() -> float:
	return g.might * POWER * boost * float(CLASS_POW.get(id, 1.0))


func _list(p: Vector2, r: float) -> PackedInt32Array:
	var m: Monsters = g.monsters
	var cnt := m.query(p.x, p.y, r)
	qlist.resize(cnt)
	for k in cnt:
		qlist[k] = m.qbuf[k]
	return qlist.duplicate()


func _cluster(max_r: float) -> Vector2:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var cnt := m.query(pp.x, pp.y, max_r)
	if cnt == 0:
		return Vector2.INF
	var cands: Array[Vector2] = []
	for k in mini(cnt, 8):
		cands.append(m.pos[m.qbuf[randi() % cnt]])
	var best := cands[0]
	var bn := -1
	for c in cands:
		var n := m.query(c.x, c.y, 110.0)
		if n > bn:
			bn = n
			best = c
	return best


## 직선 관통 판정: a에서 dir로 len만큼, 폭 w. 맞힌 수를 돌려준다. 관통 출구 파편을 몇 개 남긴다.
func _line(a: Vector2, dir: Vector2, length: float, w: float, dmg: float, kb: float, grow: float = 0.0) -> int:
	var m: Monsters = g.monsters
	var seen := {}
	var d := 0.0
	var fxn := 0
	while d <= length:
		var q := a + dir * d
		var cnt := m.query(q.x, q.y, w)
		var lst := PackedInt32Array()
		for k in cnt:
			lst.append(m.qbuf[k])
		for i in lst:
			if seen.has(m.uid[i]):
				continue
			seen[m.uid[i]] = true
			g.hit(i, dmg * (1.0 + grow * seen.size()), dir.x, dir.y, kb)
			if fxn < 4 and seen.size() % 3 == 1:
				fxn += 1
				g.fx_play(true, [["hx_pierce_exit", 0.8], ["fx_hit_spark", 1.2]], m.pos[i] + dir * 10.0 - Vector2(0, 10), 40.0, dir.angle())
		d += w
	return seen.size()


func _strongest(r: float, skip: Dictionary = {}) -> int:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	if g.boss.active:
		var b: int = g.boss.find()
		if b >= 0 and (m.pos[b] - pp).length() < r and not skip.has(m.uid[b]):
			return b
	var cnt := m.query(pp.x, pp.y, r)
	var best := -1
	var bh := -1.0
	for k in cnt:
		var i := m.qbuf[k]
		if skip.has(m.uid[i]):
			continue
		var h: float = m.hp[i] * (3.0 if m.elite[i] == 1 or Data.is_mid(m.type[i]) else 1.0)
		if h > bh:
			bh = h
			best = i
	return best


func _dir() -> Vector2:
	if aim_dir != Vector2.ZERO:
		return aim_dir
	var mv: Vector2 = g._move_input()
	if mv.length() > 0.2:
		return mv.normalized()
	return Vector2(g.pface, 0.0)


## 가장 가까운 적 쪽 (없으면 이동 방향)
func _aim(r: float = 420.0) -> Vector2:
	if aim_dir != Vector2.ZERO:
		return aim_dir
	var m: Monsters = g.monsters
	var tgt := m.nearest(g.ppos.x, g.ppos.y, r)
	return (m.pos[tgt] - g.ppos).normalized() if tgt >= 0 else _dir()


## 지금 시전 중인 기술 id(_cast 동안만). _pose가 기술마다 다른 동작을 고른다.
var cast_sid := ""
var posed := false
## 기술마다 주인공 동작(docs/atlas/65). 직업 시트에 그 동작 그림이 있으면 그것, 없으면 기본 자세(58) + 코드 몸짓(main.hero_kick).
const POSE_MAP := {
	"bash": "lunge", "hook": "throw", "rift": "chop", "parry": "parry", "slam": "chop", "bloodlust": "roar",
	"combo": "combo", "warcry": "roar", "berserk": "roar", "execute": "chop", "banner": "chop",
	"blink": "blink", "firewall": "slam", "manashield": "barrier", "ball": "point", "chain": "zap", "pillar": "slam",
	"missile": "point", "prison": "slam", "blizzard": "sky", "overload": "zap", "gravity": "sky",
	"vault": "flip", "windwalk": "wind", "bombtrap": "plant", "shadowroll": "flip", "snipe": "aim", "arrowrain": "volley",
	"poisonarrow": "wind", "bigarrow": "aim", "vines": "plant", "wolfking": "call", "hawkeye": "aim", "grove": "plant",
	"nova": "slam", "lightchain": "throw", "hammerthrow": "throw", "taunt": "taunt", "judgment": "sky", "reflect": "barrier",
	"purge": "sky", "release": "slam", "guardian": "barrier", "sanctum": "slam", "martyr": "pray",
	"harvest": "sweep", "corpseboom": "curse", "bonewall": "raise", "plague": "hurl", "bonevolley": "hurl", "drain": "drain",
	"curse": "curse", "golem": "raise", "scythe": "sweep", "lich": "roar", "deadgate": "raise",
}


## 주인공 자세(docs/atlas/58): cast, dash, power, guard. 기술 고유 동작(65)이 있으면 그것을 먼저 쓴다.
func _pose(kind: String) -> void:
	posed = true
	var mv: String = POSE_MAP.get(cast_sid, "")
	g.hero_kick(mv if mv != "" else kind)
	if mv != "" and g.hatlas.has_anim(g.hero_base + "_" + mv):
		g.hero_play(mv, true)
	elif g.hatlas.has_anim(g.hero_base + "_" + kind):
		g.hero_play(kind, true)
	else:
		g.hero_play("shoot" if kind == "cast" else "atk")


func _heal(v: float) -> void:
	if v <= 0.0:
		return
	g.php = minf(g.max_hp, g.php + v)
	heal_fx_t = maxf(heal_fx_t, 0.8)


func _sx(sid: String, p: Vector2, sc: float = 1.0, rot: float = 0.0, alt: Array = [], over: bool = true, ms: float = 55.0) -> void:
	var cands: Array = [["sx_" + sid, sc]]
	cands.append_array(alt)
	g.fx_play(over, cands, p, ms, rot)


## 오라를 두르는 버프 기술 공용: 지속 시간, 오라(그림 후보 2개), 자세, 소리
## 고유 소리를 시전 순간에 내는 기술 (기술 함수 안에서 따로 소리를 내지 않던 것): id → 대체 키
const CAST_SND := {"slam": "slam", "release": "holy", "pillar": "fire", "martyr": "holy", "corpseboom": "explode", "bonevolley": "dark"}
## 자기 강화 기술 소리: 고유 소리(sk_<id>, tools/make_sfx_ovani.py) + 받침 소리. 고유 파일이 없으면 대체 키
const BUFF_SND := {"bloodlust": ["sk_bloodlust", "roar", "au_rage"], "berserk": ["sk_berserk", "roar", "au_rage"], "manashield": ["sk_manashield", "magic", "au_shield"],
	"overload": ["sk_overload", "magic", ""], "poisonarrow": ["sk_poisonarrow", "wind", ""], "hawkeye": ["sk_hawkeye", "snipe", ""],
	"reflect": ["sk_reflect", "holy", "au_shield"], "guardian": ["sk_guardian", "holy", ""], "lich": ["sk_lich", "dark", ""]}


func _self_buff(b: String, dur: float, aura: String, alt: String, pose: String) -> bool:
	_buff(b, dur)
	_pose(pose)
	g.fx_play(true, [[aura, 1.3], [alt, 1.3], ["fx_hit_ring", 1.8, Color.WHITE]], g.ppos - Vector2(0, 16), 50.0)
	_sx(b, g.ppos - Vector2(0, 10), 1.0)
	var s: Array = BUFF_SND.get(b, ["au_power", "magic", ""])
	g.sfx.skill(s[0], s[1], -2.0)
	if String(s[2]) != "":
		g.sfx.skill(s[2], s[1], -8.0)
	return true


func _buff_end(b: String) -> void:
	if b == "taunt_end":
		pass


## 버프가 켜진 동안 매 프레임 (지속 효과)
var _buff_tick := 0.0


func _update_buffs(dt: float) -> void:
	if buffs.is_empty():
		return
	_buff_tick -= dt
	if _buff_tick > 0.0:
		return
	_buff_tick = 0.5
	var pp: Vector2 = g.ppos
	if has("lich") and is_evo("lich"):
		var n := 0
		while n < 3:
			var k: int = g.cls._take_corpse_near(pp, 260.0)
			if k < 0:
				break
			var cp: Vector2 = g.cls._remove_corpse(k)
			n += 1
			var tgt: int = g.monsters.nearest(cp.x, cp.y, 300.0)
			if tgt >= 0:
				var d: Vector2 = (g.monsters.pos[tgt] - cp).normalized()
				g.skills.rings.add_line(cp - Vector2(0, 8), g.monsters.pos[tgt] - Vector2(0, 8), 0.2, SOULC, 3.0)
				g.hit(tgt, (14.0 + 1.5 * _lv()) * _pow(), d.x, d.y, 80.0)
			_heal(1.5)
			gain(2.0)
	if has("windwalk") and is_evo("windwalk"):
		g.skills._aoe(pp, 60.0 * g.area, (8.0 + 0.8 * _lv()) * _pow(), 160.0)
		g.fx_play(true, [["mv_speed", 1.0], ["fx_run_dust", 1.4, Color(0.8, 1.0, 0.9)]], pp, 40.0, 0.0, -g.pface)


# ---------- 전사 ----------
## 방패 돌진: 이동 방향으로 0.3초 돌진. 경로의 적은 한 번씩 맞고 크게 밀려나며 기절한다.
## 진화(성채 돌진): 거리 1.5배, 끝에서 충격파, 기절 2배
const BASH_DIST := 270.0
const BASH_TIME := 0.3


func _bash(e: bool) -> bool:
	var dir := _dir()
	move_hit.clear()
	move_dmg = (30.0 + 3.0 * _lv()) * _pow() * (1.0 + g.cls.rage / 200.0)
	_start_move("bash", g.ppos + dir * BASH_DIST * (1.5 if e else 1.0), BASH_TIME)
	g.iframes = maxf(g.iframes, BASH_TIME + 0.2)
	g.pface = 1.0 if dir.x >= 0.0 else -1.0
	_pose("dash")
	g.fx_play(false, [["mv_dash", 1.2], ["fx_shield_dash"], ["fx_dash_trail", 1.4, Color(0.8, 0.9, 1.0)]], g.ppos, 40.0, dir.angle())
	g.cls._add_rage(10.0)
	g.sfx.skill("sk_bash", "heavy", -2.0)
	g.sfx.skill("mv_dash", "wind", -6.0)
	return true


func _update_dash_hits() -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var dir := (move_to - move_from).normalized()
	var n := 0
	var stun := 1.0 * (2.0 if is_evo("bash") and move_kind == "bash" else 1.0)
	for i in _list(pp + dir * 20.0, 58.0 * g.area):
		var u: int = m.uid[i]
		if move_hit.has(u):
			continue
		move_hit[u] = true
		var side: Vector2 = m.pos[i] - pp
		var push := (dir * 0.8 + side.normalized() * 0.4).normalized()
		g.hit(i, move_dmg, push.x, push.y, 950.0 if move_kind == "bash" else 300.0)
		if move_kind == "bash":
			m.status(i, Monsters.ST_STUN, stun)
		n += 1
	if n > 0 and move_kind == "bash":
		g.fx_play(true, [["hx_knock", 1.0], ["fx_shield_bash"], ["fx_guard", 1.4, Color(0.8, 0.9, 1.0)]], pp + dir * 24.0, 40.0, 0.0, g.pface, 0.0, 0.0, 1, true)
		g.fx.add_hitstop(0.03)
		g.sfx.skill("hit_knock", "thump", -2.0, 80)


func _dash_end() -> void:
	var pp: Vector2 = g.ppos
	match move_kind:
		"bash":
			if is_evo("bash"):
				var r: float = 140.0 * g.area
				for i in _list(pp, r):
					m_stun(i, 1.5)
				g.skills._aoe(pp, r, move_dmg * 0.8, 600.0)
				g.fx_play(true, [["hx_knock", 1.8], ["fx_hit_ring", 2.4, Color(0.8, 0.9, 1.0)]], pp, 40.0)
				g.skills.rings.add(pp, 20.0, r, 0.35, Color(0.8, 0.9, 1.0), 8.0)
				g.sfx.skill("hit_heavy", "slam", -2.0)
		"holydash":
			if is_evo("holydash"):
				var r: float = 150.0 * g.area
				for i in _list(pp, r):
					m_stun(i, 1.5)
				g.skills._aoe(pp, r, (40.0 + 4.0 * _lv()) * _pow(), 500.0)
				_sx("hammerthrow", pp, 1.3, 0.0, [["fx_hammer_burst", 1.8]])
				g.skills.rings.add(pp, 20.0, r, 0.35, GOLD, 8.0)
				g.sfx.skill("sk_hammer", "heavy", -2.0)
		"iceslide":
			pass
		"roll":
			pass


func m_stun(i: int, dur: float) -> void:
	g.monsters.status(i, Monsters.ST_STUN, dur)


## 사슬 갈고리: 가장 센 적을 끌어와 기절. 진화(쌍사슬): 두 마리, 끌려온 자리에서 충격
## 사슬 갈고리(2026-12-18 "진짜 사슬갈고리처럼"): 손에서 갈고리가 사슬을 끌고 날아가(던짐) → 적에게 박혀 걸리고(피해, 기절)
## → 사슬이 팽팽해지며 적을 내 앞까지 끌어온다. 보스·중간 보스는 끌려오지 않고 갈고리만 돌아온다. 진화: 두 마리, 끌려온 자리에 충격
const HOOK_OUT := 0.16
const HOOK_PULL := 0.24
const HOOK_BACK := 0.12
var hooks: Array = []  # {uid, i, tgt, t, big, e, hit, latch, to}


func _hook(e: bool) -> bool:
	var m: Monsters = g.monsters
	var skip := {}
	var got := 0
	for n in (2 if e else 1):
		var i := _strongest(420.0, skip)
		if i < 0:
			break
		skip[m.uid[i]] = true
		got += 1
		hooks.append({"uid": m.uid[i], "i": i, "tgt": m.pos[i], "t": -0.07 * n, "e": e, "hit": false,
			"big": Data.is_boss(m.type[i]) or Data.is_mid(m.type[i]), "dmg": (35.0 + 3.5 * _lv()) * _pow(),
			"aoe": (20.0 + 2.0 * _lv()) * _pow()})
	if got == 0:
		return false
	g.cls._add_rage(15.0)
	_pose("cast")
	g.sfx.skill("sk_hook", "heavy", -2.0)
	return true


func _hook_hand() -> Vector2:
	return g.ppos + Vector2(10.0 * signf(g.pface if g.pface != 0.0 else 1.0), -20.0)


func _update_hooks(dt: float) -> void:
	if hooks.is_empty():
		return
	var m: Monsters = g.monsters
	for h in hooks.duplicate():
		h["t"] = float(h["t"]) + dt
		var tt: float = h["t"]
		var i: int = h["i"]
		var alive := i < m.n and m.uid[i] == int(h["uid"]) and m.hp[i] > 0.0
		if tt < HOOK_OUT:
			if alive:
				h["tgt"] = m.pos[i]  # 날아가는 동안 적을 따라간다
			continue
		if not bool(h["hit"]):
			h["hit"] = true
			if alive:
				var d: Vector2 = (g.ppos - m.pos[i]).normalized()
				h["latch"] = m.pos[i]
				g.hit(i, float(h["dmg"]), d.x, d.y, 0.0)
				m_stun(i, 1.5)
				g.fx_play(true, [["hx_knock", 0.9], ["fx_hit_spark", 1.4]], m.pos[i] - Vector2(0, 10), 40.0)
				g.skills.rings.add(m.pos[i], 6.0, 34.0, 0.2, Color(0.95, 0.9, 0.8), 4.0)
				g.fx.add_hitstop(0.04)
				g.vibrate(60, 0.7)
			else:
				h["big"] = true  # 놓쳤으면 갈고리만 돌아온다
		if bool(h["big"]) or not alive:
			if tt >= HOOK_OUT + HOOK_BACK:
				hooks.erase(h)
			continue
		var k: float = clampf((tt - HOOK_OUT) / HOOK_PULL, 0.0, 1.0)
		var to: Vector2 = g.ppos + (Vector2(h["latch"]) - g.ppos).normalized() * 40.0
		var ease_k := k * k  # 처음엔 버티다 확 끌려온다
		m.pos[i] = Vector2(h["latch"]).lerp(to, ease_k)
		h["tgt"] = m.pos[i]
		if k >= 1.0:
			if bool(h["e"]):
				g.skills._aoe(to, 90.0 * g.area, float(h["aoe"]), 380.0)
				g.fx_play(true, [["hx_knock", 1.2], ["fx_hit_ring", 1.6, Color(0.9, 0.8, 0.7)]], to, 40.0)
			g.fx_play(false, [["fx_dust", 1.0]], to + Vector2(0, 6), 50.0)
			hooks.erase(h)


## 사슬 그리기: 고리 하나는 길쭉한 고리(앞에서 본 것), 다음 고리는 옆에서 본 짧은 막대로 번갈아 놓는다.
## 갈고리 머리: 굵은 자루 + 휘어진 미늘 두 개
func _draw_hooks(r: Skills.RingNode) -> void:
	var steel := Color(0.78, 0.8, 0.84)
	var dark := Color(0.12, 0.1, 0.14)
	for h in hooks:
		var tt: float = h["t"]
		if tt < 0.0:
			continue
		var hand := _hook_hand()
		var tgt: Vector2 = Vector2(h["tgt"]) - Vector2(0, 12)
		var head: Vector2
		if tt < HOOK_OUT:
			head = hand.lerp(tgt, tt / HOOK_OUT)
		elif bool(h["big"]):
			head = tgt.lerp(hand, clampf((tt - HOOK_OUT) / HOOK_BACK, 0.0, 1.0))
		else:
			head = tgt
		var v := head - hand
		var ln := v.length()
		if ln < 4.0:
			continue
		var u := v / ln
		var side := Vector2(-u.y, u.x)
		# 팽팽함: 날아갈 때·끌 때는 곧게, 걸린 순간 살짝 출렁
		var sag := 0.0 if tt < HOOK_OUT else 6.0 * maxf(0.0, 1.0 - (tt - HOOK_OUT) / 0.1)
		var step := 10.0
		var n := int(ln / step)
		for k in n:
			var f0 := float(k) / maxf(1.0, float(n))
			var c := hand + u * (k * step + step * 0.5) + side * sin(f0 * PI) * sag
			if k % 2 == 0:
				# 앞에서 본 고리: 검은 테두리 → 쇠빛 몸통 → 가운데 구멍(검게)으로 속이 빈 고리처럼
				r.seg(c - u * 7.5, c + u * 7.5, dark, 10.0)
				r.seg(c - u * 6.0, c + u * 6.0, steel, 6.5)
				r.seg(c - u * 3.0, c + u * 3.0, dark, 2.5)
			else:
				# 옆에서 본 고리: 짧고 납작한 막대
				r.seg(c - u * 5.5, c + u * 5.5, dark, 5.5)
				r.seg(c - u * 4.5, c + u * 4.5, steel.lightened(0.15), 2.5)
		# 갈고리 머리: 굵은 자루 + 고리 + 휘어진 미늘 두 개
		var hk := 1.4
		r.seg(head - u * 13.0 * hk, head + u * 7.0 * hk, dark, 10.0)
		r.seg(head - u * 12.0 * hk, head + u * 6.0 * hk, Color(0.9, 0.9, 0.95), 5.5)
		for sd: float in [-1.0, 1.0]:
			var p0 := head + u * 7.0 * hk
			var p1 := head + u * 2.0 * hk + side * sd * 10.0 * hk
			var p2 := head - u * 7.0 * hk + side * sd * 9.0 * hk
			var p3 := head - u * 3.0 * hk + side * sd * 4.0 * hk
			r.seg(p0, p1, dark, 7.0)
			r.seg(p1, p2, dark, 7.0)
			r.seg(p2, p3, dark, 6.0)
			r.seg(p0, p1, Color(0.92, 0.92, 0.96), 3.5)
			r.seg(p1, p2, Color(0.92, 0.92, 0.96), 3.5)
			r.seg(p2, p3, Color(1.0, 1.0, 1.0), 2.5)


## 대지 가르기: 고른 방향(누르고 끌기) 또는 가까운 적 쪽으로 일직선 충격파 (길이 620, 폭 56).
## 진화(대지 균열, 기술 Lv4): 6방향으로 동시에 갈라지고 갈라진 땅이 2초 남는다. 각성(Lv7): 8방향
const RIFT_LEN := 620.0
const RIFT_W := 56.0


func _rift(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	var aim := _aim(460.0)
	var dmg := (32.0 + 3.2 * _lv()) * _pow()
	var aw_ := false
	for kk in defs.size():
		if defs[kk]["id"] == "rift":
			aw_ = awk[kk]
	var n := 1
	if e:
		n = 8 if aw_ else 6
	var length: float = RIFT_LEN * g.area
	for k in n:
		var dir := aim.rotated(TAU * k / n)
		_line(pp, dir, length, RIFT_W * g.area, dmg, 320.0)
		g.skills.rings.add_line(pp, pp + dir * length, 0.45, Color(1.0, 0.6, 0.3, 0.95), 9.0 if k == 0 else 6.0)
		var segs := int(length / 68.0)
		for s_ in segs:
			var q := pp + dir * (40.0 + s_ * 68.0)
			_sx("rift", q, 1.6, dir.angle(), [["hx_rift", 1.6], ["fx_ground_crack", 1.9, Color(1.0, 0.6, 0.35)]], false)
			if k == 0 or s_ % 2 == 0:
				g.fx_play(false, [["fx_dust", 1.5]], q, 46.0, 0.0, 1.0, 0.0, 0.03 * s_)
			if e and s_ % 2 == 0:
				zones.append({"kind": "crack", "pos": q, "r": 40.0 * g.area, "life": 2.0, "tick": 0.0, "gap": 0.4,
					"dmg": dmg * 0.15, "col": Color(1.0, 0.55, 0.3)})
	_pose("power")
	g.sfx.skill("sk_rift", "slam", -2.0)
	return true


## 철벽 반격: 1.5초간 방패. 맞으면 막고 반격(on_player_hit). 진화: 무적, 반격 범위 2배
func _parry(e: bool) -> bool:
	_buff("parry", 1.5)
	g.cls._add_rage(15.0)
	_pose("guard")
	g.fx_play(true, [["sx_parry", 1.0], ["au_shield", 1.2], ["fx_guard", 1.6, Color(0.9, 0.9, 1.0)]], g.ppos - Vector2(0, 14), 60.0, 0.0, g.pface)
	g.sfx.skill("sk_parry", "heavy", -2.0)
	return true


## 회오리 베기. 진화(폭풍 칼날): 5초, 범위 +40%, 주변 적을 끌어당긴다
## 2026-12-13: 쓰는 동안 주인공이 빙글빙글 돌고(main 그리기가 whirl_spin으로 몸 폭을 cos로 접는다),
## 다른 기술·기본 공격·궁극기·특수기는 잠시 못 쓴다(spinning()). 이동은 된다
func _whirl(e: bool) -> bool:
	whirl_t = 5.0 if e else 3.0
	whirl_tick = 0.0
	g.sfx.skill("sk_whirl", "heavy")
	g.hero_play("atk")
	return true


## 회오리 베기 중이면 true: 다른 공격을 막는다
func spinning() -> bool:
	return whirl_t > 0.0


## 회오리 베기 중 몸이 도는 각도(1초에 약 3바퀴)
func whirl_spin() -> float:
	return t * 19.0


func _update_whirl(dt: float) -> void:
	if whirl_t <= 0.0:
		return
	whirl_t -= dt
	whirl_tick -= dt
	if whirl_tick > 0.0:
		return
	whirl_tick = 0.2
	g.sfx.layer("ba_slash", -10.0, 150, true, randf_range(0.9, 1.1))
	var pp: Vector2 = g.ppos
	var e := is_evo("whirl")
	var r: float = 95.0 * g.area * (1.4 if e else 1.0)
	if e:
		var m: Monsters = g.monsters
		for i in _list(pp, r * 2.0):
			var d: Vector2 = (pp - m.pos[i]).normalized()
			m.kn[i] += d * 60.0
	var n: int = g.skills._aoe(pp, r, (9.0 + 1.0 * _lv()) * _pow(), 160.0)
	g.skills.rings.add(pp, r * 0.5, r, 0.2, Color(1.0, 0.85, 0.6, 0.8), 4.0)
	if n > 0:
		g.cls._add_rage(0.6 * mini(n, 5))
		g.sfx.swing()


## 대지 강타: 큰 원형 충격 + 2초 기절. 진화(지각 붕괴): 두 번째가 더 크게
func _slam(e: bool) -> bool:
	_slam_hit(1.0)
	if e:
		later.append({"t": t + 0.5, "f": _slam_hit2})
	_pose("power")
	return true


## 진화(지각 붕괴) 두 번째 내리치기: 더 크고 한 번 더 흔든다
func _slam_hit2() -> void:
	_slam_hit(1.5)
	g.fx.skill_shake(0.8)


func _slam_hit(k: float) -> void:
	var pp: Vector2 = g.ppos
	var r: float = 170.0 * g.area * k
	for i in _list(pp, r):
		m_stun(i, 2.0)
	g.skills._aoe(pp, r, (34.0 + 3.4 * _lv()) * _pow() * k, 300.0)
	_sx("slam", pp, 1.3 * k, 0.0, [["fx_ground_crack", 2.0 * k, Color(1.0, 0.7, 0.4)]], false)
	g.fx_play(true, [["hx_knock", 1.6 * k], ["fx_hit_ring", 2.4 * k, Color(1.0, 0.75, 0.45)]], pp, 40.0)
	_quake_fx(pp, r, k)
	g.fx.add_hitstop(0.04)
	g.sfx.skill("hit_heavy", "slam", -1.0)


## 대지 강타 지진 연출(2026-12-16 "대지를 강타하는 지진이 보여야"): 궁극기 대지 분쇄 그림을 작게 빌려 쓴다.
## 가운데 지진 파문 + 사방으로 뻗는 갈라짐 6줄 + 튀어 오르는 바위 + 가장자리 흙먼지 + 세 겹 충격 고리
func _quake_fx(pp: Vector2, r: float, k: float) -> void:
	var earth := Color(1.0, 0.7, 0.4)
	g.fx_play(false, [["ult_quake", 0.42 * k], ["fx_ground_crack", 2.2 * k, earth]], pp + Vector2(0, 10), 70.0, 0.0, 1.0, 0.3, 0.0, 1, true)
	var a0 := randf() * TAU
	for j in 6:
		var a := a0 + TAU * j / 6.0
		g.fx_play(false, [["fx_ground_crack", 1.3 * k, Color(1, 1, 1, 0.9)]], pp + Vector2.from_angle(a) * r * 0.5, 70.0, a, 1.0, 0.25, 0.03 * j)
	for j in 8:
		var a := a0 + TAU * (j + 0.5) / 8.0
		g.fx_play(true, [["ult_quake_rock", 0.45 * k, Color.WHITE, false], ["fx_dust", 0.9 * k]], pp + Vector2.from_angle(a) * r * randf_range(0.35, 0.75), 60.0, 0.0, 1.0, 0.0, 0.04 + 0.025 * j)
	for j in 6:
		var a := a0 + TAU * j / 6.0 + 0.3
		g.fx_play(true, [["fx_dust", 1.2 * k], ["fx_death_smoke", 1.1 * k]], pp + Vector2.from_angle(a) * r * 0.95, 60.0, 0.0, 1.0, 0.0, 0.12)
	for j in 3:
		later.append({"t": t + 0.09 * j, "f": func(): g.skills.rings.add(pp, 20.0 + 30.0 * j, r * (1.0 + 0.12 * j), 0.45, Color(earth, 0.9 - 0.25 * j), 10.0 - 2.5 * j)})


## 연속 베기: 앞으로 세 번, 마지막에 충격파. 진화(광폭 연격): 다섯 번, 충격파 2배
func _combo(e: bool) -> bool:
	var n := 5 if e else 3
	var aim := _aim(300.0)
	g.pface = 1.0 if aim.x >= 0.0 else -1.0
	for s in n:
		var last := s == n - 1
		later.append({"t": t + 0.14 * s, "f": func(): _combo_hit(aim, last, e)})
	return true


func _combo_hit(aim: Vector2, last: bool, e: bool) -> void:
	var pp: Vector2 = g.ppos
	var c := pp + aim * 60.0
	var dmg := (16.0 + 1.6 * _lv()) * _pow()
	g.skills._aoe(c, 75.0 * g.area, dmg, 200.0, aim)
	_sx("combo", c - Vector2(0, 10), 1.0, aim.angle(), [["fx_slash_hit", 1.4, Color(1.0, 0.6, 0.5)]])
	g.face_to(aim.x)
	g.hero_play("atk")
	g.sfx.skill("sk_combo", "heavy", -4.0, 40)
	if last:
		var k := 2.0 if e else 1.0
		_line(pp, aim, 300.0 * (1.3 if e else 1.0), 40.0 * g.area, dmg * 1.5 * k, 420.0)
		g.fx_play(true, [["hx_knock", 1.4], ["fx_hit_ring", 2.0, BLOOD]], c, 40.0)
		g.fx.add_hitstop(0.03)


## 전투 함성. 진화(군주의 함성): 범위 +50%, 7초 피해 -40%, 주변 적 공포
func _warcry(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	var r: float = 220.0 * g.area * (1.5 if e else 1.0)
	g.skills._aoe(pp, r, (10.0 + 1.0 * _lv()) * _pow(), 650.0)
	if e:
		for i in _list(pp, r):
			g.monsters.status(i, Monsters.ST_FEAR, 3.0)
	g.cls._add_rage(50.0)
	guard_t = 7.0 if e else 5.0
	guard_k = 0.6 if e else 0.7
	for k in 5:
		g.fx_play(true, [["fx_rage_gain", 1.6], ["fx_enrage_aura", 1.0]], pp + Vector2.from_angle(TAU * k / 5.0) * 26.0 - Vector2(0, 16), 50.0, 0.0, 1.0, 0.0, 0.04 * k)
	g.fx_play(true, [["au_rage", 1.6]], pp - Vector2(0, 16), 60.0)
	g.skills.rings.add(pp, 20.0, r, 0.45, RAGE, 9.0)
	g.skills.rings.add(pp, 10.0, r * 0.7, 0.4, Color.WHITE, 4.0, 0.08)
	_pose("power")
	g.sfx.skill("sk_warcry", "roar", -2.0)
	g.sfx.skill("au_rage", "roar", -6.0)
	return true


## 처형: 주변에서 체력이 낮은 적을 즉사(정예·보스는 큰 피해). 처치마다 쿨타임 감소. 진화(단두대): 기준 40%, 처형마다 분노 +5
func _execute(e: bool) -> bool:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var th := 0.4 if e else 0.3
	var killed := 0
	var lst := _list(pp, 260.0 * g.area)
	if lst.is_empty():
		return false
	for i in lst:
		var t0 := int(m.type[i])
		var mx: float = Data.MON_HP[t0] * g.hp_mult() * (12.0 if m.elite[i] == 1 else 1.0)
		var big := Data.is_boss(t0) or Data.is_mid(t0) or m.elite[i] == 1
		if big:
			g.hit(i, (90.0 + 9.0 * _lv()) * _pow(), 0.0, -1.0, 0.0)
		elif m.hp[i] <= mx * th:
			g.hit(i, m.hp[i] + 1.0, 0.0, -1.0, 0.0)
			killed += 1
			if killed <= 8:
				_sx("execute", m.pos[i] - Vector2(0, 16), 0.8, 0.0, [["fx_hit_crit", 1.2]])
	if e:
		g.cls._add_rage(5.0 * mini(killed, 10))
	# 처치마다 쿨타임 감소 (최대 40%)
	for k in defs.size():
		if defs[k]["id"] == "execute":
			later.append({"t": t + 0.01, "f": func(): cd[k] *= 1.0 - minf(0.4, 0.04 * killed)})
	g.fx.add_hitstop(0.05)
	_pose("power")
	g.sfx.skill("sk_execute", "heavy", -2.0)
	return true


## 전쟁 깃발: 8초간 깃발 안에서 공격력 +30%, 분노가 찬다. 진화(정복자의 깃발): 범위 2배, 안의 적 느려짐
func _banner(e: bool) -> bool:
	var p: Vector2 = g.ppos
	zones.append({"kind": "banner", "pos": p, "r": 170.0 * g.area * (2.0 if e else 1.0), "life": 8.0, "tick": 0.0, "gap": 0.5,
		"dmg": 0.0, "col": Color(1.0, 0.5, 0.3), "evo": e})
	_sx("banner", p - Vector2(0, 20), 1.2, 0.0, [["fx_levelup_pillar", 1.2, RAGE]])
	_pose("power")
	g.sfx.skill("sk_banner", "roar", -2.0)
	return true


# ---------- 마법사 ----------
## 점멸. 진화(번개 이동): 두 번 연속(try_cast), 떠난 자리 폭발 2배
func _blink(e: bool) -> bool:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var dir := Vector2.ZERO
	var mv: Vector2 = g._move_input()
	if mv.length() > 0.2:
		dir = mv.normalized()
	else:
		var near := m.nearest(pp.x, pp.y, 260.0)
		dir = (pp - m.pos[near]).normalized() if near >= 0 else Vector2(g.pface, 0.0)
	var to: Vector2 = pp + dir * 230.0
	var k := 2.0 if e else 1.0
	var r: float = 100.0 * g.area * (1.3 if e else 1.0)
	g.skills._aoe(pp, r, (25.0 + 2.5 * _lv()) * _pow() * k, 300.0, Vector2.ZERO, ClassSys.SHOCK)
	g.fx_play(true, [["mv_blink_out", 1.2], ["fx_orb_pop_shock", 1.6]], pp - Vector2(0, 14), 45.0)
	g.fx_play(true, [["fx_bolt_strike", 1.2 * k]], pp, 40.0)
	g.skills.rings.add(pp, 12.0, r, 0.3, SHOCK, 6.0)
	g.skills.rings.add_line(pp - Vector2(0, 14), to - Vector2(0, 14), 0.2, SHOCK, 5.0)
	g.ppos = to
	g.iframes = maxf(g.iframes, 0.4)
	g.fx_play(true, [["mv_blink_in", 1.2], ["fx_bolt_node", 1.4]], to - Vector2(0, 14), 45.0)
	g.sfx.skill("mv_blink", "magic", -3.0)
	g.sfx.skill("sk_blink", "magic", -6.0)
	return true


## 화염 장벽: 적이 오는 쪽에 6초 불벽(지나는 적 화상). 진화(지옥불 고리): 주변을 두르는 불 고리 7초
## 2026-12-13 너무 보잘것없다: 벽 7칸 → 11칸(길이 약 2배), 불 반지름 32 → 46, 피해 2배, 화상 세게, 불꽃이 일렁이고 바닥이 달아오른다(_draw_flame)
func _firewall(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	var dmg := (16.0 + 1.6 * _lv()) * _pow()
	if e:
		for k in 18:
			var q: Vector2 = pp + Vector2.from_angle(TAU * k / 18.0) * 160.0 * g.area
			_fire_spot(q, 7.0, dmg, 0.025 * k)
	else:
		var back := -_aim(300.0)
		var side := back.orthogonal()
		# 적이 오는 쪽(가장 가까운 적 방향)에 세운다
		var c: Vector2 = pp - back * 100.0 * g.area
		for k in 11:
			_fire_spot(c + side * (k - 5) * 40.0 * g.area, 6.0, dmg, 0.025 * k)
	_pose("cast")
	g.sfx.skill("sk_firewall", "fire", -1.0)
	g.sfx.play("fire", -3.0, 200)
	return true


## 불꽃 그리기(2026-12-13 불 마술이 진짜 불 같게): 바닥이 붉게 달아오르고(두꺼운 원 = 원판), 불꽃 혀가 시간에 따라 일렁이며 솟고,
## 위로 튀는 불티. 그림이 아니라 선이라 수가 많아도 가볍다(RingNode.seg는 한 프레임 256개 한도)
func draw_flame(r: Skills.RingNode, p: Vector2, zr: float, seed: float, a: float) -> void:
	r.circle(p, zr * 0.45, Color(1.0, 0.35, 0.08, 0.22 * a), zr * 0.9)
	r.circle(p, zr * 0.25, Color(1.0, 0.7, 0.2, 0.25 * a), zr * 0.5)
	for k in 4:
		var fx := (float(k) / 3.0 - 0.5) * zr * 1.2 + sin(seed * 3.1 + k * 2.3) * 4.0
		var base := p + Vector2(fx, sin(seed + k) * zr * 0.18)
		var ph := t * (8.0 + k) + seed * 5.0 + k * 1.9
		var h := zr * (0.7 + 0.4 * sin(ph)) * (1.0 - absf(float(k) / 3.0 - 0.5) * 0.8)
		var sway := sin(ph * 0.7) * zr * 0.18
		var tip := base + Vector2(sway, -h)
		r.seg(base, tip, Color(1.0, 0.3, 0.05, 0.4 * a), 12.0)
		r.seg(base, base.lerp(tip, 0.6) + Vector2(sway * 0.3, 0.0), Color(1.0, 0.7, 0.2, 0.55 * a), 6.0)
	# 불티: 위로 올라가며 사라진다
	for k in 3:
		var u := fmod(t * (0.9 + 0.2 * k) + seed + k * 0.37, 1.0)
		var sx := sin(seed * 7.0 + k * 4.1) * zr * 0.6 + sin(t * 3.0 + k) * 5.0
		var sp := p + Vector2(sx, -zr * 0.4 - u * zr * 1.8)
		r.seg(sp, sp + Vector2(0, 3.0), Color(1.0, 0.8, 0.3, (1.0 - u) * a), 2.5)


func _fire_spot(q: Vector2, life: float, dmg: float, delay: float) -> void:
	zones.append({"kind": "fire", "pos": q, "r": 46.0 * g.area, "life": life, "tick": delay, "gap": 0.25, "dmg": dmg,
		"st": Monsters.ST_BURN, "st_t": 3.5, "st_v": dmg * 0.9, "col": FIRE, "seed": randf() * 10.0})
	_sx("firewall", q - Vector2(0, 18), 1.2, 0.0, [["fx_fire_burst", 0.7], ["es_fireball", 1.8]], true, 70.0)


## 얼음 미끄럼: 앞으로 미끄러지며 얼음 길(적 느려짐). 진화(빙결 질주): 길 위 적 1초 얼림
const ICE_TRAIL_T := 6.0
const ICE_TRAIL_DMG := 6.0
func _iceslide(e: bool) -> bool:
	var dir := _dir()
	move_hit.clear()
	move_dmg = (12.0 + 1.2 * _lv()) * _pow()
	_start_move("iceslide", g.ppos + dir * 260.0, 0.35)
	g.iframes = maxf(g.iframes, 0.45)
	_pose("dash")
	g.sfx.skill("sk_iceslide", "ice", -3.0)
	return true


## 번개 구체. 진화(뇌운): 구체 2개, 지나간 길에 번개
func _ball(e: bool) -> bool:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var tgt := m.nearest(pp.x, pp.y, 420.0)
	var dir: Vector2 = (m.pos[tgt] - pp).normalized() if tgt >= 0 else _dir()
	for k in (2 if e else 1):
		var d := dir.rotated((k - 0.5) * 0.6) if e else dir
		balls.append({"pos": pp - Vector2(0, 16), "vel": d * 110.0, "life": 4.0, "tick": 0.0, "bolt": 0.0, "evo": e})
	_pose("cast")
	g.sfx.skill("sk_ball", "magic")
	return true


func _update_balls(dt: float) -> void:
	if balls.is_empty():
		return
	var m: Monsters = g.monsters
	var w := 0
	for b in balls:
		b["life"] -= dt
		if b["life"] <= 0.0:
			g.fx_play(true, [["fx_orb_pop_shock", 1.4], ["fx_bolt_node", 1.6]], b["pos"], 40.0)
			continue
		b["pos"] += b["vel"] * dt
		b["tick"] -= dt
		if b.get("evo", false):
			b["bolt"] -= dt
			if b["bolt"] <= 0.0:
				b["bolt"] = 0.35
				var q: Vector2 = b["pos"] + Vector2(randf_range(-60, 60), randf_range(-40, 40))
				g.skills._aoe(q, 50.0 * g.area, (12.0 + 1.2 * _lv()) * _pow(), 120.0, Vector2.ZERO, ClassSys.SHOCK)
				g.fx_play(true, [["fx_bolt_strike", 1.0]], q, 40.0)
		if b["tick"] <= 0.0:
			b["tick"] = 0.25
			var p: Vector2 = b["pos"]
			var lst := _list(p, 150.0 * g.area)
			var dmg: float = (9.0 + 1.0 * _lv()) * _pow()
			for z in mini(lst.size(), 3):
				var i := lst[randi() % lst.size()]
				var d: Vector2 = (m.pos[i] - p).normalized()
				g.skills.rings.add_line(p, m.pos[i] - Vector2(0, 8), 0.12, SHOCK, 3.0)
				g.hit(i, dmg, d.x, d.y, 60.0)
				g.cls.elem_hit(i, ClassSys.SHOCK)
			if not lst.is_empty():
				g.sfx.zap()
		balls[w] = b
		w += 1
	balls.resize(w)


## 연쇄 번개: 적 12마리를 튕긴다(튕길수록 강하게). 진화(폭풍 사슬): 20마리, 1초 기절
func _chain(e: bool) -> bool:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var cur := m.nearest(pp.x, pp.y, 380.0)
	if cur < 0:
		return false
	var seen := {}
	var from := pp - Vector2(0, 18)
	var dmg := (18.0 + 1.8 * _lv()) * _pow()
	var n := 20 if e else 12
	for s in n:
		if cur < 0:
			break
		seen[m.uid[cur]] = true
		var q: Vector2 = m.pos[cur] - Vector2(0, 10)
		g.skills.rings.add_line(from, q, 0.22, SHOCK, 4.0)
		if s % 2 == 0:
			_sx("chain", from.lerp(q, 0.5), 0.8, (q - from).angle(), [["fx_bolt_node", 1.0]])
		var d := (q - from).normalized()
		g.hit(cur, dmg * (1.0 + 0.08 * s), d.x, d.y, 40.0)
		g.cls.elem_hit(cur, ClassSys.SHOCK)
		if e:
			m_stun(cur, 1.0)
		from = q
		# 다음 대상: 가까운 적 중 아직 안 맞은 것
		var nxt := -1
		var cnt := m.query(q.x, q.y, 170.0)
		var bd := 1e9
		for k in cnt:
			var j := m.qbuf[k]
			if seen.has(m.uid[j]):
				continue
			var dd: float = m.pos[j].distance_squared_to(q)
			if dd < bd:
				bd = dd
				nxt = j
		cur = nxt
	_pose("cast")
	g.sfx.skill("sk_chain", "zap", -2.0)
	return true


## 불기둥: 적이 모인 곳에 5개를 차례로. 진화(화산 분출): 8개 + 용암 웅덩이 3초
func _pillar(e: bool) -> bool:
	var c: Vector2 = aim_pt if aim_pt != Vector2.INF else _cluster(460.0)
	if c == Vector2.INF:
		return false
	var n := 8 if e else 5
	for s in n:
		var q := c + Vector2.from_angle(randf() * TAU) * randf() * 110.0
		later.append({"t": t + 0.18 * s, "f": func(): _pillar_at(q, e)})
	_pose("cast")
	return true


## 불기둥이 서 있는 시간(그림만, 피해는 솟는 순간 한 번)
const PCOL_T := 0.8
func _pillar_at(q: Vector2, e: bool) -> void:
	var r: float = 60.0 * g.area
	var dmg := (30.0 + 3.0 * _lv()) * _pow()
	for i in _list(q, r):
		g.hit(i, dmg, 0.0, -1.0, 120.0)
		g.cls.elem_hit(i, ClassSys.FIRE)
		g.monsters.status(i, Monsters.ST_BURN, 2.5, dmg * 0.15)
	# 불기둥(2026-12-16 "불기둥이 안 보인다"): 세로 불기둥(빛기둥 그림에 불 색) + 바닥 불꽃 + 폭발 + 잠깐 남는 불길
	g.fx_play(true, [["fx_levelup_pillar", 2.2, Color(1.0, 0.42, 0.12)]], q - Vector2(0, 62), 55.0, 0.0, 1.0, 0.25, 0.0, 1, true)
	g.fx_play(true, [["fx_levelup_pillar", 1.5, Color(1.0, 0.85, 0.4)]], q - Vector2(0, 44), 50.0, 0.0, 1.0, 0.15)
	_sx("pillar", q - Vector2(0, 20), 1.35, 0.0, [["fx_fire_burst", 1.1], ["es_fireball", 2.4]])
	g.fx_play(false, [["fx_fire_burst", 1.0], ["fx_ground_crack", 1.0, FIRE]], q, 55.0)
	g.skills.rings.add(q, 8.0, r, 0.3, FIRE, 5.0)
	g.sfx.skill("sk_firewall", "fire", -5.0, 80)
	zones.append({"kind": "pcol", "pos": q, "r": r, "life": PCOL_T, "tick": 99.0, "gap": 99.0, "dmg": 0.0, "col": FIRE})
	if not e:
		zones.append({"kind": "fire", "pos": q, "r": r * 0.6, "life": 1.2, "tick": 9.0, "gap": 9.0, "dmg": 0.0, "seed": randf() * TAU,
			"col": Color(1.0, 0.4, 0.15)})
	if e:
		zones.append({"kind": "fire", "pos": q, "r": r, "life": 3.0, "tick": 0.3, "gap": 0.4, "dmg": dmg * 0.2,
			"st": Monsters.ST_BURN, "st_t": 2.0, "st_v": dmg * 0.1, "col": Color(1.0, 0.4, 0.15)})


## 비전 미사일: 쫓아가는 마력탄 8발. 진화(비전 폭풍): 16발, 맞힐 때마다 마나 회복
func _missile(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	if g.monsters.nearest(pp.x, pp.y, 460.0) < 0:
		return false
	var n := 16 if e else 8
	for k in n:
		var a := TAU * k / n + randf() * 0.3
		_shot("missile", pp - Vector2(0, 18), Vector2.from_angle(a) * 240.0, (16.0 + 1.6 * _lv()) * _pow(), 2.5, true, {"mana": e})
	_pose("cast")
	g.sfx.skill("sk_missile", "magic", -3.0)
	return true


## 얼음 감옥. 진화(영구 동토): 3초 얼림, 깨질 때 파편 피해
func _prison(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	var r: float = 230.0 * g.area
	var dmg: float = (15.0 + 1.5 * _lv()) * _pow()
	var dur := 3.0 if e else 2.0
	for i in _list(pp, r):
		g.hit(i, dmg, 0.0, 0.0, 0.0)
		g.monsters.status(i, Monsters.ST_FREEZE, dur)
		g.cls.elem_hit(i, ClassSys.ICE)
	if e:
		later.append({"t": t + dur, "f": func(): _shatter(pp, r, dmg * 1.5)})
	g.fx_play(true, [["fx_frost_ring", r / 64.0], ["fx_hit_ring", r / 24.0, ICE]], pp, 55.0)
	g.skills.rings.add(pp, 20.0, r, 0.5, ICE, 9.0)
	g.skills.rings.add(pp, 10.0, r * 0.8, 0.6, Color(0.9, 0.97, 1.0), 4.0, 0.1)
	_pose("power")
	g.sfx.skill("sk_prison", "ice")
	return true


func _shatter(p: Vector2, r: float, dmg: float) -> void:
	g.skills._aoe(p, r, dmg, 200.0)
	g.fx_play(true, [["fx_frost_ring", r / 64.0], ["fx_hit_ring", r / 24.0, ICE]], p, 55.0)
	g.sfx.skill("st_shatter", "ice", -3.0)


## 눈보라: 6초 넓은 지역 둔화 + 피해. 진화(절대 영도): 9초, 끝날 때 모두 얼림
func _blizzard(e: bool) -> bool:
	var c := _cluster(400.0)
	if c == Vector2.INF:
		c = g.ppos
	zones.append({"kind": "blizzard", "pos": c, "r": 210.0 * g.area, "life": 9.0 if e else 6.0, "tick": 0.0, "gap": 0.4,
		"dmg": (9.0 + 0.9 * _lv()) * _pow(), "st": Monsters.ST_SLOW, "st_t": 0.8, "st_v": 0.45, "col": ICE, "evo": e, "follow": true})
	_pose("cast")
	g.sfx.skill("sk_blizzard", "ice", -3.0)
	return true


## 중력 구체: 4초간 빨아들인 뒤 폭발. 진화(사건의 지평선): 6초, 폭발 2배
func _gravity(e: bool) -> bool:
	var c := _cluster(420.0)
	if c == Vector2.INF:
		return false
	zones.append({"kind": "gravity", "pos": c, "r": 240.0 * g.area, "life": 6.0 if e else 4.0, "tick": 0.0, "gap": 0.25,
		"dmg": (6.0 + 0.6 * _lv()) * _pow(), "col": ARCANE, "evo": e})
	_pose("cast")
	g.sfx.skill("sk_gravity", "magic", -3.0)
	return true


# ---------- 엘프 ----------
## 후퇴 사격. 진화(바람의 춤): 화살 12발, 뛰는 거리 +50%
func _vault(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	var aim := _aim(420.0)
	_start_move("vault", pp - aim * 200.0 * (1.5 if e else 1.0), 0.2)
	g.iframes = maxf(g.iframes, 0.35)
	var dmg: float = (22.0 + 2.5 * _lv()) * _pow()
	var a := pp - Vector2(0, 14)
	var n := 12 if e else 7
	for k in n:
		var dir := aim.rotated((k - (n - 1) * 0.5) * (0.13 if not e else 0.09))
		_line(a, dir, 420.0, 18.0, dmg, 220.0)
		if k % 2 == 0:
			g.skills.rings.add_line(a, a + dir * 420.0, 0.16, Color(0.8, 1.0, 0.8), 3.0)
	g.fx_play(true, [["hx_pierce_trail", 1.0], ["fx_arrow_muzzle", 1.4]], a + aim * 30.0, 40.0, aim.angle())
	g.fx_play(false, [["mv_roll", 1.0], ["fx_run_dust", 1.2]], pp, 40.0)
	_pose("dash")
	g.sfx.skill("sk_vault", "wind")
	return true


## 바람 걸음: 3초 이동속도 +50%, 공격 회피. 진화(질풍): 5초 + 지나간 자리 바람 칼날(_update_buffs)
func _windwalk(e: bool) -> bool:
	_buff("windwalk", 5.0 if e else 3.0)
	g._apply_cls_mods()
	g.fx_play(true, [["sx_windwalk", 1.0], ["au_wind", 1.2], ["fx_run_dust", 1.6, Color(0.8, 1.0, 0.9)]], g.ppos - Vector2(0, 10), 50.0)
	_pose("dash")
	g.sfx.skill("sk_windwalk", "wind", -3.0)
	return true


## 폭발 덫: 발밑에 덫 3개. 진화(덫의 달인): 5개 + 뿌리 묶기
func _bombtrap(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	var n := 5 if e else 3
	for k in n:
		var q := pp + Vector2.from_angle(TAU * k / n + randf() * 0.5) * (30.0 + 30.0 * randf())
		zones.append({"kind": "trap", "pos": q, "r": 28.0 * g.area, "life": 12.0, "tick": 0.3, "gap": 0.15,
			"dmg": (40.0 + 4.0 * _lv()) * _pow(), "col": Color(1.0, 0.8, 0.35), "evo": e})
	_pose("cast")
	g.sfx.skill("sk_trap", "magic", -4.0)
	return true


## 그림자 구르기: 구르며 잔상(적이 노린다). 진화(환영 분신): 잔상이 3초간 화살을 쏜다
func _shadowroll(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	var dir := _dir()
	pets.append({"kind": "decoy", "pos": pp, "life": 3.0, "tick": 0.0, "sc": 1.0, "face": g.pface, "evo": e})
	_start_move("roll", pp + dir * 200.0, 0.3)
	g.iframes = maxf(g.iframes, 0.45)
	g.fx_play(false, [["sx_shadowroll", 1.0], ["mv_roll", 1.2], ["fx_run_dust", 1.2, ARCANE]], pp, 45.0, dir.angle())
	_pose("dash")
	g.sfx.skill("sk_shadowroll", "wind", -3.0)
	return true


## 관통 저격. 진화(사냥꾼의 일격): 5발, 정예·보스 +50%
func _snipe(e: bool) -> bool:
	var tgt := _strongest(650.0)
	if tgt < 0:
		return false
	snipe_uid = g.monsters.uid[tgt]
	snipe_left = 5 if e else 3
	snipe_t = 0.0
	g.cls.focus = 100.0
	_pose("cast")
	return true


func _update_snipe(dt: float) -> void:
	if snipe_left <= 0:
		return
	snipe_t -= dt
	if snipe_t > 0.0:
		return
	snipe_t = 0.15
	snipe_left -= 1
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var tgt := -1
	var cnt := m.query(pp.x, pp.y, 700.0)
	for k in cnt:
		if m.uid[m.qbuf[k]] == snipe_uid:
			tgt = m.qbuf[k]
			break
	if tgt < 0:
		tgt = _strongest(650.0)
		if tgt < 0:
			snipe_left = 0
			return
		snipe_uid = m.uid[tgt]
	var a := pp - Vector2(0, 14)
	var dir := (m.pos[tgt] - a).normalized()
	var big := m.elite[tgt] == 1 or Data.is_boss(m.type[tgt]) or Data.is_mid(m.type[tgt])
	var k2 := 1.5 if big and is_evo("snipe") else 1.0
	_line(a, dir, 760.0, 22.0, (70.0 + 7.0 * _lv()) * _pow() * k2, 400.0)
	g.skills.rings.add_line(a, a + dir * 760.0, 0.22, Color(0.7, 0.95, 1.0), 6.0)
	g.cls.focus_shots.append({"pos": a, "dir": dir, "life": 0.18})
	g.fx_play(true, [["hx_pierce_trail", 1.2], ["fx_focus_hit"], ["fx_arrow_hit_evo", 1.4]], a + dir * 60.0, 40.0, dir.angle())
	g.hero_play("shoot")
	g.sfx.skill("sk_snipe", "snipe", -2.0)
	g.sfx.skill("hit_pierce", "", -8.0, 120)


## 화살비: 적이 모인 곳에 3초. 진화(별똥 화살비): 5초, 범위 +50%
func _arrowrain(e: bool) -> bool:
	var c := _cluster(460.0)
	if c == Vector2.INF:
		return false
	zones.append({"kind": "arrowrain", "pos": c, "r": 140.0 * g.area * (1.5 if e else 1.0), "life": 5.0 if e else 3.0, "tick": 0.0,
		"gap": 0.2, "dmg": (11.0 + 1.1 * _lv()) * _pow(), "col": Color(0.85, 1.0, 0.6), "follow": true})
	_pose("cast")
	g.sfx.skill("sk_rain", "wind", -3.0)
	return true


## 거대 관통 화살: 꿰뚫을수록 강해진다. 진화(용 사냥 화살): 크기 2배, 끝에서 폭발
func _bigarrow(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	var aim := _aim(600.0)
	var a := pp - Vector2(0, 14)
	_shot("bigarrow", a, aim * 620.0, (45.0 + 4.5 * _lv()) * _pow(), 1.2, false, {"r": 34.0 * (2.0 if e else 1.0), "evo": e, "pierce": 999})
	g.fx_play(true, [["hx_pierce_trail", 1.4], ["fx_arrow_muzzle", 2.0]], a + aim * 30.0, 40.0, aim.angle())
	_pose("cast")
	g.sfx.skill("sk_bigarrow", "snipe", -2.0)
	g.sfx.skill("hit_pierce", "snipe", -6.0)
	return true


## 덩굴 올가미. 진화(숲의 분노): 5초, 묶인 적 주변으로 가시
func _vines(e: bool) -> bool:
	var c := _cluster(450.0)
	if c == Vector2.INF:
		return false
	zones.append({"kind": "vine", "pos": c, "r": 150.0 * g.area, "life": 5.0 if e else 3.0, "tick": 0.0, "gap": 0.5,
		"dmg": (10.0 + 1.2 * _lv()) * _pow(), "st": Monsters.ST_ROOT, "st_t": 0.6, "col": VINE, "evo": e})
	g.fx_play(false, [["sx_vines", 0.9], ["fx_trap_snap", 1.6, Color.WHITE, false], ["fx_ground_crack", 1.4, VINE]], c, 60.0)
	g.skills.rings.add(c, 150.0 * g.area, 20.0, 0.35, VINE, 7.0)
	_pose("cast")
	g.sfx.skill("sk_vines", "magic")
	return true


## 늑대 왕: 10초. 진화(달의 무리): 15초 + 작은 늑대 4마리
func _wolfking(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	pets.append({"kind": "wolfking", "pos": pp + Vector2(g.pface * 40.0, 10.0), "life": 15.0 if e else 10.0, "tick": 0.0, "sc": 2.0, "face": g.pface})
	if e:
		for k in 4:
			pets.append({"kind": "wolf", "pos": pp + Vector2.from_angle(TAU * k / 4.0) * 50.0, "life": 15.0, "tick": randf() * 0.5, "sc": 1.0, "face": g.pface})
	g.fx_play(false, [["sx_wolfking", 1.3], ["fx_summon_portal", 1.4, Color(0.8, 0.9, 1.0)]], pp + Vector2(g.pface * 40.0, 10.0), 60.0)
	_pose("power")
	g.sfx.skill("sk_wolfking", "roar", -2.0)
	return true


## 정령의 숲: 나무 정령 2기 10초. 진화(고대 수목): 거대 정령 1기 + 주변 체력 회복
func _grove(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	if e:
		pets.append({"kind": "tree", "pos": pp + Vector2(g.pface * 50.0, 0.0), "life": 12.0, "tick": 0.0, "sc": 2.2, "face": g.pface, "big": true})
	else:
		for k in 2:
			pets.append({"kind": "tree", "pos": pp + Vector2((k * 2 - 1) * 50.0, 0.0), "life": 10.0, "tick": k * 0.4, "sc": 1.3, "face": g.pface})
	g.fx_play(false, [["sx_grove", 1.3], ["fx_summon_portal", 1.4, VINE]], pp, 60.0)
	_pose("power")
	g.sfx.skill("sk_grove", "magic", -2.0)
	return true


# ---------- 성전사 ----------
## 정화의 빛. 진화(성스러운 빛): 회복 20%, 피해 2배, 신앙 +20
func _nova(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	var r: float = 150.0 * g.area
	g.skills._aoe(pp, r, (30.0 + 3.0 * _lv()) * _pow() * (2.0 if e else 1.0), 350.0)
	_heal(g.max_hp * (0.2 if e else 0.12))
	g.cls.faith = minf(100.0, g.cls.faith + (20.0 if e else 10.0))
	g.fx_play(true, [["fx_hammer_burst", 1.6], ["fx_levelup_ring", 2.0, GOLD]], pp, 45.0)
	g.skills.rings.add(pp, 16.0, r, 0.4, GOLD, 8.0)
	g.skills.rings.add(pp, 8.0, r * 0.6, 0.35, Color.WHITE, 4.0, 0.06)
	_pose("power")
	g.sfx.skill("sk_nova", "holy")
	g.sfx.skill("au_heal", "holy", -6.0)
	return true


## 신성 돌진: 앞으로 돌진, 지나간 자리에 3초 빛의 길. 진화(심판 돌진): 끝에서 망치로 내리쳐 기절
func _holydash(e: bool) -> bool:
	var dir := _dir()
	move_hit.clear()
	move_dmg = (26.0 + 2.6 * _lv()) * _pow()
	_start_move("holydash", g.ppos + dir * 240.0, 0.3)
	g.iframes = maxf(g.iframes, 0.45)
	g.pface = 1.0 if dir.x >= 0.0 else -1.0
	g.fx_play(false, [["mv_dash", 1.2, GOLD], ["fx_dash_trail", 1.4, GOLD]], g.ppos, 40.0, dir.angle())
	_pose("dash")
	g.sfx.skill("sk_holydash", "holy", -2.0)
	return true


## 빛의 사슬: 가까운 적 6마리 2초 묶기. 진화(천상의 쇠사슬): 10마리 3초, 받는 피해 +30%
func _lightchain(e: bool) -> bool:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var lst := _list(pp, 300.0)
	if lst.is_empty():
		return false
	var n := mini(lst.size(), 10 if e else 6)
	var dmg := (14.0 + 1.4 * _lv()) * _pow()
	for k in n:
		var i := lst[k]
		g.hit(i, dmg, 0.0, 0.0, 0.0)
		m.status(i, Monsters.ST_ROOT, 3.0 if e else 2.0)
		if e:
			m.status(i, Monsters.ST_BREAK, 3.0)
		g.skills.rings.add_line(pp - Vector2(0, 14), m.pos[i] - Vector2(0, 8), 0.3, GOLD, 3.0)
		if k < 5:
			_sx("lightchain", m.pos[i] - Vector2(0, 8), 0.7)
	_pose("cast")
	g.sfx.skill("sk_lightchain", "holy", -2.0)
	return true


## 망치 투척: 앞으로 던져 땅에 박히며 충격파 + 기절. 진화(천둥 망치): 박힌 자리에서 번개가 5마리를 잇는다
func _hammerthrow(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	var aim := _aim(400.0)
	_shot("hammer", pp - Vector2(0, 16), aim * 520.0, (40.0 + 4.0 * _lv()) * _pow(), 0.5, false, {"r": 26.0, "evo": e, "pierce": 999})
	_pose("cast")
	g.sfx.skill("sk_hammer", "heavy", -4.0)
	return true


func _hammer_land(q: Vector2, dmg: float, e: bool) -> void:
	var r: float = 120.0 * g.area
	for i in _list(q, r):
		m_stun(i, 1.5)
	g.skills._aoe(q, r, dmg, 420.0)
	_sx("hammerthrow", q - Vector2(0, 10), 1.2, 0.0, [["fx_hammer_burst", 2.0]])
	g.skills.rings.add(q, 10.0, r, 0.35, GOLD, 8.0)
	g.sfx.skill("hit_heavy", "slam", -2.0)
	if e:
		var lst := _list(q, 260.0)
		for k in mini(5, lst.size()):
			var i := lst[k]
			g.skills.rings.add_line(q - Vector2(0, 20), g.monsters.pos[i] - Vector2(0, 8), 0.25, SHOCK, 4.0)
			g.hit(i, dmg * 0.6, 0.0, -1.0, 60.0)
			m_stun(i, 1.0)
		g.sfx.zap()


## 도발. 진화(불굴): 피해 -70%, 끝날 때 끌어온 적에게 빛 폭발
func _taunt(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	var r: float = 300.0 * g.area
	var dmg: float = (6.0 + 0.6 * _lv()) * _pow()
	for i in _list(pp, r):
		var d: Vector2 = (pp - g.monsters.pos[i]).normalized()
		g.hit(i, dmg, d.x, d.y, 340.0)
	guard_t = 3.0
	guard_k = 0.3 if e else 0.5
	if e:
		later.append({"t": t + 3.0, "f": func(): _holy_burst(g.ppos, 200.0, (40.0 + 4.0 * _lv()) * _pow())})
	g.fx_play(true, [["fx_faith_block", 1.4], ["fx_guard", 2.0, Color(0.8, 0.85, 1.0)]], pp - Vector2(0, 8), 45.0, 0.0, g.pface, 0.0, 0.0, 1, true)
	g.skills.rings.add(pp, r, 24.0, 0.4, Color(0.85, 0.9, 1.0), 7.0)
	g.skills.rings.add(pp, r * 0.8, 20.0, 0.4, GOLD, 4.0, 0.08)
	_pose("guard")
	g.sfx.skill("sk_taunt", "roar", -2.0)
	return true


func _holy_burst(p: Vector2, r0: float, dmg: float) -> void:
	var r: float = r0 * g.area
	g.skills._aoe(p, r, dmg, 500.0)
	g.fx_play(true, [["fx_hammer_burst", 2.0], ["fx_levelup_ring", 2.4, GOLD]], p, 45.0)
	g.skills.rings.add(p, 20.0, r, 0.4, GOLD, 9.0)
	g.sfx.skill("sk_judgment", "holy", -3.0)


## 천벌: 빛기둥 5개. 진화(최후의 심판): 9개, 정예·보스를 먼저 노린다
## 고른 자리 표시: 금빛 고리가 바깥에서 조여 들고 가운데 십자 빛
func rings_mark(p: Vector2, r: float) -> void:
	var gold := Color(1.0, 0.9, 0.45)
	g.skills.rings.add(p, r * 1.25, r, 0.35, gold, 5.0)
	g.skills.rings.add(p, r, r * 0.15, 0.6, Color(gold, 0.6), 3.0, 0.15)
	g.skills.rings.add_line(p - Vector2(r * 0.35, 0), p + Vector2(r * 0.35, 0), 0.5, gold, 4.0)
	g.skills.rings.add_line(p - Vector2(0, r * 0.35), p + Vector2(0, r * 0.35), 0.5, gold, 4.0)


func _judgment(e: bool) -> bool:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var n := 9 if e else 5
	var tg: Array[Vector2] = []
	if aim_pt != Vector2.INF:
		# 끌어서 고른 자리(2026-12-18): 그 원 안의 적 먼저, 모자라면 원 안 아무 곳에 내린다
		var rr: float = 150.0 * g.area * SKILL_SCALE
		var near := Array(_list(aim_pt, rr))
		near.shuffle()
		for i in near:
			if tg.size() >= n:
				break
			tg.append(m.pos[i])
		while tg.size() < n:
			tg.append(aim_pt + Vector2.from_angle(randf() * TAU) * sqrt(randf()) * rr)
		rings_mark(aim_pt, rr)
		for s in tg.size():
			var q2: Vector2 = tg[s]
			later.append({"t": t + 0.12 * s, "f": func(): _light_pillar(q2)})
		_pose("cast")
		return true
	var lst := _list(pp, 420.0)
	if lst.is_empty():
		return false
	if e:
		var skip := {}
		for k in 3:
			var i := _strongest(420.0, skip)
			if i < 0:
				break
			skip[m.uid[i]] = true
			tg.append(m.pos[i])
	while tg.size() < n:
		tg.append(m.pos[lst[randi() % lst.size()]])
	for s in tg.size():
		var q: Vector2 = tg[s]
		later.append({"t": t + 0.12 * s, "f": func(): _light_pillar(q)})
	_pose("cast")
	return true


func _light_pillar(q: Vector2) -> void:
	var r: float = 65.0 * g.area
	g.skills._aoe(q, r, (36.0 + 3.6 * _lv()) * _pow(), 200.0)
	_sx("judgment", q - Vector2(0, 40), 1.1, 0.0, [["ult_divine_pillar", 0.8], ["fx_levelup_pillar", 1.2, GOLD]])
	g.skills.rings.add(q, 8.0, r, 0.3, GOLD, 5.0)
	g.sfx.skill("sk_judgment", "holy", -5.0, 80)


## 정화 장막: 6초 주변 빛 피해 + 체력 회복. 진화(성광 장막): 범위 +50%, 회복 2배
func _purge(e: bool) -> bool:
	zones.append({"kind": "purge", "pos": g.ppos, "r": 140.0 * g.area * (1.5 if e else 1.0), "life": 6.0, "tick": 0.0, "gap": 0.5,
		"dmg": (10.0 + 1.0 * _lv()) * _pow(), "col": GOLD, "follow_hero": true, "heal": g.max_hp * 0.008 * (2.0 if e else 1.0)})
	_sx("purge", g.ppos - Vector2(0, 10), 1.3)
	_pose("power")
	g.sfx.skill("sk_purge", "holy", -2.0)
	return true


## 신앙 해방. 진화(신앙의 폭풍): 파동이 세 번
func _release(e: bool) -> bool:
	var f: float = g.cls.faith
	g.cls.faith = 0.0
	_release_wave(f, 1.0)
	if e:
		later.append({"t": t + 0.4, "f": func(): _release_wave(f, 1.2)})
		later.append({"t": t + 0.8, "f": func(): _release_wave(f, 1.4)})
	_pose("power")
	return true


func _release_wave(f: float, k: float) -> void:
	var pp: Vector2 = g.ppos
	var r: float = (150.0 + 1.2 * f) * g.area * k
	var dmg: float = (35.0 + 4.0 * _lv()) * _pow() * (1.0 + f / 40.0)
	g.skills._aoe(pp, r, dmg, 600.0)
	if f >= 60.0:
		g.iframes = maxf(g.iframes, 1.5)
	for k2 in 6:
		var p := pp + Vector2.from_angle(TAU * k2 / 6.0) * r * 0.6
		g.fx_play(true, [["ult_divine_pillar", 0.8], ["fx_levelup_pillar", 1.2, GOLD]], p, 45.0, 0.0, 1.0, 0.0, 0.03 * k2)
	g.skills.rings.add(pp, 20.0, r, 0.5, GOLD, 10.0)
	g.skills.rings.add(pp, 10.0, r * 0.7, 0.45, Color.WHITE, 5.0, 0.1)
	g.fx.add_hitstop(0.05)
	g.sfx.skill("sk_release", "holy")


## 성역 확장: 10초 발밑 성역 2배(적 느려짐). 진화(천국의 문): 3배 + 체력 재생
func _sanctum(e: bool) -> bool:
	zones.append({"kind": "sanctum", "pos": g.ppos, "r": 120.0 * g.area * (3.0 if e else 2.0), "life": 10.0, "tick": 0.0, "gap": 0.5,
		"dmg": (5.0 + 0.5 * _lv()) * _pow(), "st": Monsters.ST_SLOW, "st_t": 0.7, "st_v": 0.5, "col": GOLD, "follow_hero": true,
		"heal": g.max_hp * 0.01 if e else 0.0})
	_sx("sanctum", g.ppos, 1.4, 0.0, [], false)
	_pose("power")
	g.sfx.skill("sk_sanctum", "holy", -2.0)
	return true


## 순교자의 결의: 체력 20%를 바쳐 10초 공격력 +60%. 진화(성자의 결의): 신앙을 쓰고, 끝날 때 회복
func _martyr(e: bool) -> bool:
	if e:
		g.cls.faith = maxf(0.0, g.cls.faith - 40.0)
		later.append({"t": t + 10.0, "f": func(): _heal(g.max_hp * 0.25)})
	else:
		g.php = maxf(1.0, g.php - g.max_hp * 0.2)
	return _self_buff("martyr", 10.0, "au_power", "au_berserk", "power")


# ---------- 네크로맨서 ----------
## 영혼 수확. 진화(영혼 폭풍): 범위 2배, 영혼이 적을 쫓아간다
func _harvest(e: bool) -> bool:
	var c: ClassSys = g.cls
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var used := 0
	var r := 640.0 if e else 320.0
	var dmg: float = (18.0 + 2.0 * _lv()) * _pow()
	while used < (30 if e else 20):
		var k := c._take_corpse_near(pp, r)
		if k < 0:
			break
		var cp := c._remove_corpse(k)
		used += 1
		if e:
			_shot("soul", cp - Vector2(0, 10), Vector2.from_angle(randf() * TAU) * 200.0, dmg, 2.5, true)
		else:
			var tgt := m.nearest(cp.x, cp.y, 300.0)
			if tgt >= 0:
				var d: Vector2 = (m.pos[tgt] - cp).normalized()
				if used <= 8:
					g.skills.rings.add_line(cp - Vector2(0, 8), m.pos[tgt] - Vector2(0, 8), 0.2, SOULC, 3.0)
				g.hit(tgt, dmg, d.x, d.y, 120.0)
		if used <= 10:
			g.fx_play(true, [["fx_soul_wisp"], ["fx_death_soul", 0.8]], cp - Vector2(0, 10), 60.0)
	if used == 0:
		if manual:
			g.toast("주변에 시체가 없다", SOULC)
		return false
	_heal(2.2 * used)
	g.skills.rings.add(pp, r, 20.0, 0.4, SOULC, 5.0)
	_pose("cast")
	g.sfx.skill("sk_harvest", "dark")
	return true


## 시체 폭발: 주변 시체를 모두 터뜨린다. 진화(연쇄 폭발): 폭발로 죽은 적도 터진다(on_kill)
func _corpseboom(e: bool) -> bool:
	var c: ClassSys = g.cls
	var n := 0
	boom_chain = 0
	while n < 20:
		var k := c._take_corpse_near(g.ppos, 340.0)
		if k < 0:
			break
		var cp := c._remove_corpse(k)
		n += 1
		later.append({"t": t + 0.04 * n, "f": func(): _corpse_blast(cp, 1.0)})
	if n == 0:
		if manual:
			g.toast("주변에 시체가 없다", SOULC)
		return false
	_pose("cast")
	return true


func _corpse_blast(p: Vector2, k: float) -> void:
	var r: float = 80.0 * g.area * k
	var dmg := (26.0 + 2.6 * _lv()) * _pow() * k
	var m: Monsters = g.monsters
	var ev := is_evo("corpseboom")
	for i in _list(p, r):
		if ev:
			boom_mark[m.uid[i]] = t + 0.3
		var d: Vector2 = (m.pos[i] - p).normalized()
		g.hit(i, dmg, d.x, d.y, 380.0)
	_sx("corpseboom", p - Vector2(0, 10), 0.9 * k, 0.0, [["fx_corpse_explode"], ["fx_death_bone", 1.6]])
	g.skills.rings.add(p, 8.0, r, 0.3, SOULC, 5.0)
	g.sfx.play("explode", -6.0, 60)


## 뼈 벽: 앞에 4초 벽(적을 막는다). 진화(뼈 요새): 주변을 두르고 닿은 적은 피해
func _bonewall(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	var dmg := (10.0 + 1.0 * _lv()) * _pow() if e else 0.0
	if e:
		for k in 12:
			_wall_at(pp + Vector2.from_angle(TAU * k / 12.0) * 110.0 * g.area, dmg, 0.03 * k)
	else:
		var aim := _aim(300.0)
		var side := aim.orthogonal()
		for k in 6:
			_wall_at(pp + aim * 80.0 + side * (k - 2.5) * 34.0 * g.area, dmg, 0.03 * k)
	_pose("cast")
	g.sfx.skill("sk_bonewall", "dark", -3.0)
	return true


func _wall_at(q: Vector2, dmg: float, delay: float) -> void:
	zones.append({"kind": "wall", "pos": q, "r": 26.0 * g.area, "life": 4.0, "tick": delay, "gap": 0.1, "dmg": dmg, "col": BONE})
	_sx("bonewall", q - Vector2(0, 14), 0.8, 0.0, [["fx_death_bone", 1.4]], true, 80.0)


## 시체 걸음: 가장 가까운 시체 자리로 순간이동, 떠난 자리에 독. 진화(영혼 도약): 두 번 연속, 도착 자리에서 영혼 폭발
func _corpsestep(e: bool) -> bool:
	var c: ClassSys = g.cls
	var pp: Vector2 = g.ppos
	var k := c._take_corpse_near(pp, 380.0)
	if k < 0:
		if manual:
			g.toast("주변에 시체가 없다", SOULC)
		return false
	var to := c._remove_corpse(k)
	_plague_at(pp, 3.0, false, 80.0)
	g.fx_play(true, [["sx_corpsestep", 1.0], ["mv_blink_out", 1.0, SOULC]], pp - Vector2(0, 14), 45.0)
	g.ppos = to
	g.iframes = maxf(g.iframes, 0.4)
	g.fx_play(true, [["mv_blink_in", 1.0, SOULC], ["fx_soul_wisp", 1.4]], to - Vector2(0, 14), 45.0)
	if e:
		g.skills._aoe(to, 110.0 * g.area, (30.0 + 3.0 * _lv()) * _pow(), 360.0)
		g.fx_play(true, [["fx_death_soul", 1.6], ["fx_hit_ring", 1.8, SOULC]], to, 45.0)
	g.sfx.skill("sk_corpsestep", "dark", -2.0)
	return true


## 역병 구름. 진화(흑사병): 적을 따라가고, 구름 안에서 죽은 적에게서 새 구름(on_kill)
func _plague(e: bool) -> bool:
	var c := _cluster(450.0)
	if c == Vector2.INF:
		return false
	_plague_at(c, 5.0, e)
	_pose("cast")
	g.sfx.skill("sk_plague", "dark")
	return true


func _plague_at(c: Vector2, life: float, e: bool, r0: float = 130.0) -> void:
	zones.append({"kind": "plague", "pos": c, "r": r0 * g.area, "life": life, "tick": 0.0, "gap": 0.5,
		"dmg": (8.0 + 1.0 * _lv()) * _pow(), "st": Monsters.ST_POISON, "st_t": 2.0, "st_v": (3.0 + 0.3 * _lv()) * g.might,
		"col": PLAGUE, "evo": e, "follow": e, "kids": 0})
	g.skills.rings.add(c, 10.0, r0 * g.area, 0.4, PLAGUE, 7.0)


## 뼈 창 일제: 사방으로 12개. 진화(뼈 폭풍): 24개를 두 번
func _bonevolley(e: bool) -> bool:
	_volley(24 if e else 12)
	if e:
		later.append({"t": t + 0.35, "f": func(): _volley(24)})
	_pose("cast")
	return true


func _volley(n: int) -> void:
	var pp: Vector2 = g.ppos - Vector2(0, 14)
	var dmg := (20.0 + 2.0 * _lv()) * _pow()
	var off := randf() * TAU
	for k in n:
		_shot("bone", pp, Vector2.from_angle(off + TAU * k / n) * 520.0, dmg, 0.9, false, {"pierce": 3})
	g.sfx.skill("sk_bonewall", "dark", -5.0, 60)


## 생명 흡수: 가장 강한 적과 4초간 이어져 체력을 빼앗는다. 진화(영혼 착취): 세 마리
func _drain(e: bool) -> bool:
	var m: Monsters = g.monsters
	var skip := {}
	for k in (3 if e else 1):
		var i := _strongest(380.0, skip)
		if i < 0:
			break
		skip[m.uid[i]] = true
		links.append({"uid": m.uid[i], "life": 4.0, "tick": 0.0})
	if skip.is_empty():
		return false
	_pose("cast")
	g.sfx.skill("sk_drain", "dark", -3.0)
	return true


func _update_links(dt: float) -> void:
	if links.is_empty():
		return
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var w := 0
	for l in links:
		l["life"] -= dt
		if l["life"] <= 0.0:
			continue
		var i := -1
		var cnt := m.query(pp.x, pp.y, 480.0)
		for k in cnt:
			if m.uid[m.qbuf[k]] == int(l["uid"]):
				i = m.qbuf[k]
				break
		if i < 0:
			continue
		l["tick"] -= dt
		if l["tick"] <= 0.0:
			l["tick"] = 0.25
			var dmg := (10.0 + 1.0 * _lv()) * _pow()
			g.hit(i, dmg, 0.0, 0.0, 0.0)
			_heal(minf(dmg * 0.15, g.max_hp * 0.01))
			g.skills.rings.add_line(pp - Vector2(0, 16), m.pos[i] - Vector2(0, 10), 0.26, BLOOD, 4.0)
			g.fx_play(true, [["sx_drain", 0.8], ["fx_hit_ring", 0.8, BLOOD]], m.pos[i] - Vector2(0, 10), 40.0)
		links[w] = l
		w += 1
	links.resize(w)


## 약화의 저주: 6초 받는 피해 +30%, 죽으면 영혼 2배. 진화(파멸의 저주): 죽으면 주변으로 옮는다(on_kill)
func _curse(e: bool) -> bool:
	var pp: Vector2 = g.ppos
	var lst := _list(pp, 260.0 * g.area)
	if lst.is_empty():
		return false
	for i in lst:
		g.monsters.status(i, Monsters.ST_CURSE, 6.0)
	_sx("curse", pp - Vector2(0, 10), 1.4, 0.0, [["fx_hit_ring", 2.4, ARCANE]])
	g.skills.rings.add(pp, 20.0, 260.0 * g.area, 0.45, ARCANE, 8.0)
	_pose("cast")
	g.sfx.skill("sk_curse", "dark", -2.0)
	return true


## 뼈 골렘. 진화(뼈 거인): 25초, 크기 1.5배, 내리칠 때 뼈 파편
func _golem(e: bool) -> bool:
	var c: ClassSys = g.cls
	var p: Vector2 = g.ppos + Vector2(g.pface * 40.0, 10.0)
	var before := c.minions.size()
	c._raise(p, true, 25.0 if e else 15.0)
	if c.minions.size() == before:
		return false
	var mn: Dictionary = c.minions[c.minions.size() - 1]
	mn["ult"] = true
	mn["golem"] = true
	if e:
		mn["giant"] = true
	g.fx_play(false, [["ult_legion_rift", 0.7], ["fx_summon_portal", 1.4, SOULC]], p + Vector2(0, 10), 60.0)
	g.skills.rings.add(p, 10.0, 90.0, 0.4, SOULC, 6.0)
	_pose("power")
	g.sfx.skill("sk_golem", "slam", -2.0)
	return true


## 죽음의 낫: 앞쪽 부채꼴을 크게 벤다(처치마다 영혼). 진화(사신의 낫): 주변 전체, 벤 적이 해골로
func _scythe(e: bool) -> bool:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var aim := _aim(300.0)
	var r: float = 230.0 * g.area
	var dmg := (60.0 + 6.0 * _lv()) * _pow()
	var n := 0
	for i in _list(pp, r):
		var d: Vector2 = m.pos[i] - pp
		if not e and d.normalized().dot(aim) < 0.3:
			continue
		if e:
			reap_mark[m.uid[i]] = t + 0.3
		g.hit(i, dmg, d.normalized().x, d.normalized().y, 300.0)
		gain(0.5)
		n += 1
	_sx("scythe", pp + aim * 60.0 - Vector2(0, 14), 1.6, aim.angle() if not e else 0.0, [["fx_slash_hit", 3.0, SOULC]])
	if e:
		g.skills.rings.add(pp, 30.0, r, 0.35, SOULC, 8.0)
	g.fx.add_hitstop(0.04)
	_pose("power")
	g.sfx.skill("sk_scythe", "dark", -2.0)
	return true


## 망자의 문: 8초 유령이 나와 적을 덮친다. 진화(지옥문): 12초, 유령 2배, 문 근처 적 느려짐
func _deadgate(e: bool) -> bool:
	var p: Vector2 = g.ppos + Vector2(g.pface * 60.0, 0.0)
	zones.append({"kind": "gate", "pos": p, "r": 160.0 * g.area, "life": 12.0 if e else 8.0, "tick": 0.0, "gap": 0.5 if e else 1.0,
		"dmg": 0.0, "col": SOULC, "evo": e, "st": Monsters.ST_SLOW if e else 0, "st_t": 0.7, "st_v": 0.5})
	_sx("deadgate", p - Vector2(0, 20), 1.4, 0.0, [["ult_legion_rift", 0.8], ["fx_summon_portal", 1.6, SOULC]], false)
	_pose("power")
	g.sfx.skill("sk_deadgate", "dark", -2.0)
	return true


# ---------- 지속 지역 ----------
func _update_zones(dt: float) -> void:
	if zones.is_empty():
		return
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var w := 0
	for z in zones:
		z["life"] -= dt
		var kind: String = z["kind"]
		if z.get("follow_hero", false):
			z["pos"] = pp
		elif z.get("follow", false):
			var near := m.nearest(z["pos"].x, z["pos"].y, 260.0)
			if near >= 0:
				z["pos"] = (z["pos"] as Vector2).move_toward(m.pos[near], 50.0 * dt)
		if z["life"] <= 0.0:
			_zone_end(z)
			continue
		z["tick"] -= dt
		if z["tick"] > 0.0:
			zones[w] = z
			w += 1
			continue
		z["tick"] = float(z.get("gap", 0.5))
		var p: Vector2 = z["pos"]
		var r: float = z["r"]
		var dmg: float = z.get("dmg", 0.0)
		var st: int = z.get("st", 0)
		var gone := false
		match kind:
			"trap":
				if m.query(p.x, p.y, r) > 0:
					var rr: float = 90.0 * g.area
					for i in _list(p, rr):
						var d: Vector2 = (m.pos[i] - p).normalized()
						g.hit(i, dmg, d.x, d.y, 420.0)
						if z.get("evo", false):
							m.status(i, Monsters.ST_ROOT, 1.0)
					_sx("bombtrap", p - Vector2(0, 14), 1.2, 0.0, [["fx_fire_burst", 0.7], ["fx_corpse_explode", 1.2]])
					g.skills.rings.add(p, 10.0, rr, 0.3, Color(1.0, 0.8, 0.35), 6.0)
					g.sfx.play("explode", -6.0, 60)
					gone = true
			"wall":
				# 벽 안으로 들어온 적을 밖으로 밀어낸다 (보스는 못 막는다)
				for i in _list(p, r):
					if Data.is_boss(m.type[i]):
						continue
					var d: Vector2 = m.pos[i] - p
					var l := d.length()
					var out := (d / l if l > 0.1 else Vector2.RIGHT) * (r + 2.0)
					m.pos[i] = p + out
					if dmg > 0.0:
						g.hit(i, dmg, out.normalized().x, out.normalized().y, 120.0)
			"gravity":
				for i in _list(p, r):
					var big := Data.is_boss(m.type[i]) or Data.is_mid(m.type[i])
					var d: Vector2 = p - m.pos[i]
					if not big:
						m.pos[i] += d * 0.18
					if dmg > 0.0 and d.length() < r * 0.5:
						g.hit(i, dmg, 0.0, 0.0, 0.0)
				g.skills.rings.add(p, r, 20.0, 0.25, Color(ARCANE.r, ARCANE.g, ARCANE.b, 0.5), 3.0)
			"arrowrain":
				var lst := _list(p, r)
				for k in mini(6, lst.size()):
					var i := lst[randi() % lst.size()]
					g.hit(i, dmg, 0.0, 1.0, 60.0)
				for k in 2:
					var q := p + Vector2.from_angle(randf() * TAU) * randf() * r
					g.fx_play(true, [["sx_arrowrain", 0.8], ["proj_arrow", 1.1, Color(1.0, 1.0, 0.8)]], q - Vector2(0, 20), 45.0, PI / 2.0)
			"banner":
				if pp.distance_squared_to(p) < r * r:
					g.cls._add_rage(2.0)
				if z.get("evo", false):
					for i in _list(p, r):
						m.status(i, Monsters.ST_SLOW, 0.7, 0.5)
			"gate":
				var n := 2 if z.get("evo", false) else 1
				for k in n:
					pets.append({"kind": "ghost", "pos": p + Vector2(randf_range(-20, 20), -20.0), "life": 3.0, "tick": 0.0, "sc": 1.0, "face": 1.0,
						"dmg": (22.0 + 2.2 * _lv()) * _pow()})
				if st > 0:
					for i in _list(p, r):
						m.status(i, st, float(z.get("st_t", 0.7)), float(z.get("st_v", 0.0)))
			_:
				var lst := _list(p, r)
				for i in lst:
					if dmg > 0.0:
						g.hit(i, dmg, 0.0, -1.0, 0.0)
					if st > 0:
						m.status(i, st, float(z.get("st_t", 0.6)), float(z.get("st_v", 0.0)))
					if kind == "ice" and z.get("evo", false):
						m.status(i, Monsters.ST_FREEZE, 1.0)
				if kind == "vine" and z.get("evo", false) and not lst.is_empty():
					g.skills._aoe(p, r * 1.4, dmg * 0.5, 80.0)
				var h: float = z.get("heal", 0.0)
				if h > 0.0 and pp.distance_squared_to(p) <= r * r:
					_heal(h)
				var off := Vector2.from_angle(randf() * TAU) * randf() * r * 0.7
				match kind:
					"vine":
						g.fx_play(false, [["fx_trap_snap", 1.0, Color.WHITE, false], ["fx_ground_crack", 0.8, VINE]], p + off, 60.0, randf() * TAU)
					"plague":
						g.fx_play(true, [["fx_death_smoke", 2.0, Color(0.7, 1.0, 0.4, 0.8)]], p + off, 70.0)
					"blizzard":
						g.fx_play(true, [["fx_frost_ring", 0.6], ["fx_hit_ring", 1.0, ICE]], p + off, 50.0)
					"ice":
						if not lst.is_empty():
							g.fx_play(true, [["fx_status_ice", 1.4], ["fx_hit_ring", 0.7, ICE]], p + off * 0.6, 60.0)
					"purge":
						if not lst.is_empty():
							g.skills.rings.add(p, r * 0.5, r, 0.4, Color(GOLD.r, GOLD.g, GOLD.b, 0.6), 3.0)
		if gone:
			continue
		zones[w] = z
		w += 1
	zones.resize(w)


func _zone_end(z: Dictionary) -> void:
	var p: Vector2 = z["pos"]
	var r: float = z["r"]
	match String(z["kind"]):
		"gravity":
			var dmg := (60.0 + 6.0 * _lv()) * _pow() * (2.0 if z.get("evo", false) else 1.0)
			g.skills._aoe(p, r * 0.6, dmg, 700.0)
			g.fx_play(true, [["sx_gravity", 1.8], ["fx_hit_ring", 3.0, ARCANE]], p, 45.0)
			g.skills.rings.add(p, 20.0, r * 0.6, 0.45, ARCANE, 10.0)
			g.fx.add_hitstop(0.05)
			g.sfx.play("explode", -2.0)
		"blizzard":
			if z.get("evo", false):
				for i in _list(p, r):
					g.monsters.status(i, Monsters.ST_FREEZE, 2.0)
				g.fx_play(true, [["fx_frost_ring", r / 64.0], ["fx_hit_ring", r / 24.0, ICE]], p, 55.0)
				g.sfx.skill("st_freeze", "ice", -3.0)


# ---------- 투사체 ----------
func _shot(kind: String, p: Vector2, vel: Vector2, dmg: float, life: float, home: bool, extra: Dictionary = {}) -> void:
	var s := {"kind": kind, "pos": p, "vel": vel, "dmg": dmg, "life": life, "home": home, "hit": {}, "r": 14.0, "pierce": 1, "n": 0}
	s.merge(extra, true)
	shots.append(s)


func _update_shots(dt: float) -> void:
	if shots.is_empty():
		return
	var m: Monsters = g.monsters
	var w := 0
	for s in shots:
		s["life"] -= dt
		var kind: String = s["kind"]
		var p: Vector2 = s["pos"]
		if s["life"] <= 0.0:
			if kind == "hammer":
				_hammer_land(p, s["dmg"], s.get("evo", false))
			elif kind == "bigarrow" and s.get("evo", false):
				g.skills._aoe(p, 130.0 * g.area, float(s["dmg"]) * 1.5, 500.0)
				g.fx_play(true, [["fx_fire_burst", 1.0], ["fx_hit_ring", 2.6, Color(0.8, 1.0, 0.5)]], p, 45.0)
				g.sfx.play("explode", -2.0)
			continue
		if s["home"]:
			var tgt := m.nearest(p.x, p.y, 320.0)
			if tgt >= 0:
				var want: Vector2 = (m.pos[tgt] - Vector2(0, 8) - p).normalized() * 420.0
				s["vel"] = (s["vel"] as Vector2).lerp(want, minf(1.0, 5.0 * dt))
		p += (s["vel"] as Vector2) * dt
		s["pos"] = p
		var hl: Dictionary = s["hit"]
		var dead := false
		var cnt := m.query(p.x, p.y + 8.0, float(s["r"]))
		var lst := PackedInt32Array()
		for k in cnt:
			lst.append(m.qbuf[k])
		for i in lst:
			if hl.has(m.uid[i]):
				continue
			hl[m.uid[i]] = true
			var d: Vector2 = (s["vel"] as Vector2).normalized()
			var dmg: float = s["dmg"]
			if kind == "bigarrow":
				dmg *= 1.0 + 0.12 * hl.size()
				if hl.size() % 4 == 1:
					g.fx_play(true, [["hx_pierce_exit", 1.0], ["fx_hit_spark", 1.4]], m.pos[i] - Vector2(0, 10), 40.0, d.angle())
			g.hit(i, dmg, d.x, d.y, 200.0 if kind != "bigarrow" else 300.0)
			if kind == "missile" and s.get("mana", false):
				gain(1.5)
			if kind == "missile" or kind == "soul":
				g.fx_play(true, [["fx_hit_ring", 0.8, ARCANE if kind == "missile" else SOULC]], p, 30.0)
			s["pierce"] = int(s["pierce"]) - 1
			if int(s["pierce"]) <= 0:
				dead = true
				break
		if dead:
			continue
		shots[w] = s
		w += 1
	shots.resize(w)


# ---------- 소환수 (늑대 왕, 나무 정령, 잔상, 유령) ----------
func _update_pets(dt: float) -> void:
	if pets.is_empty():
		return
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var w := 0
	for a in pets:
		a["life"] -= dt
		if a["life"] <= 0.0:
			if a["kind"] != "ghost":
				g.fx_play(true, [["fx_spawn", 1.0, Color(0.8, 1.0, 0.8)]], a["pos"], 50.0)
			continue
		var kind: String = a["kind"]
		var p: Vector2 = a["pos"]
		a["tick"] -= dt
		match kind:
			"decoy":
				# 주변 적이 잔상을 노린다
				if a["tick"] <= 0.0:
					a["tick"] = 0.4
					for i in _list(p, 220.0):
						if not Data.is_boss(m.type[i]):
							m.kn[i] += (p - m.pos[i]).normalized() * 90.0
					if a.get("evo", false):
						var tg := m.nearest(p.x, p.y, 420.0)
						if tg >= 0:
							var d: Vector2 = (m.pos[tg] - p).normalized()
							_line(p - Vector2(0, 14), d, 420.0, 16.0, (14.0 + 1.4 * _lv()) * _pow(), 160.0)
							g.skills.rings.add_line(p - Vector2(0, 14), p - Vector2(0, 14) + d * 420.0, 0.14, ARCANE, 3.0)
			"ghost":
				var tg := m.nearest(p.x, p.y, 360.0)
				if tg >= 0:
					var to: Vector2 = m.pos[tg]
					p = p.move_toward(to, 300.0 * dt)
					a["face"] = 1.0 if to.x >= p.x else -1.0
					if p.distance_squared_to(to) < 24.0 * 24.0:
						g.skills._aoe(p, 55.0 * g.area, float(a["dmg"]), 200.0)
						g.fx_play(true, [["fx_death_soul", 1.2], ["fx_hit_ring", 1.2, SOULC]], p, 40.0)
						a["life"] = 0.0
				else:
					p += Vector2(0, -20.0) * dt
			_:
				# 늑대·나무 정령: 주인공 주변의 적을 쫓아 공격하고, 적이 없으면 곁으로 돌아온다
				var big: bool = kind == "wolfking" or a.get("big", false)
				var reach := 34.0 if kind != "tree" else 90.0
				var spd := 300.0 if kind != "tree" else 90.0
				var tg := m.nearest(p.x, p.y, 360.0)
				if tg >= 0 and m.pos[tg].distance_squared_to(pp) < 520.0 * 520.0:
					var to: Vector2 = m.pos[tg]
					a["face"] = 1.0 if to.x >= p.x else -1.0
					if p.distance_squared_to(to) > reach * reach:
						p = p.move_toward(to, spd * dt)
					elif a["tick"] <= 0.0:
						match kind:
							"tree":
								a["tick"] = 0.6
								var dmg := (18.0 + 1.8 * _lv()) * _pow() * (1.8 if big else 1.0)
								for i in _list(p, 120.0 * g.area * (1.4 if big else 1.0)):
									g.hit(i, dmg, 0.0, -1.0, 100.0)
									m.status(i, Monsters.ST_ROOT, 0.5)
								g.fx_play(false, [["fx_trap_snap", 1.2, Color.WHITE, false], ["fx_ground_crack", 1.2, VINE]], to, 60.0)
								g.sfx.skill("sk_grove", "magic", -8.0, 200)
							_:
								a["tick"] = 0.35 if big else 0.45
								var dmg := (20.0 + 2.0 * _lv()) * _pow() * (2.2 if big else 0.8)
								g.skills._aoe(to, (60.0 if big else 34.0) * g.area, dmg, 200.0)
								g.fx_play(true, [["fx_bite", 0.8 if big else 0.6], ["fx_slash_hit", 1.2, Color(0.9, 0.95, 1.0)]], to - Vector2(0, 8), 40.0)
				else:
					var home: Vector2 = pp + Vector2(-g.pface * 50.0, 10.0)
					if p.distance_squared_to(home) > 40.0 * 40.0:
						p = p.move_toward(home, spd * 1.2 * dt)
						a["face"] = 1.0 if home.x >= p.x else -1.0
				if kind == "tree" and big and pp.distance_squared_to(p) < 220.0 * 220.0 and a["tick"] > 0.5:
					_heal(g.max_hp * 0.002)
		a["pos"] = p
		pets[w] = a
		w += 1
	pets.resize(w)


# ---------- 이동기 ----------
func _start_move(kind: String, to: Vector2, dur: float) -> void:
	move_kind = kind
	move_from = g.ppos
	move_to = to
	move_dur = dur
	move_t = dur
	_trail_d = 0.0


var _trail_d := 0.0


func _update_move(dt: float) -> void:
	if move_t <= 0.0:
		return
	move_t -= dt
	var k := clampf(1.0 - move_t / move_dur, 0.0, 1.0)
	var before: Vector2 = g.ppos
	g.ppos = move_from.lerp(move_to, 1.0 - pow(1.0 - k, 2.0))
	g.iframes = maxf(g.iframes, 0.1)
	_trail_d += before.distance_to(g.ppos)
	if _trail_d > 40.0:
		_trail_d = 0.0
		var pp: Vector2 = g.ppos
		match move_kind:
			"holydash":
				zones.append({"kind": "light", "pos": pp, "r": 34.0 * g.area, "life": 3.0, "tick": 0.0, "gap": 0.4,
					"dmg": (8.0 + 0.8 * _lv()) * _pow(), "col": GOLD})
				_sx("holydash", pp - Vector2(0, 6), 0.8, 0.0, [], false)
			"iceslide":
				# 얼음 길(2026-12-16 "한동안 남아 있고 데미지"): 6초(진화 8초) 남아 0.4초마다 피해 + 둔화
				zones.append({"kind": "ice", "pos": pp, "r": 36.0 * g.area, "life": ICE_TRAIL_T * (1.35 if is_evo("iceslide") else 1.0),
					"tick": 0.0, "gap": 0.4, "seed": randf() * TAU,
					"dmg": (ICE_TRAIL_DMG + 0.6 * _lv()) * _pow(), "st": Monsters.ST_SLOW, "st_t": 1.0, "st_v": 0.4, "col": ICE, "evo": is_evo("iceslide")})
				_sx("iceslide", pp, 0.9, 0.0, [["fx_frost_ring", 0.6]], false)
			_:
				g.fx_play(false, [["mv_speed", 0.8], ["fx_run_dust", 1.0]], pp, 40.0, 0.0, -g.pface)
	if move_kind == "bash" or move_kind == "holydash" or move_kind == "iceslide":
		_update_dash_hits()
	if move_t <= 0.0:
		g.ppos = move_to
		_dash_end()


func hero_lift() -> float:
	return 0.0


# ---------- 그리기 (skills.render가 부른다) ----------
## 그림 후보 해석 (직업 아틀라스 → 공용 아틀라스). 없으면 빈 Spr.
const SPR_ALT := {
	"fx_slash_wave": [["fx_slash", 1.2, Color(0.8, 0.95, 1.0)]],
	"sx_firewall": [["fx_fire_burst", 0.4]], "sx_banner": [["fx_levelup_pillar", 0.8, RAGE]],
	"sx_gravity": [["fx_summon_portal", 1.4, ARCANE]], "sx_blizzard": [["fx_frost_ring", 1.4]],
	"sx_deadgate": [["fx_summon_portal", 1.6, SOULC]], "sx_bombtrap": [["fx_summon_rune_0", 0.5, Color(1.0, 0.8, 0.35)]],
	"sx_sanctum": [["skill_sanctuary", 1.0]], "sx_purge": [["fx_levelup_ring", 1.4, GOLD]],
	"sx_bonewall": [["fx_death_bone", 1.0]], "sx_missile": [["fx_orb_pop_shock", 0.8, ARCANE]],
	"sx_bonevolley": [["proj_bonespear", 0.35], ["fx_death_bone", 0.6]], "sx_bigarrow": [["proj_arrow", 2.4, Color(0.85, 1.0, 0.6)]],
	"sx_hammerthrow": [["proj_hammer", 1.0], ["fx_hammer_burst", 0.6]], "sx_grove": [["fx_summon_portal", 1.0, VINE]],
	"sx_wolfking": [["ally_wolf_gallop", 2.0], ["mon_wolf_move", 2.0, Color(0.8, 0.9, 1.0)]],
	"ghost": [["fx_soul_wisp", 1.4], ["fx_death_soul", 1.0]], "soul": [["fx_soul_wisp", 1.0]],
}


func sprite(key: String) -> Skills.Spr:
	if not _spr.has(key):
		var cands: Array = [[key, 1.0]]
		cands.append_array(SPR_ALT.get(key, []))
		_spr[key] = g.skills._resolve(cands)
	return _spr[key]


## 오라 (docs/atlas/56): 버프마다 주인공에 겹쳐 그린다
const AURA_OF := {"berserk": "au_berserk", "bloodlust": "au_rage", "parry": "au_shield", "manashield": "au_mana",
	"overload": "au_power", "poisonarrow": "au_curse", "hawkeye": "au_power", "windwalk": "au_wind", "reflect": "au_reflect",
	"martyr": "au_power", "lich": "au_lich", "guardian": "au_shield"}
const AURA_SC := 0.9


func draw(sk) -> void:
	var r: Skills.RingNode = sk.rings
	var pp: Vector2 = g.ppos
	_draw_hooks(r)
	# 뼈 갑옷: 몸 둘레를 도는 뼈빛 고리 두 겹(끝나 갈수록 옅어짐)
	if bone_armor_t > 0.0:
		var ba := minf(1.0, bone_armor_t / 1.0)
		r.ellipse(pp + Vector2(0, -4), 22.0, 26.0, Color(BONE, 0.55 * ba), 2.5)
		r.ellipse(pp + Vector2(0, -4), 26.0 + 2.0 * sin(t * 6.0), 30.0, Color(SOULC, 0.3 * ba), 1.5)
	# 지속 지역
	for z in zones:
		var a: float = minf(1.0, float(z["life"]) * 2.0)
		var col: Color = z.get("col", Color.WHITE)
		var zp: Vector2 = z["pos"]
		var zr: float = z["r"]
		var kind: String = z["kind"]
		var key := ""
		var sc := 1.0
		var ground := false
		match kind:
			"pcol":
				# 불기둥: 바닥 불꽃 그림(sx_pillar)을 세로로 길게 늘려 솟았다가 사그라든다
				var el: float = PCOL_T - float(z["life"])
				var grow := clampf(el / 0.12, 0.0, 1.0)
				var fade := clampf(float(z["life"]) / 0.3, 0.0, 1.0)
				var ps := sprite("sx_pillar")
				if ps.ok():
					var sy := 3.6 * grow * (0.94 + 0.08 * sin(t * 30.0))
					var f := 2 + int(t * 14.0) % 3
					sk._air(ps, zp.x, zp.y - 30.0 * sy, 1.5, sy, 0.0, f, fade)
					sk._air(ps, zp.x, zp.y - 27.0 * sy, 0.8, sy * 0.92, 0.0, (f + 1) % 6, fade, Color(1.0, 1.0, 0.75))
				draw_flame(r, zp, zr * 0.7, 0.0, fade)
				continue
			"fire":
				key = "sx_firewall"
				sc = zr / 40.0 * (0.92 + 0.12 * sin(t * 13.0 + float(z.get("seed", 0.0))))
				draw_flame(r, zp, zr, float(z.get("seed", 0.0)), a)
			"banner": key = "sx_banner"; sc = 1.0
			"gravity": key = "sx_gravity"; sc = zr / 120.0
			"blizzard": key = "sx_blizzard"; sc = zr / 110.0
			"gate": key = "sx_deadgate"; sc = 1.2
			"trap": key = "sx_bombtrap"; sc = 0.6
			"sanctum": key = "sx_sanctum"; sc = zr / 110.0; ground = true
			"purge": key = "sx_purge"; sc = zr / 120.0
			"wall": key = "sx_bonewall"; sc = 0.7
			"vine": key = "sx_vines"; sc = zr / 110.0; ground = true
			"ice": key = "sx_iceslide"; sc = zr / 26.0; ground = true
		if key != "":
			var s := sprite(key)
			if s.ok():
				var f := s.fi(t + float(z.get("tick", 0.0)), 8.0) if kind != "trap" else 0
				if ground:
					sk._ground(s, zp.x, zp.y, sc, sc, f, a * 0.85)
				else:
					sk._air(s, zp.x, zp.y - 14.0 * sc, sc, sc, 0.0, f, a)
		if kind != "trap" and kind != "wall" and kind != "fire":
			var pulse := 0.85 + 0.15 * sin(t * 6.0)
			r.circle(zp, zr, Color(col.r, col.g, col.b, 0.5 * a * pulse), 3.0)
			if kind != "light" and kind != "ice" and kind != "crack":
				r.circle(zp, zr * 0.65, Color(col.r, col.g, col.b, 0.22 * a), 2.0)
	# 화염구가 남긴 불길도 진짜 불처럼
	for pa in sk.patches:
		draw_flame(r, pa["pos"], float(pa["r"]), float(pa.get("seed", 0.0)), minf(1.0, float(pa["life"]) * 2.0) * 0.8)
	if whirl_t > 0.0:
		var sp: Skills.Spr = sk.spr["axe"]
		var wr: float = 58.0 * g.area * (1.4 if is_evo("whirl") else 1.0)
		if sp.ok():
			for k in 3:
				var ang := t * 14.0 + TAU * k / 3.0
				var p: Vector2 = pp + Vector2.from_angle(ang) * wr - Vector2(0, 10)
				sk._air(sp, p.x, p.y, 1.2, 1.2, ang + PI / 2.0 if not sp.spin else t * 20.0, sp.fi(t, 16.0))
		r.circle(pp, wr * 1.64, Color(1.0, 0.85, 0.6, 0.35), 2.0)
	# (방패 돌진 방향 점선은 2026-12-13에 뺐다: 방향이 바뀔 때마다 보여 뜻을 알기 어렵다. 방향은 기술 버튼을 끌어 조준한다)
	if guard_t > 0.0:
		var gc := RAGE if id == "warrior" else Color(0.85, 0.9, 1.0)
		r.circle(pp - Vector2(0, 6), 26.0 + 2.0 * sin(t * 10.0), Color(gc.r, gc.g, gc.b, 0.7), 2.0)
	var bs: Skills.Spr = sk.spr["orb_shock"]
	if bs.ok():
		for b in balls:
			var p: Vector2 = b["pos"]
			var s := 2.0 + 0.2 * sin(t * 18.0)
			sk._air(bs, p.x, p.y, s, s, 0.0, bs.fi(t, 14.0))
	# 투사체
	for s in shots:
		var key: String = {"missile": "sx_missile", "bone": "sx_bonevolley", "bigarrow": "sx_bigarrow", "hammer": "sx_hammerthrow", "soul": "soul", "wave": "fx_slash_wave"}.get(s["kind"], "")
		var sp := sprite(key)
		if not sp.ok():
			continue
		var v: Vector2 = s["vel"]
		var sc := 1.0
		if s["kind"] == "bigarrow":
			sc = float(s["r"]) / 34.0
		elif s["kind"] == "wave":
			sc = 0.5 * float(s["r"]) / 26.0
		var rot := v.angle() if s["kind"] != "hammer" else t * 18.0
		sk._air(sp, s["pos"].x, s["pos"].y, sc, sc, rot, sp.fi(t, 14.0))
	# 소환수 (내 것 표시: 발밑 고리, 머리 위 표식, 주인과 잇는 실. 미끼는 표시하지 않는다)
	var nt := 0
	var oc: Color = Data.CLASS_CRIT.get(g.char_id, {}).get("col", Skills.OWN_ELF)
	for a in pets:
		if String(a["kind"]) != "decoy":
			if not a.has("ph"):
				a["ph"] = randf() * 6.0
			nt = sk.own_mark(a["pos"], float(a.get("sc", 1.0)), Skills.OWN_ELF if g.char_id == "elf" else oc, float(a["ph"]), nt, minf(1.0, float(a["life"]) * 2.0))
	for a in pets:
		var kind: String = a["kind"]
		var al := minf(1.0, float(a["life"]) * 2.0)
		var p: Vector2 = a["pos"]
		var fl: float = a.get("face", 1.0)
		match kind:
			"wolfking", "wolf":
				var sp: Skills.Spr = sk.spr["wolf"]
				if sp.ok():
					var sc: float = a["sc"]
					sk._air(sp, p.x, p.y - 10.0 * sc, sc * fl, sc, 0.0, sp.fi(t + p.x * 0.01, 10.0), al)
				if kind == "wolfking":
					r.circle(p, 30.0, Color(0.8, 0.9, 1.0, 0.4 * al), 2.0)
			"tree":
				var sp := sprite("sx_grove")
				if sp.ok():
					var sc: float = float(a["sc"]) * 0.8
					sk._air(sp, p.x, p.y - 20.0 * sc, sc * fl, sc, 0.0, mini(sp.uvs.size() - 1, 2 + int(t * 4.0) % 3), al)
			"ghost":
				var sp := sprite("ghost")
				if sp.ok():
					sk._air(sp, p.x, p.y - 12.0, fl, 1.0, 0.0, sp.fi(t, 12.0), al)
			"decoy":
				var sp := sprite(g.hero_base + "_idle")
				if sp.ok():
					sp.tint = Color(0.7, 0.5, 1.0, 0.55)
					sk._air(sp, p.x, p.y - 20.0, fl, 1.0, 0.0, sp.fi(t, 6.0), al)
				r.circle(p, 26.0, Color(ARCANE.r, ARCANE.g, ARCANE.b, 0.4 * al), 2.0)
	# 오라: 켜진 버프 하나 + 회복
	var aura := ""
	for b in buffs:
		if AURA_OF.has(b):
			aura = AURA_OF[b]
			break
	if aura == "" and guard_t > 0.0:
		aura = "au_rage" if id == "warrior" else "au_shield"
	if aura != "":
		var sp := sprite(aura)
		if sp.ok():
			sk._air(sp, pp.x, pp.y - 18.0, AURA_SC, AURA_SC, 0.0, sp.fi(t, 10.0), 0.8)
	# 분노 폭발 뒤 분노 최대(classes.fury_t, 8초): 붉은 광전사 오라 + 발밑 고동 고리(2026-12-16 사용자 요청), 끝 1초는 옅어짐
	var fury: float = g.cls.fury_t
	if fury > 0.0:
		var fa := minf(1.0, fury)
		var fsp := sprite("au_berserk")
		if fsp.ok():
			var fsc := AURA_SC * 1.15
			sk._air(fsp, pp.x, pp.y - 20.0, fsc, fsc, 0.0, fsp.fi(t, 12.0), 0.9 * fa)
		var pulse := 0.5 + 0.5 * sin(t * 9.0)
		r.ellipse(pp + Vector2(0, 2), 26.0 + 4.0 * pulse, 10.0 + 1.5 * pulse, Color(1.0, 0.25, 0.15, (0.45 + 0.3 * pulse) * fa), 2.5)
	if heal_fx_t > 0.0:
		var sp := sprite("au_heal")
		if sp.ok():
			sk._air(sp, pp.x, pp.y - 18.0, AURA_SC, AURA_SC, 0.0, sp.fi(t, 10.0), minf(1.0, heal_fx_t * 2.0))
	if shield > 0.0:
		r.circle(pp - Vector2(0, 10), 30.0, Color(BLOOD.r, BLOOD.g, BLOOD.b, 0.6), 3.0)


# ---------- 자원이 가득 찼을 때 ----------
func _update_full(dt: float) -> void:
	if res_kind == "":
		return
	var now := res >= res_max - 0.01
	if now != full:
		full = now
		if full:
			empowered = true
			var rd: Dictionary = Data.RESOURCES[res_kind]
			g.toast(TranslationServer.translate("%s 가득! %s\n다음 기술 무료, 위력 +30%%") % [TranslationServer.translate(rd["name"]), TranslationServer.translate(rd["full"])], rd["color"])
			g.fx_play(true, [["fx_evolve", 0.7], ["fx_hit_ring", 1.8, rd["color"]]], g.ppos - Vector2(0, 30), 45.0)
			g.sfx.skill("full_" + res_kind, "levelup", -3.0, 500)
		if res_kind == "stamina":
			g._apply_cls_mods()
	if not full:
		return
	full_t -= dt
	match res_kind:
		"fury":
			if full_t <= 0.0:
				full_t = 1.5
				var r: float = 100.0 * g.area
				g.skills._aoe(g.ppos, r, 10.0 * g.might, 220.0)
				g.skills.rings.add(g.ppos, 20.0, r, 0.25, Color(1.0, 0.6, 0.25, 0.85), 4.0)
		"holy":
			g.php = minf(g.max_hp, g.php + g.max_hp * 0.015 * dt)
			if full_t <= 0.0:
				full_t = 1.0
				g.skills.rings.add(g.ppos, 30.0, 45.0, 0.5, Color(1.0, 0.92, 0.5, 0.6), 3.0)
		"mana", "soul":
			if full_t <= 0.0:
				full_t = 1.2 if res_kind == "mana" else 1.0
				var i: int = g.monsters.nearest(g.ppos.x, g.ppos.y, 380.0)
				if i >= 0:
					var p: Vector2 = g.monsters.pos[i]
					var d: Vector2 = (p - g.ppos).normalized()
					var col := Color(0.55, 0.7, 1.0) if res_kind == "mana" else Color(0.55, 1.0, 0.6)
					g.skills.rings.add_line(g.ppos - Vector2(0, 20), p, 0.18, col, 3.0)
					g.hit(i, (25.0 if res_kind == "mana" else 18.0) * g.might, d.x, d.y, 60.0)
					g.fx_play(true, [["fx_hit_ring", 0.9, col]], p, 30.0)
					if res_kind == "soul":
						g.php = minf(g.max_hp, g.php + 1.0)


func speed_full() -> float:
	return 1.15 if full and res_kind == "stamina" else 1.0
