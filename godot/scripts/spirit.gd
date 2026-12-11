class_name Spirit
extends RefCounted
## 주인공을 따라다니는 정령. Data.SPIRITS의 id와 레벨(1~5)로 동작이 정해진다.
## 레벨마다 기술이 하나씩 열린다(Data.SPIRIT_SKILLS). 모습: Lv1~2 아기, Lv3~4 성장, Lv5 각성(Data.spirit_form).
## 성장 모습 정식 그림: spirit_<id>_f2_idle(성장), spirit_<id>_f3_idle(각성). 없으면 기본 그림을 키우고 빛을 더한다.
## - fire : 가까운 적에게 화염탄을 쏘고, 맞으면 주변에 폭발 피해
## - water: 주기적으로 최대 체력의 일부를 회복
## - wind : 이동속도 증가(패시브), 주기적인 돌풍으로 주변 적을 밀쳐내며 피해
## - earth: 피격을 한 번 막는 보호막(재생), 받는 피해 감소(패시브)
## 그래픽: 정식 그림(spirit_*, fx_spirit_*, proj_spirit_fire)이 있으면 쓰고, 없으면 흰 입자(fx_puff)에 원소 색을 입혀 그린다.
## 정식 에셋 ID는 docs/ASSETS.md의 spirit_* 항목을 따른다. 아틀라스에 `spirit_{id}_idle`이 있으면 그것을 쓴다.

const FB_CAP := 24
const FB_SPEED := 430.0

var g
var mm: MM
var id := ""
var lv := 1
var color := Color.WHITE
var pos := Vector2.ZERO
var t := 0.0
var cd := 1.5
var shields := 0
var shield_max := 0
var shield_cd := 0.0
var fb_pos := PackedVector2Array()
var fb_vel := PackedVector2Array()
var fb_life := PackedFloat32Array()
var fb_n := 0

var uv_puff: Vector4
var sz_puff: Vector2
var own_uvs: Array[Vector4] = []
var own_sz: Array[Vector2] = []
var fb_uvs: Array[Vector4] = []
var fb_sz: Array[Vector2] = []
var guard_uvs: Array[Vector4] = []
var guard_sz: Array[Vector2] = []
var fb_own := false  # 정식 정령 화염탄(proj_spirit_fire)
## 레벨 기술 타이머: cd2(Lv4 기술), cd3(Lv3/Lv5 기술)
var cd2 := 6.0
var cd3 := 3.0
var form := 0
## 성장 모습 그림을 찾았는지(못 찾으면 기본 그림을 키운다)
var form_own := false
## 발현: active면 곁에 나타나 싸우는 중, 아니면 쉬는 중(rest_t초 뒤 다시 나타남)
var active := false
var act_t := 0.0
var rest_t := 4.0
## 생명의 샘(물 Lv5): 한 판에 한 번
var fountain_used := false
## 회오리(바람 Lv4)
var tor_pos := Vector2.ZERO
var tor_dir := Vector2.RIGHT
var tor_t := 0.0
var tor_tick := 0.0
## 불사조 강하(불 Lv5) 연출: 정령이 날아간 끝 위치
var dive_t := 0.0
## 던전에서 만난(아직 계약 전) 정령 그림
var meet_uvs: Array[Vector4] = []
var meet_sz: Array[Vector2] = []
var meet_col := Color.WHITE
var guard_own := false  # 정식 대지 보호막(fx_spirit_shield)


func _init(game, atlas: AtlasData, mat: Material) -> void:
	g = game
	mm = MM.new(atlas.texture, mat, FB_CAP + 20)
	fb_pos.resize(FB_CAP)
	fb_vel.resize(FB_CAP)
	fb_life.resize(FB_CAP)
	uv_puff = atlas.uv("fx_puff")
	sz_puff = atlas.size("fx_puff")
	# 정식 그림(docs/atlas/33_spirits.md)이 있으면 그것, 없으면 임시 그림
	fb_own = atlas.has_anim("proj_spirit_fire")
	var fb_id := "proj_spirit_fire" if fb_own else "es_fireball"
	if atlas.has_anim(fb_id):
		fb_uvs = atlas.uvs(fb_id)
		fb_sz = atlas.world_sizes(fb_id)
	guard_own = atlas.has_anim("fx_spirit_shield")
	var gd_id := "fx_spirit_shield" if guard_own else "fx_guard"
	if atlas.has_anim(gd_id):
		guard_uvs = atlas.uvs(gd_id)
		guard_sz = atlas.world_sizes(gd_id)


