class_name Weapons
extends RefCounted
## 무기 4종: 광휘의 검격, 회전 검, 관통 화살, 연쇄 번개
## 각 무기는 Lv8 + 해당 장비 착용 시 진화한다 (Data.EVO). 진화 무기는 같은 코드에서 수치와 연출만 강화된다.

const EVO_COLOR := Color(1.0, 0.62, 0.28)
const GOLD := Color(1.0, 0.86, 0.45)

class Proj:
	var on := false
	var evo := false
	var pos := Vector2.ZERO
	var vel := Vector2.ZERO
	var life := 0.0
	var dmg := 0.0
	var pierce := 0
	var hit: Array[int] = []


class Arc:
	var pos := Vector2.ZERO
	var dir := 1.0
	var t := 0.0
	var s := 1.0
	var tint := Color.WHITE
	## 0 기본 베기, 1 반대쪽 베기, 2 진화
	var kind := 0
	var half_w := 80.0


class BoltNode:
	extends Node2D
	var bolts: Array = []

	func _draw() -> void:
		for b in bolts:
			var a: float = 1.0 - b["t"] / 0.18
			var pts: PackedVector2Array = b["pts"]
			var glow: Color = b["glow"]
			var w: float = b["w"]
			draw_polyline(pts, Color(glow.r, glow.g, glow.b, a * 0.35), w * 3.0)


var g
var mm: MM
var bolt_node := BoltNode.new()
var owned: Array = []  # {id, lvl, cd, evo}
var projs: Array[Proj] = []
var arcs: Array[Arc] = []
var pending: Array = []  # {t, dir, l, evo}
var orbit_angle := 0.0
var blade_count := 0
var orbit_evo := false
## 레벨로 생기는 수호 칼날(회전 검과 같은 동작, 모든 직업). main._guard_up이 정한다(0이면 없음). 직업 색이 살짝 섞인다
var guard_lv := 0
var guard_evo := false
var guard_col := Color.WHITE
## 마법사 수호 원소(2026-12-13 칼 대신 원소): 0 칼날, 1 불, 2 얼음, 3 번개. 원소면 칼 대신 원소 구슬(classes.draw)이 돌고 맞은 적에게 그 원소를 건다
var guard_elem := 0
var atlas: AtlasData

var uv_blade: Vector4
var sz_blade: Vector2
var uv_arrow: Vector4
var sz_arrow: Vector2
var uv_arc: Vector4
var sz_arc: Vector2
var cand := PackedInt32Array()
const SLASH_MS := 50.0
const SEG_CAP := 320
var blade_uv: Array[Vector4] = []
var blade_sz: Array[Vector2] = []
var bladee_uv: Array[Vector4] = []
var bladee_sz: Array[Vector2] = []
var trail_uv: Array[Vector4] = []
var trail_sz: Array[Vector2] = []
var traile_uv: Array[Vector4] = []
var traile_sz: Array[Vector2] = []
var arrow_uv: Array[Vector4] = []
var arrow_sz: Array[Vector2] = []
var arrowe_uv: Array[Vector4] = []
var arrowe_sz: Array[Vector2] = []
var arc_uv: Array = []
var arc_sz: Array = []
var seg_uv: Array[Vector4] = []
var seg_sz: Array[Vector2] = []
var sege_uv: Array[Vector4] = []
var sege_sz: Array[Vector2] = []
var anim_t := 0.0


