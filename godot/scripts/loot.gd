class_name Loot
extends RefCounted
## 판 중에 줍는 소모 아이템: 회복 물약(모든 직업, 최대 체력 25%), 기술 물약(그 직업 자원: 마나·투기·신성력·기력·영혼), 궁극의 결정(궁극기 +1회).
## 개수가 적어서(많아야 수십 개) 배열로 둔다. 자석 반경(g.magnet, 꺼져 있으면 발밑) 안에 들어오면 끌려온다.
## 드롭 확률은 행운(g.luck)을 곱한다. 확률 표는 아래 상수.

const CAP := 40
const PICK_R := 26.0
## 기술 물약(마나 직업): 일반 처치 0.1%, 정예 15%, 보스 3개 (2026-12-24 게이지가 늘 넘쳐서 줄임. 전: 0.25%, 40%)
const POTION_NORMAL := 0.001
const POTION_ELITE := 0.15
## 궁극의 결정: 일반 처치 0.008%, 정예 3%, 보스 1개
const CRYSTAL_NORMAL := 0.00008
## 회복 물약: 일반 처치 0.3%, 정예 30%, 보스 3개. 체력이 절반 아래면 일반 처치 확률 2.5배
## (2026-12-13 너무 어렵다 → 0.5%, 50%. 2026-12-24 너무 쉽다: 1스테이지 한 판에 40~60개를 주워 체력이 안 깎였다 → 0.3%, 30%)
const HEAL_NORMAL := 0.003
const HEAL_ELITE := 0.3
const HEAL_LOW_K := 2.5
## 마나가 아닌 직업의 기술 물약: 일반 0.06%, 정예 10%
const RES_NORMAL := 0.0006
const RES_ELITE := 0.1
const CRYSTAL_ELITE := 0.03
## 정령의 부름(정령 하루 횟수 +1): 정예 4%, 보스 35%. 정령과 계약한 적이 있을 때만
const CALL_ELITE := 0.04
const CALL_BOSS := 0.35
## 골드(싸우는 중에 떨어진다, 주워야 판 골드에 더해진다): 일반 처치 2%로 동전(1~4G, 뒤 스테이지일수록 큼),
## 0.1%로 금화 주머니(10G + 스테이지 × 2), 정예는 동전 여러 개(15G + 스테이지 × 2), 보스는 동전이 쏟아진다. 행운을 곱한다.
const COIN_CAP := 60
## 상자에서 튄 동전은 이 시간 안에 줍지 않으면 사라진다(마지막 COIN_BLINK초는 깜빡임). 골드 모으기를 어렵게(사용자 요청).
const COIN_LIFE := 12.0
## 자석 아이템(줍으면 3초 동안 화면 전체를 끌어온다): 정예 3%, 상자 6%, 보스 반드시. 행운 적용
const MAG_ELITE := 0.03
const MAG_CHEST := 0.06
const COIN_BLINK := 3.0
## 기술서(직업 무기 배우기/레벨업)·부적(패시브 레벨업): 레벨업 카드 대신 이것으로 강해진다(2026-12-09).
## 정예는 반드시 하나, 보스는 둘. 일반 처치는 게이지: n번째 강화에 처치 UP_BASE × UP_GROW^n (행운이 높으면 빨리 찬다).
## 1스테이지(처치 3천)에서 약 20개, 처치가 아주 많아도 로그로 늘어 40개 남짓.
const UP_BASE := 18.0
const UP_GROW := 1.15
## 떨어지는 강화 중 기술서 비율 (나머지는 부적)
const TOME_SHARE := 0.25

var g
var items: Array = []  # {k, p, pull, sp, v(골드), pv(튀어 나가는 속도)}
var t := 0.0
var potions_got := 0
var crystals_got := 0
var heals_got := 0
## 지금까지 떨어진 강화 수, 일반 처치 게이지
var ups := 0
var up_acc := 0.0
## 아이콘 그림 캐시 (icon_<무기|패시브>)
var icon_spr := {}


func _init(game) -> void:
	g = game


func reset() -> void:
	items.clear()
	t = 0.0
	potions_got = 0
	crystals_got = 0
	heals_got = 0
	ups = 0
	up_acc = 0.0
	chests_opened = 0
	icon_spr.clear()


