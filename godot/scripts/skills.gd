class_name Skills
extends RefCounted
## 직업 기술: 전용 무기 6종과 궁극기 3종.
## - 전용 무기는 weapons.owned에 함께 들어 있고(레벨, 진화 여부), 발사와 판정은 여기서 한다.
##   전사: axe(투척 도끼), shield(방패 돌진) / 마법사: fireball(화염구), frost(서리 고리) / 엘프: trap(가시 덫), wolf(늑대 소환)
## - 궁극기는 별도 키로 쓰고 쿨타임(Data.ULTS[].cd × 기술 가속)이 있다. quake(대지 분쇄), meteor(메테오), storm(화살 폭풍)
##   직업 기술 3개(Q, E, R)는 actives.gd
## 그래픽은 기존 아틀라스 프레임을 빌려 쓴다(임시). 정식 ID는 docs/ASSET_PROMPTS.md 의 skill_* 항목.

const GROUND_CAP := 128
const AIR_CAP := 220
const ICE := Color(0.55, 0.85, 1.0)
const POISON := Color(0.55, 1.0, 0.45)
const WOLF_TINT := Color(0.8, 1.0, 0.85)

## 큰 범위 충격파. 작은 도트 고리를 크게 확대하면 픽셀이 덩어리로 보여서, 퍼지는 선으로 그린다.
class RingNode:
	extends Node2D
	var rings: Array = []  # {p, r0, r1, t, dur, col, w, delay}
	var lines: Array = []  # {a, b, t, dur, col, w}
	var circles: Array = []  # 이번 프레임에만 그리는 원 [p, r, col, w]

	var segs: Array = []  # 이번 프레임에만 그리는 선 [a, b, col, w]
	var ells: Array = []  # 이번 프레임에만 그리는 납작한 타원 [p, rx, ry, col, w] (발밑 표시)
	static var _unit := PackedVector2Array()

	func ellipse(p: Vector2, rx: float, ry: float, col: Color, w: float) -> void:
		if ells.size() < 192:
			ells.append([p, rx, ry, col, w])

	func circle(p: Vector2, r: float, col: Color, w: float) -> void:
		if circles.size() < 160:
			circles.append([p, r, col, w])

	func seg(a: Vector2, b: Vector2, col: Color, w: float) -> void:
		if segs.size() < 256:
			segs.append([a, b, col, w])

	func add_line(a: Vector2, b: Vector2, dur: float, col: Color, w: float) -> void:
		if lines.size() < 16:
			lines.append({"a": a, "b": b, "t": 0.0, "dur": dur, "col": col, "w": w})

	func add(p: Vector2, r0: float, r1: float, dur: float, col: Color, w: float, delay: float = 0.0) -> void:
		if rings.size() < 48:
			rings.append({"p": p, "r0": r0, "r1": r1, "t": -delay, "dur": dur, "col": col, "w": w})

	func step(dt: float) -> void:
		var n := 0
		for r in rings:
			r["t"] += dt
			if r["t"] < r["dur"]:
				rings[n] = r
				n += 1
		rings.resize(n)
		n = 0
		for l in lines:
			l["t"] += dt
			if l["t"] < l["dur"]:
				lines[n] = l
				n += 1
		lines.resize(n)
		queue_redraw()

	func _draw() -> void:
		for c in circles:
			draw_arc(c[0], c[1], 0.0, TAU, 48, c[2], c[3])
		circles.clear()
		for sg in segs:
			draw_line(sg[0], sg[1], sg[2], sg[3])
		segs.clear()
		if not ells.is_empty():
			if _unit.is_empty():
				for i in 21:
					_unit.append(Vector2.from_angle(float(i) / 20.0 * TAU))
			var pts := PackedVector2Array()
			pts.resize(_unit.size())
			for e in ells:
				var c: Vector2 = e[0]
				for i in _unit.size():
					pts[i] = c + Vector2(_unit[i].x * e[1], _unit[i].y * e[2])
				draw_polyline(pts, e[3], e[4])
			ells.clear()
		for l in lines:
			var k: float = l["t"] / l["dur"]
			var c: Color = l["col"]
			draw_line(l["a"], l["b"], Color(c.r, c.g, c.b, (1.0 - k) * 0.4), l["w"] * 3.0 * (1.0 - k))
			draw_line(l["a"], l["b"], Color(1, 1, 1, 1.0 - k), l["w"] * (1.0 - k * 0.7))
		for r in rings:
			if r["t"] < 0.0:
				continue
			var k: float = r["t"] / r["dur"]
			var e := 1.0 - pow(1.0 - k, 3.0)
			var rad: float = lerpf(r["r0"], r["r1"], e)
			var c: Color = r["col"]
			var w: float = r["w"] * (1.0 - 0.6 * k)
			draw_arc(r["p"], rad, 0.0, TAU, 64, Color(c.r, c.g, c.b, c.a * (1.0 - k) * 0.35), w * 2.6)
			draw_arc(r["p"], rad, 0.0, TAU, 64, Color(c.r, c.g, c.b, c.a * (1.0 - k)), w)


## 기술 조준 가이드 그림(docs/atlas/63). 그림이 있으면 더하기 섞기로 그리고 코드가 움직인다:
## 띠 위로 화살표 무늬가 흐르고(aim_flow), 화살촉이 고동치고, 사거리 원과 발밑 고리 둘이 서로 반대로 돌고, 끝 불꽃 8칸 시트가 돈다.
## 그림이 없으면 ok()가 false라 main._draw_aim이 선으로 그린다.
class AimNode:
	extends Node2D
	static var tex := {}
	static var loaded := false
	var on := false
	var a := Vector2.ZERO
	var dir := Vector2.RIGHT
	var ln := 0.0
	var w := 0.0
	var col := Color.WHITE
	var t := 0.0  # 누르기 시작한 뒤 시간(나타나는 연출, 회전, 흐름)

	func _ready() -> void:
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m
		texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED  # 흐름 무늬를 가로로 이어 붙인다
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_process(false)

	static func ok() -> bool:
		if not loaded:
			loaded = true
			for k in ["band", "flow", "head", "range", "origin", "runes", "spark"]:
				var p := "res://assets/ui/aim_%s.png" % k
				if ResourceLoader.exists(p):
					tex[k] = load(p)
		return tex.has("band")

	func show_aim(p: Vector2, d: Vector2, length: float, half_w: float, c: Color) -> void:
		if not on:
			t = 0.0
		on = true
		a = p
		dir = d
		ln = length
		w = half_w
		col = c
		set_process(true)

	func hide_aim() -> void:
		if on:
			on = false
			set_process(false)
			queue_redraw()

	func _process(dt: float) -> void:
		t += dt
		queue_redraw()

	func _ring(k: String, r: float, rot: float, c: Color) -> void:
		if not tex.has(k):
			return
		var tx: Texture2D = tex[k]
		draw_set_transform(a, rot, Vector2.ONE)
		draw_texture_rect(tx, Rect2(-Vector2(r, r), Vector2(r, r) * 2.0), false, c)

	func _draw() -> void:
		if not on or not ok():
			return
		# 처음 누를 때: 0.18초 동안 밝아지고 발밑 고리가 1.6배에서 줄어든다
		var intro := clampf(t / 0.18, 0.0, 1.0)
		var e := 1.0 - pow(1.0 - intro, 3.0)
		var c := Color(col.r, col.g, col.b, 0.95 * e)
		# 사거리 원: 천천히 돈다
		_ring("range", ln, t * TAU / 10.0, Color(c, 0.4 * e))
		# 발밑: 안쪽 고리 시계 방향, 룬 고리 반대 방향
		var orr := maxf(w * 1.3, 34.0) * lerpf(1.6, 1.0, e)
		_ring("origin", orr, t * 1.6, c)
		_ring("runes", orr * 1.25, -t * 0.9, Color(c, 0.8 * e))
		draw_set_transform(a, dir.angle(), Vector2.ONE)
		var hl := 0.0
		if tex.has("head"):
			hl = minf(w * 2.0, ln * 0.35)
		# 띠는 앞으로 뻗어 나가며 나타난다
		var body := (ln - hl) * e
		var bt: Texture2D = tex["band"]
		draw_texture_rect(bt, Rect2(Vector2(0, -w * 1.1), Vector2(body, w * 2.2)), false, Color(c, 0.7 * e))
		# 흐름 무늬: 이어 붙인 타일이 기술 방향으로 흐른다(초당 무늬 한 칸 반)
		if tex.has("flow") and body > 1.0:
			var ft: Texture2D = tex["flow"]
			var fs := ft.get_size()
			var fh := w * 1.6
			var px_per_unit := fs.y / fh  # 화면 1픽셀이 무늬 그림 몇 픽셀인지
			var off := fmod(t * 1.5 * fs.x / 3.0, fs.x)  # 무늬 하나 = 그림 폭의 1/3
			var src := Rect2(Vector2(-off, 0), Vector2(body * px_per_unit, fs.y))
			draw_texture_rect_region(ft, Rect2(Vector2(0, -fh * 0.5), Vector2(body, fh)), src, Color(c, 0.85 * e))
		# 화살촉: 크기·밝기 고동
		if hl > 0.0:
			var pulse := 0.5 + 0.5 * sin(t * TAU * 2.5)
			var hs := 1.0 + 0.06 * pulse
			var ht: Texture2D = tex["head"]
			var hx := body
			draw_texture_rect(ht, Rect2(Vector2(hx, -w * 1.25 * hs), Vector2(hl * hs, w * 2.5 * hs)), false, Color(c, (0.75 + 0.25 * pulse) * e))
		# 끝 불꽃: 8칸 시트를 초당 12프레임으로 반복
		if tex.has("spark"):
			var st: Texture2D = tex["spark"]
			var cell := st.get_size().y
			var nf := maxi(1, int(st.get_size().x / cell))
			var f := int(t * 12.0) % nf
			var sr := maxf(w * 1.2, 30.0)
			draw_texture_rect_region(st, Rect2(Vector2(body + hl * 0.8 - sr, -sr), Vector2(sr, sr) * 2.0), Rect2(f * cell, 0, cell, cell), c)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

var g
var rings := RingNode.new()
var aim_node := AimNode.new()
var ground: MM  # 몬스터 아래 (덫)
var air: MM  # 몬스터 위 (도끼, 화염구, 늑대, 운석, 화살)
var t := 0.0
var cds := {}

