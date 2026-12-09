class_name EnemyShots
extends RefCounted
## 보스가 쏘는 탄환. 종류: 0 화염탄(방사), 1 조준탄, 2 뼈, 3 화살, 4 영혼 구슬 (docs/atlas/15_enemy_proj.md)
const CAP := 320
const DAMAGE := 12.0
const RADIUS := 12.0
const NAMES := ["es_fireball", "es_aimed", "es_bone", "es_arrow", "es_orb"]
## 탄 지름(월드 px). 판정 반지름 12에 맞춘다.
const LEN := [30.0, 44.0, 28.0, 40.0, 30.0]
var mm: MM
var n := 0
var pos := PackedVector2Array()
var vel := PackedVector2Array()
var life := PackedFloat32Array()
var kind := PackedByteArray()
var uv: Vector4
var sz: Vector2
var k_uv: Array = []
var k_sz: Array = []
var trail_uv: Array[Vector4] = []
var trail_sz: Array[Vector2] = []
func _init(atlas: AtlasData, mat: Material) -> void:
	pos.resize(CAP)
	vel.resize(CAP)
	life.resize(CAP)
	kind.resize(CAP)
	mm = MM.new(atlas.texture, mat, CAP * 2)
	uv = atlas.uv("fx_spark")
	sz = atlas.size("fx_spark")
	for nm in NAMES:
		k_uv.append(atlas.uvs(nm))
		k_sz.append(atlas.world_sizes(nm))
	trail_uv = atlas.uvs("es_fireball_trail")
	trail_sz = atlas.world_sizes("es_fireball_trail")
func clear() -> void:
	n = 0
func fire(p: Vector2, v: Vector2, k: int = 0) -> void:
	if n >= CAP:
		return
	pos[n] = p
	vel[n] = v
	life[n] = 5.0
	kind[n] = k
	n += 1
## 이번 프레임에 맞은 느려지는 탄(마력탄·거미줄·서리, 종류 4) 수
var slow_hits := 0
## 플레이어에 맞은 탄환 수를 돌려준다.
func update(dt: float, pp: Vector2, pr: float) -> int:
	var hits := 0
	slow_hits = 0
	var w := 0
	var rr := (RADIUS + pr) * (RADIUS + pr)
	for i in n:
		var l := life[i] - dt
		if l <= 0.0:
			continue
		var p := pos[i] + vel[i] * dt
		if (p - pp).length_squared() < rr:
			hits += 1
			if kind[i] == 4:
				slow_hits += 1
			continue
		pos[w] = p
		vel[w] = vel[i]
		life[w] = l
		kind[w] = kind[i]
		w += 1
	n = w
	return hits
func render(time: float) -> void:
	var pi := 0
	var fr := int(time * 16.0)
	for i in n:
		var k := kind[i]
		var uvl: Array = k_uv[k]
		if uvl.is_empty():
			var sc := Cfg.SPRITE_SCALE * 1.7 * (1.0 + 0.12 * sin(time * 18.0))
			mm.put(pi, pos[i].x, pos[i].y, sz.x * sc, sz.y * sc, time * 6.0, uv, Color(1.0, 0.45, 0.15))
			pi += 1
			continue
		var f := (fr + i) % uvl.size()
		var z: Vector2 = (k_sz[k] as Array)[f]
		var ang := vel[i].angle()
		# 화염탄은 꼬리를 뒤에 먼저 그린다
		if k == 0 and not trail_uv.is_empty():
			var tf := (fr + i) % trail_uv.size()
			var tz := trail_sz[tf]
			var ts := 46.0 / maxf(tz.x, 1.0)
			var back := -vel[i].normalized() * 16.0
			mm.put(pi, pos[i].x + back.x, pos[i].y + back.y, tz.x * ts, tz.y * ts, ang, trail_uv[tf], Color.WHITE)
			pi += 1
		var s: float = LEN[k] / maxf(maxf(z.x, z.y), 1.0)
		var rot := ang if k == 1 or k == 3 else (time * 3.0 if k == 0 else 0.0)
		mm.put(pi, pos[i].x, pos[i].y, z.x * s, z.y * s, rot, uvl[f], Color.WHITE)
		pi += 1
	mm.set_count(pi)
	mm.upload()
