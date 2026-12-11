class_name WTech
extends RefCounted
## 무기 기술: 장착한 무기 아이템의 종류(Data.WTYPES)마다 저절로 나가는 기술. 정의(이름, 쿨타임, 설명)는 Data.WTECH.
## - 적이 가까이 있을 때 쿨타임마다 한 번 나간다. 무기 등급(g 1~6)이 높을수록 위력이 크고 쿨타임이 짧다.
## - 직업 성격에 맞춰 동작이 모두 다르다: 전사 근접 베기/찌르기, 마법사 원소 마법, 엘프 화살, 성전사 빛과 기절, 네크로맨서 흡수와 시체.
## - 그림은 따로 없이 fx_play(기존 이펙트 후보)와 선 고리(skills.rings)로 그린다. 지연 폭발만 작은 배열(pend)에 둔다.

const PEND_CAP := 24
const RANGE := 330.0

var g
var kind := ""
var grade := 1
var cd := 0.0
var cd_max := 1.0
## 지연 폭발: {t, p, r, dmg, kb, e, col}
var pend: Array[Dictionary] = []
## 회복의 초당 상한
var heal_budget := 0.0
## 이번 판에 기술이 나간 횟수
var uses := 0


func _init(game) -> void:
	g = game


func reset(w: Dictionary) -> void:
	kind = String(w.get("type", ""))
	grade = int(w.get("g", 1))
	if not Data.WTECH.has(kind):
		kind = ""
	pend.clear()
	cd = 2.0
	cd_max = _cd_full()


func name() -> String:
	return String(Data.WTECH[kind]["name"]) if kind != "" else ""


func _cd_full() -> float:
	if kind == "":
		return 1.0
	return float(Data.WTECH[kind]["cd"]) * (1.0 - 0.05 * (grade - 1)) * g.cdr


## 위력: 레벨과 무기 등급에 따라 오른다
func _dmg(base: float, per_lv: float) -> float:
	return (base + per_lv * g.plevel) * g.might * (1.0 + 0.18 * (grade - 1))


func update(dt: float) -> void:
	heal_budget = minf(6.0, heal_budget + 2.0 * dt)
	_update_pend(dt)
	if kind == "" or g.php <= 0.0:
		return
	cd -= dt
	if cd > 0.0:
		return
	var pp: Vector2 = g.ppos
	if g.monsters.nearest(pp.x, pp.y, RANGE) < 0:
		cd = 0.3
		return
	cd_max = _cd_full()
	cd = cd_max
	uses += 1
	call("_t_" + kind)


func _update_pend(dt: float) -> void:
	var w := 0
	for e in pend:
		e["t"] -= dt
		if e["t"] > 0.0:
			pend[w] = e
			w += 1
			continue
		var p: Vector2 = e["p"]
		g.skills._aoe(p, e["r"], e["dmg"], e["kb"], Vector2.ZERO, e["e"])
		g.skills.rings.add(p, e["r"] * 0.3, e["r"], 0.25, e["col"], 6.0)
		g.fx_play(true, [["fx_hit_ring", e["r"] / 40.0, e["col"]]], p, 40.0)
	pend.resize(w)


func _later(t: float, p: Vector2, r: float, dmg: float, kb: float, col: Color, e: int = 0) -> void:
	if pend.size() < PEND_CAP:
		pend.append({"t": t, "p": p, "r": r, "dmg": dmg, "kb": kb, "e": e, "col": col})


func _heal(v: float) -> void:
	var h := minf(v, heal_budget)
	if h <= 0.0:
		return
	heal_budget -= h
	g.php = minf(g.max_hp, g.php + h)


## 가장 가까운 적 쪽 방향 (없으면 바라보는 방향)
func _aim(r: float = RANGE) -> Vector2:
	var pp: Vector2 = g.ppos
	var i: int = g.monsters.nearest(pp.x, pp.y, r)
	if i < 0:
		return Vector2(g.pface, 0.0)
	var d: Vector2 = g.monsters.pos[i] - pp
	return d.normalized() if d.length() > 1.0 else Vector2(g.pface, 0.0)