var axes: Array = []  # {pos, vel, life, dmg, hit, s}
var fballs: Array = []  # {pos, vel, life, lv, evo}
var patches: Array = []  # {pos, life, tick, r, dmg}
var traps: Array = []  # {pos, life, lv, evo, tick}
var wolves: Array = []  # {pos, vel, cd, face}
var dash_t := 0.0
var dash_v := Vector2.ZERO
var dash_hit: Array[int] = []
var dash_dmg := 0.0

# 궁극기
var ult := ""
## 궁극기 진화 (actives.evolve_ult, Data.ULT_EVO). 판마다 처음엔 false
var ult_evo := false
var ult_cd := 0.0  # 남은 쿨타임(초)
var ult_t := 0.0
var ult_buzz_t := 0.0   # 궁극기 동안 이어지는 진동 간격
var spawn_t := 0.0
var meteors: Array = []  # {pos, t}
var rain: Array = []  # {pos, t}

## 그림 한 종류. 직업 아틀라스(c=true) 또는 공용 아틀라스의 프레임 목록과 표시 보정값
class Spr:
	var c := false
	var uvs: Array[Vector4] = []
	var sz: Array[Vector2] = []
	var k := 1.0
	var tint := Color.WHITE
	var rot := 0.0
	var spin := false

	func ok() -> bool:
		return not uvs.is_empty()

	func fi(time: float, fps: float) -> int:
		return int(time * fps) % uvs.size()


## 기술 그림 후보: [ID, 배율, 색, 추가 회전, 회전시켜 돌리기]. 앞의 것이 정식 그림(직업 아틀라스, docs/atlas/28~32),
## 뒤의 것이 지금 쓰는 임시 그림(공용 아틀라스). 정식 그림이 들어오면 코드 수정 없이 바뀐다.
const SPRITES := {
	"axe": [["proj_axe", 1.0], ["proj_orbit_blade", 1.1, Color(1.0, 0.82, 0.6), 0.0, true]],
	"axe_evo": [["proj_axe_evo", 1.0], ["proj_orbit_blade", 1.5, Color(1.0, 0.82, 0.6), 0.0, true]],
	"fireball": [["proj_fireball", 0.7], ["es_fireball", 1.25]],
	"fireball_evo": [["proj_fireball_evo", 0.75], ["es_fireball", 1.6]],
	"meteor": [["ult_meteor", 1.0], ["es_fireball", 3.0, Color.WHITE, PI]],
	"rain": [["ult_arrow_rain", 1.0], ["proj_arrow", 1.1, Color(1.0, 1.0, 0.8), PI / 2.0]],
	"wolf": [["ally_wolf_gallop", 1.0], ["ally_wolf_run", 1.0], ["mon_wolf_move", 1.0, Color(0.8, 1.0, 0.85)]],
	"trap": [["skill_trap", 1.0], ["fx_summon_rune_0", 0.6, Color(0.55, 1.0, 0.45)]],
	"trap_evo": [["skill_trap_evo", 1.0], ["fx_summon_rune_0", 0.9, Color(0.55, 1.0, 0.45)]],
	# classes.gd (마법사 원소 구, 성전사, 네크로맨서)
	"orb_fire": [["proj_orb_fire", 0.5], ["fx_puff", 2.2, Color(1.0, 0.55, 0.25)]],
	"orb_ice": [["proj_orb_ice", 0.5], ["fx_puff", 2.2, Color(0.45, 0.8, 1.0)]],
	"orb_shock": [["proj_orb_shock", 0.5], ["fx_puff", 2.2, Color(1.0, 0.92, 0.35)]],
	"hammer": [["proj_hammer", 1.0], ["proj_orbit_blade", 0.9, Color(1.0, 0.9, 0.5), 0.0, true]],
	"hammer_evo": [["proj_hammer_evo", 1.0], ["proj_orbit_blade", 1.3, Color(1.0, 0.8, 0.3), 0.0, true]],
	"spear": [["proj_bone_spear", 1.0], ["es_bone", 1.4, Color(0.8, 1.0, 0.8)]],
	"skel": [["ally_skeleton_shamble", 1.0], ["ally_skeleton_walk", 1.0], ["mon_skeleton_move", 1.0, Color(0.6, 1.0, 0.6)]],
	"skel_lord": [["ally_skeleton_lord_shamble", 1.0], ["ally_skeleton_lord_walk", 1.0], ["mon_skeleton_elite_move", 0.9, Color(0.6, 1.0, 0.6)]],
	"corpse": [["fx_corpse", 0.6], ["prop_bones_0", 0.7, Color(0.7, 0.9, 0.7)]],
	# 유물 (relics.gd). 정식 그림 relic_<종류>는 공용 아틀라스(docs/atlas/39_relics.md)
	"relic_blade": [["relic_blade", 1.0], ["proj_orbit_blade", 1.0]],
	"relic_axe_ring": [["relic_axe_ring", 1.0], ["proj_axe", 0.9], ["proj_orbit_blade", 1.2, Color(1.0, 0.8, 0.6)]],
	"relic_flail": [["relic_flail", 1.0], ["proj_orbit_blade", 1.6, Color(0.7, 0.7, 0.85)]],
	"relic_fire_orb": [["relic_fire_orb", 1.0], ["proj_orb_fire", 0.6], ["fx_puff", 2.4, Color(1.0, 0.5, 0.2)]],
	"relic_frost_shard": [["relic_frost_shard", 1.0], ["proj_orb_ice", 0.5], ["fx_puff", 2.0, Color(0.55, 0.85, 1.0)]],
	"relic_spark_orb": [["relic_spark_orb", 1.0], ["proj_orb_shock", 0.6], ["fx_puff", 2.4, Color(1.0, 0.92, 0.4)]],
	"relic_wind_leaf": [["relic_wind_leaf", 1.0], ["proj_arrow", 0.8, Color(0.6, 1.0, 0.6)]],
	"relic_thorn_seed": [["relic_thorn_seed", 1.0], ["fx_puff", 2.0, Color(0.5, 0.9, 0.3)]],
	"relic_hawk_feather": [["relic_hawk_feather", 1.0], ["proj_arrow_evo", 0.8, Color(0.85, 0.95, 1.0)]],
	"relic_light_hammer": [["relic_light_hammer", 1.0], ["proj_hammer", 0.8], ["proj_orbit_blade", 1.0, Color(1.0, 0.9, 0.5)]],
	"relic_holy_shield": [["relic_holy_shield", 1.0], ["fx_guard_0", 0.6, Color(1.0, 0.95, 0.7)]],
	"relic_stigma_orb": [["relic_stigma_orb", 1.0], ["fx_puff", 2.2, Color(1.0, 0.85, 0.4)]],
	"relic_skull": [["relic_skull", 1.0], ["es_bone", 1.5, Color(0.85, 1.0, 0.85)]],
	"relic_soul_flame": [["relic_soul_flame", 1.0], ["fx_soul_wisp", 0.8], ["fx_puff", 2.2, Color(0.5, 1.0, 0.6)]],
	"relic_bone_blade": [["relic_bone_blade", 1.0], ["es_bone", 1.2, Color(0.95, 0.95, 0.85)]],
	"relic_pick": [["relic_pickup", 1.0], ["icon_orbit_blade", 1.0]],
	# 줍는 소모 아이템 (loot.gd). 정식 그림은 docs/atlas/46_loot_items.md
	"loot_potion": [["item_mana_potion", 1.0], ["pick_heart", 0.85, Color(0.45, 0.7, 1.0)]],
	"loot_crystal": [["item_ult_crystal", 1.0], ["pick_xp_l", 1.8, Color(1.0, 0.72, 0.3)]],
	"loot_heal": [["item_heal_potion", 1.0], ["pick_heart", 0.85, Color(1.0, 0.45, 0.45)]],
	"loot_coin": [["pick_gold", 0.8], ["pick_xp_l", 1.0, Color(1.0, 0.8, 0.25)]],
	"loot_pouch": [["item_gold_pouch", 0.45], ["icon_gold", 0.6]],
	# 공격 동작, 상태 표시 (정식 그림이 없으면 기존 표시를 쓴다)
	"wolf_bite": [["ally_wolf_bite", 1.0]],
	"skel_atk": [["ally_skeleton_atk", 1.0]],
	"skel_lord_atk": [["ally_skeleton_lord_atk", 1.0]],
	# 동료 움직임 (docs/atlas/50_ally_motion.md). 없으면 달리기/걷기 그림으로 대신한다
	"wolf_idle": [["ally_wolf_idle", 1.0]],
	"wolf_trot": [["ally_wolf_trot", 1.0]],
	"wolf_leap": [["ally_wolf_leap", 1.0]],
	"wolf_howl": [["ally_wolf_howl", 1.0]],
	"skel_idle": [["ally_skeleton_idle", 1.0]],
	# 해골 등급 그림(docs/atlas/64 시트 6). 없으면 기본 해골에 색·크기만 바꿔 쓴다(classes.SKEL_TIER_*)
	"skel_t1": [["ally_skeleton_t1_walk", 1.0]], "skel_t1_atk": [["ally_skeleton_t1_atk", 1.0]], "skel_t1_idle": [["ally_skeleton_t1_idle", 1.0]],
	"skel_t2": [["ally_skeleton_t2_walk", 1.0]], "skel_t2_atk": [["ally_skeleton_t2_atk", 1.0]], "skel_t2_idle": [["ally_skeleton_t2_idle", 1.0]],
	"skel_lord_idle": [["ally_skeleton_lord_idle", 1.0]],
	"holy_aura": [["fx_holy_aura", 1.0]],
	"rage_aura": [["fx_rage_aura", 1.0]],
	"focus_ready": [["fx_focus_ready", 1.0]],
	"focus_arrow": [["proj_focus_arrow", 1.0]],
	"status_1": [["fx_status_fire", 0.8]],
	"status_2": [["fx_status_ice", 0.8]],
	"status_3": [["fx_status_shock", 0.8]],
}

var base_atlas: AtlasData
## 직업 전용 아틀라스(없으면 null)
var ca: AtlasData
var ground_c: MM  # 직업 아틀라스 그림용 (바닥)
var air_c: MM  # 직업 아틀라스 그림용 (공중)
var spr := {}
var _n := [0, 0, 0, 0]  # ground, ground_c, air, air_c 의 이번 프레임 개수


func _init(game, atlas: AtlasData, mat: Material) -> void:
	g = game
	base_atlas = atlas
	ground = MM.new(atlas.texture, mat, GROUND_CAP)
	air = MM.new(atlas.texture, mat, AIR_CAP)
	ground_c = MM.new(atlas.texture, mat, GROUND_CAP)
	air_c = MM.new(atlas.texture, mat, AIR_CAP)
	rings.add_child(aim_node)
	set_class_atlas(null)


