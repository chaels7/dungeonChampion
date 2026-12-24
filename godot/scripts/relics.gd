class_name Relics
extends RefCounted
## 유물: 판 안에서만 쓰는 특수 아이템. 정의는 Data.RELICS(직업마다 3종).
## - 엘리트(Data.RELIC_ELITE 확률)와 보스가 유물을 떨어뜨린다. 주우면 그 직업의 유물 하나가 Lv1로 생기거나,
##   가진 유물이 한 단계 오른다(최대 Data.RELIC_MAX). 레벨은 1부터 센다.
## - 유물은 직업 성격에 맞춰 움직이는 방식(mode)이 모두 다르다. 몸 주위를 도는 것은 전사의 회전 검(orbit) 하나뿐이다.
##   orbit 회전 / boomerang 던지고 돌아옴 / smash 앞쪽 내려찍기 / lob 포물선 폭발 / turret 머리 위에 떠서 유도탄 /
##   wander 적에게 흘러가며 감전 / trail 이동 경로에 잎날 / seed 씨앗이 터져 묶음 / hawk 가장 센 적에게 급강하 /
##   strike 하늘에서 망치 / guard 앞쪽 방패가 탄환을 막음 / nova 치유 파동 / seeker 해골이 쫓아가 물어뜯음 /
##   soul 처치한 자리에서 영혼 불꽃 / spikes 적 발밑에서 뼈 가시
## - 투사체와 폭발은 수십 개 이하라 배열(Dictionary)로 둔다. 몬스터 판정은 공간 해시(query).
## - 같은 적을 여러 번 긁는 판정(회전, 부메랑, 장판, 방패)은 m.orbit_hit으로 0.25초에 한 번만 맞는다.
## - 그림은 skills.SPRITES의 relic_<종류>(정식 → 임시 순서). 그리기는 skills.render가 draw(sk)를 부른다.

const GAP := 0.25
const PICK_R := 44.0
const DROP_CAP := 12
const SHOT_CAP := 60
const ZONE_CAP := 40

var g
## 종류 -> 레벨(1~RELIC_MAX). 얻은 순서를 지키려고 order에 따로 담는다.
var lv := {}
var order: Array[String] = []
var angle := {}
## 종류 -> 다음 발동까지 남은 시간
var timer := {}
## 바닥에 떨어진 유물 위치
var drops: Array[Vector2] = []
var t := 0.0
## 회복 효과의 초당 상한을 지키려고 쌓는 값
var heal_budget := 0.0
## 투사체: {k, p, v, life, mode, ...}
var shots: Array[Dictionary] = []
## 예고 후 터지는 것: {k, p, t, t0, r, dmg}
var blasts: Array[Dictionary] = []
## 장판(잎날, 번개 구체): {k, p, v, life, r, tick, dmg}
var zones: Array[Dictionary] = []
## 물어뜯는 해골: {p, v, cd}
var skulls: Array[Dictionary] = []
## 서리 결정 발사 순서
var turret_i := 0


func _init(game) -> void:
	g = game


## 이번 판에 주운 유물 수 (일일 임무)
var picks := 0


func reset() -> void:
	picks = 0
	lv.clear()
	order.clear()
	angle.clear()
	timer.clear()
	drops.clear()
	shots.clear()
	blasts.clear()
	zones.clear()
	skulls.clear()
	t = 0.0
	heal_budget = 0.0


func level(kind: String) -> int:
	return int(lv.get(kind, 0))


## 바닥에 유물을 떨어뜨린다
func drop(p: Vector2) -> void:
	if drops.size() >= DROP_CAP:
		grant_random()
		return
	drops.append(p)
	g.skills.rings.add(p, 8.0, 50.0, 0.5, Color(1.0, 0.85, 0.4), 4.0)


