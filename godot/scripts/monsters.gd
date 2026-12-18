class_name Monsters
extends RefCounted
## 몬스터 수천 마리를 위한 데이터 지향 구조.
## - 필드를 Packed 배열로 분리(SoA)해 노드/객체 생성을 없앤다.
## - 공간 해시(토러스)로 근처 몬스터만 조회한다.
## - 죽은 몬스터는 프레임 끝에서 한 번에 압축 제거한다. (프레임 도중 인덱스가 바뀌지 않는다)

const CAP := Cfg.MAX_MONSTERS
const CELL := Cfg.GRID_CELL
const INV_CELL := 1.0 / Cfg.GRID_CELL
const DIM := Cfg.GRID_DIM
const MASK := Cfg.GRID_DIM - 1
const ELITE_SCALE := 1.9

var n := 0
var uid_next := 1
var pos := PackedVector2Array()
var kn := PackedVector2Array()
var hp := PackedFloat32Array()
var flash := PackedFloat32Array()
var anim := PackedFloat32Array()
var spd := PackedFloat32Array()
## 둔화: 남은 시간, 속도 배율(0 = 속박)
var slow_t := PackedFloat32Array()
var slow_f := PackedFloat32Array()
## 마법사 원소 상태(0 없음, 1 불, 2 얼음, 3 번개)와 남은 시간
var elem := PackedByteArray()
var elem_t := PackedFloat32Array()
const ELEM_TINT := [Color.WHITE, Color(1.0, 0.6, 0.4), Color(0.6, 0.82, 1.0), Color(1.0, 0.95, 0.5)]
## 상태 이상 (직업 기술): 보이는 상태 하나(st, st_t, 우선순위 ST_PRI) + 효과 타이머(지속 피해 dot, 받는 피해 증가 vul, 공포 fear).
## 기절·얼음·묶임은 slow(0)으로 멈춘다. 그림은 st_<이름>_N(docs/atlas/55)을 몬스터 위에 겹친다(smm, MultiMesh 한 장).
## 보스·중간 보스는 지속 시간 절반, 지속 피해·공포가 걸리지 않는다.
enum { ST_NONE, ST_STUN, ST_FREEZE, ST_BURN, ST_POISON, ST_BLEED, ST_SLOW, ST_ROOT, ST_FEAR, ST_CURSE, ST_BREAK }
const ST_NAMES: Array[String] = ["", "stun", "freeze", "burn", "poison", "bleed", "slow", "root", "fear", "curse", "break"]
const ST_PRI: Array[int] = [0, 5, 6, 2, 2, 2, 1, 4, 4, 3, 3]
## 머리 위에 그리는 상태 (나머지는 몸 위)
const ST_HEAD: Array[int] = [0, 1, 0, 0, 0, 0, 0, 0, 1, 1, 0]
const ST_TINT: Array[Color] = [Color.WHITE, Color.WHITE, Color(0.55, 0.85, 1.3), Color(1.2, 0.75, 0.55), Color(0.75, 1.15, 0.6),
	Color(1.15, 0.6, 0.6), Color(0.8, 0.9, 1.1), Color(0.85, 1.05, 0.75), Color(0.85, 0.7, 1.1), Color(0.95, 0.75, 1.15), Color(1.0, 0.85, 0.8)]
var st := PackedByteArray()
var st_t := PackedFloat32Array()
var dot := PackedFloat32Array()
var dot_t := PackedFloat32Array()
var vul_t := PackedFloat32Array()
var fear_t := PackedFloat32Array()
## 이번 프레임에 새로 걸린 상태 비트 (main이 소리를 1초에 한 번 낸다)
var st_new := 0
var smm: MM
const ST_CAP := 1024
var st_uv: Array = []  # 상태마다 Array[Vector4]
var st_sz: Array = []  # 상태마다 Array[Vector2] (아틀라스 픽셀)
var rad := PackedFloat32Array()
## 회전 검이 이 몬스터를 마지막으로 때린 시각
var orbit_hit := PackedFloat32Array()
var type := PackedByteArray()
var elite := PackedByteArray()
var uid := PackedInt32Array()
## 다음 행동 시각(clock 기준, MobAI)
var act_at := PackedFloat32Array()
## move()가 쌓는 시계(초)
var clock := 0.0