## 직업이 바뀔 때 main.gd가 부른다. 기술 그림을 정식 → 임시 순서로 다시 고른다.
func set_class_atlas(a: AtlasData) -> void:
	ca = a
	var tex: Texture2D = a.texture if a != null else base_atlas.texture
	ground_c.node.texture = tex
	air_c.node.texture = tex
	for key in SPRITES:
		spr[key] = _resolve(SPRITES[key])
		if key.begins_with("wolf") or key.begins_with("skel"):
			spr[key].k *= Cfg.BODY_K  # 소환수도 주인공·몬스터처럼 110%


func _resolve(cands: Array) -> Spr:
	var out := Spr.new()
	for c in cands:
		var id: String = c[0]
		for pair in [[ca, true], [base_atlas, false]]:
			var at: AtlasData = pair[0]
			if at == null:
				continue
			if at.has_frame(id):
				out.uvs = [at.uv(id)]
				out.sz = [at.world_size(id)]
			elif at.has_anim(id):
				out.uvs = at.uvs(id)
				out.sz = at.world_sizes(id)
			else:
				continue
			out.c = pair[1]
			out.k = c[1] if c.size() > 1 else 1.0
			out.tint = c[2] if c.size() > 2 else Color.WHITE
			out.rot = c[3] if c.size() > 3 else 0.0
			out.spin = c[4] if c.size() > 4 else false
			return out
	return out


## 아군 공격 동작 길이(초)와 남은 시간으로 고르는 프레임
const ATK_T := 0.2


func atk_frame(s: Spr, left: float) -> int:
	return clampi(int((1.0 - left / ATK_T) * s.uvs.size()), 0, s.uvs.size() - 1)


## 공중 그림 한 장. alpha만 바꿀 수 있고 색은 Spr.tint
## 내 소환수 표시 색 (엘프 늑대·정령, 다른 직업 소환수)
const OWN_ELF := Color(0.55, 1.0, 0.4)


## 내 소환수 표시: 발밑 납작한 고리(숨 쉬듯), 머리 위 아래를 가리키는 표식(둥실), 주인과 잇는 가는 실(최대 12개).
## s는 몸 크기 배율, ph는 개체마다 다른 위상. 그린 실 개수를 돌려준다(다음 호출에 넘긴다)
func own_mark(p0: Vector2, s0: float, col: Color, ph: float, tethers: int, a0: float = 1.0) -> int:
	var rr: RingNode = rings
	var br := 1.0 + 0.08 * sin(t * 4.0 + ph)
	rr.ellipse(p0 + Vector2(0, 14.0 * s0), 15.0 * s0 * br, 5.5 * s0 * br, Color(col, 0.9 * a0), 3.0)
	rr.ellipse(p0 + Vector2(0, 14.0 * s0), 9.0 * s0 * br, 3.2 * s0 * br, Color(1.0, 1.0, 0.9, 0.55 * a0), 2.0)
	var hy := p0.y - 30.0 * s0 - 3.0 * sin(t * 3.0 + ph)
	var mc := Color(col, 0.95 * a0)
	rr.seg(Vector2(p0.x - 5.0, hy - 4.0), Vector2(p0.x + 5.0, hy - 4.0), mc, 2.5)
	rr.seg(Vector2(p0.x - 5.0, hy - 4.0), Vector2(p0.x, hy + 3.0), mc, 2.5)
	rr.seg(Vector2(p0.x + 5.0, hy - 4.0), Vector2(p0.x, hy + 3.0), mc, 2.5)
	var pp: Vector2 = g.ppos
	var d0 := p0 - pp
	if tethers < 12 and d0.length() < 360.0 and d0.length() > 24.0:
		tethers += 1
		var a := pp - Vector2(0, 14)
		var b := p0 - Vector2(0, 8.0 * s0)
		var side := Vector2(-(b - a).y, (b - a).x).normalized() * 5.0
		var mid := (a + b) * 0.5 + side * sin(t * 5.0 + ph)
		var tc := Color(col, 0.22 * a0)
		rr.seg(a, mid, tc, 1.5)
		rr.seg(mid, b, tc, 1.5)
		var k := fmod(t * 0.9 + ph * 0.25, 1.0)
		var q := a.lerp(mid, k * 2.0) if k < 0.5 else mid.lerp(b, k * 2.0 - 1.0)
		rr.circle(q, 1.5, Color(1.0, 1.0, 0.85, 0.7 * a0), 2.5)
	return tethers


func _air(s: Spr, x: float, y: float, scale_x: float, scale_y: float, rot: float, f: int, alpha: float = 1.0, tint := Color.WHITE) -> void:
	var slot := 3 if s.c else 2
	if _n[slot] >= AIR_CAP:
		return
	var mm: MM = air_c if s.c else air
	var col := s.tint * tint
	col.a *= alpha
	mm.put(_n[slot], x, y, s.sz[f].x * s.k * scale_x, s.sz[f].y * s.k * scale_y, rot + s.rot, s.uvs[f], col)
	_n[slot] += 1


func _ground(s: Spr, x: float, y: float, scale_x: float, scale_y: float, f: int, alpha: float) -> void:
	var slot := 1 if s.c else 0
	if _n[slot] >= GROUND_CAP:
		return
	var mm: MM = ground_c if s.c else ground
	var col := s.tint
	col.a *= alpha
	mm.put(_n[slot], x, y, s.sz[f].x * s.k * scale_x, s.sz[f].y * s.k * scale_y, s.rot, s.uvs[f], col)
	_n[slot] += 1


func reset(char_id: String) -> void:
	t = 0.0
	cds.clear()
	for a in [axes, fballs, patches, traps, wolves, meteors, rain, rings.rings, rings.lines]:
		a.clear()
	dash_t = 0.0
	ult = Data.CHAR_ULT.get(char_id, "")
	# 판을 시작하면 바로 쓸 수 있다
	ult_cd = 0.0
	ult_t = 0.0
	ult_charges = Data.ULT_BASE_CHARGES + Save.level("ult_cap")
	ult_used = 0
	ult_lv = 0
	auto_t = 0.0


## 궁극기 남은 횟수, 이번 판에 쓴 횟수
var ult_charges := 0
var ult_used := 0
var auto_t := 0.0


func add_charge(n: int, msg: String = "") -> void:
	if ult == "":
		return
	ult_charges = mini(Data.ULT_CHARGE_CAP, ult_charges + n)
	if msg != "":
		g.toast(TranslationServer.translate(msg) + "  (%d)" % ult_charges, Color(1.0, 0.75, 0.3))
	g.sfx.play("magic", -4.0)
	g.fx_play(true, [["fx_evolve", 0.8], ["fx_hit_ring", 1.6, Color(1.0, 0.75, 0.3)]], g.ppos - Vector2(0, 30), 50.0)


# ---------- 궁극기 ----------
## 궁극기 위력 배율. 쿨타임이 길어서(90~120초) 한 번의 위력을 키운다. classes.gd의 신의 심판도 이 값을 쓴다
const ULT_POWER := 1.5
## 궁극기 레벨(판 중 강화 점수로 올림, 0~ULT_LV_MAX): 레벨마다 위력 +15%, 쿨타임 -6%, Lv3 사용 +1회, Lv5 진화
const ULT_LV_MAX := 5
var ult_lv := 0


func upow() -> float:
	return ULT_POWER * (1.0 + 0.15 * ult_lv)
## 처치하면 남은 쿨타임이 줄어든다 (일반 0.08초, 엘리트 2초). 초당 최대 0.5초까지만 줄어 많아야 1.5배 빨라진다.
const KILL_CUT := 0.08
const ELITE_CUT := 2.0
var cut_budget := 0.0


func on_kill(elite: bool) -> void:
	if ult == "" or ult_t > 0.0 or ult_cd <= 0.0:
		return
	var v := minf(cut_budget, ELITE_CUT if elite else KILL_CUT)
	cut_budget -= v
	ult_cd = maxf(0.0, ult_cd - v)


## 자동 사용: 횟수가 정해져 있어서 위험할 때만 쓴다 (보스, 체력 절반 아래, 주변에 적이 많을 때)
func _auto_ult_ok() -> bool:
	if g.boss.active or g.php < g.max_hp * 0.5 or ult_charges >= 3:
		return true
	return g.monsters.query(g.ppos.x, g.ppos.y, 220.0) >= 45


## 지금 능력치로 계산한 전체 쿨타임
func ult_max() -> float:
	return float(Data.ULTS[ult]["cd"]) * g.scdr * (1.0 - 0.06 * ult_lv) if ult != "" else 1.0


func is_ready() -> bool:
	return ult != "" and ult_t <= 0.0 and ult_cd <= 0.0 and ult_charges > 0


## 준비된 정도 0~1 (1이면 준비됨)
func ratio() -> float:
	return 1.0 if ult_t > 0.0 else clampf(1.0 - ult_cd / ult_max(), 0.0, 1.0)