## 가까운 적 n마리 (서로 다른 적)
func _near(r: float, n: int) -> Array[int]:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var cnt := m.query(pp.x, pp.y, r)
	var items: Array = []
	for k in mini(cnt, 64):
		var i := m.qbuf[k]
		items.append([(m.pos[i] - pp).length_squared(), i])
	items.sort_custom(func(a, b): return a[0] < b[0])
	var out: Array[int] = []
	for k in mini(n, items.size()):
		out.append(int(items[k][1]))
	return out


func _line(a: Vector2, dir: Vector2, length: float, w: float, dmg: float, kb: float) -> Array[int]:
	var m: Monsters = g.monsters
	var seen := {}
	var hits: Array[int] = []
	var d := 0.0
	while d <= length:
		var q := a + dir * d
		var cnt := m.query(q.x, q.y, w)
		var list: Array[int] = []
		for k in cnt:
			list.append(m.qbuf[k])
		for i in list:
			if seen.has(m.uid[i]):
				continue
			seen[m.uid[i]] = true
			hits.append(i)
			g.hit(i, dmg, dir.x, dir.y, kb)
		d += w
	return hits


func _kills(list: Array[int]) -> int:
	var n := 0
	for i in list:
		if g.monsters.hp[i] <= 0.0:
			n += 1
	return n


func _cluster() -> Vector2:
	var c: Vector2 = g.actives._cluster(RANGE)
	return g.ppos + _aim() * 120.0 if c == Vector2.INF else c


# ---------- 전사 ----------
func _t_sword() -> void:
	var pp: Vector2 = g.ppos
	var dir := _aim()
	_line(pp, dir, 280.0 * g.area, 30.0, _dmg(22.0, 2.4), 140.0)
	g.skills.rings.add_line(pp, pp + dir * 280.0 * g.area, 0.22, Color(0.85, 0.95, 1.0), 10.0)
	g.fx_play(true, [["fx_slash_wave", 0.75], ["fx_slash", 1.4, Color(0.8, 0.95, 1.0)]], pp + dir * 60.0, 40.0, dir.angle())
	g.sfx.skill("wt_sword", "swing", -4.0)


func _t_axe() -> void:
	var i: int = g.actives._strongest(260.0)
	if i < 0:
		return
	var m: Monsters = g.monsters
	var p: Vector2 = m.pos[i]
	var big := m.elite[i] == 1 or Data.is_boss(m.type[i])
	g.hit(i, _dmg(40.0, 4.0) * (2.0 if big else 1.0), 0.0, 1.0, 120.0)
	g.skills._aoe(p, 60.0 * g.area, _dmg(16.0, 1.6), 160.0)
	g.skills.rings.add(p, 10.0, 70.0 * g.area, 0.25, Color(1.0, 0.5, 0.3), 7.0)
	g.fx_play(true, [["fx_axe_hit", 0.6], ["fx_hit_ring", 2.0, Color(1.0, 0.5, 0.3)]], p, 40.0)
	if g.char_id == "warrior":
		g.cls._add_rage(8.0)
	g.sfx.skill("wt_axe", "heavy", -3.0)


func _t_spear() -> void:
	var pp: Vector2 = g.ppos
	var dir := _aim()
	for k in 3:
		var off := dir.orthogonal() * (k - 1) * 14.0
		_line(pp + off, dir, 220.0 * g.area, 20.0, _dmg(14.0, 1.5), 260.0)
		g.skills.rings.add_line(pp + off, pp + off + dir * 220.0 * g.area, 0.15 + 0.05 * k, Color(1.0, 0.9, 0.7), 5.0)
	g.sfx.skill("wt_spear", "swing", -4.0)


func _t_greatsword() -> void:
	var pp: Vector2 = g.ppos
	var dir := _aim()
	for k in 5:
		_later(0.08 * k + 0.05, pp + dir * (50.0 + 55.0 * k), 48.0 * g.area, _dmg(20.0, 2.0), 200.0, Color(1.0, 0.65, 0.35))
	g.sfx.skill("wt_greatsword", "heavy", -2.0)


# ---------- 마법사 ----------
func _t_staff() -> void:
	var pp: Vector2 = g.ppos
	g.skills.rings.add(pp, 150.0 * g.area, 20.0, 0.35, Color(1.0, 0.55, 0.25, 0.7), 4.0)
	_later(0.35, pp, 150.0 * g.area, _dmg(30.0, 3.0), 260.0, Color(1.0, 0.55, 0.25), ClassSys.FIRE)
	g.sfx.skill("wt_staff", "magic")