var head := PackedInt32Array()
var nxt := PackedInt32Array()
## query() 결과 버퍼 (호출 직후 바로 소비해야 한다)
var qbuf := PackedInt32Array()
var frame := 0
## 애니메이션 전역 시계. 몬스터별 anim은 위상(offset)으로만 쓴다.
var anim_t := 0.0
## 마지막으로 버퍼에 쓴 표시 상태(프레임|플래시|좌우). 255=무효. 바뀔 때만 스케일/UV/색을 다시 쓴다.
var shown := PackedByteArray()

var mm: MM
## 보물 고블린 uid (Events). 이 몬스터만 금빛으로 그린다
var gold_uid := -1
## 흰 실루엣 그림(#w)에 금색을 입혀 금 조각상처럼 그린다(반짝임)
const GOLD_TINT := Color(1.0, 0.78, 0.22)
var t_speed := PackedFloat32Array()
var t_r := PackedFloat32Array()
## 종류별 프레임 테이블. 종류 t, 프레임 f의 칸 = t * MF + f. 엘리트는 e* 테이블.
const MF := 6
var nf_tab := PackedInt32Array()
var uv_tab := PackedFloat32Array()
var uvw_tab := PackedFloat32Array()
var sz_tab := PackedVector2Array()
var lift_tab := PackedFloat32Array()
var e_own := PackedByteArray()
var enf_tab := PackedInt32Array()
var euv_tab := PackedFloat32Array()
var euvw_tab := PackedFloat32Array()
var esz_tab := PackedVector2Array()
var elift_tab := PackedFloat32Array()
var t_scale := PackedFloat32Array()
var tint_tab: Array[Color] = []
var base_speed := PackedFloat32Array()
var base_tint: Array[Color] = []
## 보스 자세 덮어쓰기: 이 uid의 몬스터는 pose 프레임을 대신 그린다(보스 스킬 연출)
var pose_uid := -1
var pose_uv: Array[Vector4] = []
var pose_uvw: Array[Vector4] = []
var pose_sz: Array[Vector2] = []
var pose_lift := 0.0
var pose_ms := 100.0
var pose_t := 0.0
var pose_loop := false
var pose_from := 0
var pose_to := 0
var pose_scale := 1.0
var pose_tint := Color.WHITE
var atlas_ref: AtlasData
func _init(atlas: AtlasData, mat: Material) -> void:
	atlas_ref = atlas
	pos.resize(CAP)
	kn.resize(CAP)
	hp.resize(CAP)
	flash.resize(CAP)
	anim.resize(CAP)
	spd.resize(CAP)
	slow_t.resize(CAP)
	slow_f.resize(CAP)
	for a in [st_t, dot, dot_t, vul_t, fear_t]:
		a.resize(CAP)
	st.resize(CAP)
	elem.resize(CAP)
	elem_t.resize(CAP)
	rad.resize(CAP)
	orbit_hit.resize(CAP)
	type.resize(CAP)
	elite.resize(CAP)
	uid.resize(CAP)
	act_at.resize(CAP)
	nxt.resize(CAP)
	shown.resize(CAP)
	shown.fill(255)
	head.resize(DIM * DIM)
	head.fill(-1)
	qbuf.resize(768)
	mm = MM.new(atlas.texture, mat, CAP)
	smm = MM.new(atlas.texture, mat, ST_CAP)
	for k in ST_NAMES.size():
		var uvs: Array[Vector4] = []
		var szs: Array[Vector2] = []
		var pre := "st_" + ST_NAMES[k]
		if k > 0 and atlas.has_anim(pre):
			uvs = atlas.uvs(pre)
			for f in uvs.size():
				szs.append(atlas.size("%s_%d" % [pre, f]))
		st_uv.append(uvs)
		st_sz.append(szs)
	for t in Data.MON_IDS.size():
		t_speed.append(Data.MON_SPEED[t])
		t_r.append(Data.MON_R[t])
		var id: String = Data.MON_IDS[t]
		var prefix := Data.move_anim(id)
		var ds := (Data.BOSS_DRAW if Data.is_boss(t) else 1.0) * Cfg.BODY_K
		var alt := Data.move_anim(Data.MON_SPRITE[t])
		if atlas.has_anim(prefix):
			t_scale.append(ds)
			tint_tab.append(Color.WHITE)
			_fill(atlas, prefix, nf_tab, uv_tab, uvw_tab, sz_tab, lift_tab, ds)
		elif atlas.has_anim(alt):
			# 정식 그림이 아직 없으면 다른 몬스터(보스) 그림에 색을 입히고 크기를 바꿔 쓴다
			# (새 몬스터 17~28은 기존 몬스터, 중간 보스 29~34는 정예 그림. docs/atlas/53~54)
			t_scale.append(ds * Data.MON_SCALE[t])
			tint_tab.append(Data.MON_TINT[t])
			_fill(atlas, alt, nf_tab, uv_tab, uvw_tab, sz_tab, lift_tab, ds * Data.MON_SCALE[t])
		else:
			# 정식 스프라이트가 없으면 예전 임시 스프라이트(2프레임)를 확대해서 쓴다
			t_scale.append(Data.MON_SCALE[t] * Cfg.BODY_K)
			tint_tab.append(Data.MON_TINT[t])
			_fill_legacy(atlas, Data.MON_SPRITE[t], Data.MON_SCALE[t] * Cfg.BODY_K)
		var ep := id + "_elite_move"
		if atlas.has_anim(ep):
			e_own.append(1)
			_fill(atlas, ep, enf_tab, euv_tab, euvw_tab, esz_tab, elift_tab, Cfg.BODY_K)
		else:
			e_own.append(0)
			enf_tab.append(nf_tab[t])
			for f in MF:
				var k := t * MF + f
				euv_tab.append_array(uv_tab.slice(k * 4, k * 4 + 4))
				euvw_tab.append_array(uvw_tab.slice(k * 4, k * 4 + 4))
				esz_tab.append(sz_tab[k] * ELITE_SCALE)
				elift_tab.append(lift_tab[k] * ELITE_SCALE)