## 정식 이펙트가 있으면 그것을, 없으면 임시 이펙트를 재생한다
func _fx(own: String, temp: String, p: Vector2, ms: float, sc: float, temp_sc: float, col: Color, fl: float = 1.0) -> void:
	if g.fx_over.has(own):
		# 정식 그림 중 흰빛 등장·퇴장 그림은 정령 색을 입힌다
		g.fx_over.play(own, p, ms, sc, 0.0, fl, col if own.begins_with("fx_spirit_appear") or own.begins_with("fx_spirit_vanish") else Color.WHITE, 0.0, 0.0, 1, 1.0, true)
	elif temp != "":
		g.fx_over.play(temp, p, ms, temp_sc, 0.0, fl, col, 0.0, 0.0, 1, 1.0, true)


## id == "" 이면 정령 없음
func setup(spirit_id: String, level: int, atlas: AtlasData) -> void:
	id = spirit_id
	lv = clampi(level, 1, Data.SPIRIT_MAX)
	color = Data.spirit_def(id)["color"] if id != "" else Color.WHITE
	pos = g.ppos + Vector2(-30, -40)
	t = 0.0
	cd = 1.5
	fb_n = 0
	shield_max = (3 if lv >= 5 else (2 if lv >= 3 else 1)) if id == "earth" else 0
	shields = shield_max
	shield_cd = _shield_time()
	cd2 = 6.0
	cd3 = 3.0
	tor_t = 0.0
	dive_t = 0.0
	fountain_used = false
	active = false
	rest_t = 4.0
	act_t = 0.0
	form = Data.spirit_form(lv)
	form_own = false
	own_uvs.clear()
	own_sz.clear()
	if id == "":
		return
	var cands: Array[String] = []
	if form >= 1:
		cands.append("spirit_%s_f%d_idle" % [id, form + 1])
	cands.append("spirit_%s_idle" % id)
	for pre in cands:
		if atlas.has_anim(pre):
			own_uvs = atlas.uvs(pre)
			own_sz = atlas.world_sizes(pre)
			form_own = pre.contains("_f")
			break


## 만남 정령 그림 준비 (id == ""이면 지운다)
func set_meet(mid: String, atlas: AtlasData) -> void:
	meet_uvs.clear()
	meet_sz.clear()
	if mid == "":
		return
	meet_col = Data.spirit_def(mid)["color"]
	var pre := "spirit_%s_idle" % mid
	if atlas.has_anim(pre):
		meet_uvs = atlas.uvs(pre)
		meet_sz = atlas.world_sizes(pre)


# ---------- 패시브 수치 (main._recalc에서 사용) ----------
func speed_bonus() -> float:
	return 0.05 + 0.02 * lv if id == "wind" and active else 0.0


func damage_taken_mult() -> float:
	return 1.0 - (0.04 * lv if lv >= 2 else 0.0) if id == "earth" and active else 1.0


## 피격 순간 배율(물 Lv3: 체력 30% 아래면 -30%)
func hit_mult() -> float:
	if id == "water" and active and lv >= 3 and g.php < g.max_hp * 0.3:
		return 0.7
	return 1.0


## 물 Lv5 생명의 샘: 쓰러질 피해를 한 번 막는다
func save_life() -> bool:
	if id != "water" or lv < 5 or fountain_used:
		return false
	fountain_used = true
	g.php = g.max_hp * 0.5
	g.iframes = 2.0
	_fx("fx_spirit_heal", "", g.ppos - Vector2(0, 20), 70.0, 2.4, 2.0, color)
	g.fx_play(true, [["fx_levelup_pillar", 1.4], ["fx_hit_ring", 3.0, color]], g.ppos, 60.0)
	g.skills.rings.add(g.ppos, 20.0, 260.0, 0.7, color, 8.0)
	g.toast(TranslationServer.translate("생명의 샘! 정령이 쓰러짐을 막았다"), color)
	g.sfx.level_up()
	return true