func _t_wand() -> void:
	var pp: Vector2 = g.ppos
	for i in _near(RANGE, 5):
		var q: Vector2 = g.monsters.pos[i]
		var d := (q - pp).normalized()
		g.hit(i, _dmg(16.0, 1.8), d.x, d.y, 60.0)
		g.cls.elem_hit(i, ClassSys.SHOCK)
		g.skills.rings.add_line(pp - Vector2(0, 14), q - Vector2(0, 8), 0.15, Color(1.0, 0.92, 0.45), 3.0)
	g.sfx.skill("wt_wand", "magic", -4.0)


func _t_orb() -> void:
	var c := _cluster()
	var m: Monsters = g.monsters
	var cnt := m.query(c.x, c.y, 200.0 * g.area)
	var list: Array[int] = []
	for k in cnt:
		list.append(m.qbuf[k])
	for i in list:
		var d := (c - m.pos[i])
		if d.length() > 4.0:
			d = d.normalized()
			g.hit(i, _dmg(5.0, 0.5), d.x, d.y, 420.0)
	g.skills.rings.add(c, 200.0 * g.area, 15.0, 0.45, Color(0.7, 0.5, 1.0, 0.8), 5.0)
	_later(0.5, c, 90.0 * g.area, _dmg(32.0, 3.2), 180.0, Color(0.75, 0.55, 1.0))
	g.sfx.skill("wt_orb", "magic")


func _t_tome() -> void:
	var m: Monsters = g.monsters
	var pts: Array[Vector2] = []
	for i in _near(RANGE, 12):
		var p: Vector2 = m.pos[i]
		var far := true
		for q in pts:
			if (q - p).length() < 90.0:
				far = false
		if far:
			pts.append(p)
		if pts.size() >= 3:
			break
	for p in pts:
		g.skills.rings.add(p, 60.0 * g.area, 50.0 * g.area, 0.8, Color(0.6, 0.85, 1.0, 0.7), 3.0)
		_later(0.8, p, 70.0 * g.area, _dmg(24.0, 2.4), 80.0, Color(0.6, 0.9, 1.0), ClassSys.ICE)
	g.sfx.skill("wt_tome", "magic", -3.0)


# ---------- 엘프 ----------
func _t_shortbow() -> void:
	var pp: Vector2 = g.ppos
	var dir := _aim()
	for k in 5:
		var d := dir.rotated((k - 2) * 0.22)
		_line(pp, d, 260.0, 18.0, _dmg(10.0, 1.2), 90.0)
		g.skills.rings.add_line(pp - Vector2(0, 10), pp + d * 260.0 - Vector2(0, 10), 0.14, Color(0.8, 1.0, 0.6), 2.5)
	g.sfx.skill("wt_shortbow", "arrow", -4.0)


func _t_longbow() -> void:
	var pp: Vector2 = g.ppos
	var i: int = g.actives._strongest(480.0)
	var dir := _aim(480.0)
	if i >= 0:
		dir = (g.monsters.pos[i] - pp).normalized()
	_line(pp, dir, 520.0, 22.0, _dmg(55.0, 5.5), 220.0)
	g.skills.rings.add_line(pp - Vector2(0, 10), pp + dir * 520.0 - Vector2(0, 10), 0.3, Color(1.0, 1.0, 0.8), 6.0)
	g.sfx.skill("wt_longbow", "arrow", -2.0)


func _t_crossbow() -> void:
	var pp: Vector2 = g.ppos
	var c := _cluster()
	g.skills.rings.add_line(pp - Vector2(0, 10), c, 0.2, Color(1.0, 0.8, 0.5), 4.0)
	_later(0.25, c, 95.0 * g.area, _dmg(28.0, 2.8), 300.0, Color(1.0, 0.6, 0.3))
	g.sfx.skill("wt_crossbow", "arrow", -3.0)


func _t_twinblade() -> void:
	var pp: Vector2 = g.ppos
	for k in 4:
		_later(0.12 * k, pp, 95.0 * g.area, _dmg(10.0, 1.1), 60.0, Color(0.7, 1.0, 0.85))
	g.fx_play(true, [["fx_slash", 1.3, Color(0.7, 1.0, 0.85)]], pp, 40.0, randf() * TAU)
	g.sfx.skill("wt_twinblade", "swing", -4.0)