func _init(game, a: AtlasData, mat: Material) -> void:
	g = game
	atlas = a
	mm = MM.new(a.texture, mat, Cfg.MAX_PROJ + 16 * 3 + 16 + SEG_CAP)
	for i in Cfg.MAX_PROJ:
		projs.append(Proj.new())
	uv_blade = a.uv("proj_orbit_blade")
	sz_blade = a.size("proj_orbit_blade")
	uv_arrow = a.uv("proj_arrow")
	sz_arrow = a.size("proj_arrow")
	uv_arc = a.uv("fx_slash_arc")
	sz_arc = a.size("fx_slash_arc")
	blade_uv = a.uvs("proj_orbit_blade")
	blade_sz = a.world_sizes("proj_orbit_blade")
	bladee_uv = a.uvs("proj_orbit_blade_evo")
	bladee_sz = a.world_sizes("proj_orbit_blade_evo")
	trail_uv = a.uvs("fx_orbit_trail")
	trail_sz = a.world_sizes("fx_orbit_trail")
	traile_uv = a.uvs("fx_orbit_trail_evo")
	traile_sz = a.world_sizes("fx_orbit_trail_evo")
	arrow_uv = a.uvs("proj_arrow")
	arrow_sz = a.world_sizes("proj_arrow")
	arrowe_uv = a.uvs("proj_arrow_evo")
	arrowe_sz = a.world_sizes("proj_arrow_evo")
	for k in ["fx_slash_arc", "fx_slash_arcb", "fx_slash_evo"]:
		arc_uv.append(a.uvs(k))
		arc_sz.append(a.size("%s_0" % k))
	seg_uv = a.uvs("fx_bolt_seg")
	seg_sz = a.world_sizes("fx_bolt_seg")
	sege_uv = a.uvs("fx_bolt_seg_evo")
	sege_sz = a.world_sizes("fx_bolt_seg_evo")


func reset() -> void:
	owned.clear()
	for p in projs:
		p.on = false
	arcs.clear()
	pending.clear()
	bolt_node.bolts.clear()
	blade_count = 0
	orbit_evo = false
	guard_lv = 0
	guard_evo = false
	guard_elem = 0
	bolt_node.queue_redraw()


func level(id: String) -> int:
	for w in owned:
		if w["id"] == id:
			return w["lvl"]
	return 0


func is_evolved(id: String) -> bool:
	for w in owned:
		if w["id"] == id:
			return w["evo"]
	return false


func add(id: String) -> void:
	for w in owned:
		if w["id"] == id:
			w["lvl"] = mini(Data.WEAPON_MAX, w["lvl"] + 1)
			return
	owned.append({"id": id, "lvl": 1, "cd": 0.2, "evo": false})


func evolve(id: String) -> void:
	for w in owned:
		if w["id"] == id:
			w["evo"] = true
			w["cd"] = 0.1


func update(dt: float) -> void:
	for w in owned:
		# 회전 검은 아래에서 따로 처리하고, 직업 전용 무기는 skills.gd가 처리한다
		if w["id"] == "orbit" or not Data.WEAPON_IDS.has(w["id"]):
			continue
		w["cd"] -= dt
		if w["cd"] > 0.0 or g.actives.spinning():
			continue
		var evo: bool = w["evo"]
		match w["id"]:
			"slash":
				w["cd"] = (0.75 if evo else 0.95) * g.cdr
				_fire_slash(w["lvl"], evo)
			"arrow":
				w["cd"] = (0.6 if evo else 0.8) * g.cdr
				_fire_arrows(w["lvl"], evo)
			"lightning":
				w["cd"] = (1.0 if evo else 1.5) * g.cdr
				_fire_lightning(w["lvl"], evo)
	for i in range(pending.size() - 1, -1, -1):
		var q: Dictionary = pending[i]
		q["t"] -= dt
		if q["t"] <= 0.0:
			pending.remove_at(i)
			_do_slash(q["dir"], q["l"], q["evo"], true)
	_update_orbit(dt)
	_update_projectiles(dt)
	_render(dt)