func _shield_time() -> float:
	return 13.5 - 1.5 * lv


## 보호막이 있으면 하나 소모하고 true (피해 무효)
func absorb() -> bool:
	if id != "earth" or not active or shields <= 0:
		return false
	shields -= 1
	shield_cd = _shield_time()
	g.fx_under.play("fx_ground_crack", g.ppos + Vector2(0, 12), 50.0, 0.9, 0.0, 1.0, color, 0.0, 0.0, 1, 1.0, true)
	_fx("fx_spirit_shield_break", "", g.ppos - Vector2(0, 6), 45.0, 1.4, 1.0, color)
	g.skills.rings.add(g.ppos, 10.0, 70.0, 0.35, color, 6.0)
	g.sfx.chest()
	if lv >= 3:  # 파편 방패: 깨질 때 돌 파편 폭발
		_burst(g.ppos, 120.0 + 30.0 * (lv - 3), (20.0 + 8.0 * lv) * (2.0 if lv >= 5 else 1.0), 500.0, 0.0, 0.0)
		g.fx_under.play("fx_ground_crack", g.ppos + Vector2(0, 12), 60.0, 1.5, 0.0, 1.0, color, 0.0, 0.0, 1, 1.0, true)
	return true


# ---------- 갱신 ----------
func update(dt: float) -> void:
	if id == "":
		return
	t += dt
	if id == "fire":
		_update_fireballs(dt)
	if not active:
		rest_t -= dt
		if rest_t <= 0.0:
			_manifest()
		return
	act_t -= dt
	if act_t <= 0.0:
		_vanish()
		return
	var target: Vector2 = g.ppos + Vector2(-34.0 * g.pface, -44.0 + sin(t * 3.0) * 6.0)
	pos = pos.lerp(target, 1.0 - exp(-7.0 * dt))
	cd -= dt
	cd2 -= dt
	cd3 -= dt
	match id:
		"fire":
			if cd <= 0.0:
				cd = 2.4 - 0.2 * lv
				_shoot(0.0)
				if lv >= 3:
					_shoot(0.25)
				if lv >= 5:
					_shoot(-0.25)
			if lv >= 4 and cd2 <= 0.0:
				cd2 = 8.0
				_fire_ring()
			if lv >= 5 and cd3 <= 0.0:
				cd3 = 14.0
				_phoenix()
		"water":
			if cd <= 0.0:
				cd = 6.0
				if g.php < g.max_hp:
					g.php = minf(g.max_hp, g.php + g.max_hp * (0.03 + 0.01 * lv))
					g._heal_fx()
					_fx("fx_spirit_heal", "", g.ppos - Vector2(0, 20), 70.0, 1.2, 1.0, color)
				g.skills.rings.add(g.ppos, 10.0, 60.0, 0.4, color, 4.0)
				if lv >= 2:  # 잔물결: 주변 감속
					_burst(g.ppos, 150.0, 0.0, 0.0, 0.5, 2.0)
			if lv >= 4 and cd2 <= 0.0:
				cd2 = 10.0
				_burst(g.ppos, 230.0, (10.0 + 4.0 * lv) * g.might, 760.0, 0.4, 2.0)
				_fx("fx_spirit_heal", "fx_frost_ring", g.ppos, 50.0, 3.0, 3.0, color)
				g.skills.rings.add(g.ppos, 30.0, 230.0, 0.5, color, 10.0)
				g.skills.rings.add(g.ppos, 10.0, 180.0, 0.6, Color(1, 1, 1, 0.6), 4.0, 0.1)
				g.sfx.play("ice", -3.0)
		"wind":
			if cd <= 0.0:
				cd = 7.5 - 0.5 * lv
				_gust()
			if lv >= 3 and cd3 <= 0.0:
				cd3 = 2.5
				_wind_blades()
			if lv >= 4:
				if cd2 <= 0.0:
					cd2 = 9.0
					tor_t = 4.0
					tor_pos = g.ppos + Vector2(g.pface * 60.0, 0)
					tor_dir = Vector2(g.pface, 0).rotated(randf_range(-0.4, 0.4))
				_update_tornado(dt)
			if lv >= 5:
				_storm(dt)
		"earth":
			if shields < shield_max:
				shield_cd -= dt
				if shield_cd <= 0.0:
					shields += 1
					shield_cd = _shield_time()
					g.skills.rings.add(g.ppos, 10.0, 55.0, 0.4, color, 4.0)
			if lv >= 4 and cd2 <= 0.0:
				cd2 = 12.0
				_quake()
	if dive_t > 0.0:
		dive_t -= dt