# ---------- 성전사 ----------
func _t_mace() -> void:
	var pp: Vector2 = g.ppos
	var m: Monsters = g.monsters
	var cnt := m.query(pp.x, pp.y, 120.0 * g.area)
	var list: Array[int] = []
	for k in cnt:
		list.append(m.qbuf[k])
	for i in list:
		var d := (m.pos[i] - pp).normalized()
		g.hit(i, _dmg(22.0, 2.2), d.x, d.y, 100.0)
		m.slow(i, 0.0, 1.2)
	g.skills.rings.add(pp, 20.0, 120.0 * g.area, 0.3, Color(1.0, 0.9, 0.5), 8.0)
	g.sfx.skill("wt_mace", "thump", -2.0, 50)


func _t_hammer() -> void:
	var m: Monsters = g.monsters
	var list := _near(RANGE, 10)
	list.shuffle()
	for k in mini(3, list.size()):
		var p: Vector2 = m.pos[list[k]]
		g.skills.rings.add_line(p - Vector2(0, 260), p, 0.2, Color(1.0, 0.95, 0.6), 6.0)
		_later(0.05 * k, p, 60.0 * g.area, _dmg(30.0, 3.0), 120.0, Color(1.0, 0.95, 0.5), ClassSys.SHOCK)
	g.sfx.skill("wt_hammer", "magic", -2.0)


func _t_lance() -> void:
	var pp: Vector2 = g.ppos
	var dir := _aim()
	var hits := _line(pp, dir, 320.0, 26.0, _dmg(24.0, 2.4), 160.0)
	_heal(1.5 * hits.size())
	g.skills.rings.add_line(pp - Vector2(0, 12), pp + dir * 320.0 - Vector2(0, 12), 0.25, Color(1.0, 0.95, 0.7), 7.0)
	g.sfx.skill("wt_lance", "magic", -4.0)


func _t_sceptre() -> void:
	var pp: Vector2 = g.ppos
	_heal(g.max_hp * 0.05)
	g.skills._aoe(pp, 160.0 * g.area, _dmg(18.0, 1.8), 120.0)
	g.skills.rings.add(pp, 10.0, 160.0 * g.area, 0.45, Color(1.0, 0.95, 0.6), 6.0)
	g.fx_play(true, [["fx_heal", 1.4], ["fx_pick_flash", 1.8, Color(1.0, 0.95, 0.6)]], pp - Vector2(0, 20), 40.0)
	if g.actives.res_kind == "holy":
		g.actives.gain(10.0)
	g.sfx.skill("wt_sceptre", "magic", -4.0)


# ---------- 네크로맨서 ----------
func _t_dagger() -> void:
	var pp: Vector2 = g.ppos
	var list := _near(150.0, 1)
	if list.is_empty():
		cd = 0.5
		uses -= 1
		return
	var i := list[0]
	var d: Vector2 = (g.monsters.pos[i] - pp).normalized()
	g.hit(i, _dmg(45.0, 4.5), d.x, d.y, 80.0)
	g.fx_play(true, [["fx_slash", 1.0, Color(0.75, 0.5, 1.0)]], g.monsters.pos[i], 40.0, d.angle())
	if g.monsters.hp[i] <= 0.0:
		cd *= 0.5
	g.sfx.skill("wt_dagger", "swing", -4.0)


func _t_scythe() -> void:
	var pp: Vector2 = g.ppos
	var dir := _aim()
	var m: Monsters = g.monsters
	var r: float = 150.0 * g.area
	var cnt := m.query(pp.x, pp.y, r)
	var list: Array[int] = []
	for k in cnt:
		var i := m.qbuf[k]
		if (m.pos[i] - pp).normalized().dot(dir) > -0.1:
			list.append(i)
	for i in list:
		var d := (m.pos[i] - pp).normalized()
		g.hit(i, _dmg(20.0, 2.0), d.x, d.y, 120.0)
	var k := _kills(list)
	if k > 0 and g.actives.res_kind == "soul":
		g.actives.gain(3.0 * k)
	g.fx_play(true, [["fx_slash_wave", 0.85, Color(0.6, 1.0, 0.7)], ["fx_slash", 1.8, Color(0.6, 1.0, 0.7)]], pp + dir * 50.0, 40.0, dir.angle())
	g.sfx.skill("wt_scythe", "swing", -4.0)