func drop(kind: String, p: Vector2, v: int = 0, pv: Vector2 = Vector2.ZERO, id: String = "") -> void:
	if items.size() >= CAP + (COIN_CAP if kind == "coin" or kind == "pouch" else 0):
		_take(kind, v, id)
		return
	var e := {"k": kind, "p": p, "pull": false, "sp": 0.0, "v": v, "pv": pv, "id": id}
	if kind == "coin" or kind == "pouch":
		e["life"] = COIN_LIFE
	items.append(e)


## 기술서 또는 부적 하나를 떨어뜨린다 (무엇인지는 떨어질 때 정하고, 주울 때 다시 확인한다)
func drop_upgrade(p: Vector2) -> void:
	var r: Dictionary = g._roll_upgrade()
	ups += 1
	if r.is_empty():
		drop("heal", p)
		return
	drop(r["kind"], p, 0, Vector2.from_angle(randf() * TAU) * 120.0, r["id"])


## 일반 처치 n번째 강화에 필요한 처치 수
static func up_need(n: int) -> float:
	return UP_BASE * pow(UP_GROW, n)


## 골드 total을 n개 동전으로 나눠 사방으로 튀긴다(큰 몫은 금화 주머니)
func coins(p: Vector2, total: int, n: int) -> void:
	n = maxi(1, mini(n, total))
	var left := total
	for k in n:
		var v := left / (n - k)
		left -= v
		var a := randf() * TAU
		drop("pouch" if v >= 10 else "coin", p, v, Vector2.from_angle(a) * randf_range(90.0, 260.0))


## 판이 승리로 끝날 때 바닥에 남은 골드를 모두 줍는다(보스 동전을 못 줍고 끝나지 않게)
func flush_coins() -> void:
	for e in items:
		if e["k"] == "coin" or e["k"] == "pouch":
			g.run_gold += int(e["v"])
	items = items.filter(func(e): return e["k"] != "coin" and e["k"] != "pouch")


## 처치할 때 main._on_death가 부른다
func on_kill(p: Vector2, elite: bool) -> void:
	var lm: float = Data.luck_mult(g.luck)
	if elite:
		drop_upgrade(p)
	else:
		up_acc += lm
		if up_acc >= up_need(ups):
			up_acc = 0.0
			drop_upgrade(p)
	var rk: String = g.actives.res_kind
	if rk != "":
		var pp: float = (POTION_ELITE if elite else POTION_NORMAL) if rk == "mana" else (RES_ELITE if elite else RES_NORMAL)
		if randf() < pp * lm:
			drop("potion", p + Vector2(randf() - 0.5, randf() - 0.5) * 30.0)
	var hp_ch := HEAL_ELITE if elite else HEAL_NORMAL * (HEAL_LOW_K if g.php < g.max_hp * 0.5 else 1.0)
	if randf() < hp_ch * lm:
		drop("heal", p + Vector2(randf() - 0.5, randf() - 0.5) * 30.0)
	if g.skills.ult != "" and randf() < (CRYSTAL_ELITE if elite else CRYSTAL_NORMAL) * lm:
		drop("crystal", p + Vector2(0, -20))
	if elite and randf() < MAG_ELITE * lm:
		drop("magnet", p + Vector2(-20, -10))
	if elite and _has_spirit() and randf() < CALL_ELITE * lm:
		drop("call", p + Vector2(20, -10))
	# 골드는 처치로 떨어지지 않는다. 상자를 열 때만 나온다(chest_gold).


func on_boss(p: Vector2) -> void:
	drop_upgrade(p + Vector2(-40, 40))
	drop_upgrade(p + Vector2(40, 40))
	if g.actives.res_kind != "":
		for k in (3 if g.actives.res_kind == "mana" else 2):
			drop("potion", p + Vector2(-50 + 50 * k, 60))
	for k in 3:
		drop("heal", p + Vector2(-60 + 60 * k, 100))
	if g.skills.ult != "":
		drop("crystal", p + Vector2(0, -50))
	drop("magnet", p + Vector2(-60, -40))
	if _has_spirit() and randf() < CALL_BOSS * Data.luck_mult(g.luck):
		drop("call", p + Vector2(60, -40))


func _has_spirit() -> bool:
	return Save.sel_spirit != "" or g.spirit_tired != ""