func _fill(atlas: AtlasData, prefix: String, nf: PackedInt32Array, uvt: PackedFloat32Array, uvwt: PackedFloat32Array, szt: PackedVector2Array, lt: PackedFloat32Array, scale: float) -> void:
	var cnt := mini(atlas.count(prefix), MF)
	nf.append(cnt)
	var lift := atlas.center_lift(prefix + "_0")
	for f in MF:
		var nm := "%s_%d" % [prefix, f % cnt]
		var a := atlas.uv(nm)
		var w := atlas.uv(nm + "#w") if atlas.has_frame(nm + "#w") else a
		uvt.append_array(PackedFloat32Array([a.x, a.y, a.z, a.w]))
		uvwt.append_array(PackedFloat32Array([w.x, w.y, w.z, w.w]))
		szt.append(atlas.world_size(nm) * scale)
		lt.append(lift * scale)
func _fill_legacy(atlas: AtlasData, sprite: String, scale: float) -> void:
	nf_tab.append(2)
	for f in MF:
		var nm := "%s_%d" % [sprite, f % 2]
		var a := atlas.uv(nm)
		var w := atlas.uv(nm + "#w")
		uv_tab.append_array(PackedFloat32Array([a.x, a.y, a.z, a.w]))
		uvw_tab.append_array(PackedFloat32Array([w.x, w.y, w.z, w.w]))
		sz_tab.append(atlas.world_size(nm) * scale)
		lift_tab.append(0.0)
## 보스 uid에 자세 애니메이션을 건다. 프레임 from..to 를 ms 간격으로 재생, loop면 반복. 끝나면 걷기로 돌아간다.
func set_pose(u: int, prefix: String, ms: float, from: int = 0, to: int = -1, loop: bool = false, scale: float = 1.0, tint: Color = Color.WHITE) -> void:
	if not atlas_ref.has_anim(prefix):
		return
	pose_scale = scale * Cfg.BODY_K
	pose_tint = tint
	pose_uid = u
	pose_uv = atlas_ref.uvs(prefix)
	pose_uvw = atlas_ref.uvs(prefix, true)
	pose_sz = atlas_ref.world_sizes(prefix)
	pose_lift = atlas_ref.center_lift(prefix + "_0")
	pose_ms = ms
	pose_t = 0.0
	pose_loop = loop
	pose_from = from
	pose_to = (pose_uv.size() - 1) if to < 0 else mini(to, pose_uv.size() - 1)
func clear_pose() -> void:
	pose_uid = -1
func clear() -> void:
	n = 0
	uid_next = 1
	pose_uid = -1