func _t_skullstaff() -> void:
	var cps: PackedVector2Array = g.cls.corpse_pos
	var pp: Vector2 = g.ppos
	var used := 0
	var k := cps.size() - 1
	while k >= 0 and used < 3:
		var p := cps[k]
		if (p - pp).length() < RANGE:
			_later(0.1 * used, p, 80.0 * g.area, _dmg(26.0, 2.6), 180.0, Color(0.6, 1.0, 0.4))
			cps.remove_at(k)
			used += 1
		k -= 1
	g.cls.corpse_pos = cps
	if used == 0:
		var c := _cluster()
		g.skills.rings.add_line(pp - Vector2(0, 14), c, 0.2, Color(0.6, 1.0, 0.4), 4.0)
		_later(0.2, c, 70.0 * g.area, _dmg(22.0, 2.2), 140.0, Color(0.6, 1.0, 0.4))
	g.sfx.skill("wt_skullstaff", "magic", -3.0)


func _t_grimoire() -> void:
	var pp: Vector2 = g.ppos
	var list := _near(RANGE, 6)
	for i in list:
		var q: Vector2 = g.monsters.pos[i]
		var d := (pp - q).normalized()
		g.hit(i, _dmg(14.0, 1.4), d.x, d.y, 80.0)
		g.skills.rings.add_line(q - Vector2(0, 8), pp - Vector2(0, 14), 0.25, Color(0.9, 0.3, 0.4), 3.0)
	_heal(1.2 * list.size())
	g.sfx.skill("wt_grimoire", "magic", -4.0)


# ---------- 추가 종류 (2026-12-09) ----------
## 원 안의 적 목록 (query 버퍼를 복사해 둔다: hit 안에서 다시 query가 불릴 수 있다)
func _in(c: Vector2, r: float) -> Array[int]:
	var m: Monsters = g.monsters
	var cnt := m.query(c.x, c.y, r)
	var list: Array[int] = []
	for k in cnt:
		list.append(m.qbuf[k])
	return list


func _t_katana() -> void:
	var pp: Vector2 = g.ppos
	var dir := _aim()
	var hits := _line(pp, dir, 200.0 * g.area, 34.0, _dmg(26.0, 2.6), 60.0)
	for i in hits:
		if g.monsters.hp[i] > 0.0:
			g.monsters.status(i, Monsters.ST_BLEED, 3.0, _dmg(4.0, 0.4))
	g.skills.rings.add_line(pp, pp + dir * 200.0 * g.area, 0.12, Color(0.75, 0.95, 1.0), 4.0)
	g.fx_play(true, [["fx_slash", 1.6, Color(0.75, 0.95, 1.0)]], pp + dir * 90.0, 40.0, dir.angle())
	g.sfx.skill("wt_katana", "swing", -4.0)


func _t_flail() -> void:
	var pp: Vector2 = g.ppos
	var r: float = 130.0 * g.area
	for k in 2:
		_later(0.18 * k + 0.02, pp, r, _dmg(14.0, 1.4), 140.0, Color(0.95, 0.75, 0.55))
	for i in _in(pp, r):
		g.monsters.status(i, Monsters.ST_STUN, 1.0)
	g.skills.rings.add(pp, r * 0.6, r, 0.4, Color(0.95, 0.75, 0.55), 9.0)
	g.sfx.skill("wt_flail", "heavy", -3.0)


func _t_halberd() -> void:
	var pp: Vector2 = g.ppos
	var r: float = 150.0 * g.area
	for i in _in(pp, r):
		var d: Vector2 = (g.monsters.pos[i] - pp).normalized()
		var big: bool = g.monsters.elite[i] == 1 or Data.is_boss(g.monsters.type[i])
		g.hit(i, _dmg(22.0, 2.2) * (1.5 if big else 1.0), d.x, d.y, 380.0)
	g.skills.rings.add(pp, 20.0, r, 0.3, Color(1.0, 0.8, 0.55), 10.0)
	g.fx_play(true, [["fx_slash_wave", 1.0, Color(1.0, 0.8, 0.55)]], pp, 40.0, randf() * TAU)
	g.sfx.skill("wt_halberd", "heavy", -3.0)