## 유물을 하나 얻는다: 직업 유물 중 아직 없는 것과 최대가 아닌 것 중에서 고른다.
## 이미 가진 유물이 있으면 60%는 가진 것을 올린다(한 판에 여러 종류가 너무 빨리 모이지 않게).
func grant_random() -> String:
	var pool: Array[String] = Data.relics_for(g.char_id)
	if pool.is_empty():
		return ""
	var owned_up: Array[String] = []
	var fresh: Array[String] = []
	for k in pool:
		var l := level(k)
		if l == 0:
			fresh.append(k)
		elif l < Data.RELIC_MAX:
			owned_up.append(k)
	var pick := ""
	if not owned_up.is_empty() and (fresh.is_empty() or randf() < 0.6):
		pick = owned_up[randi() % owned_up.size()]
	elif not fresh.is_empty():
		pick = fresh[randi() % fresh.size()]
	if pick == "":
		# 모두 최대: 체력 회복으로 바꾼다
		g.php = minf(g.max_hp, g.php + g.max_hp * 0.3)
		g._heal_fx()
		return ""
	give(pick)
	return pick


func give(kind: String) -> void:
	Meta.seen("r", kind)
	if level(kind) == 0:
		order.append(kind)
		angle[kind] = randf() * TAU
		timer[kind] = 0.5
	lv[kind] = mini(Data.RELIC_MAX, level(kind) + 1)
	if _mode(kind) == "seeker":
		_sync_skulls(kind)
	var d: Dictionary = Data.RELICS[kind]
	var nm: String = TranslationServer.translate(d["name"])
	if level(kind) == 1:
		g.toast(TranslationServer.translate("유물 획득: %s Lv1\n%s") % [nm, TranslationServer.translate(d["desc"])], d["color"])
	else:
		g.toast(TranslationServer.translate("유물 강화: %s Lv%d") % [nm, level(kind)], d["color"])
	g.loadout_dirty = true
	g.sfx.evolve()
	g.fx_over.play("fx_evolve", g.ppos - Vector2(0, 14), 60.0, 1.4, 0.0, 1.0, d["color"], 0.0, 0.0, 1, 1.0, true)


# ---------- 수치 ----------
func _mode(kind: String) -> String:
	return String(Data.RELICS[kind]["mode"])


func count(kind: String) -> int:
	var d: Dictionary = Data.RELICS[kind]
	return int(d["n"]) + mini(3, (level(kind) - 1) / 2)


func damage(kind: String) -> float:
	var d: Dictionary = Data.RELICS[kind]
	return float(d["dmg"]) * (1.0 + 0.35 * (level(kind) - 1)) * g.might


## 효과 반지름(폭발, 판정)
func size(kind: String) -> float:
	var d: Dictionary = Data.RELICS[kind]
	return float(d["size"]) * (1.0 + 0.04 * (level(kind) - 1)) * g.area


## 거리(회전 반지름, 사거리)
func radius(kind: String) -> float:
	var d: Dictionary = Data.RELICS[kind]
	return float(d["r"]) * (1.0 + 0.03 * (level(kind) - 1)) * g.area


func cooldown(kind: String) -> float:
	var d: Dictionary = Data.RELICS[kind]
	return float(d.get("cd", 1.0)) * maxf(0.55, 1.0 - 0.05 * (level(kind) - 1)) * g.cdr


## 수호의 방패: 방패 하나마다 받는 피해 -3% (main._damage_player가 곱한다)
func taken_mult() -> float:
	return 1.0 - 0.03 * count("holy_shield") if level("holy_shield") > 0 else 1.0


# ---------- 갱신 ----------
func update(dt: float) -> void:
	t += dt
	heal_budget = minf(3.0, heal_budget + dt * 3.0)
	_pickup()
	if order.is_empty():
		return
	for kind in order:
		var mode := _mode(kind)
		match mode:
			"orbit":
				_update_orbit(kind, dt)
				continue
			"guard":
				_update_guard(kind)
				continue
			"seeker", "soul":
				continue
			"trail":
				# 움직일 때만 잎날을 흘린다
				if g._move_input().length() < 0.2:
					continue
		timer[kind] = float(timer[kind]) - dt
		if float(timer[kind]) > 0.0:
			continue
		timer[kind] = cooldown(kind) if _fire(kind, mode) else 0.3
	_update_shots(dt)
	_update_blasts(dt)
	_update_zones(dt)
	if not skulls.is_empty():
		_update_skulls(dt)


