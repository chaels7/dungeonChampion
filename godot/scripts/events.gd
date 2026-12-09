class_name Events
extends RefCounted
## 판 중 재미 요소 (2026-12-09 사용자 선택: 보물 고블린, 저주 제단)
## - 보물 고블린: 금빛 고블린이 나타나 도망친다. GOB_LIFE초 안에 잡으면 동전 비 + 상자 + 무기, 놓치면 사라진다.
##   맞을 때마다 동전을 흘린다. 몬스터 배열 안의 한 마리(uid로 찾음)라 수천 마리 구조를 그대로 쓴다.
## - 저주 제단: 맵에 제단이 생긴다. 고리 안에 ALTAR_HOLD초 서 있으면 저주 시험 시작:
##   CURSE_SEC초 동안 몬스터가 더 많고 튼튼하며 정예가 계속 온다. 버티면 좋은 상자 + 무기 + 희귀 장비 기회.

## 보물 고블린
const GOB_FIRST := Vector2(70.0, 170.0)    # 첫 고블린이 나올 시각(초) 범위
const GOB_SECOND := Vector2(280.0, 420.0)  # 두 번째 고블린 시각 범위
const GOB_SECOND_P := 0.6                  # 두 번째 고블린이 나올 확률
const GOB_LIFE := 25.0                     # 이 시간 안에 못 잡으면 도망친다
const GOB_HP := 30.0                       # 그때 일반 몬스터 체력 배율 × 이 값
const GOB_SPEED := 0.78                    # 주인공 이동 속도 대비 도망 속도
const GOB_COIN_GAP := 0.35                 # 맞는 동안 동전을 흘리는 간격(초)
const GOB_GOLD := 3.0                      # 잡으면 그 스테이지 금 상자 골드의 이 배수만큼 동전 비
const GOB_WEAPON_P := 0.5                  # 잡으면 무기 드롭 확률
const GOLD_TINT := Color(1.5, 1.2, 0.3)

## 저주 제단
const ALTAR_AT := Vector2(110.0, 230.0)    # 제단이 생길 시각 범위
const ALTAR_DIST := 380.0                  # 주인공에게서 떨어진 거리
const ALTAR_R := 46.0                      # 발동 고리 반지름
const ALTAR_HOLD := 1.5                    # 고리 안에 서 있어야 하는 시간
const ALTAR_LIFE := 90.0                   # 안 건드리면 사라지는 시간
const CURSE_SEC := 40.0                    # 저주 시험 길이
const CURSE_HP := 1.35                     # 시험 중 새 몬스터 체력 배율
const CURSE_SPAWN := 1.8                   # 시험 중 몬스터 수 배율
const CURSE_ELITE_GAP := 7.0               # 시험 중 정예가 오는 간격

var g
var t := 0.0
# 고블린
var gob_times: Array[float] = []
var gob_uid := -1
var gob_t := 0.0
var gob_hp := 0.0
var gob_coin_t := 0.0
var escape_uid := -1   # 도망친 고블린(조용히 지운다)
var gob_dir := Vector2.RIGHT
var gob_turn_t := 0.0
# 제단
var altar_at := -1.0
var altar_on := false
var altar_p := Vector2.ZERO
var altar_life := 0.0
var altar_hold := 0.0
var curse_t := 0.0
var curse_elite_t := 0.0
var altar_spr = null
var arrow_t := 0.0


func _init(game) -> void:
	g = game


func reset() -> void:
	t = 0.0
	gob_uid = -1
	escape_uid = -1
	gob_times = [randf_range(GOB_FIRST.x, GOB_FIRST.y)]
	if randf() < GOB_SECOND_P:
		gob_times.append(randf_range(GOB_SECOND.x, GOB_SECOND.y))
	altar_at = randf_range(ALTAR_AT.x, ALTAR_AT.y)
	altar_on = false
	altar_hold = 0.0
	curse_t = 0.0
	g.monsters.gold_uid = -1


## 저주 시험 중인가 (main.hp_mult, _director가 본다)
func cursed() -> bool:
	return curse_t > 0.0


func hp_k() -> float:
	return CURSE_HP if curse_t > 0.0 else 1.0


func spawn_k() -> float:
	return CURSE_SPAWN if curse_t > 0.0 else 1.0