func _t_gauntlet() -> void:
	var list := _near(110.0, 1)
	if list.is_empty():
		cd = 0.5
		uses -= 1
		return
	var i := list[0]
	var uid: int = g.monsters.uid[i]
	for k in 5:
		var last := k == 4
		g.actives.later.append({"t": g.actives.t + 0.09 * k, "f": func():
			var m: Monsters = g.monsters
			if i >= m.n or m.uid[i] != uid or m.hp[i] <= 0.0:
				return
			var d: Vector2 = (m.pos[i] - g.ppos).normalized()
			g.hit(i, _dmg(12.0, 1.2) * (2.0 if last else 1.0), d.x, d.y, 420.0 if last else 10.0)
			g.fx_play(true, [["fx_hit_ring", 0.9 if not last else 1.6, Color(0.95, 0.9, 1.0)]], m.pos[i], 40.0)
			if last and g.char_id == "warrior":
				g.cls._add_rage(5.0)})
	g.sfx.skill("wt_gauntlet", "thump", -3.0, 40)


func _t_rod() -> void:
	var m: Monsters = g.monsters
	var from: Vector2 = g.ppos - Vector2(0, 14)
	var seen := {}
	var i: int = m.nearest(g.ppos.x, g.ppos.y, RANGE)
	for k in 7:
		if i < 0:
			break
		seen[m.uid[i]] = true
		var q: Vector2 = m.pos[i]
		var d := (q - from).normalized()
		g.skills.rings.add_line(from, q - Vector2(0, 8), 0.18, Color(1.0, 0.95, 0.5), 3.0)
		g.hit(i, _dmg(13.0, 1.3), d.x, d.y, 40.0)
		g.cls.elem_hit(i, ClassSys.SHOCK)
		from = q - Vector2(0, 8)
		var nxt := -1
		var bd := 1e12
		for j in _in(q, 170.0):
			if seen.has(m.uid[j]) or m.hp[j] <= 0.0:
				continue
			var dd := (m.pos[j] - q).length_squared()
			if dd < bd:
				bd = dd
				nxt = j
		i = nxt
	g.sfx.skill("wt_rod", "magic", -4.0)


func _t_crystal() -> void:
	var pp: Vector2 = g.ppos
	var r: float = 140.0 * g.area
	for i in _in(pp, r):
		var d: Vector2 = (g.monsters.pos[i] - pp).normalized()
		g.hit(i, _dmg(14.0, 1.4), d.x, d.y, 20.0)
		g.monsters.status(i, Monsters.ST_FREEZE, 1.6)
		g.cls.elem_hit(i, ClassSys.ICE)
	g.skills.rings.add(pp, 10.0, r, 0.5, Color(0.6, 0.9, 1.0, 0.9), 7.0)
	g.fx_play(true, [["fx_hit_ring", r / 40.0, Color(0.6, 0.9, 1.0)]], pp, 40.0)
	g.sfx.skill("wt_crystal", "magic", -3.0)


func _t_lantern() -> void:
	var pp: Vector2 = g.ppos
	for k in 3:
		var r: float = (70.0 + 55.0 * k) * g.area
		_later(0.15 * k + 0.05, pp, r, _dmg(12.0, 1.2), 60.0, Color(1.0, 0.55, 0.3), ClassSys.FIRE)
	g.sfx.skill("wt_lantern", "magic", -3.0)


func _t_scroll() -> void:
	var c := _cluster()
	g.skills.rings.add(c, 100.0 * g.area, 20.0, 0.7, Color(1.0, 0.6, 0.3, 0.8), 4.0)
	g.skills.rings.add_line(c + Vector2(160, -380), c, 0.7, Color(1.0, 0.7, 0.4), 8.0)
	_later(0.7, c, 110.0 * g.area, _dmg(48.0, 4.8), 260.0, Color(1.0, 0.55, 0.25), ClassSys.FIRE)
	g.sfx.skill("wt_scroll", "magic", -2.0)