# ---------- 검격 ----------
func _fire_slash(l: int, evo: bool) -> void:
	# 가장 가까운 적이 있는 쪽을 벤다. 적이 없으면 바라보는 방향.
	var dir: float = g.pface
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var near := m.nearest(pp.x, pp.y, 320.0)
	if near >= 0:
		dir = 1.0 if m.pos[near].x >= pp.x else -1.0
	g.face_to(dir)
	_do_slash(dir, l, evo)
	g.hero_play("atk")
	# 레벨 5마다 검기 1개: 가까운 적들에게 꿰뚫는 검기를 날린다(lv_extra)
	var nw: int = g.lv_extra()
	if nw > 0:
		var picked := PackedInt32Array()
		var dmg_w: float = (14.0 + 5.0 * l) * g.might * (1.6 if evo else 1.0)
		for k in nw:
			var t := m.nearest(pp.x, pp.y, 520.0, picked)
			var a := (m.pos[t] - pp).angle() if t >= 0 else (0.0 if dir > 0.0 else PI) + (k - (nw - 1) * 0.5) * 0.3
			if t >= 0:
				picked.append(t)
			g.actives._shot("wave", pp - Vector2(0, 10), Vector2.from_angle(a) * 640.0, dmg_w, 0.6, false,
				{"r": 26.0 * g.area * g.lv_area(), "pierce": 4})
	g.fx_over.play("fx_slash_wind", pp + Vector2(-dir * 26.0, -6.0), 50.0, 1.0, 0.0, -dir)
	# 레벨 4부터(진화 시 항상) 반대쪽도 약간 늦게 한 번 더 벤다 (시뮬레이션 시간 기준)
	if l >= 4 or evo:
		pending.append({"t": 0.08 if evo else 0.11, "dir": -dir, "l": l, "evo": evo})


func _do_slash(dir: float, l: int, evo: bool, back: bool = false) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var half_w: float = (78.0 + 9.0 * l) * g.area * g.lv_area() * (1.5 if evo else 1.0)
	var half_h: float = (40.0 + 3.0 * l) * g.area * g.lv_area() * (1.4 if evo else 1.0)
	var c := Vector2(pp.x + dir * half_w * 0.75, pp.y)
	var dmg: float = (20.0 + 7.0 * l) * g.might * (2.2 if evo else 1.0)
	g.sfx.swing()
	var ar := Arc.new()
	ar.pos = Vector2(pp.x + dir * half_w * 0.3, pp.y)
	ar.dir = dir
	ar.s = half_w / 15.0
	ar.tint = Color.WHITE
	ar.kind = 2 if evo else (1 if back else 0)
	ar.half_w = half_w
	arcs.append(ar)
	var marks := 0
	var cnt := m.query(c.x, c.y, maxf(half_w, half_h))
	var hits := 0
	for k in cnt:
		var i := m.qbuf[k]
		var ex := (m.pos[i].x - c.x) / (half_w + m.rad[i] * 0.5)
		var ey := (m.pos[i].y - c.y) / (half_h + m.rad[i] * 0.5)
		if ex * ex + ey * ey > 1.0:
			continue
		if marks < 4:
			marks += 1
			g.fx_over.play("fx_slash_hit", m.pos[i] - Vector2(0, 8), 45.0, 0.7, randf_range(-0.4, 0.4), dir)
		g.hit(i, dmg, dir, (m.pos[i].y - pp.y) * 0.004, 520.0 if evo else 420.0)
		hits += 1
	if hits > 0:
		g.sfx.layer("ba_slash", -5.0, 90, true)
		if hits >= 3:
			g.fx.add_hitstop(0.03)
			g.fx_over.play("fx_hit_ring", c, 50.0, 1.6 if evo else 1.2)


# ---------- 회전 검 ----------
func _update_orbit(dt: float) -> void:
	var l := maxi(level("orbit"), guard_lv)
	orbit_evo = is_evolved("orbit") or guard_evo
	blade_count = 0 if l == 0 else (8 if orbit_evo else 2 + l / 2)
	if l == 0:
		return
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	orbit_angle += dt * (3.2 + 0.25 * l) * (1.3 if orbit_evo else 1.0)
	var r: float = _orbit_radius()
	var dmg: float = (14.0 + 5.0 * l) * g.might * (1.9 if orbit_evo else 1.0)
	var gap := 0.2 if orbit_evo else 0.28
	var br: float = (26.0 if orbit_evo else 17.0) * g.area
	for b in blade_count:
		var a := orbit_angle + b * TAU / blade_count
		var bp := pp + Vector2(cos(a), sin(a)) * r
		var cnt := m.query(bp.x, bp.y, br)
		for k in cnt:
			var i := m.qbuf[k]
			if g.time - m.orbit_hit[i] < gap:
				continue
			m.orbit_hit[i] = g.time
			var d := m.pos[i] - pp
			var dl := maxf(d.length(), 1.0)
			if guard_elem > 0 and guard_lv > 0:
				g.cls.elem_hit(i, guard_elem)
			g.hit(i, dmg, d.x / dl, d.y / dl, 300.0)


