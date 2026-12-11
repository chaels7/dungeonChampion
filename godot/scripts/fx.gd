class_name Fx
extends RefCounted
## 파편, 연기, 불꽃, 데미지 숫자, 화면 흔들림, 히트스톱

const CAP := Cfg.MAX_DEBRIS
const KIND_DOT := 0
const KIND_PUFF := 1
const KIND_SPARK := 2
const MAX_NUMS := 48

var debris: MM
var digits: MM
var atlas: AtlasData

var n := 0
var px := PackedFloat32Array()
var py := PackedFloat32Array()
var vx := PackedFloat32Array()
var vy := PackedFloat32Array()
var life := PackedFloat32Array()
var lmax := PackedFloat32Array()
var size := PackedFloat32Array()
var col := PackedColorArray()
var kind := PackedByteArray()
var grav := PackedFloat32Array()

# 데미지 숫자: {x,y,vy,t,life,v,crit,s}
var nums: Array = []

var trauma := 0.0
## 화면 흔들림은 네 경우만: 치명타(crit_shake, CRIT_GAP마다 한 번까지), 대규모 학살(on_kill로 처치 열기를 쌓아 MASS_KILLS를 넘을 때), 궁극기(ult_shake), 큰 직업 기술(skill_shake).
const CRIT_SHAKE := 0.3
const CRIT_GAP := 1.0
const MASS_KILLS := 18.0
const MASS_GAP := 0.8
var crit_cool := 0.0
var mass_cool := 0.0
## 최근 처치 열기 (초당 약 4배 빠르게 식는다)
var kill_heat := 0.0
## 대규모 학살 흔들림 때 부른다(세기 0.3~0.8). main이 진동을 붙인다.
var on_mass: Callable
var hitstop := 0.0
var hitstop_cool := 0.0

var uv_dot: Vector4
var uv_puff: Vector4
var uv_spark: Vector4
var sz_dot: Vector2
var sz_puff: Vector2
var sz_spark: Vector2
var uv_digit: Array[Vector4] = []
var sz_digit: Vector2
var uv_crit: Array[Vector4] = []
var sz_crit: Vector2
var uv_bang := Vector4.ZERO
var sz_bang := Vector2.ZERO


func _init(a: AtlasData, mat: Material) -> void:
	atlas = a
	for arr in [px, py, vx, vy, life, lmax, size, grav]:
		arr.resize(CAP)
	col.resize(CAP)
	kind.resize(CAP)
	debris = MM.new(a.texture, mat, CAP)
	digits = MM.new(a.texture, mat, MAX_NUMS * 14)  # 치명타는 그림자 글자를 한 벌 더 그린다
	uv_dot = a.uv("fx_dot")
	uv_puff = a.uv("fx_puff")
	uv_spark = a.uv("fx_spark")
	sz_dot = a.size("fx_dot")
	sz_puff = a.size("fx_puff")
	sz_spark = a.size("fx_spark")
	for d in 10:
		uv_digit.append(a.uv("dn_%d" % d) if a.has_frame("dn_%d" % d) else a.uv("d%d" % d))
		uv_crit.append(a.uv("dc_%d" % d) if a.has_frame("dc_%d" % d) else uv_digit[d])
	sz_digit = a.size("dn_0") if a.has_frame("dn_0") else a.size("d0")
	sz_crit = a.size("dc_0") if a.has_frame("dc_0") else sz_digit
	if a.has_frame("dc_bang"):
		uv_bang = a.uv("dc_bang")
		sz_bang = a.size("dc_bang")


func reset() -> void:
	n = 0
	nums.clear()
	trauma = 0.0
	hitstop = 0.0


## 흔든 횟수 (--log 확인용)
var shakes := 0
var shakes_crit := 0


func _shake(v: float) -> void:
	shakes += 1
	trauma = minf(1.0, trauma + v)


func crit_shake() -> void:
	if crit_cool > 0.0:
		return
	crit_cool = CRIT_GAP
	shakes_crit += 1
	_shake(CRIT_SHAKE)


## 궁극기 흔들림(사용자 요청 2026-12-09: 궁극기는 흔들림 + 진동). 시전 순간 크게, 지속 중 작게.
func ult_shake(v: float) -> void:
	_shake(v)