## 발동 성공 시 true
func try_cast() -> bool:
	if not is_ready() or g.state != Main.State.PLAYING or g.actives.spinning():
		return false
	ult_cd = ult_max()
	ult_charges -= 1
	ult_used += 1
	# 대규모 공격: 시전 순간 길고 센 진동, 궁극기 동안 묵직한 진동이 이어진다(_update_ult)
	g.vibrate(280, 1.0)
	g.fx.ult_shake(0.75)
	ult_buzz_t = 0.4
	g.hero_play("atk")
	g.sfx.layer("ul_" + g.char_id, 0.0, 500)
	Ach.unlock("ult_1")
	match ult:
		"quake":
			# (2026-12-11 "더 티 나게") 기 모으기(0.3초: 금빛 고리가 안으로 조여 듦, 땅의 돌이 떠오름) → 내려찍기(화면 번쩍임,
			# 사방 12줄 균열, 충격파 세 겹) → 여진 세 번(주변 아무 곳). 진화(세계 분쇄): 내려찍기 세 번 + 용암
			ult_t = 2.2
			var pp0: Vector2 = g.ppos
			for k in 3:
				rings.add(pp0, 300.0 * g.area - 80.0 * k, 16.0, 0.3, Color(1.0, 0.82, 0.4, 0.9), 6.0, 0.06 * k)
			for k in 8:
				g.fx_play(true, [["ult_quake_rock", 0.6, Color.WHITE, false], ["fx_dust", 1.0]], pp0 + Vector2.from_angle(TAU * k / 8.0) * 120.0, 60.0, 0.0, 1.0, 0.0, 0.02 * k)
			g.actives._pose("power")
			g.actives.later.append({"t": g.actives.t + 0.3, "f": func(): _quake_slam()})
			for k in 3:
				g.actives.later.append({"t": g.actives.t + 0.95 + 0.4 * k, "f": func(): _aftershock()})
			if ult_evo:
				ult_t = 2.6
				g.actives.later.append({"t": g.actives.t + 0.75, "f": func(): _quake(1.25)})
				g.actives.later.append({"t": g.actives.t + 1.2, "f": func(): _quake(1.5, true)})
				g.fx_play(false, [["ux_worldbreak", 2.0]], g.ppos + Vector2(0, 10), 70.0, 0.0, 1.0, 0.0, 0.0, 1, true)
		"meteor":
			ult_t = 5.0 if ult_evo else 3.0
			spawn_t = 0.0
			if ult_evo:
				g.fx_play(true, [["ux_starfall", 2.0]], g.ppos - Vector2(0, 60), 70.0, 0.0, 1.0, 0.0, 0.0, 1, true)
			g.fx_play(true, [["fx_summon_portal", 1.6, Color(1.0, 0.6, 0.3)]], g.ppos - Vector2(0, 40), 60.0, 0.0, 1.0, 0.0, 0.0, 1, true)
			g.sfx.ult_skill("ult_meteor", "fire")
		"storm":
			ult_t = 6.0 if ult_evo else 4.0
			spawn_t = 0.0
			if ult_evo:
				g.fx_play(true, [["ux_skyhunt", 2.0]], g.ppos - Vector2(0, 30), 70.0, 0.0, 1.0, 0.0, 0.0, 1, true)
			g.sfx.ult_skill("ult_storm", "wind")
		"divine", "legion":
			ult_t = g.cls.cast_ult(ult)
	_ult_flourish(true)
	_ult_show()
	g.ui.ult_cutin(g.char_id, TranslationServer.translate(Data.ULTS[ult]["name"]))
	ult_fx_t = 0.2
	g.toast(TranslationServer.translate(Data.ULTS[ult]["name"]) + "!", Color(1.0, 0.86, 0.3))
	return true


var _quake_rage := 1.0


## 대지 분쇄 내려찍기: 본 충격 + 화면 번쩍임 + 사방 균열 + 충격파 세 겹
func _quake_slam() -> void:
	if g.state != Main.State.PLAYING:
		return
	var pp: Vector2 = g.ppos
	_quake()
	var r: float = 320.0 * g.area
	for k in 12:
		var d := Vector2.from_angle(TAU * k / 12.0 + randf() * 0.2)
		rings.add_line(pp, pp + d * r * randf_range(0.85, 1.15), 0.6, Color(1.0, 0.6, 0.25, 0.95), 7.0)
		g.fx_play(false, [["fx_ground_crack", 1.6, Color(1.0, 0.7, 0.4)]], pp + d * r * 0.5, 60.0, d.angle(), 1.0, 0.3, 0.02 * k)
	for k in 3:
		rings.add(pp, 30.0, r * (1.0 + 0.35 * k), 0.55, Color(1.0, 0.85 - 0.15 * k, 0.45, 0.9), 10.0 - 2.5 * k, 0.1 * k)
	g.ui.lvl_flash.color = Color(1.0, 0.85, 0.55, 0.55)
	g.ui.lvl_flash.create_tween().tween_property(g.ui.lvl_flash, "color:a", 0.0, 0.5)
	g.fx.ult_shake(1.0)
	g.vibrate(320, 1.0)


## 여진: 주변 아무 곳(적이 있으면 적 쪽)에 작은 충격
func _aftershock() -> void:
	if g.state != Main.State.PLAYING:
		return
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var c := m.query(pp.x, pp.y, 360.0)
	var q: Vector2 = m.pos[m.qbuf[randi() % c]] if c > 0 else pp + Vector2.from_angle(randf() * TAU) * 200.0
	var r: float = 130.0 * g.area
	_aoe(q, r, (40.0 + 3.0 * g.plevel) * g.might * upow(), 380.0)
	g.fx_play(false, [["ult_quake", 0.55], ["fx_ground_crack", 1.4]], q + Vector2(0, 8), 70.0, 0.0, 1.0, 0.2, 0.0, 1, true)
	rings.add(q, 10.0, r, 0.4, Color(1.0, 0.7, 0.35), 7.0)
	g.fx.ult_shake(0.45)
	g.vibrate(120, 0.8)
	g.sfx.play("slam", -4.0, 100)


func _quake(kr: float = 1.0, lava: bool = false) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var r: float = 320.0 * g.area * kr
	if kr == 1.0:
		_quake_rage = g.cls.use_rage_for_quake()
	var dmg: float = (90.0 + 6.0 * g.plevel) * g.might * upow() * _quake_rage * (0.6 if kr > 1.0 else 1.0)
	if lava:
		for s in 10:
			var q := pp + Vector2.from_angle(TAU * s / 10.0 + randf() * 0.3) * r * randf_range(0.3, 0.8)
			g.actives.zones.append({"kind": "fire", "pos": q, "r": 50.0 * g.area, "life": 3.0, "tick": 0.1 * s, "gap": 0.35,
				"dmg": (20.0 + 2.0 * g.plevel) * g.might, "st": Monsters.ST_BURN, "st_t": 2.0, "st_v": (6.0 + 0.6 * g.plevel) * g.might,
				"col": Color(1.0, 0.45, 0.15)})
	var cnt := m.query(pp.x, pp.y, r)
	var hit_list := PackedInt32Array()
	hit_list.resize(cnt)
	for k in cnt:
		hit_list[k] = m.qbuf[k]
	for i in hit_list:
		var d := m.pos[i] - pp
		var dl := maxf(d.length(), 1.0)
		g.hit(i, dmg, d.x / dl, d.y / dl, 520.0)
		m.slow(i, 0.0, 1.6)
	g.fx_play(false, [["ult_quake"], ["fx_ground_crack", 2.2]], pp + Vector2(0, 12), 70.0, 0.0, 1.0, 0.4, 0.0, 1, true)
	for k in 5:
		var a := TAU * k / 5.0 + randf() * 0.5
		g.fx_play(false, [["ult_quake_rock", 1.0, Color.WHITE, false], ["fx_ground_crack", 1.3, Color(1, 1, 1, 0.85)]], pp + Vector2.from_angle(a) * r * 0.55, 70.0, a, 1.0, 0.2, 0.05 * k, 1, true)
	rings.add(pp, 20.0, r, 0.45, Color(1.0, 0.78, 0.45), 9.0)
	rings.add(pp, 10.0, r * 0.65, 0.4, Color.WHITE, 5.0, 0.08)
	g.fx.add_hitstop(0.14)
	g.sfx.ult_skill("ult_quake", "boom")


## 궁극기 덧 이펙트(2026-12-13 "궁극기는 이펙트 라이브러리를 더 활용"): 시전 순간 주인공 둘레 3겹(start),
## 지속 중 0.16초마다 주변 적 자리에 하나씩(tick, 돌아가며). 후보 목록이라 그림이 없으면 대체 그림을 쓴다
const GOLD_U := Color(1.0, 0.85, 0.35)
const ULT_FX := {
	"quake": {"start": [[["sx_slam", 2.2], ["fx_rage_burst", 2.6]], [["fx_rage_aura", 2.0], ["au_rage", 1.6]], [["fx_levelup_pillar", 1.6, Color(1.0, 0.4, 0.2)]]],
		"tick": [[["fx_ground_crack", 1.6, Color(1.0, 0.6, 0.35)]], [["ult_quake_rock", 0.8, Color.WHITE, false], ["fx_death_smoke", 1.4]], [["fx_rage_burst", 1.0], ["fx_hit_ring", 1.8, Color(1.0, 0.5, 0.25)]]]},
	"meteor": {"start": [[["fx_summon_portal", 2.6, Color(1.0, 0.55, 0.25)]], [["fx_special_mage", 2.2], ["au_power", 1.6]], [["sx_overload", 1.6], ["fx_levelup_ring", 2.2, Color(1.0, 0.6, 0.3)]]],
		"tick": [[["fx_fire_patch", 1.2], ["fx_death_fire", 1.2]], [["fx_react_overload", 1.1], ["fx_fire_burst", 0.9]], [["fx_orb_pop_fire", 1.4], ["fx_hit_ring", 1.8, Color(1.0, 0.6, 0.3)]]]},
	"storm": {"start": [[["sx_windwalk", 1.8], ["fx_spirit_gust", 2.0]], [["fx_special_elf", 2.2], ["au_wind", 1.6]], [["sx_hawkeye", 1.6], ["fx_levelup_ring", 2.2, Color(0.6, 1.0, 0.5)]]],
		"tick": [[["fx_arrow_rain_hit", 1.1], ["fx_arrow_hit", 1.4]], [["fx_focus_hit", 1.1], ["fx_hit_spark", 1.6]], [["fx_trap_snap", 0.9], ["fx_hit_ring", 1.6, Color(0.6, 1.0, 0.5)]]]},
	"divine": {"start": [[["skill_sanctuary", 1.6], ["fx_levelup_ring", 2.6, GOLD_U]], [["fx_special_paladin", 2.2], ["au_heal", 1.6]], [["fx_holy_aura", 2.0], ["fx_levelup_pillar", 1.6, GOLD_U]]],
		"tick": [[["fx_hammer_burst", 1.2], ["fx_hit_crit", 1.6, GOLD_U]], [["fx_faith_gain", 1.4], ["fx_levelup_pillar", 0.9, GOLD_U]], [["fx_hammer_hit", 1.4], ["fx_hit_ring", 2.0, GOLD_U]]]},
	"legion": {"start": [[["fx_summon_portal", 2.4, Color(0.5, 1.0, 0.6)]], [["fx_special_necromancer", 2.2], ["au_lich", 1.6]], [["fx_bone_shield", 1.6], ["fx_levelup_ring", 2.2, Color(0.5, 1.0, 0.6)]]],
		"tick": [[["fx_soul_wisp", 1.4], ["fx_death_soul", 1.4]], [["fx_corpse_explode", 1.0], ["fx_death_bone", 1.4]], [["fx_bone_hit", 1.4], ["fx_hit_ring", 1.8, Color(0.5, 1.0, 0.6)]]]},
}
var ult_fx_t := 0.0
var ult_fx_i := 0