## 처치 때 (main._on_death): 영혼 불꽃
func on_kill(p: Vector2) -> void:
	var l := level("soul_flame")
	if l == 0 or shots.size() >= SHOT_CAP:
		return
	if randf() > 0.2 + 0.04 * l:
		return
	shots.append({"k": "soul_flame", "p": p - Vector2(0, 10), "v": Vector2(0, -120), "life": 3.0, "mode": "homing", "spd": 300.0, "ti": -1, "tu": -1})


## 쿨타임마다 한 번 발동. 쏠 대상이 없으면 false
func _fire(kind: String, mode: String) -> bool:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var rng := radius(kind)
	var n := count(kind)
	match mode:
		"boomerang":
			var j := m.nearest(pp.x, pp.y, rng)
			if j < 0:
				return false
			var base := (m.pos[j] - pp).angle()
			for b in n:
				var a := base + (b - (n - 1) * 0.5) * 0.45
				shots.append({"k": kind, "p": pp, "v": Vector2.from_angle(a) * 520.0, "life": 1.6, "mode": "boomerang", "t": 0.0})
			g.sfx.play("heavy", -8.0)
		"smash":
			var dir: Vector2 = g.actives._dir()
			var c := pp + dir * rng
			if m.query(c.x, c.y, size(kind) + 30.0) == 0:
				var j := m.nearest(pp.x, pp.y, rng + 60.0)
				if j < 0:
					return false
				c = pp + (m.pos[j] - pp).normalized() * rng
			for b in n:
				var q := c + (Vector2.ZERO if b == 0 else Vector2.from_angle(randf() * TAU) * size(kind) * 0.9)
				blasts.append({"k": kind, "p": q, "t": 0.25 + 0.15 * b, "t0": 0.25 + 0.15 * b, "r": size(kind), "dmg": damage(kind)})
		"lob":
			var hits := 0
			for b in n:
				var j := _random_target(pp, rng)
				if j < 0:
					break
				blasts.append({"k": kind, "p": m.pos[j], "t": 0.55, "t0": 0.55, "r": size(kind), "dmg": damage(kind), "from": pp})
				hits += 1
			if hits == 0:
				return false
			g.sfx.play("fire", -8.0)
		"turret":
			var j := m.nearest(pp.x, pp.y, rng)
			if j < 0 or shots.size() >= SHOT_CAP:
				return false
			var o := _turret_pos(kind, turret_i % n)
			turret_i += 1
			shots.append({"k": kind, "p": o, "v": (m.pos[j] - o).normalized() * 420.0, "life": 1.2, "mode": "homing", "spd": 420.0, "ti": j, "tu": m.uid[j]})
			g.sfx.play("ice", -12.0)
		"wander":
			var j := m.nearest(pp.x, pp.y, rng)
			if j < 0:
				return false
			for b in n:
				if zones.size() >= ZONE_CAP:
					break
				var v := (m.pos[j] - pp).normalized().rotated((b - (n - 1) * 0.5) * 0.6) * 90.0
				zones.append({"k": kind, "p": pp, "v": v, "life": 3.5, "r": size(kind), "tick": 0.0, "dmg": damage(kind)})
			g.sfx.play("zap", -10.0)
		"trail":
			for b in n:
				if zones.size() >= ZONE_CAP:
					break
				var off := Vector2(randf() - 0.5, randf() - 0.5) * 30.0
				zones.append({"k": kind, "p": pp + off, "v": Vector2.ZERO, "life": 1.6, "r": size(kind), "tick": 0.0, "dmg": damage(kind)})
		"seed":
			var hits := 0
			for b in n:
				var j := _random_target(pp, rng)
				if j < 0:
					break
				blasts.append({"k": kind, "p": m.pos[j], "t": 0.7, "t0": 0.7, "r": size(kind), "dmg": damage(kind)})
				hits += 1
			if hits == 0:
				return false
		"hawk":
			for b in n:
				var j := _strongest(pp, rng, b)
				if j < 0 or shots.size() >= SHOT_CAP:
					return b > 0
				var start := pp + Vector2(randf_range(-60.0, 60.0), -160.0)
				shots.append({"k": kind, "p": start, "v": Vector2(0, 200), "life": 1.6, "mode": "homing", "spd": 620.0, "ti": j, "tu": m.uid[j]})
			g.sfx.play("wind", -8.0)
		"strike":
			var c: Vector2 = g.actives._cluster(rng)
			if c == Vector2.INF:
				return false
			for b in n:
				var p := c if b == 0 else c + Vector2.from_angle(randf() * TAU) * size(kind) * 1.1
				blasts.append({"k": kind, "p": p, "t": 0.55 + 0.12 * b, "t0": 0.55 + 0.12 * b, "r": size(kind), "dmg": damage(kind)})
		"nova":
			var r := size(kind)
			g.skills._aoe(pp, r, damage(kind), 320.0)
			g.skills.rings.add(pp, 20.0, r, 0.4, Color(1.0, 0.85, 0.4, 0.9), 5.0)
			g.skills.rings.add(pp, 10.0, r * 0.7, 0.5, Color(1.0, 1.0, 0.85, 0.7), 3.0, 0.08)
			g.php = minf(g.max_hp, g.php + 1.5 + 0.5 * level(kind))
			g.fx_play(true, [["fx_heal", 1.0], ["fx_hit_ring", 2.0, Color(1.0, 0.85, 0.4)]], pp - Vector2(0, 20), 70.0)
			g.sfx.play("holy", -8.0)
		"spikes":
			var hits := 0
			for b in n:
				var j := _random_target(pp, rng)
				if j < 0:
					break
				blasts.append({"k": kind, "p": m.pos[j], "t": 0.35 + 0.08 * b, "t0": 0.35 + 0.08 * b, "r": size(kind), "dmg": damage(kind)})
				hits += 1
			if hits == 0:
				return false
	return true