# ---------- 발현 ----------
func active_time() -> float:
	return Data.SPIRIT_ACTIVE[lv - 1]


func rest_time() -> float:
	return Data.SPIRIT_REST[lv - 1]


## 정령이 나타난다: 기술 타이머를 짧게 당겨 머무는 동안 기술을 쓰게 한다
func _manifest() -> void:
	active = true
	act_t = active_time()
	pos = g.ppos + Vector2(-34.0 * g.pface, -44.0)
	cd = 0.4
	cd2 = 1.5
	cd3 = 2.0
	shields = shield_max
	_fx("fx_spirit_appear", "fx_summon_portal", pos + Vector2(0, 10), 60.0, 1.0 + 0.3 * form, 0.6 + 0.25 * form, color)
	g.skills.rings.add(pos, 6.0, 50.0 + 25.0 * form, 0.4, color, 4.0 + 2.0 * form)
	g.sfx.play("magic", -8.0 + 2.0 * form, 60)
	g.on_spirit_change()


func _vanish() -> void:
	active = false
	rest_t = rest_time()
	tor_t = 0.0
	_fx("fx_spirit_vanish", "fx_puff", pos, 50.0, 0.6, 2.5 + form, color)
	g.on_spirit_change()


## HUD 한 줄: 소환 중 남은 초 또는 다시 오기까지 남은 초
func status_text() -> String:
	if id == "":
		return ""
	if active:
		return TranslationServer.translate("소환 %d초") % ceili(act_t)
	return TranslationServer.translate("대기 %d초") % ceili(rest_t)


# ---------- 레벨 기술 ----------
## 둘레 range 안 적에게 피해/밀치기/감속. slow_f: 속도 배율(0이면 기절), slow_t: 초
func _burst(p: Vector2, r: float, dmg: float, kb: float, slow_f: float, slow_t: float) -> void:
	var m: Monsters = g.monsters
	var cnt := m.query(p.x, p.y, r)
	for k in cnt:
		var i := m.qbuf[k]
		var d := m.pos[i] - p
		var dl := maxf(d.length(), 1.0)
		if dmg > 0.0:
			g.hit(i, dmg, d.x / dl, d.y / dl, kb)
		if slow_t > 0.0 and not Data.is_boss(m.type[i]):
			m.slow(i, slow_f, slow_t)


func _fire_ring() -> void:
	var pp: Vector2 = g.ppos
	var r := 150.0 + 15.0 * (lv - 4)
	_burst(pp, r, (26.0 + 8.0 * lv) * g.might, 300.0, 0.0, 0.0)
	for k in 10:
		var a := TAU * k / 10.0
		_fx("fx_spirit_fire_burst", "fx_death_fire", pp + Vector2.from_angle(a) * r * 0.8, 45.0, 1.0, 1.2, Color.WHITE)
	g.skills.rings.add(pp, 30.0, r, 0.45, color, 8.0)
	g.sfx.play("fire", -3.0)