func _ult_flourish(start: bool) -> void:
	var d: Dictionary = ULT_FX.get(ult, {})
	if d.is_empty():
		return
	var pp: Vector2 = g.ppos
	var u: String = "ufx_" + ult
	if start:
		# (2026-12-16 docs/atlas/66) 궁극기 다섯 박자 그림: 모으기 → 터짐 → 퍼짐. 그림이 없으면 건너뛰고 아래 대체 층만
		g.fx_play(true, [[u + "_charge", 1.1]], pp - Vector2(0, 12), 45.0, 0.0, 1.0, 0.0, 0.0, 2, true)
		g.fx_play(true, [[u + "_burst", 1.6]], pp - Vector2(0, 6), 55.0, 0.0, 1.0, 0.1, 0.3, 1, true)
		g.fx_play(false, [[u + "_wave", 2.2]], pp + Vector2(0, 12), 55.0, 0.0, 1.0, 0.0, 0.4, 1, true)
		var st: Array = d["start"]
		g.fx_play(false, st[0], pp + Vector2(0, 10), 45.0, 0.0, 1.0, 0.0, 0.0, 1, true)
		g.fx_play(true, st[1], pp - Vector2(0, 16), 45.0, 0.0, 1.0, 0.0, 0.05, 1, true)
		g.fx_play(true, st[2], pp - Vector2(0, 10), 45.0, 0.0, 1.0, 0.0, 0.15, 1, true)
		return
	var tk: Array = d["tick"]
	var m: Monsters = g.monsters
	var q: Vector2 = pp + Vector2.from_angle(randf() * TAU) * randf_range(80.0, 360.0)
	var c := m.query(pp.x, pp.y, 400.0)
	if c > 0:
		q = m.pos[m.qbuf[randi() % c]]
	ult_fx_i = (ult_fx_i + 1) % tk.size()
	if ult_fx_i != 0:
		# 지속 타격 그림(적 자리마다 반복). 대체 그림 셋과 번갈아
		if g.fx_play(true, [[u + "_tick", 1.0]], q - Vector2(0, 14), 50.0):
			return
	g.fx_play(true, tk[ult_fx_i], q - Vector2(0, 8), 45.0, randf() * TAU if ult_fx_i == 0 else 0.0)


## 궁극기 공통 연출(2026-12-18 "궁극기를 더 멋있게"): 시전 순간 화면이 직업 색으로 번쩍이고 카메라가 확 당겨졌다 풀리며,
## 0.3초 뒤 터지는 순간 짧은 멈춤 + 충격파 두 겹 + 사방으로 빛줄기. 궁극기 동안 발밑에 직업 색 마법진이 돈다
var ult_show_t := 0.0
var ult_show_col := Color.WHITE
const ULT_SHOW_T := 1.1


func _ult_show() -> void:
	var col: Color = Ui.CUTIN_COL.get(g.char_id, Color(1.0, 0.85, 0.4))
	ult_show_col = col
	ult_show_t = ULT_SHOW_T
	g.cam_punch(0.12)
	g.ui.lvl_flash.color = Color(col.lerp(Color.WHITE, 0.5), 0.5)
	g.ui.lvl_flash.create_tween().tween_property(g.ui.lvl_flash, "color:a", 0.0, 0.55)
	var pp: Vector2 = g.ppos
	g.actives.later.append({"t": g.actives.t + 0.3, "f": func():
		g.fx.add_hitstop(0.1)
		rings.add(g.ppos, 30.0, 420.0 * g.area, 0.5, Color(col, 0.95), 12.0)
		rings.add(g.ppos, 20.0, 300.0 * g.area, 0.45, Color(1, 1, 1, 0.85), 6.0, 0.06)
		g.cam_punch(0.07)})
	rings.add(pp, 260.0 * g.area, 30.0, 0.3, Color(col, 0.8), 6.0)


func _draw_ult_show() -> void:
	var dt: float = g.get_process_delta_time()
	var pp: Vector2 = g.ppos
	var col := ult_show_col
	if ult_show_t > 0.0:
		ult_show_t = maxf(0.0, ult_show_t - dt)
		var k := 1.0 - ult_show_t / ULT_SHOW_T  # 0 → 1
		# 빛줄기: 터지는 순간(0.27)부터 뻗어 나가며 옅어진다
		var bk := clampf((k - 0.25) / 0.75, 0.0, 1.0)
		if bk > 0.0:
			var a := (1.0 - bk) * 0.9
			for i in 20:
				var ang := TAU * i / 20.0 + t * 0.4 + (0.08 if i % 2 == 0 else 0.0)
				var d := Vector2.from_angle(ang)
				var l0 := 40.0 + 260.0 * bk
				var l1 := l0 + (180.0 if i % 2 == 0 else 110.0) * (1.0 - bk * 0.5)
				rings.seg(pp + d * l0, pp + d * l1, Color(col.lerp(Color.WHITE, 0.4), a), 6.0 if i % 2 == 0 else 3.0)
	if ult_t > 0.0 and ult != "":
		# 발밑 마법진: 두 겹 원 + 반대로 도는 눈금 12개 + 가운데 별
		var r: float = 120.0 * g.area
		var a2 := minf(1.0, ult_t * 2.0) * 0.8
		rings.circle(pp, r, Color(col, 0.55 * a2), 4.0)
		rings.circle(pp, r * 0.78, Color(col.lerp(Color.WHITE, 0.3), 0.45 * a2), 2.0)
		for i in 12:
			var d := Vector2.from_angle(TAU * i / 12.0 + t * 1.3)
			rings.seg(pp + d * r * 0.8, pp + d * r * 1.02, Color(col, 0.8 * a2), 3.0)
		for i in 5:
			var a0 := TAU * i / 5.0 - t * 0.8
			var a1 := TAU * (i + 2) / 5.0 - t * 0.8
			rings.seg(pp + Vector2.from_angle(a0) * r * 0.74, pp + Vector2.from_angle(a1) * r * 0.74, Color(col, 0.5 * a2), 2.0)


## 궁극기가 끝난 자리에 남는 흔적(잔상 그림 루프 후 사라짐)
func _ult_linger() -> void:
	g.fx_play(false, [["ufx_" + ult + "_linger", 1.8]], g.ppos + Vector2(0, 12), 90.0, 0.0, 1.0, 0.4, 0.0, 2, true)


func _update_ult(dt: float) -> void:
	# 궁극기 시간이 끝나도 이미 떨어지는 운석·화살비는 끝까지 처리한다(예전에는 여기서 멈춰 그림이 화면에 남았다)
	if ult_t <= 0.0 and meteors.is_empty() and rain.is_empty():
		return
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var casting := ult_t > 0.0
	if casting:
		ult_buzz_t -= dt
		if ult_buzz_t <= 0.0:
			ult_buzz_t = 0.35
			g.vibrate(90, 0.75)
			g.fx.ult_shake(0.3)
	if casting:
		ult_fx_t -= dt
		if ult_fx_t <= 0.0:
			ult_fx_t = 0.16
			_ult_flourish(false)
	ult_t = maxf(0.0, ult_t - dt)
	if casting and ult_t <= 0.0:
		_ult_linger()
	spawn_t -= dt
	match ult if casting else "":
		"meteor":
			while spawn_t <= 0.0 and ult_t > 0.0:
				spawn_t += 0.05 if ult_evo else 0.1
				var tgt: Vector2 = pp + Vector2(randf_range(-420, 420), randf_range(-260, 260))
				var c := m.query(tgt.x, tgt.y, 160.0)
				if c > 0:
					tgt = m.pos[m.qbuf[randi() % c]]
				meteors.append({"pos": tgt, "t": 0.45})
			# 진화(별의 종말): 마지막에 거대 운석 하나
			if ult_evo and ult_t <= 0.0:
				var big: Vector2 = g.actives._cluster(520.0)
				meteors.append({"pos": pp if big == Vector2.INF else big, "t": 0.8, "big": true})
		"storm":
			while spawn_t <= 0.0 and ult_t > 0.0:
				spawn_t += 0.045
				var c := m.query(pp.x, pp.y, 520.0)
				var tgt: Vector2 = pp + Vector2.from_angle(randf() * TAU) * randf_range(60, 420)
				if c > 0:
					tgt = m.pos[m.qbuf[randi() % c]]
				# 진화(천공의 사냥): 정예·보스를 먼저 노린다
				if ult_evo and randf() < 0.35:
					var st: int = g.actives._strongest(520.0)
					if st >= 0:
						tgt = m.pos[st]
				rain.append({"pos": tgt, "t": 0.14})
			# 끝날 때 늑대 무리가 남은 적을 덮친다
			if ult_evo and ult_t <= 0.0:
				for k in 6:
					g.actives.pets.append({"kind": "wolf", "pos": pp + Vector2.from_angle(TAU * k / 6.0) * 60.0, "life": 7.0, "tick": randf() * 0.4, "sc": 1.1, "face": 1.0})
				g.sfx.skill("sk_wolfking", "roar", -2.0)
	# 낙하 중인 운석
	var w := 0
	for e in meteors:
		e["t"] -= dt
		if e["t"] > 0.0:
			meteors[w] = e
			w += 1
			continue
		var p: Vector2 = e["pos"]
		if e.get("big", false):
			var br: float = 230.0 * g.area
			_aoe(p, br, (45.0 + 4.0 * g.plevel) * g.might * upow() * 4.0, 700.0, Vector2.ZERO, ClassSys.FIRE)
			var cnt := m.query(p.x, p.y, br)
			var lst := PackedInt32Array()
			for k in cnt:
				lst.append(m.qbuf[k])
			for i in lst:
				g.cls.elem_hit(i, ClassSys.ICE)
				g.cls.elem_hit(i, ClassSys.SHOCK)
			g.fx_play(true, [["ux_starfall", 3.0], ["ult_meteor_hit", 3.0]], p, 50.0, 0.0, 1.0, 0.0, 0.0, 1, true)
			rings.add(p, 20.0, br, 0.5, Color(1.0, 0.6, 0.25), 12.0)
			g.fx.add_hitstop(0.12)
			g.sfx.play("explode", 0.0)
			continue
		_aoe(p, 75.0 * g.area, (45.0 + 4.0 * g.plevel) * g.might * upow(), 320.0, Vector2.ZERO, ClassSys.FIRE)
		g.fx_play(true, [["ult_meteor_hit"], ["fx_death_fire", 1.6]], p, 40.0, 0.0, 1.0, 0.0, 0.0, 1, true)
		g.sfx.play("explode", -6.0, 90)
		g.fx_under.play("fx_ground_crack", p + Vector2(0, 8), 60.0, 1.1, randf() * TAU, 1.0, Color(1.0, 0.6, 0.4), 0.0, 0.0, 1, 1.0, true)
		rings.add(p, 10.0, 75.0 * g.area, 0.3, Color(1.0, 0.6, 0.25), 5.0)
	meteors.resize(w)
	w = 0
	for e in rain:
		e["t"] -= dt
		if e["t"] > 0.0:
			rain[w] = e
			w += 1
			continue
		var p: Vector2 = e["pos"]
		_aoe(p, 40.0 if ult_evo else 26.0, (28.0 + 3.0 * g.plevel) * g.might * upow(), 160.0, Vector2.DOWN)
		g.fx_play(true, [["fx_arrow_rain_hit"], ["fx_arrow_hit"]], p, 40.0)
	rain.resize(w)