func _orbit_radius() -> float:
	return (104.0 if orbit_evo else 82.0) * g.area


# ---------- 화살 ----------
func _fire_arrows(l: int, evo: bool) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var count: int = (7 if evo else 1 + l / 3) + g.lv_extra()
	var pierce: int = (8 if evo else 1 + l / 3) + g.w_pierce
	var dmg: float = (12.0 + 4.0 * l) * g.might * (2.0 if evo else 1.0)
	if g.w_no_pierce > 0.0:   # 관통 불가 무기: 첫 적에서 멈추는 대신 더 아프다
		pierce = 1
		dmg *= 1.0 + g.w_no_pierce
	var first := m.nearest(pp.x, pp.y, 700.0)
	if first < 0:
		return
	g.sfx.arrow()
	g.sfx.layer("ba_bow", -7.0, 70, true)
	g.hero_play("shoot")
	var a0 := atan2(m.pos[first].y - pp.y, m.pos[first].x - pp.x)
	g.fx_over.play("fx_arrow_muzzle", pp + Vector2(cos(a0), sin(a0)) * 22.0 - Vector2(0, 6), 50.0, 1.0, a0)
	var picked := PackedInt32Array([first])
	for k in range(1, count):
		var nx := m.nearest(pp.x, pp.y, 700.0, picked)
		picked.append(nx)
	for k in picked.size():
		var idx := picked[k]
		var t := idx if idx >= 0 else first
		var a := atan2(m.pos[t].y - pp.y, m.pos[t].x - pp.x)
		if idx < 0:
			a += (1.0 if k % 2 == 1 else -1.0) * 0.18 * ceil(k / 2.0)
		for pr in projs:
			if pr.on:
				continue
			pr.on = true
			pr.evo = evo
			pr.pos = pp
			pr.vel = Vector2(cos(a), sin(a)) * (720.0 if evo else 640.0)
			pr.life = 1.1
			pr.dmg = dmg
			pr.pierce = pierce
			pr.hit.clear()
			break


func _update_projectiles(dt: float) -> void:
	var m: Monsters = g.monsters
	for pr in projs:
		if not pr.on:
			continue
		pr.pos += pr.vel * dt
		pr.life -= dt
		if pr.life <= 0.0:
			pr.on = false
			continue
		var cnt := m.query(pr.pos.x, pr.pos.y, 10.0 if pr.evo else 8.0)
		var dir := pr.vel.normalized()
		for k in cnt:
			if not pr.on:
				break
			var i := m.qbuf[k]
			var u := m.uid[i]
			if pr.hit.has(u):
				continue
			pr.hit.append(u)
			g.hit(i, pr.dmg, dir.x, dir.y, 260.0)
			g.sfx.layer("ba_arrowhit", -9.0, 60, true)
			g.fx_over.play("fx_arrow_hit_evo" if pr.evo else "fx_arrow_hit", m.pos[i] - Vector2(0, 6), 50.0, 1.0 if pr.evo else 0.9, dir.angle())
			pr.pierce -= 1
			if pr.pierce <= 0:
				pr.on = false


# ---------- 번개 ----------
func _fire_lightning(l: int, evo: bool) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var chain := 6 if evo else 2 + l
	var dmg: float = (20.0 + 7.0 * l) * g.might * (2.0 if evo else 1.0)
	var rng: float = 460.0 * g.area
	var cnt := m.query(pp.x, pp.y, rng)
	if cnt == 0:
		return
	# qbuf는 체인 계산 중 덮어써지므로 후보를 복사해 둔다
	cand.resize(mini(cnt, 64))
	for k in cand.size():
		cand[k] = m.qbuf[k]
	g.sfx.zap()
	g.hero_play("shoot")
	g.fx_over.play("fx_bolt_origin", pp - Vector2(0, 20), 50.0, 1.4)
	var strikes := 3 if evo else 1
	for s in strikes:
		_chain(cand[randi() % cand.size()], chain, dmg, evo)