## 직업 기술(특수기) 흔들림: 큰 기술만(actives.SKILL_FEEL)
func skill_shake(v: float) -> void:
	_shake(v)


## 처치마다 부른다. 짧은 시간에 많이 죽이면 처치 수에 비례해 흔든다.
func on_kill() -> void:
	kill_heat += 1.0
	if kill_heat >= MASS_KILLS and mass_cool <= 0.0:
		mass_cool = MASS_GAP
		var k := minf(0.8, 0.3 + kill_heat * 0.012)
		_shake(k)
		if on_mass.is_valid():
			on_mass.call(k)


## 짧게 시간을 멈춰 묵직한 타격감을 준다. 연속 발동은 막는다.
func add_hitstop(sec: float) -> void:
	if hitstop_cool > 0.0:
		return
	hitstop = maxf(hitstop, sec)
	hitstop_cool = 0.22


func _emit(k: int, x: float, y: float, ax: float, ay: float, lf: float, sz: float, c: Color, g: float) -> void:
	if n >= CAP:
		return
	var i := n
	n += 1
	px[i] = x
	py[i] = y
	vx[i] = ax
	vy[i] = ay
	life[i] = lf
	lmax[i] = lf
	size[i] = sz
	col[i] = c
	kind[i] = k
	grav[i] = g


func hit_burst(x: float, y: float, dx: float, dy: float, crit: bool, blood: Color) -> void:
	var cnt := 7 if crit else 2
	var base := atan2(dy, dx)
	for k in cnt:
		var a := base + (randf() - 0.5) * 1.6
		var sp := 140.0 + randf() * 260.0
		_emit(KIND_DOT, x, y, cos(a) * sp, sin(a) * sp - 40.0, 0.35 + randf() * 0.25, 1.4 + randf() * 1.6, blood, 520.0)
	_emit(KIND_SPARK, x, y, 0, 0, 0.2 if crit else 0.12, 3.2 if crit else 1.7, Color(1, 0.82, 0.25) if crit else Color.WHITE, 0.0)


func death_burst(x: float, y: float, blood: Color, big: bool) -> void:
	var cnt := 22 if big else 7
	for k in cnt:
		var a := randf() * TAU
		var sp := 80.0 + randf() * (420.0 if big else 260.0)
		_emit(KIND_DOT, x, y, cos(a) * sp, sin(a) * sp - 60.0, 0.4 + randf() * 0.4, 1.6 + randf() * 2.0, Color(0.91, 0.88, 0.78) if k % 3 == 0 else blood, 560.0)
	_emit(KIND_PUFF, x, y, 0, 0, 0.45 if big else 0.28, 4.5 if big else 2.6, Color(0.54, 0.51, 0.6), 0.0)


func number(x: float, y: float, v: float, crit: bool, ccol: Color = Color(1.0, 0.78, 0.2)) -> void:
	if nums.size() >= MAX_NUMS:
		return
	if not crit and nums.size() >= 24 and randf() < 0.6:
		return
	nums.append({
		"x": x + (randf() - 0.5) * 18.0, "y": y - 14.0, "vy": -150.0 if crit else -95.0, "t": 0.0,
		"life": 1.0 if crit else 0.55, "v": maxi(1, roundi(v)), "crit": crit, "s": 5.6 if crit else 3.0, "c": ccol,
	})