## 원형 범위 피해. dir가 0이면 중심에서 바깥으로 밀어낸다.
## e: 마법사 원소(classes.gd ClassSys.FIRE/ICE/SHOCK). 0이면 원소 없음
func _aoe(p: Vector2, r: float, dmg: float, kb: float, dir: Vector2 = Vector2.ZERO, e: int = 0) -> int:
	var m: Monsters = g.monsters
	var cnt := m.query(p.x, p.y, r)
	var list := PackedInt32Array()
	list.resize(cnt)
	for k in cnt:
		list[k] = m.qbuf[k]
	for i in list:
		var d := dir
		if d == Vector2.ZERO:
			d = (m.pos[i] - p).normalized()
			if d == Vector2.ZERO:
				d = Vector2.RIGHT
		g.hit(i, dmg, d.x, d.y, kb)
		if e > 0:
			g.cls.elem_hit(i, e)
	return cnt


# ---------- 전용 무기 ----------
func update(dt: float) -> void:
	t += dt
	if ult_t <= 0.0:
		ult_cd = maxf(0.0, ult_cd - dt)
	cut_budget = minf(1.0, cut_budget + 0.5 * dt)
	if (bool(Save.settings.get("ult_auto", false)) or g.bot) and is_ready():
		auto_t -= dt
		if auto_t <= 0.0:
			auto_t = 0.25
			if _auto_ult_ok():
				try_cast()
	for w in g.weapons.owned:
		var id: String = w["id"]
		if Data.WEAPON_IDS.has(id) or ClassSys.OWN.has(id):
			continue
		if id == "wolf":
			_update_wolves(dt, w["lvl"])
			continue
		cds[id] = float(cds.get(id, 0.3)) - dt
		if cds[id] > 0.0 or g.actives.spinning():
			continue
		var l: int = w["lvl"]
		var evo: bool = w["evo"]
		match id:
			"axe":
				cds[id] = (0.9 if evo else 1.3) * g.cdr
				_throw_axes(l, evo)
			"shield":
				cds[id] = (3.6 - 0.15 * l) * g.cdr
				_shield(l)
			"fissure":
				cds[id] = (2.6 - 0.1 * l) * (0.8 if evo else 1.0) * g.cdr
				_fissure(l, evo)
			"fireball":
				cds[id] = 1.6 * g.cdr
				_fireballs(l, evo)
			"frost":
				cds[id] = (3.2 - 0.1 * l) * g.cdr
				_frost(l)
			"trap":
				cds[id] = (1.7 - 0.05 * l) * g.cdr
				_place_trap(l, evo)
	_update_dash(dt)
	_update_axes(dt)
	_update_fireballs(dt)
	_update_patches(dt)
	_update_traps(dt)
	_update_ult(dt)
	rings.step(dt)


func _throw_axes(l: int, evo: bool) -> void:
	var count: int = (6 if evo else 1 + l / 3) + g.lv_extra() / 2
	var dmg: float = (24.0 + 8.0 * l) * g.might * (1.8 if evo else 1.0)
	for k in count:
		var v: Vector2
		if evo:
			var a := TAU * k / count + t
			v = Vector2(cos(a) * 300.0, sin(a) * 200.0 - 380.0)
		else:
			var spread := (k - (count - 1) * 0.5) * 70.0
			v = Vector2(g.pface * (230.0 + randf() * 40.0) + spread, -470.0)
		axes.append({"pos": g.ppos - Vector2(0, 16), "vel": v, "life": 1.7, "dmg": dmg, "hit": [], "s": 1.5 if evo else 1.1})
	g.sfx.play("heavy", -7.0, 120)


func _update_axes(dt: float) -> void:
	var m: Monsters = g.monsters
	var w := 0
	for a in axes:
		a["life"] -= dt
		if a["life"] <= 0.0:
			continue
		a["vel"] += Vector2(0, 900.0) * dt
		a["pos"] += a["vel"] * dt
		var p: Vector2 = a["pos"]
		var cnt := m.query(p.x, p.y, 16.0 * a["s"])
		var hl: Array = a["hit"]
		for k in cnt:
			var i := m.qbuf[k]
			if hl.has(m.uid[i]):
				continue
			hl.append(m.uid[i])
			var d: Vector2 = (a["vel"] as Vector2).normalized()
			g.hit(i, a["dmg"], d.x, d.y, 300.0)
		axes[w] = a
		w += 1
	axes.resize(w)


## 전사 대지 가르기: 가까운 적 쪽으로 땅을 일직선으로 가른다. 진화하면 세 갈래, 더 길고 끝에서 터진다.
func _fissure(l: int, evo: bool) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var j := m.nearest(pp.x, pp.y, 420.0)
	var dir := Vector2(g.pface, 0.0) if j < 0 else (m.pos[j] - pp).normalized()
	var length: float = (240.0 + 18.0 * l) * g.area * (1.5 if evo else 1.0)
	var dmg: float = (26.0 + 9.0 * l) * g.might * (1.4 if evo else 1.0)
	var dirs: Array[Vector2] = [dir]
	if evo:
		dirs.append(dir.rotated(0.45))
		dirs.append(dir.rotated(-0.45))
	# Lv3·6: 갈래가 하나씩 더 (뒤쪽·옆쪽으로)
	for k in l / 3:
		dirs.append(dir.rotated(PI if k == 0 else PI * 0.5 * (1 if k % 2 else -1)))
	for d in dirs:
		var a := pp + d * 20.0
		g.actives._line(a, d, length, 30.0 * g.area, dmg, 380.0)
		rings.add_line(a, a + d * length, 0.35, Color(1.0, 0.65, 0.3, 0.9), 5.0)
		var steps := int(length / 70.0)
		for k in steps:
			g.fx_play(false, [["fx_ground_crack", 0.8], ["fx_dust", 1.0]], a + d * (35.0 + 70.0 * k), 46.0, d.angle(), 1.0, 0.0, 0.03 * k)
		if evo:
			_aoe(a + d * length, 70.0 * g.area, dmg * 0.8, 300.0)
			g.fx_play(true, [["fx_death_fire", 1.0], ["fx_hit_ring", 1.8, Color(1.0, 0.6, 0.3)]], a + d * length, 60.0)
	g.sfx.play("slam", -7.0, 150)


func _shield(l: int) -> void:
	var mv: Vector2 = g._move_input()
	dash_dmg = (16.0 + 6.0 * l) * g.might
	dash_hit.clear()
	g.iframes = maxf(g.iframes, 0.4)
	g.sfx.play("heavy", -6.0)
	if mv.length() > 0.2:
		dash_t = 0.16
		dash_v = mv.normalized() * 900.0
		g.fx_play(false, [["fx_shield_dash"], ["fx_dash_trail", 1.2, Color(0.8, 0.9, 1.0)]], g.ppos, 40.0, dash_v.angle())
	else:
		# 서 있으면 그 자리에서 방패로 밀쳐낸다
		_aoe(g.ppos + Vector2(g.pface * 40.0, 0), 80.0 + 4.0 * l, dash_dmg, 700.0)
		g.fx_play(true, [["fx_shield_bash"], ["fx_guard", 1.6, Color(0.8, 0.9, 1.0)]], g.ppos, 40.0, 0.0, g.pface, 0.0, 0.0, 1, true)
func _update_dash(dt: float) -> void:
	if dash_t <= 0.0:
		return
	dash_t -= dt
	g.ppos += dash_v * dt
	g.iframes = maxf(g.iframes, 0.15)
	var m: Monsters = g.monsters
	var cnt := m.query(g.ppos.x, g.ppos.y, 44.0)
	var d := dash_v.normalized()
	for k in cnt:
		var i := m.qbuf[k]
		if dash_hit.has(m.uid[i]):
			continue
		dash_hit.append(m.uid[i])
		g.hit(i, dash_dmg, d.x, d.y, 720.0)


func _fireballs(l: int, evo: bool) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var count: int = (6 if evo else 1 + l / 3) + g.lv_extra() / 2
	var c := m.query(pp.x, pp.y, 460.0)
	if c == 0:
		cds["fireball"] = 0.3
		return
	for k in count:
		var tgt: Vector2 = m.pos[m.qbuf[randi() % c]]
		var v := (tgt - pp).normalized() * 380.0
		fballs.append({"pos": pp - Vector2(0, 18), "vel": v, "life": 1.6, "lv": l, "evo": evo, "pierce": g.w_pierce, "hit": []})
	g.sfx.play("fire", -8.0, 120)


func _update_fireballs(dt: float) -> void:
	var m: Monsters = g.monsters
	var w := 0
	for f in fballs:
		f["life"] -= dt
		f["pos"] += f["vel"] * dt
		var p: Vector2 = f["pos"]
		var l: int = f["lv"]
		var evo: bool = f["evo"]
		var r: float = (50.0 + 5.0 * l) * g.area * (1.3 if evo else 1.0)
		var dmg: float = (20.0 + 7.0 * l) * g.might * (1.6 if evo else 1.0) * (1.0 + g.w_no_pierce)
		var qc := m.query(p.x, p.y, 12.0)
		var hl: Array = f["hit"]
		var fresh := -1
		for k in qc:
			if not hl.has(m.uid[m.qbuf[k]]):
				fresh = m.qbuf[k]
				break
		if f["life"] > 0.0 and fresh < 0:
			fballs[w] = f
			w += 1
			continue
		# 관통: 처음 만난 적 N마리는 꿰뚫고 지나가며(작은 폭발) 마지막에 크게 터진다
		if f["life"] > 0.0 and int(f["pierce"]) > 0:
			hl.append(m.uid[fresh])
			f["pierce"] = int(f["pierce"]) - 1
			var d: Vector2 = (f["vel"] as Vector2).normalized()
			_aoe(p, r * 0.5, dmg * 0.6, 180.0, Vector2.ZERO, ClassSys.FIRE)
			g.fx_play(true, [["fx_orb_pop_fire", r / 64.0], ["fx_hit_ring", 0.8, Color(1.0, 0.6, 0.3)]], p, 40.0, d.angle())
			fballs[w] = f
			w += 1
			continue
		_aoe(p, r, dmg, 260.0, Vector2.ZERO, ClassSys.FIRE)
		g.fx_play(true, [["fx_orb_pop_fire", r / 32.0], ["fx_death_fire", r / 45.0]], p, 40.0)
		if patches.size() < 20:
			patches.append({"pos": p, "life": (3.0 if evo else 1.5 + 0.15 * l), "tick": 0.0, "r": r * 0.8, "dmg": dmg * 0.15, "seed": randf() * 10.0})
	fballs.resize(w)