func update(dt: float) -> void:
	t += dt
	if g.stress > 0:
		return
	_update_goblin(dt)
	_update_altar(dt)


# ---------- 보물 고블린 ----------
func _gob_index() -> int:
	if gob_uid < 0:
		return -1
	var m: Monsters = g.monsters
	for i in m.n:
		if m.uid[i] == gob_uid:
			return i
	return -1


func _update_goblin(dt: float) -> void:
	if gob_uid < 0:
		if not gob_times.is_empty() and t >= gob_times[0] and not g.boss.active:
			gob_times.remove_at(0)
			_spawn_goblin()
		return
	var i := _gob_index()
	if i < 0:
		gob_uid = -1
		g.monsters.gold_uid = -1
		return
	var m: Monsters = g.monsters
	gob_t -= dt
	var p := m.pos[i]
	var away: Vector2 = p - g.ppos
	var dist := away.length()
	if gob_t <= 0.0 or dist > g.view_radius() * 1.9:
		# 놓쳤다: 연기와 함께 사라진다
		escape_uid = gob_uid
		g.fx_over.play("fx_death_smoke", p, 60.0, 1.0, 0.0, 1.0, Color(1.0, 0.85, 0.3))
		g.toast(TranslationServer.translate("보물 고블린이 도망쳤다..."), Color(0.8, 0.7, 0.4))
		m.hp[i] = 0.0
		gob_uid = -1
		m.gold_uid = -1
		return
	# 도망: 주인공 반대쪽으로, 가끔 방향을 비튼다. 몬스터 추격 이동은 spd 0으로 꺼 둔다.
	gob_turn_t -= dt
	if gob_turn_t <= 0.0:
		gob_turn_t = randf_range(0.6, 1.4)
		gob_dir = away.normalized().rotated(randf_range(-0.9, 0.9)) if dist > 1.0 else Vector2.from_angle(randf() * TAU)
	var flee := gob_dir
	if dist < 140.0:  # 가까우면 곧장 반대로
		flee = away.normalized()
	var sp: float = Cfg.PLAYER_SPEED * GOB_SPEED
	if m.slow_t[i] > 0.0:
		sp *= m.slow_f[i]
	m.pos[i] = p + flee * sp * dt
	# 맞는 동안 동전을 흘린다
	gob_coin_t -= dt
	if m.hp[i] < gob_hp - 0.01:
		gob_hp = m.hp[i]
		if gob_coin_t <= 0.0:
			gob_coin_t = GOB_COIN_GAP
			g.loot.drop("coin", p, 1 + int(g.stage / 4), Vector2.from_angle(randf() * TAU) * randf_range(80.0, 180.0))
			g.sfx.play("coin", -10.0, 90)
	# 반짝이
	arrow_t -= dt
	if arrow_t <= 0.0:
		arrow_t = 0.25
		g.fx_over.play("fx_spark", p + Vector2(randf_range(-14, 14), randf_range(-30, 0)), 16.0, 0.5, 0.0, 1.0, Color(1.0, 0.85, 0.3))


func _spawn_goblin() -> void:
	var m: Monsters = g.monsters
	if m.n >= Cfg.MAX_MONSTERS:
		return
	var a := PI if g.dbg_goblin else randf() * TAU  # 디버그: 왼쪽 가까이
	var p: Vector2 = g.ppos + Vector2(cos(a), sin(a)) * g.view_radius() * (0.25 if g.dbg_goblin else 0.7)
	m.spawn(0, p, g.hp_mult() * GOB_HP, false)
	var i := m.n - 1
	m.spd[i] = 0.0
	m.rad[i] *= 1.25
	m.act_at[i] = 1e9
	gob_uid = m.uid[i]
	m.gold_uid = gob_uid
	gob_hp = m.hp[i]
	gob_t = GOB_LIFE
	gob_dir = (p - g.ppos).normalized()
	g.toast(TranslationServer.translate("보물 고블린 출현! 도망치기 전에 잡아라"), Color(1.0, 0.85, 0.3))
	g.sfx.play("coin", -2.0)
	g.vibrate(80, 0.5)
	g.fx_under.play("fx_spawn", p + Vector2(0, 16), 60.0, 2.0, 0.0, 1.0, Color(1.0, 0.85, 0.3), 0.0, 0.0, 1, 1.0, true)