## 스테이지 변이: 일반 몬스터(보스 제외)의 이동속도 배율과 색. 판 시작 때 한 번 부른다.
func set_stage(spd_mult: float, tint: Color) -> void:
	if base_speed.is_empty():
		base_speed = t_speed.duplicate()
		base_tint = tint_tab.duplicate()
	stage_spd = spd_mult
	for t in t_speed.size():
		if Data.is_boss(t):
			continue
		t_speed[t] = base_speed[t] * spd_mult * speed_k
		tint_tab[t] = base_tint[t] * tint


var stage_spd := 1.0
var speed_k := 1.0   # 시간에 따른 속도 배율(main._speed_ramp). 종류 표만 고치므로 싸다.


func set_speed_k(k: float) -> void:
	if absf(k - speed_k) < 0.005 or base_speed.is_empty():
		return
	speed_k = k
	for t in t_speed.size():
		if Data.is_boss(t):
			continue
		t_speed[t] = base_speed[t] * stage_spd * speed_k


func spawn(t: int, p: Vector2, hp_mult: float, is_elite: bool) -> void:
	if n >= CAP:
		return
	var i := n
	n += 1
	pos[i] = p
	hp[i] = Data.MON_HP[t] * hp_mult * (12.0 if is_elite else 1.0)
	kn[i] = Vector2.ZERO
	flash[i] = 0.0
	anim[i] = randf()
	spd[i] = (0.85 + randf() * 0.3) * (0.8 if is_elite else 1.0)
	slow_t[i] = 0.0
	slow_f[i] = 1.0
	st[i] = 0
	st_t[i] = 0.0
	dot[i] = 0.0
	dot_t[i] = 0.0
	vul_t[i] = 0.0
	fear_t[i] = 0.0
	elem[i] = 0
	elem_t[i] = 0.0
	rad[i] = Data.MON_R[t] * (ELITE_SCALE if is_elite else 1.0)
	orbit_hit[i] = -9.0
	type[i] = t
	elite[i] = 1 if is_elite else 0
	uid[i] = uid_next
	uid_next += 1
	act_at[i] = clock + 1.0 + randf() * 2.0
	shown[i] = 255


## 몬스터 i를 dur초 동안 속도 f배로 만든다(0 = 속박). 보스는 절반만 걸린다.
func slow(i: int, f: float, dur: float) -> void:
	if Data.is_boss(type[i]) or Data.is_mid(type[i]):
		f = lerpf(f, 1.0, 0.5)
		dur *= 0.5
	if slow_t[i] > 0.0:
		f = minf(f, slow_f[i])
	slow_f[i] = f
	slow_t[i] = maxf(slow_t[i], dur)


## 상태 이상을 건다. val: 둔화 배율(ST_SLOW), 초당 피해(화상·독·출혈)
func status(i: int, kind: int, dur: float, val: float = 0.0) -> void:
	var big := Data.is_boss(type[i]) or Data.is_mid(type[i])
	match kind:
		ST_STUN, ST_FREEZE, ST_ROOT:
			slow(i, 0.0, dur)
		ST_SLOW:
			slow(i, val if val > 0.0 else 0.5, dur)
		ST_FEAR:
			if not big:
				fear_t[i] = maxf(fear_t[i], dur)
		ST_BURN, ST_POISON, ST_BLEED:
			if not big:
				dot[i] = val if dot_t[i] <= 0.0 else maxf(dot[i], val)
				dot_t[i] = maxf(dot_t[i], dur)
		ST_CURSE, ST_BREAK:
			vul_t[i] = maxf(vul_t[i], dur * (0.5 if big else 1.0))
	if big:
		dur *= 0.5
	var cur := int(st[i])
	if st_t[i] <= 0.0 or ST_PRI[kind] >= ST_PRI[cur]:
		if cur != kind or st_t[i] <= 0.0:
			st_new |= 1 << kind
			st_t[i] = dur
		else:
			st_t[i] = maxf(st_t[i], dur)
		st[i] = kind
		shown[i] = 255


## 독을 겹쳐 쌓는다(맹독): 초당 피해를 더하되 cap까지
func dot_add(i: int, dps: float, dur: float, cap: float) -> void:
	if Data.is_boss(type[i]) or Data.is_mid(type[i]):
		return
	dot[i] = minf(cap, (dot[i] if dot_t[i] > 0.0 else 0.0) + dps)
	dot_t[i] = maxf(dot_t[i], dur)
	status(i, ST_POISON, dur, dot[i])