func _update_patches(dt: float) -> void:
	var w := 0
	for pa in patches:
		pa["life"] -= dt
		if pa["life"] <= 0.0:
			continue
		pa["tick"] -= dt
		if pa["tick"] <= 0.0:
			pa["tick"] = 0.4
			var p: Vector2 = pa["pos"]
			_aoe(p, pa["r"], pa["dmg"], 0.0, Vector2.UP, ClassSys.FIRE)
			g.fx_play(false, [["fx_fire_patch", pa["r"] / 32.0], ["fx_death_fire", pa["r"] / 60.0, Color(1, 1, 1, 0.8)]], p + Vector2(randf_range(-12, 12), randf_range(-8, 8)), 50.0)
		patches[w] = pa
		w += 1
	patches.resize(w)


func _frost(l: int) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var r: float = (95.0 + 10.0 * l) * g.area
	var dmg: float = (8.0 + 4.0 * l) * g.might
	var cnt := m.query(pp.x, pp.y, r)
	var list := PackedInt32Array()
	list.resize(cnt)
	for k in cnt:
		list[k] = m.qbuf[k]
	for i in list:
		var d := (m.pos[i] - pp).normalized()
		g.hit(i, dmg, d.x, d.y, 120.0)
		m.slow(i, 0.6 - 0.01 * l, 1.2 + 0.05 * l)
		g.cls.elem_hit(i, ClassSys.ICE)
	rings.add(pp, 16.0, r, 0.4, ICE, 7.0)
	g.fx_play(true, [["fx_frost_ring", r / 64.0]], pp, 55.0)
	rings.add(pp, 8.0, r * 0.75, 0.55, Color(0.85, 0.95, 1.0, 0.8), 3.0, 0.08)
	# Lv3부터 3레벨마다: 멀리 있는 적 무리에 얼음 폭발이 하나씩 더 터진다
	var far := m.query(pp.x, pp.y, 380.0)
	if far > 0:
		var picks := PackedInt32Array()
		for k in mini(l / 3, 4):
			picks.append(m.qbuf[randi() % far])
		for j in picks:
			var q: Vector2 = m.pos[j]
			var br: float = (55.0 + 5.0 * l) * g.area
			var bc := m.query(q.x, q.y, br)
			var bl := PackedInt32Array()
			bl.resize(bc)
			for k in bc:
				bl[k] = m.qbuf[k]
			for i in bl:
				g.hit(i, dmg * 1.2, 0.0, 0.0, 60.0)
				m.slow(i, 0.6 - 0.01 * l, 1.0 + 0.05 * l)
				g.cls.elem_hit(i, ClassSys.ICE)
			rings.add(q, 8.0, br, 0.35, ICE, 5.0)
			g.fx_play(true, [["fx_frost_ring", br / 64.0]], q, 55.0)
	g.sfx.play("ice", -6.0, 150)


## 엘프 가시 덫(2026-12-11): 한 번에 2 + 레벨/3개를 몬스터 근처로 던진다(포물선으로 날아가 0.3초 뒤 깔린다).
## 이미 깔린 덫과 50 안쪽은 피한다. 최대 4 + 레벨개(진화 10개). 몬스터가 밟으면 덫이 오므라들며(0.5초) 주변을 묶는다
const TRAP_FLY := 0.3
const TRAP_SNAP := 0.5


func _place_trap(l: int, evo: bool) -> void:
	var cap := 10 if evo else 4 + l
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var c := m.query(pp.x, pp.y, 380.0)
	var n := 2 + l / 3
	for j in n:
		var spot := pp + Vector2.from_angle(randf() * TAU) * randf_range(60.0, 140.0)
		for tries in 6:
			var q: Vector2 = (m.pos[m.qbuf[randi() % c]] if c > 0 else pp + Vector2.from_angle(randf() * TAU) * randf_range(60.0, 160.0)) + Vector2(randf_range(-18, 18), randf_range(-12, 12))
			var free := true
			for tr in traps:
				if (tr["pos"] as Vector2).distance_squared_to(q) < 50.0 * 50.0:
					free = false
					break
			if free:
				spot = q
				break
		while traps.size() >= cap:
			traps.pop_front()
		traps.append({"pos": spot, "from": pp - Vector2(0, 16), "fly": TRAP_FLY + 0.06 * j, "snap": 0.0, "life": (6.0 if evo else 9.0), "lv": l, "evo": evo, "tick": 0.0})
	g.sfx.play("swing", -10.0, 200)


func _update_traps(dt: float) -> void:
	var m: Monsters = g.monsters
	var w := 0
	for tr in traps:
		# 날아가는 중
		if float(tr["fly"]) > 0.0:
			tr["fly"] = float(tr["fly"]) - dt
			if float(tr["fly"]) <= 0.0:
				g.fx_play(false, [["fx_dust", 0.7]], tr["pos"], 50.0)
			traps[w] = tr
			w += 1
			continue
		# 오므라드는 중(걸린 뒤)
		if float(tr["snap"]) > 0.0:
			tr["snap"] = float(tr["snap"]) - dt
			if float(tr["snap"]) > 0.0:
				traps[w] = tr
				w += 1
			continue
		tr["life"] -= dt
		if tr["life"] <= 0.0:
			continue
		var p: Vector2 = tr["pos"]
		var l: int = tr["lv"]
		var dmg: float = (36.0 + 12.0 * l) * g.might
		if tr["evo"]:
			tr["tick"] -= dt
			if tr["tick"] <= 0.0 and m.query(p.x, p.y, 70.0) > 0:
				tr["tick"] = 0.6
				_root_aoe(p, 70.0 * g.area, dmg * 0.6, 0.6)
				rings.add(p, 70.0 * g.area, 8.0, 0.3, POISON, 4.0)
		elif m.query(p.x, p.y, 26.0) > 0:
			_root_aoe(p, 55.0 * g.area, dmg, 1.0 + 0.12 * l)
			# 조이는 고리(밖에서 안으로) + 덫이 닫히는 그림
			rings.add(p, 55.0 * g.area, 6.0, 0.3, POISON, 5.0)
			g.fx_play(true, [["fx_trap_snap", 1.6, Color.WHITE, false], ["fx_ground_crack", 0.7, POISON]], p - Vector2(0, 4), 60.0)
			g.sfx.play("bone", -8.0, 80)
			tr["snap"] = TRAP_SNAP
			traps[w] = tr
			w += 1
			continue
		traps[w] = tr
		w += 1
	traps.resize(w)


func _root_aoe(p: Vector2, r: float, dmg: float, dur: float) -> void:
	var m: Monsters = g.monsters
	var cnt := m.query(p.x, p.y, r)
	var list := PackedInt32Array()
	list.resize(cnt)
	for k in cnt:
		list[k] = m.qbuf[k]
	for i in list:
		g.hit(i, dmg, 0.0, -1.0, 0.0)
		m.slow(i, 0.0, dur)


## 늑대 무리: 따라갈 때는 주인공 뒤에서 종종걸음, 멈추면 앉아 쉰다. 사냥감을 보면 무리가 양옆으로 갈라져 둘러싸고
## 가까워지면 몸을 낮췄다가 뛰어올라 문다(포물선 도약 → 착지 때 물기 → 잠깐 물러섬). 다리 동작은 이동 거리에 맞춰 넘긴다.
const WOLF_LEAP_T := 0.32
const WOLF_CROUCH_T := 0.12
var _wolf_pp := Vector2.ZERO
var _wolf_pv := Vector2.ZERO
var _wolf_back := Vector2.LEFT