func _chain(start: int, chain: int, dmg: float, evo: bool) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var cur := start
	var hit_set := PackedInt32Array()
	var pts := PackedVector2Array([Vector2(pp.x, pp.y - 20.0)])
	var c := 0
	while c < chain and cur >= 0:
		hit_set.append(cur)
		var target := m.pos[cur]
		var from := pts[pts.size() - 1]
		var segs := 5
		for s in range(1, segs + 1):
			var pt := from.lerp(target, float(s) / segs)
			if s != segs:
				var j := (randf() - 0.5) * 26.0
				pt += Vector2(j, j * 0.7)
			pts.append(pt)
		var d := target - from
		var dl := maxf(d.length(), 1.0)
		g.hit(cur, dmg, d.x / dl, d.y / dl, 160.0)
		g.cls.elem_hit(cur, ClassSys.SHOCK)
		g.fx_over.play("fx_bolt_node_evo" if evo else "fx_bolt_node", target - Vector2(0, 6), 50.0, 1.2 if evo else 1.0)
		if evo and c == 0:
			g.fx_over.play("fx_bolt_strike", target + Vector2(0, 10), 55.0, 1.6, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 1, 1.0, true)
		# 다음 목표: 현재 위치에서 가장 가까운, 아직 맞지 않은 적
		var ncnt := m.query(target.x, target.y, 230.0)
		var best := -1
		var bd := INF
		for k in ncnt:
			var i := m.qbuf[k]
			if hit_set.has(i):
				continue
			var e := (m.pos[i] - target).length_squared()
			if e < bd:
				bd = e
				best = i
		cur = best
		c += 1
	bolt_node.bolts.append({
		"pts": pts, "t": 0.0, "w": 5.0 if evo else 3.0,
		"glow": EVO_COLOR if evo else Color(0.25, 0.63, 0.94),
	})