## 상자 골드: 등급과 스테이지가 높을수록 많다. 동전으로 튀어 나가 COIN_LIFE초 안에 주워야 한다.
static func chest_gold_amount(tier: int, st: int) -> int:
	match tier:
		1: return 5 + st / 2
		2: return 12 + st
		3: return 30 + 3 * st
	return 60 + 6 * st


## 한 판에서 연 상자 수. 상자 골드는 판 안에서 점점 줄어든다(n번째 × CHEST_DECAY/(CHEST_DECAY+n)).
## 뒤 스테이지는 처치가 수만이라 정예 상자가 수백 개 열려 한 판 골드가 8천을 넘었다.
const CHEST_DECAY := 25.0
var chests_opened := 0


## 이번 상자의 골드(줄어듦 적용, 연 수 +1). 동전으로 뿌리지 않는 경로(넘침, 승리 자동 열기)도 이것을 쓴다.
func chest_gold_value(tier: int) -> int:
	var v := float(chest_gold_amount(tier, g.stage)) * CHEST_DECAY / (CHEST_DECAY + chests_opened)
	chests_opened += 1
	return maxi(1, int(round(v)))


func chest_gold(p: Vector2, tier: int) -> void:
	var total := chest_gold_value(tier)
	coins(p, total, clampi(total / 4, 1, 2 + tier * 2))


func update(dt: float) -> void:
	t += dt
	var mr2: float = g.magnet * g.magnet
	var i := 0
	while i < items.size():
		var e: Dictionary = items[i]
		var d: Vector2 = g.ppos - e["p"]
		var d2 := d.length_squared()
		if e.has("life") and not e["pull"]:
			e["life"] = float(e["life"]) - dt
			if float(e["life"]) <= 0.0:
				items.remove_at(i)
				continue
		var pv: Vector2 = e.get("pv", Vector2.ZERO)
		if pv != Vector2.ZERO and not e["pull"]:
			# 동전이 튀어 나갔다가 멈춘다
			e["p"] = (e["p"] as Vector2) + pv * dt
			pv *= exp(-5.0 * dt)
			e["pv"] = Vector2.ZERO if pv.length_squared() < 25.0 else pv
		if not e["pull"] and d2 < mr2 and pv.length_squared() < 6400.0:
			e["pull"] = true
		if e["pull"]:
			e["sp"] = minf(800.0, float(e["sp"]) + 1800.0 * dt)
			e["p"] = (e["p"] as Vector2) + d / maxf(sqrt(d2), 0.001) * float(e["sp"]) * dt
		if d2 < PICK_R * PICK_R:
			items.remove_at(i)
			_take(e["k"], int(e.get("v", 0)), String(e.get("id", "")))
			continue
		i += 1


func _take(kind: String, v: int = 0, id: String = "") -> void:
	match kind:
		"tome", "charm":
			g._apply_upgrade(kind, id)
		"magnet":
			g.take_magnet()
		"coin", "pouch":
			# 골드는 판 골드에 더한다. 소리는 main._gold_sound가 판 골드가 늘 때 낸다
			g.run_gold += v
			if kind == "pouch":
				g.fx_over.play("fx_hit_spark", g.ppos - Vector2(0, 20), 40.0, 1.2, 0.0, 1.0, Color(1.0, 0.85, 0.3))
		"potion":
			potions_got += 1
			g.actives.drink(Data.POTION_MANA)
			g.sfx.play("magic", -8.0)
		"heal":
			heals_got += 1
			g.php = minf(g.max_hp, g.php + g.max_hp * Data.POTION_HEAL)
			g._heal_fx()
			g.sfx.play("magic", -6.0)
		"call":
			g.take_spirit_call()
		"crystal":
			crystals_got += 1
			g.skills.add_charge(1, "궁극의 결정! 궁극기 +1회")