## main._on_death 맨 앞에서 부른다. 고블린이면 처리하고 true(일반 처치 처리를 건너뜀)
func on_death(i: int) -> bool:
	var m: Monsters = g.monsters
	if m.uid[i] == escape_uid:
		escape_uid = -1
		return true
	if m.uid[i] != m.gold_uid or m.gold_uid < 0:
		return false
	var p := m.pos[i]
	gob_uid = -1
	m.gold_uid = -1
	g.kills += 1
	if g.log_on:
		print("  GOBLIN caught t=%ds" % int(g.time))
	var gold := int(Loot.chest_gold_amount(3, g.stage) * GOB_GOLD)
	g.loot.coins(p, gold, 14)
	g._drop_chest(p + Vector2(0, -24), g._roll_tier(3))
	if randf() < GOB_WEAPON_P * Data.luck_mult(g.luck):
		g._drop_weapon(false)
	g.fx.death_burst(p.x, p.y, Color(1.0, 0.85, 0.3), true)
	g.fx_over.play("fx_hit_ring", p, 90.0, 1.0, 0.0, 1.0, Color(1.0, 0.85, 0.3))
	g.toast(TranslationServer.translate("보물 고블린을 잡았다! 동전을 주워라"), Color(1.0, 0.85, 0.3))
	g.sfx.chest()
	g.vibrate(140, 0.8)
	return true


# ---------- 저주 제단 ----------
func _update_altar(dt: float) -> void:
	if curse_t > 0.0:
		curse_t -= dt
		curse_elite_t -= dt
		if curse_elite_t <= 0.0:
			curse_elite_t = CURSE_ELITE_GAP
			var elig: Array[int] = g._stage_mons()
			var a := randf() * TAU
			g.monsters.spawn(elig[randi() % elig.size()], g.ppos + Vector2(cos(a), sin(a)) * (g.view_radius() + 10.0), g.hp_mult(), true)
		if curse_t <= 0.0:
			_curse_reward()
		return
	if not altar_on:
		if altar_at >= 0.0 and t >= altar_at and not g.boss.active:
			altar_at = -1.0
			var a := randf() * TAU
			altar_p = g.ppos + Vector2(cos(a), sin(a)) * (0.0 if g.dbg_altar else ALTAR_DIST)
			altar_on = true
			altar_life = ALTAR_LIFE
			altar_hold = 0.0
			g.toast(TranslationServer.translate("저주 제단이 나타났다. 시험을 받으면 큰 보상"), Color(0.85, 0.4, 1.0))
			g.fx_under.play("fx_summon_rune", altar_p + Vector2(0, 10), 90.0, 1.5, 0.0, 1.0, Color(0.85, 0.35, 1.0), 0.0, 0.0, 1, 1.0, true)
			if g.dbg_altar and g.bot:  # 디버그 봇: 바로 시험
				_start_curse()
		return
	altar_life -= dt
	if altar_life <= 0.0 or g.boss.active:
		altar_on = false
		return
	# 너무 멀어지면 주인공 근처로 다시 옮긴다(맵이 끝없어서 잃어버리지 않게)
	if (altar_p - g.ppos).length() > g.view_radius() * 2.2:
		var a := randf() * TAU
		altar_p = g.ppos + Vector2(cos(a), sin(a)) * ALTAR_DIST
	if (g.ppos - altar_p).length() < ALTAR_R:
		altar_hold += dt
		if altar_hold >= ALTAR_HOLD:
			_start_curse()
	else:
		altar_hold = maxf(0.0, altar_hold - dt * 2.0)


func _start_curse() -> void:
	if g.log_on:
		print("  CURSE start t=%ds mon=%d" % [int(g.time), g.monsters.n])
	altar_on = false
	curse_t = CURSE_SEC
	curse_elite_t = 2.0
	g.toast(TranslationServer.translate("저주 시험! %d초를 버텨라") % int(CURSE_SEC), Color(0.9, 0.35, 1.0))
	g.sfx.boss()
	g.vibrate(200, 0.9)
	g.fx.ult_shake(0.5)
	g.fx_under.play("fx_summon_rune", altar_p + Vector2(0, 10), 140.0, 1.5, 0.0, 1.0, Color(0.9, 0.3, 1.0), 0.0, 0.0, 1, 1.0, true)
	g._spawn_ring(mini(160, 40 + int(t / 6.0)), true)