# ---------- 렌더 ----------
func _render(dt: float) -> void:
	anim_t += dt
	var pp: Vector2 = g.ppos
	var pi := 0
	var white := Color.WHITE
	# 회전 검: 꼬리(잔상)를 먼저, 검을 위에. 검마다 반짝임 시작 프레임을 어긋나게 한다.
	var r := _orbit_radius()
	var buv := bladee_uv if orbit_evo and not bladee_uv.is_empty() else blade_uv
	var bsz := bladee_sz if orbit_evo and not bladee_sz.is_empty() else blade_sz
	var tuv := traile_uv if orbit_evo and not traile_uv.is_empty() else trail_uv
	var tsz := traile_sz if orbit_evo and not traile_sz.is_empty() else trail_sz
	var blen := 78.0 if orbit_evo else 54.0
	var fr := int(anim_t * 14.0)
	for b in (0 if guard_elem > 0 and guard_lv > 0 and level("orbit") == 0 else blade_count):
		var a := orbit_angle + b * TAU / blade_count
		var bp := pp + Vector2(cos(a), sin(a)) * r
		if not tuv.is_empty():
			var tf := (fr + b) % tuv.size()
			var tz: Vector2 = tsz[tf]
			var ts := blen * 1.1 / maxf(tz.y, 1.0)
			# 꼬리는 검 뒤쪽(진행 반대 방향)에서 바깥으로 볼록하게
			var back := Vector2(sin(a), -cos(a)) * 20.0
			mm.put(pi, bp.x + back.x, bp.y + back.y, tz.x * ts, tz.y * ts, a + PI, tuv[tf], Color(1, 1, 1, 0.9))
			pi += 1
		if buv.is_empty():
			mm.put(pi, bp.x, bp.y, sz_blade.x * 3.3, sz_blade.y * 3.3, a + PI / 2.0, uv_blade, white)
		else:
			var f := (fr + b) % buv.size()
			var z: Vector2 = bsz[f]
			var k := blen / maxf(z.y, 1.0)
			mm.put(pi, bp.x, bp.y, z.x * k, z.y * k, a + PI / 2.0, buv[f], guard_col if guard_lv > 0 else white)
		pi += 1
	# 화살
	var af := int(anim_t * 20.0)
	var ai := 0
	for pr in projs:
		if not pr.on:
			continue
		ai += 1
		var uvl := arrowe_uv if pr.evo and not arrowe_uv.is_empty() else arrow_uv
		var szl := arrowe_sz if pr.evo and not arrowe_sz.is_empty() else arrow_sz
		if uvl.is_empty():
			mm.put(pi, pr.pos.x, pr.pos.y, sz_arrow.x * 3.0, sz_arrow.y * 3.0, pr.vel.angle(), uv_arrow, white)
		else:
			var f := (af + ai) % uvl.size()
			var z: Vector2 = szl[f]
			var k := (66.0 if pr.evo else 46.0) / maxf(z.x, 1.0)
			mm.put(pi, pr.pos.x, pr.pos.y, z.x * k, z.y * k, pr.vel.angle(), uvl[f], white)
		pi += 1
	# 베기: 프레임 애니메이션. 첫 프레임이 가장 크고 밝다.
	var w := 0
	for i in arcs.size():
		var ar := arcs[i]
		ar.t += dt
		var nfr: int = (arc_uv[ar.kind] as Array).size()
		if ar.t > maxf(nfr, 1) * SLASH_MS / 1000.0:
			continue
		arcs[w] = ar
		w += 1
	arcs.resize(w)
	for ar in arcs:
		var uvl: Array = arc_uv[ar.kind]
		if uvl.is_empty():
			var f0 := ar.t / 0.2
			var s0 := ar.s * (0.85 + f0 * 0.3)
			mm.put(pi, pp.x + ar.dir * ar.s * 4.5, pp.y, ar.dir * sz_arc.x * s0, sz_arc.y * s0 * 0.85, 0.0, uv_arc, Color(1, 1, 1, 1.0 - f0 * f0))
			pi += 1
			continue
		var f := mini(int(ar.t * 1000.0 / SLASH_MS), uvl.size() - 1)
		var z: Vector2 = arc_sz[ar.kind]
		var ca := Color(1, 1, 1, 0.9 - 0.5 * float(f) / uvl.size())
		var cx := pp.x + ar.dir * ar.half_w * 0.62
		var cy := pp.y - 4.0
		if ar.kind == 1:
			# 반대쪽 베기 그림은 가로로 긴 호(∩)라 90도 돌려 세운다
			var k1 := ar.half_w * 1.5 / maxf(z.x, 1.0)
			mm.put(pi, cx, cy, z.x * k1, z.y * k1, PI / 2.0 * ar.dir, uvl[f], ca)
		else:
			var hgt := ar.half_w * (1.2 if ar.kind == 2 else 1.4)
			var k2 := hgt / maxf(z.y, 1.0)
			mm.put(pi, cx, cy, ar.dir * z.x * k2 * 0.8, z.y * k2, 0.0, uvl[f], ca)
		pi += 1
	# 번개 마디: 두 점 사이에 마디 그림을 회전해 늘린다
	var wb := 0
	for i in bolt_node.bolts.size():
		var b: Dictionary = bolt_node.bolts[i]
		b["t"] += dt
		if b["t"] > 0.18:
			continue
		bolt_node.bolts[wb] = b
		wb += 1
	bolt_node.bolts.resize(wb)
	bolt_node.queue_redraw()
	var segs := 0
	var sf := int(anim_t * 25.0)
	for b in bolt_node.bolts:
		var evo: bool = b["w"] > 4.0
		var suv := sege_uv if evo and not sege_uv.is_empty() else seg_uv
		var ssz := sege_sz if evo and not sege_sz.is_empty() else seg_sz
		if suv.is_empty():
			break
		var pts: PackedVector2Array = b["pts"]
		var alpha: float = 1.0 - maxf(0.0, b["t"] - 0.06) / 0.12
		for k in range(1, pts.size()):
			if segs >= SEG_CAP:
				break
			var p0 := pts[k - 1]
			var p1 := pts[k]
			var d := p1 - p0
			var f := (sf + k) % suv.size()
			var z: Vector2 = ssz[f]
			var th := (z.y * (1.5 if evo else 1.2))
			mm.put(pi, (p0.x + p1.x) * 0.5, (p0.y + p1.y) * 0.5, d.length() * 1.15, th, d.angle(), suv[f], Color(1, 1, 1, alpha))
			pi += 1
			segs += 1
	mm.set_count(pi)
	mm.upload()