func update(dt: float, raw_dt: float) -> void:
	if hitstop_cool > 0.0:
		hitstop_cool -= raw_dt
	trauma = maxf(0.0, trauma - raw_dt * 1.8)
	crit_cool -= raw_dt
	mass_cool -= raw_dt
	kill_heat *= exp(-4.0 * raw_dt)

	# 파편 갱신 + 압축
	var w := 0
	var drag := exp(-2.2 * dt)
	for i in n:
		var l := life[i] - dt
		if l <= 0.0:
			continue
		if w != i:
			px[w] = px[i]
			py[w] = py[i]
			vx[w] = vx[i]
			vy[w] = vy[i]
			lmax[w] = lmax[i]
			size[w] = size[i]
			col[w] = col[i]
			kind[w] = kind[i]
			grav[w] = grav[i]
		life[w] = l
		vy[w] += grav[w] * dt
		if kind[w] != KIND_PUFF:
			vx[w] *= drag
		px[w] += vx[w] * dt
		py[w] += vy[w] * dt
		w += 1
	n = w

	var b := debris.buf
	for i in n:
		var k := kind[i]
		var f := life[i] / lmax[i]
		var s := size[i]
		var uv := uv_dot
		var tsz := sz_dot
		var alpha := minf(1.0, f * 2.2)
		if k == KIND_PUFF:
			uv = uv_puff
			tsz = sz_puff
			s *= 1.6 - f * 0.6
			alpha = f * 0.7
		elif k == KIND_SPARK:
			uv = uv_spark
			tsz = sz_spark
			s *= (0.6 + f * 0.6) * (Cfg.SPRITE_SCALE / 1.5)
		var o := i * 16
		b[o] = tsz.x * s
		b[o + 5] = tsz.y * s
		b[o + 3] = px[i]
		b[o + 7] = py[i]
		var c := col[i]
		b[o + 8] = c.r
		b[o + 9] = c.g
		b[o + 10] = c.b
		b[o + 11] = alpha
		b[o + 12] = uv.x
		b[o + 13] = uv.y
		b[o + 14] = uv.z
		b[o + 15] = uv.w
	debris.set_count(n)
	debris.upload()

	# 숫자
	var wn := 0
	for i in nums.size():
		var nm: Dictionary = nums[i]
		nm["t"] += dt
		if nm["t"] >= nm["life"]:
			continue
		nums[wn] = nm
		wn += 1
		nm["y"] += nm["vy"] * dt
		nm["vy"] *= exp(-3.0 * dt)
	nums.resize(wn)
	var pi := 0
	for nm in nums:
		var str: String = str(nm["v"])
		var t: float = nm["t"]
		var crit: bool = nm["crit"]
		# 생성 직후 크게 튀어나왔다가 줄어든다. 치명타는 더 크게 튀고 좌우로 떨린다.
		var pop := 1.0
		if crit and t < 0.12:
			pop = 2.0 - t / 0.12
		elif t < 0.08:
			pop = 1.3 - t / 0.08 * 0.3
		var s: float = nm["s"] * pop
		var gsz := sz_crit if crit else sz_digit
		var k := 7.0 * s / maxf(gsz.y, 1.0)
		var adv := gsz.x * k * 0.86
		var len := str.length() + (1 if crit and sz_bang != Vector2.ZERO else 0)
		var shake := sin(t * 160.0) * 2.0 if crit and t < 0.25 else 0.0
		var x0: float = nm["x"] - (len - 1) * adv * 0.5 + shake
		var a: float = (nm["life"] - t) / 0.2 if t > nm["life"] - 0.2 else 1.0
		var tint := Color(1, 1, 1, a)
		var tab := uv_crit if crit else uv_digit
		if crit:
			# 치명타(2026-12-12 "티 나게"): 처음 0.1초는 흰빛으로 번쩍이고 직업 색으로 바뀐다. 뒤에 짙은 그림자 글자를 크게 깐다
			var cc: Color = nm.get("c", Color(1.0, 0.78, 0.2))
			tint = Color(1, 1, 1).lerp(cc, clampf((t - 0.04) / 0.1, 0.0, 1.0))
			tint.a = a
			var sh := Color(cc.r * 0.25, cc.g * 0.12, cc.b * 0.12, a * 0.9)
			var k2 := k * 1.18
			var x2 := x0 - (k2 - k) * gsz.x * 0.5
			for c in str.length():
				var uv2: Vector4 = tab[str.unicode_at(c) - 48]
				digits.put(pi, x2 + c * adv + 1.5, nm["y"] + 2.0, gsz.x * k2, gsz.y * k2, 0.0, uv2, sh)
				pi += 1
		for c in str.length():
			var uv: Vector4 = tab[str.unicode_at(c) - 48]
			digits.put(pi, x0 + c * adv, nm["y"], gsz.x * k, gsz.y * k, 0.0, uv, tint)
			pi += 1
		if crit and sz_bang != Vector2.ZERO:
			digits.put(pi, x0 + str.length() * adv, nm["y"], sz_bang.x * k, sz_bang.y * k, 0.0, uv_bang, tint)
			pi += 1
	digits.set_count(pi)
	digits.upload()