## 불사조 강하: 정령이 가장 가까운 적 쪽으로 500px 꿰뚫고 날아가며 길을 불태운다
func _phoenix() -> void:
	var m: Monsters = g.monsters
	var tgt := m.nearest(pos.x, pos.y, 520.0)
	if tgt < 0:
		cd3 = 1.0
		return
	var dir := (m.pos[tgt] - pos).normalized()
	var dmg: float = 90.0 * g.might
	for k in 8:
		var p := pos + dir * (60.0 * (k + 1))
		_burst(p, 70.0, dmg, 420.0, 0.0, 0.0)
		g.fx_play(true, [["fx_spirit_fire_burst", 1.5], ["fx_death_fire", 1.8]], p, 45.0, 0.0, 1.0, 0.0, 0.03 * k, 1, true)
	g.skills.rings.add_line(pos, pos + dir * 480.0, 0.35, Color(1.0, 0.75, 0.3), 12.0)
	g.skills.rings.add(pos + dir * 480.0, 20.0, 140.0, 0.5, color, 9.0)
	pos += dir * 480.0
	dive_t = 0.6
	g.fx.add_hitstop(0.05)
	g.sfx.play("explode", -2.0)
	g.toast(TranslationServer.translate("불사조 강하!"), color)


func _wind_blades() -> void:
	var m: Monsters = g.monsters
	var cnt := m.query(pos.x, pos.y, 380.0)
	var n := 0
	for k in cnt:
		if n >= 3:
			break
		var i := m.qbuf[k]
		var d := m.pos[i] - pos
		var dl := maxf(d.length(), 1.0)
		g.hit(i, (14.0 + 5.0 * lv) * g.might, d.x / dl, d.y / dl, 200.0)
		g.skills.rings.add_line(pos, m.pos[i], 0.18, Color(0.75, 1.0, 0.8), 4.0)
		_fx("fx_spirit_gust", "fx_slash_wind", m.pos[i], 40.0, 0.6, 0.9, color)
		n += 1
	if n > 0:
		g.sfx.swing()


func _update_tornado(dt: float) -> void:
	if tor_t <= 0.0:
		return
	tor_t -= dt
	tor_pos += tor_dir * 150.0 * dt
	tor_tick -= dt
	if tor_tick > 0.0:
		return
	tor_tick = 0.2
	var m: Monsters = g.monsters
	var r := 95.0
	var cnt := m.query(tor_pos.x, tor_pos.y, r)
	for k in cnt:
		var i := m.qbuf[k]
		var d := tor_pos - m.pos[i]
		var dl := maxf(d.length(), 1.0)
		g.hit(i, (6.0 + 2.0 * lv) * g.might, -d.x / dl, -d.y / dl, 0.0)
		if not Data.is_boss(m.type[i]):
			m.kn[i] += d / dl * 260.0  # 가운데로 끌어당긴다
	_fx("fx_spirit_gust", "fx_slash_wind", tor_pos, 40.0, 1.4, 1.8, color)
	g.skills.rings.circle(tor_pos, r * 0.7, Color(color.r, color.g, color.b, 0.6), 4.0)


## 폭풍의 눈: 1초마다 주변 적 2명에게 낙뢰
func _storm(dt: float) -> void:
	if cd3 > 0.0:
		return
	cd3 = 1.0
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var cnt := m.query(pp.x, pp.y, 320.0)
	if cnt <= 0:
		return
	for n in 2:
		var i := m.qbuf[randi() % cnt]
		var p := m.pos[i]
		_burst(p, 55.0, 40.0 * g.might, 120.0, 0.0, 0.0)
		g.fx_play(true, [["fx_bolt_strike", 1.2], ["fx_hit_ring", 1.5, Color(0.8, 1.0, 1.0)]], p - Vector2(0, 20), 40.0)
		g.skills.rings.add_line(p - Vector2(0, 260), p, 0.12, Color(0.85, 1.0, 1.0), 4.0)
	g.skills.rings.circle(pp, 320.0, Color(color.r, color.g, color.b, 0.15), 2.0)
	g.sfx.play("zap", -6.0, 70)


func _quake() -> void:
	var pp: Vector2 = g.ppos
	var awake := lv >= 5
	var r := 300.0 if awake else 200.0
	_burst(pp, r, (16.0 + 6.0 * lv) * g.might * (2.0 if awake else 1.0), 260.0, 0.0, 1.4 if awake else 1.0)
	g.fx_under.play("fx_ground_crack", pp + Vector2(0, 12), 70.0, r / 60.0, 0.0, 1.0, color, 0.2, 0.0, 1, 1.0, true)
	g.skills.rings.add(pp, 20.0, r, 0.5, color, 10.0)
	g.skills.rings.add(pp, 10.0, r * 0.7, 0.4, Color(1, 1, 1, 0.5), 5.0, 0.1)
	g.sfx.play("slam", -2.0)