func _random_target(pp: Vector2, r: float) -> int:
	var m: Monsters = g.monsters
	var cnt := m.query(pp.x, pp.y, r)
	if cnt == 0:
		return -1
	for tries in 4:
		var i := m.qbuf[randi() % cnt]
		if m.hp[i] > 0.0 and (m.pos[i] - pp).length_squared() < r * r:
			return i
	return -1


## 보스 > 정예 > 체력 높은 적. skip번째로 센 적(여러 마리일 때 겹치지 않게)
func _strongest(pp: Vector2, r: float, skip: int) -> int:
	var m: Monsters = g.monsters
	var cnt := m.query(pp.x, pp.y, r)
	var best: Array = []
	for k in mini(cnt, 60):
		var i := m.qbuf[k]
		if m.hp[i] <= 0.0:
			continue
		var score := m.hp[i] + (1e6 if Data.is_boss(m.type[i]) else 0.0) + (1e4 if m.elite[i] == 1 else 0.0)
		best.append([score, i])
	if best.size() <= skip:
		return -1
	best.sort_custom(func(a, b): return a[0] > b[0])
	return int(best[skip][1])


func _turret_pos(kind: String, b: int) -> Vector2:
	var n := count(kind)
	var a := -PI / 2.0 + (b - (n - 1) * 0.5) * 0.7
	return g.ppos + Vector2(cos(a) * 34.0, sin(a) * 20.0 - 30.0) + Vector2(0, sin(t * 3.0 + b) * 3.0)


# ---------- 회전 (전사 회전 검) ----------
func _update_orbit(kind: String, dt: float) -> void:
	var d: Dictionary = Data.RELICS[kind]
	var pp: Vector2 = g.ppos
	var l := level(kind)
	angle[kind] = float(angle[kind]) + dt * float(d["spd"]) * (1.0 + 0.05 * l)
	var n := count(kind)
	var r := radius(kind)
	var dmg := damage(kind)
	var hr := size(kind)
	for b in n:
		var a: float = float(angle[kind]) + b * TAU / n
		_sweep(kind, pp + Vector2(cos(a), sin(a)) * r, hr, dmg, pp, 260.0)