## 기절·얼음: 행동하지 않고 닿아도 피해를 주지 않는다
func held(i: int) -> bool:
	return st_t[i] > 0.0 and (st[i] == ST_STUN or st[i] == ST_FREEZE)


## 받는 피해 배율 (저주, 방어 깨짐)
func vuln(i: int) -> float:
	return 1.3 if vul_t[i] > 0.0 else 1.0


func _copy(from: int, to: int) -> void:
	pos[to] = pos[from]
	kn[to] = kn[from]
	hp[to] = hp[from]
	flash[to] = flash[from]
	anim[to] = anim[from]
	spd[to] = spd[from]
	slow_t[to] = slow_t[from]
	slow_f[to] = slow_f[from]
	st[to] = st[from]
	st_t[to] = st_t[from]
	dot[to] = dot[from]
	dot_t[to] = dot_t[from]
	vul_t[to] = vul_t[from]
	fear_t[to] = fear_t[from]
	elem[to] = elem[from]
	elem_t[to] = elem_t[from]
	rad[to] = rad[from]
	orbit_hit[to] = orbit_hit[from]
	type[to] = type[from]
	elite[to] = elite[from]
	uid[to] = uid[from]
	act_at[to] = act_at[from]
	shown[to] = 255


## hp<=0인 몬스터를 on_death(index)로 알린 뒤 배열에서 제거한다.
func compact(on_death: Callable) -> void:
	var w := 0
	for i in n:
		if hp[i] <= 0.0:
			on_death.call(i)
			continue
		if w != i:
			_copy(i, w)
		w += 1
	n = w


func rebuild_grid() -> void:
	head.fill(-1)
	for i in n:
		var p := pos[i]
		var c := (int(floorf(p.x * INV_CELL)) & MASK) + (int(floorf(p.y * INV_CELL)) & MASK) * DIM
		nxt[i] = head[c]
		head[c] = i


## 추격, 넉백, 분리(겹침 해소)
## 화면 밖(respawn_r 바깥) 몬스터는 격프레임으로 2배 dt를 써서 이동한다.
func move(dt: float, pp: Vector2, respawn_r: float) -> void:
	frame += 1
	clock += dt
	anim_t += dt * 1.6
	var phase := frame & 3
	var par := frame & 1
	var kd := exp(-7.0 * dt)
	var kd2 := kd * kd
	var far := respawn_r + 450.0
	var far2 := far * far
	var near2 := respawn_r * respawn_r
	var push_k := 90.0 * 4.0 * dt
	for i in n:
		var p := pos[i]
		var d := pp - p
		var d2 := d.length_squared()
		if d2 > far2:
			var a := randf() * TAU
			pos[i] = pp + Vector2(cos(a), sin(a)) * respawn_r
			continue
		var step := dt
		var kdv := kd
		if d2 > near2:
			if (i & 1) != par:
				continue
			step = dt * 2.0
			kdv = kd2
		var dist := sqrt(d2)
		if dist < 0.001:
			dist = 1.0
		var k := kn[i]
		var sp := t_speed[type[i]] * spd[i]
		if slow_t[i] > 0.0:
			slow_t[i] -= step
			sp *= slow_f[i]
		if elem_t[i] > 0.0:
			elem_t[i] -= step
			if elem_t[i] <= 0.0:
				elem[i] = 0
		if st_t[i] > 0.0:
			st_t[i] -= step
			if st_t[i] <= 0.0:
				shown[i] = 255
				# 보이는 상태가 끝나도 남은 효과가 있으면 그 상태로 바꿔 계속 센다
				var rest := maxf(dot_t[i], maxf(vul_t[i], fear_t[i]))
				if rest > 0.0:
					st_t[i] = rest
					st[i] = ST_POISON if rest == dot_t[i] else (ST_CURSE if rest == vul_t[i] else ST_FEAR)
			if dot_t[i] > 0.0:
				dot_t[i] -= step
				hp[i] -= dot[i] * step
			if vul_t[i] > 0.0:
				vul_t[i] -= step
			if fear_t[i] > 0.0:
				fear_t[i] -= step
				sp = -sp * 0.8
		p += (d * (sp / dist) + k) * step
		kn[i] = k * kdv
		var fl := flash[i]
		if fl > 0.0:
			flash[i] = fl - step

		# 4프레임에 한 번만 분리 계산(비용 절감, 힘은 4배). 화면 밖은 생략.
		if step == dt and (i & 3) == phase:
			var cx := int(floorf(p.x * INV_CELL))
			var cy := int(floorf(p.y * INV_CELL))
			var checks := 0
			var ri := rad[i]
			for oy in range(-1, 2):
				if checks >= 7:
					break
				for ox in range(-1, 2):
					if checks >= 7:
						break
					var j := head[((cx + ox) & MASK) + ((cy + oy) & MASK) * DIM]
					while j != -1 and checks < 7:
						if j != i and j < n:
							checks += 1
							var e := p - pos[j]
							var mn := (ri + rad[j]) * 0.7
							var e2 := e.length_squared()
							if e2 < mn * mn:
								if e2 < 0.0001:
									p += Vector2(randf() - 0.5, randf() - 0.5) * push_k
								else:
									var el := sqrt(e2)
									p += e * ((mn - el) / mn * push_k / el)
						j = nxt[j]
		pos[i] = p