func _shoot(spread: float) -> void:
	var m: Monsters = g.monsters
	var tgt := m.nearest(pos.x, pos.y, 460.0)
	if tgt < 0 or fb_n >= FB_CAP:
		cd = 0.3  # 적이 없으면 잠시 뒤 다시 찾는다
		return
	var dir := (m.pos[tgt] - pos).normalized().rotated(spread)
	fb_pos[fb_n] = pos
	fb_vel[fb_n] = dir * FB_SPEED
	fb_life[fb_n] = 1.4
	fb_n += 1
	g.sfx.arrow()


func _update_fireballs(dt: float) -> void:
	var m: Monsters = g.monsters
	var w := 0
	for i in fb_n:
		var p := fb_pos[i] + fb_vel[i] * dt
		var l := fb_life[i] - dt
		var hit := m.query(p.x, p.y, 10.0) > 0
		if hit or l <= 0.0:
			if hit:
				_explode(p, fb_vel[i].normalized())
			continue
		fb_pos[w] = p
		fb_vel[w] = fb_vel[i]
		fb_life[w] = l
		w += 1
	fb_n = w


func _explode(p: Vector2, dir: Vector2) -> void:
	var m: Monsters = g.monsters
	var r := 58.0 + 6.0 * lv + (18.0 if lv >= 2 else 0.0) + 20.0 * form
	var dmg: float = (18.0 + 10.0 * lv) * g.might * (1.25 if lv >= 2 else 1.0)
	var cnt := m.query(p.x, p.y, r)
	for k in cnt:
		var i := m.qbuf[k]
		var d := m.pos[i] - p
		var dl := maxf(d.length(), 1.0)
		g.hit(i, dmg, d.x / dl if dl > 1.0 else dir.x, d.y / dl if dl > 1.0 else dir.y, 240.0)
	_fx("fx_spirit_fire_burst", "fx_death_fire", p, 45.0, 1.0 + 0.4 * form, 1.2 + 0.5 * form, Color.WHITE)
	g.skills.rings.add(p, 8.0, r, 0.3, color, 5.0)
func _gust() -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var r := 130.0 + 10.0 * lv + (45.0 if lv >= 2 else 0.0)
	var dmg: float = (6.0 + 4.0 * lv) * g.might * (1.5 if lv >= 2 else 1.0)
	var cnt := m.query(pp.x, pp.y, r)
	for k in cnt:
		var i := m.qbuf[k]
		var d := m.pos[i] - pp
		var dl := maxf(d.length(), 1.0)
		g.hit(i, dmg, d.x / dl, d.y / dl, 620.0)
	g.skills.rings.add(pp, 16.0, r, 0.4, color, 6.0)
	_fx("fx_spirit_gust", "fx_slash_wind", pp + Vector2(0, -10), 50.0, r / 44.0, 1.6, color, g.pface)
	g.sfx.swing()


# ---------- 그리기 ----------
## 몸 크기: 아기 0.5~0.58, 성장 0.8~0.88(성장 그림이면 0.65), 각성 1.15(각성 그림이면 0.75)
func body_scale() -> float:
	if form == 0:
		return 0.5 + 0.08 * (lv - 1)
	if form_own:
		# 정식 그림(성장 약 63px, 각성 약 68px)이 임시 그림을 키운 크기(약 60, 85 월드 px)와 같아지게
		return (0.46 + 0.04 * (lv - 3)) if form == 1 else 0.6
	return (0.8 + 0.08 * (lv - 3)) if form == 1 else 1.15