## 한 점 둘레의 적을 때린다(같은 적은 GAP마다 한 번). 효과는 _apply.
func _sweep(kind: String, c: Vector2, hr: float, dmg: float, from: Vector2, kb: float) -> int:
	var m: Monsters = g.monsters
	var cnt := m.query(c.x, c.y, hr)
	if cnt == 0:
		return 0
	# 효과(연쇄 등)가 query 버퍼를 덮어쓰므로 먼저 복사한다
	var lst := PackedInt32Array()
	lst.resize(cnt)
	for k in cnt:
		lst[k] = m.qbuf[k]
	var hit_n := 0
	for i in lst:
		if i >= m.n or m.hp[i] <= 0.0 or g.time - m.orbit_hit[i] < GAP:
			continue
		m.orbit_hit[i] = g.time
		var dv := m.pos[i] - from
		_apply(i, kind, dmg, dv / maxf(dv.length(), 1.0), kb)
		hit_n += 1
	return hit_n


## 적 하나에 유물 피해 + 종류별 효과
func _apply(i: int, kind: String, dmg: float, dir: Vector2, kb: float) -> void:
	var m: Monsters = g.monsters
	var l := level(kind)
	var boss := Data.is_boss(m.type[i])
	match kind:
		"flail":
			if not boss:
				m.slow(i, 0.0, 0.8)
		"thorn_seed":
			if not boss:
				m.slow(i, 0.0, 0.9 + 0.05 * l)
		"frost_shard":
			m.slow(i, 0.5, 1.4)
		"bone_blade":
			m.slow(i, 0.5, 1.5)
		"hawk_feather":
			if randf() < 0.3:
				dmg *= 2.0
	g.hit(i, dmg, dir.x, dir.y, kb)
	match kind:
		"fire_orb":
			g.cls.elem_hit(i, ClassSys.FIRE)
		"frost_shard":
			g.cls.elem_hit(i, ClassSys.ICE)
		"spark_orb":
			g.cls.elem_hit(i, ClassSys.SHOCK)
		"soul_flame":
			_heal(0.4 + 0.08 * l)
		"skull":
			_heal(0.15 + 0.03 * l)


# ---------- 투사체 ----------
func _update_shots(dt: float) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var i := 0
	while i < shots.size():
		var s: Dictionary = shots[i]
		var kind: String = s["k"]
		s["life"] = float(s["life"]) - dt
		var dead := float(s["life"]) <= 0.0
		var p: Vector2 = s["p"]
		if s["mode"] == "boomerang":
			# 나가다가 감속해 돌아온다. 경로의 적을 모두 벤다.
			s["t"] = float(s["t"]) + dt
			var v: Vector2 = s["v"]
			if float(s["t"]) > 0.45:
				var back := pp - p
				v = v.lerp(back.normalized() * 640.0, minf(1.0, dt * 6.0))
				if back.length() < 26.0:
					dead = true
			s["v"] = v
			p += v * dt
			_sweep(kind, p, size(kind), damage(kind), p - v.normalized() * 30.0, 500.0)
		else:
			# 유도: 목표(인덱스 + uid로 확인)가 없어지면 가까운 적으로 바꾼다
			var tj: int = s["ti"]
			if tj < 0 or tj >= m.n or m.uid[tj] != int(s["tu"]) or m.hp[tj] <= 0.0:
				tj = m.nearest(p.x, p.y, 320.0)
				s["ti"] = tj
				s["tu"] = m.uid[tj] if tj >= 0 else -1
			var v: Vector2 = s["v"]
			if tj >= 0:
				var want := (m.pos[tj] - Vector2(0, 10) - p).normalized() * float(s["spd"])
				v = v.lerp(want, minf(1.0, dt * 8.0))
			s["v"] = v
			p += v * dt
			var cnt := m.query(p.x, p.y, size(kind))
			for k in cnt:
				var j := m.qbuf[k]
				if m.hp[j] > 0.0:
					_apply(j, kind, damage(kind), v.normalized(), 160.0)
					_shot_hit_fx(kind, p)
					dead = true
					break
		s["p"] = p
		if dead:
			shots.remove_at(i)
			continue
		i += 1