func _t_recurve() -> void:
	var pp: Vector2 = g.ppos
	for k in 10:
		var d := Vector2.RIGHT.rotated(TAU * k / 10.0 + randf() * 0.2)
		_line(pp, d, 220.0, 16.0, _dmg(9.0, 0.9), 80.0)
		g.skills.rings.add_line(pp - Vector2(0, 10), pp + d * 220.0 - Vector2(0, 10), 0.14, Color(1.0, 0.85, 0.6), 2.5)
	g.sfx.skill("wt_recurve", "arrow", -4.0)


func _t_javelin() -> void:
	var pp: Vector2 = g.ppos
	var i: int = g.actives._strongest(420.0)
	var dir := _aim(420.0)
	if i >= 0:
		dir = (g.monsters.pos[i] - pp).normalized()
	for j in _line(pp, dir, 440.0, 24.0, _dmg(40.0, 4.0), 160.0):
		if g.monsters.hp[j] > 0.0:
			g.monsters.status(j, Monsters.ST_ROOT, 1.5)
	g.skills.rings.add_line(pp - Vector2(0, 12), pp + dir * 440.0 - Vector2(0, 12), 0.28, Color(0.7, 1.0, 0.7), 7.0)
	g.sfx.skill("wt_javelin", "arrow", -2.0)


func _t_blowgun() -> void:
	var pp: Vector2 = g.ppos
	for i in _near(RANGE, 6):
		var q: Vector2 = g.monsters.pos[i]
		var d := (q - pp).normalized()
		g.hit(i, _dmg(6.0, 0.6), d.x, d.y, 10.0)
		g.monsters.dot_add(i, _dmg(5.0, 0.5), 4.0, _dmg(15.0, 1.5))
		g.skills.rings.add_line(pp - Vector2(0, 12), q - Vector2(0, 8), 0.12, Color(0.6, 1.0, 0.45), 2.0)
	g.sfx.skill("wt_blowgun", "arrow", -6.0)


func _t_chakram() -> void:
	var pp: Vector2 = g.ppos
	var dir := _aim()
	var far: Vector2 = pp + dir * 260.0
	_line(pp, dir, 260.0, 30.0, _dmg(16.0, 1.6), 80.0)
	g.skills.rings.add_line(pp - Vector2(0, 10), far - Vector2(0, 10), 0.3, Color(0.6, 0.95, 1.0), 5.0)
	g.skills.rings.add(far, 10.0, 40.0, 0.3, Color(0.6, 0.95, 1.0), 5.0)
	g.actives.later.append({"t": g.actives.t + 0.3, "f": func():
		var back: Vector2 = g.ppos - far
		if back.length() > 1.0:
			_line(far, back.normalized(), back.length(), 30.0, _dmg(16.0, 1.6), 40.0)
			g.skills.rings.add_line(far - Vector2(0, 10), g.ppos - Vector2(0, 10), 0.25, Color(0.6, 0.95, 1.0), 5.0)})
	g.sfx.skill("wt_chakram", "swing", -4.0)


func _t_morningstar() -> void:
	var m: Monsters = g.monsters
	var list := _near(RANGE, 12)
	list.shuffle()
	for k in mini(4, list.size()):
		var p: Vector2 = m.pos[list[k]]
		g.skills.rings.add(p, 60.0 * g.area, 12.0, 0.35, Color(1.0, 0.92, 0.55, 0.8), 3.0)
		_later(0.35 + 0.08 * k, p, 65.0 * g.area, _dmg(26.0, 2.6), 120.0, Color(1.0, 0.92, 0.55))
	g.sfx.skill("wt_morningstar", "magic", -3.0)


func _t_towershield() -> void:
	var pp: Vector2 = g.ppos
	var dir := _aim()
	var r: float = 140.0 * g.area
	for i in _in(pp, r):
		var d: Vector2 = (g.monsters.pos[i] - pp)
		if d.length() > 1.0 and d.normalized().dot(dir) < 0.2:
			continue
		d = d.normalized() if d.length() > 1.0 else dir
		g.hit(i, _dmg(18.0, 1.8), d.x, d.y, 360.0)
		g.monsters.status(i, Monsters.ST_STUN, 1.2)
	g.skills.rings.add_line(pp + dir.orthogonal() * 60.0 + dir * 50.0, pp - dir.orthogonal() * 60.0 + dir * 50.0, 0.3, Color(0.8, 0.88, 1.0), 10.0)
	g.fx_play(true, [["fx_hit_ring", 2.4, Color(0.8, 0.88, 1.0)]], pp + dir * 60.0, 40.0)
	g.sfx.skill("wt_towershield", "thump", -2.0, 50)