## (x,y) 반경 r 안의 살아있는 몬스터 인덱스를 qbuf에 담고 개수를 돌려준다.
func query(x: float, y: float, r: float) -> int:
	var m := 36.0
	var x0 := int(floorf((x - r - m) * INV_CELL))
	var x1 := int(floorf((x + r + m) * INV_CELL))
	var y0 := int(floorf((y - r - m) * INV_CELL))
	var y1 := int(floorf((y + r + m) * INV_CELL))
	var cnt := 0
	var cap := qbuf.size()
	for cy in range(y0, y1 + 1):
		for cx in range(x0, x1 + 1):
			var j := head[(cx & MASK) + (cy & MASK) * DIM]
			while j != -1:
				if j < n and hp[j] > 0.0:
					var dx := pos[j].x - x
					var dy := pos[j].y - y
					var rr := r + rad[j]
					if dx * dx + dy * dy <= rr * rr and cnt < cap:
						qbuf[cnt] = j
						cnt += 1
				j = nxt[j]
	return cnt


## 가장 가까운 살아있는 몬스터. 좁은 반경부터 찾아 비용을 줄인다. 없으면 -1.
func nearest(x: float, y: float, max_r: float, exclude: PackedInt32Array = PackedInt32Array()) -> int:
	var r := minf(260.0, max_r)
	while true:
		var cnt := query(x, y, r)
		var best := -1
		var bd := INF
		for k in cnt:
			var i := qbuf[k]
			if exclude.has(i):
				continue
			var d := (pos[i] - Vector2(x, y)).length_squared()
			if d < bd:
				bd = d
				best = i
		if best >= 0 or r >= max_r:
			return best
		r = minf(r * 2.7, max_r)
	return -1