func _shot_hit_fx(kind: String, p: Vector2) -> void:
	var col: Color = Data.RELICS[kind]["color"]
	g.fx_play(true, [["fx_hit_ring", 1.0, col]], p, 34.0)
	if kind == "hawk_feather":
		g.fx_play(true, [["fx_hit_crit", 1.0]], p, 50.0)
# ---------- 예고 후 터지는 것 ----------
func _update_blasts(dt: float) -> void:
	var i := 0
	while i < blasts.size():
		var b: Dictionary = blasts[i]
		b["t"] = float(b["t"]) - dt
		if float(b["t"]) > 0.0:
			i += 1
			continue
		_explode(b)
		blasts.remove_at(i)


func _explode(b: Dictionary) -> void:
	var kind: String = b["k"]
	var p: Vector2 = b["p"]
	var r: float = b["r"]
	var dmg: float = b["dmg"]
	var col: Color = Data.RELICS[kind]["color"]
	var m: Monsters = g.monsters
	var cnt := m.query(p.x, p.y, r)
	var lst := PackedInt32Array()
	lst.resize(cnt)
	for k in cnt:
		lst[k] = m.qbuf[k]
	var kb := 300.0
	match kind:
		"flail":
			kb = 520.0
		"light_hammer":
			kb = 650.0
		"thorn_seed", "bone_blade":
			kb = 60.0
	for j in lst:
		if j < m.n and m.hp[j] > 0.0:
			var dv := m.pos[j] - p
			_apply(j, kind, dmg, dv / maxf(dv.length(), 1.0), kb)
	g.skills.rings.add(p, r * 0.3, r, 0.3, col, 4.0)
	match kind:
		"flail":
			g.fx_play(false, [["fx_ground_crack", 1.0], ["fx_dust", 1.6]], p, r * 1.2)
			g.sfx.play("slam", -6.0)
		"fire_orb":
			g.fx_play(true, [["fx_death_fire", 1.3]], p, r * 1.2)
			g.sfx.play("explode", -8.0)
		"thorn_seed":
			g.fx_play(false, [["fx_trap_snap", 1.0], ["fx_summon_rune", 1.0, col]], p, r * 1.4)
		"light_hammer":
			g.fx_play(true, [["fx_hammer_burst", 1.0], ["fx_hit_ring", 2.2, col]], p, r * 1.4)
			g.sfx.play("holy", -6.0)
		"bone_blade":
			g.fx_play(true, [["fx_bone_hit", 1.0], ["fx_death_bone", 1.0]], p, r * 1.6)
			g.sfx.play("dark", -10.0)


# ---------- 장판 (잎날, 번개 구체) ----------
func _update_zones(dt: float) -> void:
	var m: Monsters = g.monsters
	var i := 0
	while i < zones.size():
		var z: Dictionary = zones[i]
		z["life"] = float(z["life"]) - dt
		if float(z["life"]) <= 0.0:
			zones.remove_at(i)
			continue
		var p: Vector2 = z["p"]
		var kind: String = z["k"]
		if kind == "spark_orb":
			# 가까운 적 쪽으로 천천히 흘러가며 0.3초마다 둘레의 적 셋을 감전시킨다
			var j := m.nearest(p.x, p.y, 220.0)
			var v: Vector2 = z["v"]
			if j >= 0:
				v = v.lerp((m.pos[j] - p).normalized() * 110.0, minf(1.0, dt * 2.0))
			z["v"] = v
			p += v * dt
			z["p"] = p
			z["tick"] = float(z["tick"]) - dt
			if float(z["tick"]) <= 0.0:
				z["tick"] = 0.3
				var cnt := m.query(p.x, p.y, float(z["r"]))
				var lst := PackedInt32Array()
				for k in mini(cnt, 3):
					lst.append(m.qbuf[k])
				for jj in lst:
					if jj < m.n and m.hp[jj] > 0.0:
						g.skills.rings.add_line(p - Vector2(0, 8), m.pos[jj] - Vector2(0, 8), 0.12, Color(1.0, 0.92, 0.4), 2.5)
						_apply(jj, kind, float(z["dmg"]), (m.pos[jj] - p).normalized(), 40.0)
		else:
			_sweep(kind, p, float(z["r"]), float(z["dmg"]), p, 120.0)
		i += 1