func render() -> void:
	var n := 0
	var show := active
	# 만남 정령 (계약 전, 땅 위에 떠 있다)
	if g.meet_id != "":
		var mp: Vector2 = g.meet_pos + Vector2(0, -20.0 + sin(g.elapsed * 2.5) * 6.0)
		var pl := 1.0 + 0.15 * sin(g.elapsed * 6.0)
		mm.put(n, mp.x, mp.y, sz_puff.x * 7.0 * pl, sz_puff.y * 7.0 * pl, 0.0, uv_puff, Color(meet_col.r, meet_col.g, meet_col.b, 0.3))
		n += 1
		if not meet_uvs.is_empty():
			var mf := int(g.elapsed * 8.0) % meet_uvs.size()
			mm.put(n, mp.x, mp.y, meet_sz[mf].x * 0.9, meet_sz[mf].y * 0.9, 0.0, meet_uvs[mf], Color.WHITE)
		else:
			mm.put(n, mp.x, mp.y, sz_puff.x * 3.0, sz_puff.y * 3.0, 0.0, uv_puff, meet_col)
		n += 1
	if id == "":
		mm.set_count(n)
		mm.upload()
		return
	var pulse := 1.0 + 0.12 * sin(t * 7.0)
	# 보호막 (대지)
	if show and id == "earth" and shields > 0 and not guard_uvs.is_empty():
		var gf := int(t * 10.0) % guard_uvs.size()
		var gs := (1.0 if guard_own else 1.35) + 0.15 * (shields - 1)
		var gc := Color(1, 1, 1, 0.9) if guard_own else Color(color.r, color.g, color.b, 0.7)
		mm.put(n, g.ppos.x, g.ppos.y - 6.0, guard_sz[gf].x * gs, guard_sz[gf].y * gs, 0.0 if guard_own else t * 0.6, guard_uvs[gf], gc)
		n += 1
	# 성장할수록 빛(후광)이 커지고 밝아진다. 각성은 둘레에 불티가 돈다
	if show and lv >= 2:
		var ar := sz_puff.x * (3.0 + 1.2 * form + 0.4 * lv) * pulse
		mm.put(n, pos.x, pos.y, ar, ar, 0.0, uv_puff, Color(color.r, color.g, color.b, 0.12 + 0.06 * form))
		n += 1
	if show and form >= 2:
		for k in 3:
			var a := t * 2.2 + TAU * k / 3.0
			var sp := pos + Vector2(cos(a) * 26.0, sin(a) * 12.0)
			mm.put(n, sp.x, sp.y, sz_puff.x * 1.1, sz_puff.y * 1.1, 0.0, uv_puff, Color(minf(1.0, color.r + 0.3), minf(1.0, color.g + 0.3), minf(1.0, color.b + 0.3), 0.9))
			n += 1
	# 정령 몸체: 아기(작게) → 성장 → 각성(크게). 성장 그림이 없으면 기본 그림을 키운다
	if not show:
		pass
	elif not own_uvs.is_empty():
		var f := int(t * (8.0 + 2.0 * form)) % own_uvs.size()
		var sc := body_scale()
		mm.put(n, pos.x, pos.y, own_sz[f].x * sc * g.pface, own_sz[f].y * sc, 0.0, own_uvs[f], Color.WHITE)
		n += 1
	else:
		var base := sz_puff.x
		mm.put(n, pos.x, pos.y, base * 4.2 * pulse, base * 4.2 * pulse, 0.0, uv_puff, Color(color.r, color.g, color.b, 0.28))
		mm.put(n + 1, pos.x, pos.y, base * 2.3, base * 2.3, 0.0, uv_puff, Color(color.r, color.g, color.b, 0.95))
		mm.put(n + 2, pos.x - 1.0, pos.y - 1.5, base * 1.0, base * 1.0, 0.0, uv_puff, Color(1, 1, 1, 0.95))
		n += 3
	# 화염탄
	for i in fb_n:
		if fb_uvs.is_empty():
			mm.put(n, fb_pos[i].x, fb_pos[i].y, sz_puff.x * 2.0, sz_puff.y * 2.0, 0.0, uv_puff, color)
		else:
			var ff := int((t + i * 0.1) * 12.0) % fb_uvs.size()
			var fs := (0.8 if fb_own else 1.3) * (1.0 + 0.35 * form)  # 마법 진화: 단계마다 커진다
			mm.put(n, fb_pos[i].x, fb_pos[i].y, fb_sz[ff].x * fs, fb_sz[ff].y * fs, fb_vel[i].angle(), fb_uvs[ff], Color.WHITE)
		n += 1
	mm.set_count(n)
	mm.upload()