## MultiMesh 버퍼 갱신. 위치는 매 프레임, 나머지는 표시 상태가 바뀔 때만 쓴다.
func render(px: float, dt: float = 0.0) -> void:
	var b := mm.buf
	var at := anim_t
	var sc := 0
	var pose_f := -1
	if pose_uid >= 0:
		pose_t += dt
		var span := pose_to - pose_from + 1
		var k := int(pose_t * 1000.0 / pose_ms)
		if pose_loop:
			pose_f = pose_from + k % span
		elif k < span:
			pose_f = pose_from + k
		else:
			pose_uid = -1
	for i in n:
		var p := pos[i]
		var t := type[i]
		var el := elite[i] == 1
		var fl := 8 if flash[i] > 0.0 else 0
		var face := 16 if p.x < px else 0
		var o := i * 16
		if pose_f >= 0 and uid[i] == pose_uid:
			var sz := pose_sz[pose_f] * pose_scale
			var u: Vector4 = pose_uvw[pose_f] if fl == 8 else pose_uv[pose_f]
			b[o] = sz.x if face == 16 else -sz.x
			b[o + 5] = sz.y
			b[o + 3] = p.x
			b[o + 7] = p.y - pose_lift * pose_scale + rad[i] * 0.55
			b[o + 8] = 1.0 if fl == 8 else pose_tint.r
			b[o + 9] = 1.0 if fl == 8 else pose_tint.g
			b[o + 10] = 1.0 if fl == 8 else pose_tint.b
			b[o + 11] = 1.0
			b[o + 12] = u.x
			b[o + 13] = u.y
			b[o + 14] = u.z
			b[o + 15] = u.w
			shown[i] = 255
			continue
		var nf := enf_tab[t] if el else nf_tab[t]
		var stk := int(st[i]) if st_t[i] > 0.0 else 0
		# 기절·얼음 중에는 걷는 그림을 멈춘다
		var f := (int((at + anim[i]) * 5.0) if stk != ST_STUN and stk != ST_FREEZE else 0) % nf
		var ev := int(elem[i])
		var tint_st := 128 if stk > 0 and stk != ST_STUN else 0
		var sv := f | fl | face | (ev << 5) | tint_st
		var k := t * MF + f
		var lift := elift_tab[k] if el else lift_tab[k]
		b[o + 3] = p.x + (sin(at * 40.0 + float(i)) * 2.0 if stk == ST_STUN else 0.0)
		# 발바닥 피벗: 그림 중심을 위로 올리되 충돌 중심보다 조금 아래에 발이 오게 한다
		b[o + 7] = p.y - lift + rad[i] * 0.55
		if stk > 0:
			var uvs: Array = st_uv[stk]
			if not uvs.is_empty() and sc < ST_CAP:
				var sf := int(at * 5.0 + anim[i] * 4.0) % uvs.size()
				var px_sz: Vector2 = st_sz[stk][sf]
				var w := rad[i] * (1.5 if ST_HEAD[stk] == 1 else 2.4)
				var h := w * px_sz.y / maxf(px_sz.x, 1.0)
				var cy := b[o + 7]
				if ST_HEAD[stk] == 1:
					var mh := (esz_tab[k] if el else sz_tab[k]).y
					cy -= mh * 0.5 + h * 0.15
				smm.put(sc, p.x, cy, w, h, 0.0, uvs[sf], Color(1, 1, 1, minf(1.0, st_t[i] * 4.0)))
				sc += 1
		if uid[i] == gold_uid:
			var gti := k * 4
			var gsz := esz_tab[k] if el else sz_tab[k]
			var guw := euvw_tab if el else uvw_tab
			var gl := 0.85 + 0.25 * sin(at * 12.0) + (0.4 if fl == 8 else 0.0)
			b[o] = gsz.x if face == 16 else -gsz.x
			b[o + 5] = gsz.y
			b[o + 8] = GOLD_TINT.r * gl
			b[o + 9] = GOLD_TINT.g * gl
			b[o + 10] = GOLD_TINT.b * gl
			b[o + 11] = 1.0
			b[o + 12] = guw[gti]
			b[o + 13] = guw[gti + 1]
			b[o + 14] = guw[gti + 2]
			b[o + 15] = guw[gti + 3]
			shown[i] = 255
			continue
		if sv == shown[i]:
			continue
		shown[i] = sv
		var ti := k * 4
		var sz := esz_tab[k] if el else sz_tab[k]
		var uvt := euv_tab if el else uv_tab
		var uvwt := euvw_tab if el else uvw_tab
		b[o] = sz.x if face == 16 else -sz.x
		b[o + 5] = sz.y
		if fl == 8:
			b[o + 8] = 1.0
			b[o + 9] = 1.0
			b[o + 10] = 1.0
			b[o + 12] = uvwt[ti]
			b[o + 13] = uvwt[ti + 1]
			b[o + 14] = uvwt[ti + 2]
			b[o + 15] = uvwt[ti + 3]
		else:
			if el and e_own[t] == 0:
				b[o + 8] = 1.0
				b[o + 9] = 0.85
				b[o + 10] = 0.45
			else:
				var tc: Color = tint_tab[t]
				if ev > 0:
					tc = tc * ELEM_TINT[ev]
				if tint_st != 0:
					tc = tc * ST_TINT[stk]
				b[o + 8] = tc.r
				b[o + 9] = tc.g
				b[o + 10] = tc.b
			b[o + 12] = uvt[ti]
			b[o + 13] = uvt[ti + 1]
			b[o + 14] = uvt[ti + 2]
			b[o + 15] = uvt[ti + 3]
		b[o + 11] = 1.0
	mm.set_count(n)
	mm.upload()
	smm.set_count(sc)
	smm.upload()