# ---------- 앞쪽 방패 (성전사) ----------
func _shield_pos(kind: String, b: int) -> Vector2:
	var n := count(kind)
	var dir: Vector2 = g.actives._dir()
	var a := dir.angle() + (b - (n - 1) * 0.5) * 0.75
	return g.ppos + Vector2.from_angle(a) * 46.0 - Vector2(0, 10)


func _update_guard(kind: String) -> void:
	var es: EnemyShots = g.eshots
	var n := count(kind)
	var hr := size(kind)
	var dmg := damage(kind)
	for b in n:
		var sp := _shield_pos(kind, b)
		_sweep(kind, sp, hr, dmg, g.ppos, 420.0)
		# 닿은 적 탄환을 지운다
		var r2 := (hr + 8.0) * (hr + 8.0)
		for k in es.n:
			if es.life[k] > 0.0 and (es.pos[k] - sp).length_squared() < r2:
				es.life[k] = 0.0
				g.fx_play(true, [["fx_guard", 0.7], ["fx_hit_ring", 0.9, Color(1.0, 0.95, 0.75)]], sp, 30.0)


# ---------- 물어뜯는 해골 (네크로맨서) ----------
func _sync_skulls(kind: String) -> void:
	while skulls.size() < count(kind):
		skulls.append({"p": g.ppos + Vector2.from_angle(randf() * TAU) * 40.0, "v": Vector2.ZERO, "cd": 0.0})


func _update_skulls(dt: float) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var dmg := damage("skull")
	var hr := size("skull")
	for s in skulls:
		var p: Vector2 = s["p"]
		s["cd"] = float(s["cd"]) - dt
		var tgt := pp + Vector2(0, -40)
		var j := m.nearest(p.x, p.y, 260.0)
		if j >= 0 and (m.pos[j] - pp).length() < 320.0:
			tgt = m.pos[j] - Vector2(0, 10)
		else:
			j = -1
		var v: Vector2 = s["v"]
		v = v.lerp((tgt - p).normalized() * 280.0, minf(1.0, dt * 5.0))
		p += v * dt
		s["v"] = v
		s["p"] = p
		if float(s["cd"]) <= 0.0 and j >= 0 and (tgt - p).length() < hr + 10.0:
			s["cd"] = 0.55
			_apply(j, "skull", dmg, v.normalized(), 120.0)
			g.fx_play(true, [["fx_hit_crit", 0.8]], p, 40.0)
			s["v"] = -v * 0.6


func _heal(v: float) -> void:
	var a := minf(v, heal_budget)
	if a <= 0.0:
		return
	heal_budget -= a
	g.php = minf(g.max_hp, g.php + a)


func _pickup() -> void:
	var i := 0
	while i < drops.size():
		if (drops[i] - g.ppos).length_squared() < PICK_R * PICK_R:
			drops.remove_at(i)
			picks += 1
			grant_random()
			continue
		i += 1