func _curse_reward() -> void:
	curse_t = 0.0
	if g.log_on:
		print("  CURSE done t=%ds mon=%d hp=%d" % [int(g.time), g.monsters.n, int(g.php)])
	if g.php <= 0.0:
		return
	var p: Vector2 = g.ppos + Vector2(0, -60)
	g._drop_chest(p, 4)
	g._drop_weapon(false)
	g._roll_unique(true)
	g.loot.coins(p, int(Loot.chest_gold_amount(3, g.stage) * 1.5), 8)
	g.toast(TranslationServer.translate("저주 시험 통과! 보상을 받아라"), Color(1.0, 0.75, 1.0))
	g.sfx.evolve()
	g.vibrate(160, 0.8)
	g.fx_play(true, [["fx_evolve", 1.2], ["fx_hit_ring", 2.4, Color(0.9, 0.5, 1.0)]], g.ppos - Vector2(0, 30), 70.0)


# ---------- 그리기 (skills.draw에서) ----------
func draw(sk) -> void:
	var r: Skills.RingNode = sk.rings
	var m: Monsters = g.monsters
	if gob_uid >= 0:
		var i := _gob_index()
		if i >= 0:
			var p := m.pos[i]
			var pl := 1.0 + 0.12 * sin(t * 10.0)
			r.circle(p + Vector2(0, 6), m.rad[i] * 1.6 * pl, Color(1.0, 0.85, 0.3, 0.8), 2.5)
			# 남은 시간 고리(줄어듦)
			var k := clampf(gob_t / GOB_LIFE, 0.0, 1.0)
			r.circle(p + Vector2(0, 6), m.rad[i] * 1.6 + 8.0, Color(1.0, 0.6, 0.2, 0.25 + 0.5 * k), 1.5 + 2.0 * k)
			_edge_arrow(r, p, Color(1.0, 0.85, 0.3))
	if altar_on:
		if altar_spr == null:
			altar_spr = sk._resolve([["prop_altar", 1.0]])
		var s: Skills.Spr = altar_spr
		var pl := 1.0 + 0.08 * sin(t * 4.0)
		var col := Color(0.85, 0.35, 1.0)
		r.circle(altar_p + Vector2(0, 8), ALTAR_R * pl, Color(col, 0.75), 3.0)
		if altar_hold > 0.0:
			r.circle(altar_p + Vector2(0, 8), ALTAR_R * (altar_hold / ALTAR_HOLD), Color(1.0, 0.6, 1.0, 0.9), 4.0)
		if s.ok():
			sk._air(s, altar_p.x, altar_p.y - 10.0, 1.0, 1.0, 0.0, 0)
		else:
			r.circle(altar_p, 16.0, Color(col, 0.9), 6.0)
		_edge_arrow(r, altar_p, col)
	if curse_t > 0.0:
		var feet: Vector2 = g.ppos + Vector2(0, 14)
		r.circle(feet, 26.0 + 4.0 * sin(t * 8.0), Color(0.85, 0.3, 1.0, 0.6), 2.0)


## 화면 밖이면 화면 가장자리에 그 방향 화살표(삼각형)
func _edge_arrow(r: Skills.RingNode, target: Vector2, col: Color) -> void:
	var d: Vector2 = target - g.ppos
	var scr: Vector2 = g.get_viewport_rect().size / 2.0 / g.zoom
	if absf(d.x) < scr.x - 10.0 and absf(d.y) < scr.y - 10.0:
		return
	var half: Vector2 = scr - Vector2(90.0, 70.0)
	var dir := d.normalized()
	# 화면 테두리 안쪽(HUD 버튼을 피해)와 만나는 곳
	var k := minf(half.x / maxf(absf(dir.x), 0.001), half.y / maxf(absf(dir.y), 0.001))
	var tip: Vector2 = g.ppos + dir * k
	var side := Vector2(-dir.y, dir.x)
	var base := tip - dir * 26.0
	var a := tip
	var b := base + side * 15.0
	var c := base - side * 15.0
	var cc := Color(col, 0.6 + 0.3 * sin(t * 8.0))
	r.seg(a, b, cc, 4.0)
	r.seg(b, c, cc, 4.0)
	r.seg(c, a, cc, 4.0)
	r.seg(a, base, cc, 4.0)