func _t_censer() -> void:
	var pp: Vector2 = g.ppos
	var r: float = 170.0 * g.area
	var n := 0
	for i in _in(pp, r):
		g.monsters.status(i, Monsters.ST_CURSE, 4.0)
		g.monsters.status(i, Monsters.ST_BURN, 3.0, _dmg(4.0, 0.4))
		n += 1
	_heal(g.max_hp * 0.03 + 0.3 * mini(n, 10))
	g.skills.rings.add(pp, 20.0, r, 0.8, Color(0.85, 0.7, 1.0, 0.7), 5.0)
	if g.actives.res_kind == "holy":
		g.actives.gain(6.0)
	g.sfx.skill("wt_censer", "magic", -5.0)


func _t_holysword() -> void:
	var pp: Vector2 = g.ppos
	var a := _aim()
	for k in 4:
		var d := a.rotated(PI * 0.5 * k)
		_line(pp, d, 230.0 * g.area, 26.0, _dmg(18.0, 1.8), 120.0)
		g.skills.rings.add_line(pp - Vector2(0, 12), pp + d * 230.0 * g.area - Vector2(0, 12), 0.22, Color(1.0, 0.95, 0.7), 6.0)
	g.sfx.skill("wt_holysword", "swing", -3.0)


func _t_bonewand() -> void:
	var pp: Vector2 = g.ppos
	var dir := _aim()
	for k in 7:
		var d := dir.rotated((k - 3) * 0.13)
		_line(pp, d, 250.0, 16.0, _dmg(9.0, 0.9), 70.0)
		g.skills.rings.add_line(pp - Vector2(0, 12), pp + d * 250.0 - Vector2(0, 12), 0.14, Color(0.95, 0.95, 0.85), 3.0)
	g.sfx.skill("wt_bonewand", "arrow", -4.0)


func _t_soulchain() -> void:
	var pp: Vector2 = g.ppos
	var list := _near(RANGE, 5)
	for i in list:
		var q: Vector2 = g.monsters.pos[i]
		var d := (pp - q).normalized()
		g.hit(i, _dmg(16.0, 1.6), d.x, d.y, 60.0)
		g.monsters.status(i, Monsters.ST_ROOT, 2.0)
		g.skills.rings.add_line(pp - Vector2(0, 14), q - Vector2(0, 8), 0.5, Color(0.6, 0.9, 1.0), 3.0)
	_heal(0.8 * list.size())
	if g.actives.res_kind == "soul":
		g.actives.gain(1.0 * list.size())
	g.sfx.skill("wt_soulchain", "magic", -4.0)


func _t_urn() -> void:
	for k in 6:
		g.actives.later.append({"t": g.actives.t + 0.18 * k, "f": func():
			var list := _near(RANGE, 8)
			if list.is_empty():
				return
			var i: int = list[randi() % list.size()]
			var q: Vector2 = g.monsters.pos[i]
			var d: Vector2 = (q - g.ppos).normalized()
			g.skills.rings.add_line(g.ppos - Vector2(0, 30), q - Vector2(0, 8), 0.2, Color(0.75, 1.0, 0.75), 3.0)
			g.hit(i, _dmg(14.0, 1.4), d.x, d.y, 80.0)
			_heal(0.4)
			g.fx_play(true, [["fx_hit_ring", 1.0, Color(0.75, 1.0, 0.75)]], q, 40.0)})
	g.sfx.skill("wt_urn", "magic", -4.0)


func _t_doll() -> void:
	var pp: Vector2 = g.ppos
	for i in _near(220.0 * g.area, 8):
		g.monsters.status(i, Monsters.ST_CURSE, 5.0)
		g.monsters.status(i, Monsters.ST_FEAR, 2.0)
		var q: Vector2 = g.monsters.pos[i]
		var d := (q - pp).normalized()
		g.hit(i, _dmg(8.0, 0.8), d.x, d.y, 30.0)
		g.skills.rings.add(q, 26.0, 8.0, 0.4, Color(1.0, 0.5, 0.75, 0.8), 3.0)
	g.sfx.skill("wt_doll", "magic", -4.0)