# ---------- 그리기 (skills.render가 부른다) ----------
func draw(sk) -> void:
	var r: Skills.RingNode = sk.rings
	# 바닥에 떨어진 유물: 빛나는 고리 + 아이콘
	var ps: Skills.Spr = sk.spr["relic_pick"]
	for p in drops:
		var pulse := 1.0 + 0.15 * sin(t * 6.0)
		r.circle(p, 26.0 * pulse, Color(1.0, 0.85, 0.4, 0.7), 3.0)
		r.circle(p, 16.0, Color(1.0, 1.0, 1.0, 0.4), 2.0)
		if ps.ok():
			sk._air(ps, p.x, p.y - 6.0 + sin(t * 3.0) * 3.0, 1.0, 1.0, 0.0, ps.fi(t, 8.0))
	if order.is_empty():
		return
	var pp: Vector2 = g.ppos
	for kind in order:
		var sp: Skills.Spr = sk.spr["relic_" + kind]
		var d: Dictionary = Data.RELICS[kind]
		var sc := 1.0 + 0.04 * (level(kind) - 1)
		match String(d["mode"]):
			"orbit":
				var n := count(kind)
				var rr := radius(kind)
				for b in n:
					var a: float = float(angle[kind]) + b * TAU / n
					_spr(sk, sp, pp + Vector2(cos(a), sin(a)) * rr - Vector2(0, 6), sc, a + PI / 2.0, d["color"])
			"turret":
				for b in count(kind):
					_spr(sk, sp, _turret_pos(kind, b), sc * 0.8, 0.0, d["color"])
			"guard":
				for b in count(kind):
					_spr(sk, sp, _shield_pos(kind, b), sc, 0.0, d["color"])
	for s in shots:
		var kind: String = s["k"]
		var v: Vector2 = s["v"]
		var rot := 0.0
		if s["mode"] == "boomerang":
			rot = t * 18.0
		elif kind == "frost_shard" or kind == "hawk_feather":
			rot = v.angle() + PI / 2.0
		_spr(sk, sk.spr["relic_" + kind], s["p"], 1.0, rot, Data.RELICS[kind]["color"])
	for b in blasts:
		var kind: String = b["k"]
		var sp: Skills.Spr = sk.spr["relic_" + kind]
		var p: Vector2 = b["p"]
		var f := 1.0 - float(b["t"]) / float(b["t0"])
		var col: Color = Data.RELICS[kind]["color"]
		# 예고 원
		r.circle(p, float(b["r"]) * (0.4 + 0.6 * f), Color(col.r, col.g, col.b, 0.35 + 0.4 * f), 2.0)
		match kind:
			"fire_orb":
				var from: Vector2 = b.get("from", p)
				_spr(sk, sp, from.lerp(p, f) - Vector2(0, sin(f * PI) * 120.0), 1.0, t * 6.0, col)
			"light_hammer":
				_spr(sk, sp, p - Vector2(0, 220.0 * (1.0 - f)), 1.4, 0.0, col)
			"thorn_seed":
				_spr(sk, sp, p - Vector2(0, 4), 0.8 + 0.4 * f, 0.0, col)
			"flail":
				_spr(sk, sp, pp.lerp(p, f) - Vector2(0, 30.0 * sin(f * PI)), 1.2, f * TAU, col)
			"bone_blade":
				if f > 0.6:
					_spr(sk, sp, p - Vector2(0, 10), 1.0, -PI / 2.0, col)
	for z in zones:
		var kind: String = z["k"]
		var sp: Skills.Spr = sk.spr["relic_" + kind]
		var p: Vector2 = z["p"]
		if kind == "spark_orb":
			r.circle(p, float(z["r"]), Color(1.0, 0.92, 0.4, 0.25), 2.0)
			_spr(sk, sp, p - Vector2(0, 8), 1.1, 0.0, Data.RELICS[kind]["color"])
		else:
			_spr(sk, sp, p, 0.8, t * 10.0 + p.x, Data.RELICS[kind]["color"], clampf(float(z["life"]) / 0.4, 0.0, 1.0))
	if not skulls.is_empty():
		var sp: Skills.Spr = sk.spr["relic_skull"]
		var sc := 1.0 + 0.04 * (level("skull") - 1)
		for s in skulls:
			_spr(sk, sp, s["p"], sc, 0.0, Data.RELICS["skull"]["color"])


func _spr(sk, sp: Skills.Spr, p: Vector2, sc: float, rot: float, col: Color, alpha: float = 1.0) -> void:
	if sp.ok():
		sk._air(sp, p.x, p.y, sc, sc, t * 16.0 if sp.spin else rot, sp.fi(t, 12.0), alpha)
	else:
		sk.rings.circle(p, 8.0, col, 3.0)