func draw(sk) -> void:
	if items.is_empty():
		return
	var r: Skills.RingNode = sk.rings
	var sp_p: Skills.Spr = sk.spr["loot_potion"]
	var sp_c: Skills.Spr = sk.spr["loot_crystal"]
	var sp_h: Skills.Spr = sk.spr["loot_heal"]
	var sp_g: Skills.Spr = sk.spr["loot_coin"]
	var sp_b: Skills.Spr = sk.spr["loot_pouch"]
	var rcol: Color = Data.RESOURCES.get(g.actives.res_kind, Data.RESOURCES["mana"])["color"]
	for e in items:
		var p: Vector2 = e["p"]
		var bob := sin(t * 3.0 + p.x * 0.01) * 3.0
		if e.has("life") and float(e["life"]) < COIN_BLINK and int(float(e["life"]) * 8.0) % 2 == 0:
			continue
		if e["k"] == "coin":
			if sp_g.ok():
				sk._air(sp_g, p.x, p.y - 6.0 + bob * 0.6, 0.8, 1.0, 0.0, sp_g.fi(t + p.x * 0.003, 10.0))
			else:
				r.circle(p, 6.0, Color(1.0, 0.8, 0.25, 0.9), 3.0)
			continue
		if e["k"] == "tome" or e["k"] == "charm":
			var tome: bool = e["k"] == "tome"
			var gc := Color(0.6, 0.75, 1.0) if tome else Color(0.55, 1.0, 0.6)
			var pl := 1.0 + 0.15 * sin(t * 6.0 + p.x)
			r.circle(p, 20.0 * pl, Color(gc, 0.7), 3.0)
			r.circle(p, 12.0, Color(1.0, 1.0, 1.0, 0.35), 2.0)
			var key := "icon_" + String(e["id"])
			if not icon_spr.has(key):
				icon_spr[key] = sk._resolve([[key, 0.55], ["icon_chest", 0.55]])
			var s_: Skills.Spr = icon_spr[key]
			if s_.ok():
				sk._air(s_, p.x, p.y - 12.0 + bob, 1.0, 1.0, 0.0, 0)
			continue
		if e["k"] == "pouch":
			r.circle(p, 16.0, Color(1.0, 0.82, 0.3, 0.5 + 0.2 * sin(t * 6.0)), 2.0)
			if sp_b.ok():
				sk._air(sp_b, p.x, p.y - 10.0 + bob, 0.75, 1.0, 0.0, 0)
			continue
		if e["k"] == "potion":
			r.circle(p, 14.0, Color(rcol, 0.55), 2.0)
			if sp_p.ok():
				sk._air(sp_p, p.x, p.y - 8.0 + bob, 1.0, 1.0, 0.0, sp_p.fi(t, 6.0))
		elif e["k"] == "heal":
			r.circle(p, 15.0, Color(1.0, 0.35, 0.35, 0.6), 2.0)
			if sp_h.ok():
				sk._air(sp_h, p.x, p.y - 8.0 + bob, 1.0, 1.0, 0.0, sp_h.fi(t, 6.0))
		elif e["k"] == "call":
			# 정령의 부름: 청록 고리 두 겹 + 오라 아이콘
			var pc := 1.0 + 0.2 * sin(t * 5.0)
			r.circle(p, 20.0 * pc, Color(0.55, 1.0, 0.9, 0.75), 3.0)
			r.circle(p, 11.0, Color(1.0, 1.0, 1.0, 0.45), 2.0)
			if not icon_spr.has("call"):
				icon_spr["call"] = sk._resolve([["icon_aura", 0.55], ["icon_chest", 0.55]])
			var sc: Skills.Spr = icon_spr["call"]
			if sc.ok():
				sk._air(sc, p.x, p.y - 12.0 + bob, 1.0, 1.0, 0.0, 0)
		elif e["k"] == "magnet":
			# 자석: 파란 고리가 안쪽으로 조여 들고 자석 아이콘
			var mp := fmod(t * 1.6, 1.0)
			r.circle(p, 26.0 - 14.0 * mp, Color(0.5, 0.8, 1.0, 0.8 * (1.0 - mp)), 2.0)
			r.circle(p, 18.0, Color(0.5, 0.8, 1.0, 0.6), 3.0)
			if not icon_spr.has("magnet"):
				icon_spr["magnet"] = sk._resolve([["icon_magnet", 0.55], ["icon_chest", 0.55, Color(0.6, 0.85, 1.0)]])
			var sm: Skills.Spr = icon_spr["magnet"]
			if sm.ok():
				sk._air(sm, p.x, p.y - 12.0 + bob, 1.0, 1.0, 0.0, 0)
		else:
			var pulse := 1.0 + 0.2 * sin(t * 7.0)
			r.circle(p, 22.0 * pulse, Color(1.0, 0.75, 0.3, 0.75), 3.0)
			if sp_c.ok():
				sk._air(sp_c, p.x, p.y - 10.0 + bob, 1.0, 1.0, 0.0, sp_c.fi(t, 8.0))