func _update_wolves(dt: float, l: int) -> void:
	var want := 1 + l / 3
	while wolves.size() < want:
		wolves.append({"pos": g.ppos + Vector2(randf_range(-40, 40), 30), "vel": Vector2.ZERO, "cd": 0.0, "face": 1.0, "ph": randf() * 4.0,
			"st": "move", "st_t": 0.0, "lift": 0.0, "idle_t": 0.0, "tgt": -1, "tuid": -1, "rt": 0.0, "from": Vector2.ZERO, "to": Vector2.ZERO})
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	if dt > 0.0:
		_wolf_pv = _wolf_pv.lerp((pp - _wolf_pp) / dt, 1.0 - exp(-6.0 * dt))
	_wolf_pp = pp
	if _wolf_pv.length() > 40.0:
		_wolf_back = -_wolf_pv.normalized()
	var run_sp := 330.0 + 12.0 * l
	var dmg: float = (18.0 + 7.0 * l) * g.might
	var n := wolves.size()
	for k in n:
		var wf: Dictionary = wolves[k]
		var p: Vector2 = wf["pos"]
		wf["cd"] -= dt
		wf["st_t"] -= dt
		wf["atk"] = maxf(0.0, float(wf.get("atk", 0.0)) - dt)
		match str(wf["st"]):
			"crouch":
				# 뛰기 직전에 몸을 낮춘다
				wf["vel"] = (wf["vel"] as Vector2) * exp(-14.0 * dt)
				wf["pos"] = p + wf["vel"] * dt
				if wf["st_t"] <= 0.0:
					wf["st"] = "leap"
					wf["st_t"] = WOLF_LEAP_T
					wf["from"] = wf["pos"]
				continue
			"leap":
				var u := clampf(1.0 - float(wf["st_t"]) / WOLF_LEAP_T, 0.0, 1.0)
				var ti: int = int(wf["tgt"])
				if ti >= 0 and ti < m.n and m.uid[ti] == int(wf["tuid"]):
					wf["to"] = (wf["to"] as Vector2).lerp(m.pos[ti], 0.25)
				wf["pos"] = (wf["from"] as Vector2).lerp(wf["to"], 1.0 - pow(1.0 - u, 2.0))
				wf["lift"] = sin(u * PI) * 24.0
				if wf["st_t"] <= 0.0:
					wf["lift"] = 0.0
					wf["atk"] = ATK_T
					var d: Vector2 = ((wf["to"] as Vector2) - (wf["from"] as Vector2)).normalized()
					if ti >= 0 and ti < m.n and m.uid[ti] == int(wf["tuid"]) and m.pos[ti].distance_to(wf["pos"]) < 44.0:
						g.hit(ti, dmg, d.x, d.y, 220.0)
					else:
						var near := m.nearest(wf["pos"].x, wf["pos"].y, 40.0)
						if near >= 0:
							g.hit(near, dmg, d.x, d.y, 220.0)
					wf["st"] = "recover"
					wf["st_t"] = 0.22
					wf["vel"] = -d * 90.0
				continue
			"recover":
				# 물고 나서 반 발짝 물러선다
				wf["vel"] = (wf["vel"] as Vector2) * exp(-6.0 * dt)
				wf["pos"] = p + wf["vel"] * dt
				if wf["st_t"] <= 0.0:
					wf["st"] = "move"
				continue
		# 사냥감: 0.2초마다만 다시 고른다
		var tgt: int = int(wf["tgt"])
		wf["rt"] = float(wf["rt"]) - dt
		if tgt < 0 or tgt >= m.n or m.uid[tgt] != int(wf["tuid"]) or m.hp[tgt] <= 0.0 or wf["rt"] <= 0.0:
			tgt = m.nearest(p.x, p.y, 320.0)
			wf["rt"] = 0.2
			wf["tuid"] = m.uid[tgt] if tgt >= 0 else -1
		wf["tgt"] = tgt
		var goal: Vector2
		var speed: float
		if tgt >= 0 and (m.pos[tgt] - pp).length() < 450.0:
			var tp: Vector2 = m.pos[tgt]
			var dist := (tp - p).length()
			if dist < 100.0 and wf["cd"] <= 0.0:
				wf["st"] = "crouch"
				wf["st_t"] = WOLF_CROUCH_T
				wf["to"] = tp
				wf["cd"] = 0.6
				wf["face"] = signf(tp.x - p.x) if absf(tp.x - p.x) > 2.0 else wf["face"]
				wf["idle_t"] = 0.0
				continue
			# 무리는 늑대마다 다른 쪽으로 돌아 들어간다. 멀면 전력 질주, 가까우면 낮게 살금살금
			var flank := Vector2.from_angle(float(k) * TAU / float(n) + 0.7) * 50.0
			goal = tp + flank * clampf((dist - 70.0) / 140.0, 0.0, 1.0)
			speed = run_sp * (1.15 if dist > 170.0 else 0.8)
		else:
			# 따라가기: 주인공 뒤쪽에 나란히. 가까우면 걷고 멀면 뛴다
			var perp := Vector2(-_wolf_back.y, _wolf_back.x)
			var side := (float(k) - float(n - 1) * 0.5) * 40.0
			goal = pp + _wolf_back * 64.0 + perp * side + Vector2(sin(t * 0.6 + k * 2.1), cos(t * 0.8 + k)) * 6.0
			var gd := (goal - p).length()
			speed = run_sp * clampf(gd / 150.0, 0.3, 1.0)
			if gd < 16.0:
				goal = p
		var dv := goal - p
		var v: Vector2 = dv.normalized() * minf(speed, dv.length() * 5.0) if dv.length() > 0.5 else Vector2.ZERO
		# 서로 겹치지 않게 벌린다
		for j in n:
			if j == k:
				continue
			var o: Vector2 = (wolves[j]["pos"] as Vector2) - p
			var dd := o.length()
			if dd < 36.0 and dd > 0.01:
				v -= o / dd * (36.0 - dd) * 6.0
		wf["vel"] = (wf["vel"] as Vector2).lerp(v, 1.0 - exp(-7.0 * dt))
		wf["pos"] = p + wf["vel"] * dt
		var spd: float = (wf["vel"] as Vector2).length()
		wf["spd"] = spd
		wf["ph"] = float(wf["ph"]) + dt * spd / 22.0
		wf["lift"] = 0.0
		if absf(wf["vel"].x) > 40.0:
			wf["face"] = signf(wf["vel"].x)
		wf["idle_t"] = float(wf["idle_t"]) + dt if spd < 20.0 else 0.0


# ---------- 그리기 ----------
func render() -> void:
	_n = [0, 0, 0, 0]
	for tr in traps:
		var sp: Spr = spr["trap_evo" if tr["evo"] else "trap"]
		if not sp.ok():
			continue
		var p: Vector2 = tr["pos"]
		var fly := float(tr.get("fly", 0.0))
		if fly > 0.0:
			# 던진 덫: 주인공에서 그 자리로 포물선, 빙글 돈다
			var k := 1.0 - clampf(fly / TRAP_FLY, 0.0, 1.0)
			var q: Vector2 = (tr["from"] as Vector2).lerp(p, k) - Vector2(0, 60.0 * sin(k * PI))
			_air(sp, q.x, q.y, 0.8, 0.8, t * 14.0, 0, 0.95)
			continue
		var snap := float(tr.get("snap", 0.0))
		if snap > 0.0:
			# 덫이 오므라든다: 가로로 확 좁아지며 살짝 튀어 오르고, 끝에서 흐려진다
			var k := 1.0 - snap / TRAP_SNAP
			var close := 1.25 - 0.85 * minf(1.0, k * 3.0)
			var hop := 6.0 * sin(minf(1.0, k * 3.0) * PI)
			_ground(sp, p.x, p.y - hop, close, 1.15 * (1.0 if sp.c else 0.7), sp.fi(t, 4.0), clampf(snap / (TRAP_SNAP * 0.4), 0.0, 1.0))
			continue
		var pulse := 1.0 + 0.08 * sin(t * 6.0)
		var a := 1.0 if tr["life"] > 1.0 else fmod(t * 6.0, 1.0)
		_ground(sp, p.x, p.y, pulse, pulse * (1.0 if sp.c else 0.7), sp.fi(t, 4.0), 0.85 * a)
	for a in axes:
		var sp: Spr = spr["axe_evo" if a["s"] > 1.2 else "axe"]
		if sp.ok():
			var p: Vector2 = a["pos"]
			_air(sp, p.x, p.y, 1.0, 1.0, t * 18.0 if sp.spin else 0.0, sp.fi(t, 16.0))
	for f in fballs:
		var sp: Spr = spr["fireball_evo" if f["evo"] else "fireball"]
		if sp.ok():
			var p: Vector2 = f["pos"]
			_air(sp, p.x, p.y, 1.0, 1.0, (f["vel"] as Vector2).angle(), sp.fi(t, 14.0))
	var ms: Spr = spr["meteor"]
	if ms.ok():
		for e in meteors:
			var p: Vector2 = e["pos"]
			var k: float = e["t"] / 0.45
			var off := Vector2(170.0, -330.0) * k
			_air(ms, p.x + off.x, p.y + off.y, 1.0, 1.0, 0.0 if ms.c else off.angle(), ms.fi(t, 14.0))
	var rs: Spr = spr["rain"]
	if rs.ok():
		for e in rain:
			var p: Vector2 = e["pos"]
			var k: float = e["t"] / 0.14
			_air(rs, p.x, p.y - 220.0 * k, 1.0, 1.0, 0.0, int(p.x) % rs.uvs.size() if rs.c else 0)
	# 내 소환수 표시(2026-12-13 "엘프가 소환한 것도 내 것이라는 표시"): 발밑 고리 + 머리 위 표식 + 주인과 잇는 실
	var nt := 0
	for wf in wolves:
		nt = own_mark(wf["pos"], 1.0, OWN_ELF, float(wf["ph"]), nt)
	var ws_: Spr = spr["wolf"]
	var wb: Spr = spr["wolf_bite"]
	var wi: Spr = spr["wolf_idle"]
	var wl: Spr = spr["wolf_leap"]
	var wh: Spr = spr["wolf_howl"]
	var wt: Spr = spr["wolf_trot"]
	if ws_.ok():
		for wf in wolves:
			var p: Vector2 = wf["pos"]
			var fc: float = wf["face"]
			var at: float = wf.get("atk", 0.0)
			var st: String = wf["st"]
			var ph: float = wf["ph"]
			if st == "crouch":
				# 몸을 낮춘다: 납작하게 + 앞으로 숙임
				_air(ws_, p.x, p.y + 3.0, fc * 1.08, 0.82, fc * 0.12, 0)
			elif st == "leap":
				var u := clampf(1.0 - float(wf["st_t"]) / WOLF_LEAP_T, 0.0, 1.0)
				var rot := -fc * 0.35 * cos(u * PI)
				if wl.ok():
					_air(wl, p.x, p.y - float(wf["lift"]), fc, 1.0, rot, mini(int(u * wl.uvs.size()), wl.uvs.size() - 1))
				else:
					_air(ws_, p.x, p.y - float(wf["lift"]), fc * 1.1, 0.92, rot, 1 % ws_.uvs.size())
			elif at > 0.0 and wb.ok():
				_air(wb, p.x, p.y, fc, 1.0, 0.0, atk_frame(wb, at))
			elif float(wf["idle_t"]) > 0.3:
				# 쉬기: 숨 쉬듯 가볍게 부풀고, 오래 쉬면 가끔 운다(그림이 있을 때)
				var it: float = wf["idle_t"]
				if wh.ok() and fmod(it, 7.0) > 5.5:
					_air(wh, p.x, p.y, fc, 1.0, 0.0, mini(int((fmod(it, 7.0) - 5.5) / 1.5 * wh.uvs.size()), wh.uvs.size() - 1))
				elif wi.ok():
					_air(wi, p.x, p.y, fc, 1.0, 0.0, wi.fi(t + p.x * 0.01, 4.0))
				else:
					_air(ws_, p.x, p.y + 1.0, fc, 0.97 + 0.03 * sin(t * 3.0 + p.x), 0.0, 0)
			else:
				# 달리기: 이동 거리만큼 다리를 넘기고(미끄러짐 없음) 걸음마다 살짝 튄다
				# 느리면 종종걸음(trot), 빠르면 전력 질주(gallop) 그림
				var rs_: Spr = ws_
				if wt.ok() and float(wf.get("spd", 0.0)) < 230.0:
					rs_ = wt
				var f := int(ph) % rs_.uvs.size()
				var bob := absf(sin(ph * PI * 0.5)) * 2.5
				_air(rs_, p.x, p.y - bob, fc, 1.0, 0.0, f)
	g.cls.draw(self)
	_draw_ult_show()
	g.actives.draw(self)
	g._draw_aim(rings)
	g.relics.draw(self)
	g.loot.draw(self)
	g.events.draw(self)
	g.draw_magnet(self)
	g.boss.draw(self)
	for pair in [[ground, 0], [ground_c, 1], [air, 2], [air_c, 3]]:
		var mm: MM = pair[0]
		mm.set_count(_n[pair[1]])
		mm.upload()
