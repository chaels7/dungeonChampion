class_name Effects
extends RefCounted
## 아틀라스 애니메이션(prefix_0, prefix_1 ...)을 월드 위치에서 한 번 재생하는 이펙트 묶음.
## MultiMesh 하나로 그린다. 시체, 타격 불꽃, 폭발, 소환진, 레벨업 빛기둥 등에 쓴다.
## 가득 차면 새 이펙트를 버린다(게임에는 영향 없음). 한 프레임에 새로 만들 수 있는 수도 제한한다.
class Anim:
	var uvs: Array[Vector4] = []
	var sizes: Array[Vector2] = []
	var lift := 0.0
var atlas: AtlasData
var mm: MM
var cap := 0
var n := 0
var budget := 0
var per_frame := 24
var reg := {}
var kind: Array[Anim] = []
var a_id := PackedInt32Array()
var px := PackedFloat32Array()
var py := PackedFloat32Array()
var t := PackedFloat32Array()
var frame_s := PackedFloat32Array()
var hold := PackedFloat32Array()
var sc := PackedFloat32Array()
var rot := PackedFloat32Array()
var flip := PackedFloat32Array()
var col := PackedColorArray()
var loops := PackedInt32Array()
var sx_mul := PackedFloat32Array()
func _init(a: AtlasData, mat: Material, capacity: int) -> void:
	atlas = a
	cap = capacity
	mm = MM.new(a.texture, mat, capacity)
	for arr in [px, py, t, frame_s, hold, sc, rot, flip, sx_mul]:
		arr.resize(capacity)
	a_id.resize(capacity)
	loops.resize(capacity)
	col.resize(capacity)
func clear() -> void:
	n = 0
func _anim(prefix: String) -> int:
	if reg.has(prefix):
		return reg[prefix]
	var id := -1
	if atlas.has_anim(prefix):
		var an := Anim.new()
		an.uvs = atlas.uvs(prefix)
		an.sizes = atlas.world_sizes(prefix)
		an.lift = atlas.center_lift(prefix + "_0")
		kind.append(an)
		id = kind.size() - 1
	reg[prefix] = id
	return id
func has(prefix: String) -> bool:
	return _anim(prefix) >= 0
## prefix 애니메이션을 p에서 재생한다.
## ms: 프레임당 시간, scale: 크기 배율, r: 회전, fl: -1이면 좌우 반전, hold_s: 마지막 프레임 유지 시간(그 뒤 0.25초 페이드)
## delay_s: 시작 지연, n_loops: 반복 횟수, stretch: 가로 배율(번개 마디처럼 늘릴 때)
func play(prefix: String, p: Vector2, ms: float = 60.0, scale: float = 1.0, r: float = 0.0, fl: float = 1.0,
		tint: Color = Color.WHITE, hold_s: float = 0.0, delay_s: float = 0.0, n_loops: int = 1, stretch: float = 1.0, force: bool = false) -> bool:
	if n >= cap or (budget <= 0 and not force):
		return false
	var id := _anim(prefix)
	if id < 0:
		return false
	budget -= 1
	var i := n
	n += 1
	a_id[i] = id
	px[i] = p.x
	py[i] = p.y
	t[i] = -delay_s
	frame_s[i] = ms / 1000.0
	hold[i] = hold_s
	sc[i] = scale
	rot[i] = r
	flip[i] = fl
	col[i] = tint
	loops[i] = maxi(1, n_loops)
	sx_mul[i] = stretch
	return true
## 애니메이션 총 길이(초)
func length(prefix: String, ms: float = 60.0) -> float:
	var id := _anim(prefix)
	if id < 0:
		return 0.0
	return kind[id].uvs.size() * ms / 1000.0
func update(dt: float) -> void:
	budget = per_frame
	var w := 0
	var b := mm.buf
	var shown := 0
	for i in n:
		var tt := t[i] + dt
		var an := kind[a_id[i]]
		var nf := an.uvs.size()
		var total := nf * frame_s[i] * loops[i]
		if tt >= total + hold[i] + (0.25 if hold[i] > 0.0 else 0.0):
			continue
		if w != i:
			a_id[w] = a_id[i]
			px[w] = px[i]
			py[w] = py[i]
			frame_s[w] = frame_s[i]
			hold[w] = hold[i]
			sc[w] = sc[i]
			rot[w] = rot[i]
			flip[w] = flip[i]
			col[w] = col[i]
			loops[w] = loops[i]
			sx_mul[w] = sx_mul[i]
		t[w] = tt
		if tt >= 0.0:
			var f := nf - 1
			var alpha := 1.0
			if tt < total:
				f = int(tt / frame_s[w]) % nf
			elif tt > total + hold[w]:
				alpha = 1.0 - (tt - total - hold[w]) / 0.25
			var sz: Vector2 = an.sizes[f] * sc[w]
			var c := col[w]
			c.a *= alpha
			var o := shown * 16
			var sxv := sz.x * flip[w] * sx_mul[w]
			var r := rot[w]
			var cy := py[w] - an.lift * sc[w]
			if r == 0.0:
				b[o] = sxv
				b[o + 1] = 0.0
				b[o + 4] = 0.0
				b[o + 5] = sz.y
			else:
				var cs := cos(r)
				var sn := sin(r)
				b[o] = cs * sxv
				b[o + 1] = -sn * sz.y
				b[o + 4] = sn * sxv
				b[o + 5] = cs * sz.y
			b[o + 3] = px[w]
			b[o + 7] = cy
			b[o + 8] = c.r
			b[o + 9] = c.g
			b[o + 10] = c.b
			b[o + 11] = c.a
			var u: Vector4 = an.uvs[f]
			b[o + 12] = u.x
			b[o + 13] = u.y
			b[o + 14] = u.z
			b[o + 15] = u.w
			shown += 1
		w += 1
	n = w
	mm.set_count(shown)
	mm.upload()
