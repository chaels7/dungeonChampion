class_name Boss
extends RefCounted
## 스테이지 보스 6명. 보스마다 기술 3개: 두 개는 처음부터, 세 번째는 체력 50% 이하(분노)에서 쓴다.
## - 0 해골왕: 해골 소환, 뼈 부채 사격, (분노) 뼈 감옥(예고 후 터지는 원)
## - 1 도살자: 예고 후 돌진, 내려찍기(주변 원), (분노) 구울 소환
## - 2 거미 여왕: 거미줄 사격(맞으면 느려짐), 새끼 소환, (분노) 독 웅덩이
## - 3 서리 리치: 서리 고리 탄막(느려짐), 눈보라(예고 원 + 느려짐), (분노) 소용돌이 탄막 + 해골 소환
## - 4 화염 골렘: 화염 고리, 운석 낙하(예고 원), (분노) 돌진
## - 5 마왕: 방사형 화염탄, 조준 3연발, (분노) 운석 + 임프 소환
## 스테이지마다 보스가 쓰는 기술이 다르다: 기술 풀 Data.BOSS_SKILL_DEFS에서 Data.boss_kit(스테이지)로 고른다.
## 위 목록은 1장의 기본 조합(BOSS_KITS)이고, 악몽·지옥·심연은 다른 보스의 기술과 새 기술(우리, 나선, 추적)을 섞는다.
## 목록의 마지막 기술은 분노(체력 50% 이하) 때만 쓴다. 광란 변이는 쿨타임을 줄인다.
## 바닥 공격(zones)은 예고 원이 먼저 그려지고 delay 뒤에 터진다. 독 웅덩이는 남아서 계속 피해를 준다.
## (2026-12-09) 단계: 체력 70%, 40%에서 단계가 바뀐다(잠깐 무적 + 충격파, 기술이 빨라지고 마지막 기술이 열린다).
## 보스마다 고유 특수 능력(kind 기준, 스테이지 기술과 따로):
## 0 해골왕 수호병(살아 있으면 받는 피해 -60%), 1 도살자 갈고리(끌어당김) + 흡혈, 2 거미 여왕 알(밟아 깨지 않으면 부화),
## 3 리치 순간이동 + 얼음 분신(탑), 4 화염 골렘 용암 자국 + 불 보호막, 5 마왕 하수인 결계(다 잡을 때까지 무적).
## 보스가 받는 피해 배율은 taken_mult() (main.hit이 곱한다).

var g
var shots: EnemyShots
var active := false
var kind := 0
var uid := 0
var max_hp := 1.0
## 기술 타이머 3개
var t1 := 3.0
var t2 := 5.0
var t3 := 4.0
var state := 0
var st_t := 0.0
var dash_dir := Vector2.ZERO
var angle_off := 0.0
var fx_t := 0.0
var tele_dir := Vector2.RIGHT
## 이번 보스의 기술 목록(스테이지마다 다름, 마지막 것은 분노 때만)과 기술별 타이머
var kit: Array = []
var tm: Array[float] = []
## 기술 쿨타임 배율 (광란 변이 < 1)
var cdm := 1.0
var cast_t := 0.0
var vort_t := 0.0
var spiral_t := 0.0
var spiral_cd := 0.0
var chase_n := 0
var chase_t := 0.0
## 바닥 공격 {pos, r, delay, life, kind("blast"|"pool"), dmg, slow, col, tick}
var zones: Array = []
## 단계(0, 1, 2)와 단계 전환 무적 시간
var phase := 0
var inv_t := 0.0
## 특수 능력 타이머와 상태
var sp_t := 6.0
var sp2_t := 0.0
## 수호병·하수인 uid (해골왕, 마왕)
var guards: Array[int] = []
var guard_pos: Array[Vector2] = []
var guard_scan := 0.0
## 도살자 갈고리 예고(남은 시간), 거미 알 [{p, t}], 리치 얼음 탑 [{p, t, cd}], 골렘 불 보호막(남은 시간)
var hook_t := 0.0
var eggs: Array = []
var totems: Array = []
var shield_t := 0.0
var trail_t := 0.0
## 단계마다 기술 쿨타임 배율
const PHASE_CD: Array[float] = [1.0, 0.85, 0.7]
const PHASE_AT: Array[float] = [0.7, 0.4]
const IDS := ["boss_skeleton_king", "boss_butcher", "boss_spider_queen", "boss_frost_lich", "boss_flame_golem", "boss_demon_lord"]
const RED := Color(1.0, 0.3, 0.25)
const ICE := Color(0.55, 0.85, 1.0)
const POISON := Color(0.55, 1.0, 0.35)
const FIRE := Color(1.0, 0.55, 0.2)


func _init(game, s: EnemyShots) -> void:
	g = game
	shots = s


func reset() -> void:
	active = false
	intro_k = -1
	roar_sfx = -1.0
	state = 0
	zones.clear()
	_reset_special()


func _reset_special() -> void:
	phase = 0
	inv_t = 0.0
	sp_t = 6.0
	sp2_t = 0.0
	guards.clear()
	guard_pos.clear()
	guard_scan = 0.0
	hook_t = 0.0
	eggs.clear()
	totems.clear()
	shield_t = 0.0
	trail_t = 0.0


## 보스가 받는 피해 배율 (main.hit)
func taken_mult() -> float:
	if inv_t > 0.0:
		return 0.0
	if not guards.is_empty():
		return 0.0 if kind == 5 else 0.4
	if shield_t > 0.0:
		return 0.35
	return 1.0


## 보스에게 닿아 주인공이 다쳤을 때 (main._contact): 도살자 흡혈
func on_touch(i: int) -> void:
	if kind == 1:
		var m: Monsters = g.monsters
		m.hp[i] = minf(max_hp, m.hp[i] + max_hp * 0.02)
		g.fx_over.play("fx_heal", m.pos[i] - Vector2(0, 60), 60.0, 1.6, 0.0, 1.0, Color(1.0, 0.3, 0.3), 0.0, 0.0, 1, 1.0, true)


# ---------- 등장 연출 (2026-12-25 "보스 등장을 더 인상 깊게") ----------
## 경고(INTRO_WARN초: 사이렌, 붉은 경고 띠, 착지 지점으로 조여드는 고리) → 착지(충격파, 번쩍임, 주변 몬스터 밀어냄)
## → 포효(INTRO_ROAR초 동안 무적, 이름 카드). 화면 흔들림은 쓰지 않는다(CLAUDE.md 3장).
const INTRO_WARN := 1.8
const INTRO_ROAR := 1.6
var intro_k := -1
var intro_t := 0.0
var intro_pos := Vector2.ZERO
var intro_ring := 0.0
var roar_sfx := -1.0


## 보스를 예고한다. INTRO_WARN초 뒤 그 자리에 떨어진다
func announce(k: int) -> void:
	if active or intro_k >= 0:
		return
	intro_k = k
	intro_t = INTRO_WARN
	intro_ring = 0.0
	var a := randf() * TAU
	intro_pos = g.ppos + Vector2(cos(a), sin(a) * 0.6) * minf(g.view_radius() * 0.5, 230.0)
	var nm: String = TranslationServer.translate(Data.BOSS_NAMES[k])
	g.ui.boss_warning(TranslationServer.translate("경고! %s 출현") % nm, INTRO_WARN)
	g.sfx.duck_bgm(INTRO_WARN)
	g.sfx.skill("boss_alarm", "boss", -1.0)
	g.sfx.layer("boss_rise", -3.0)
	g.vibrate(220)


func _update_intro(dt: float) -> void:
	intro_t -= dt
	intro_ring -= dt
	if intro_ring <= 0.0:
		intro_ring = 0.3
		var col: Color = Data.BOSS_COLORS[intro_k]
		g.skills.rings.add(intro_pos, 250.0, 30.0, 0.5, Color(1.0, 0.25, 0.2, 0.8), 5.0)
		g.skills.rings.add(intro_pos, 60.0, 70.0, 0.3, Color(col.r, col.g, col.b, 0.5), 3.0)
		g.fx_under.play("fx_spawn", intro_pos + Vector2(0, 20), 70.0, 2.0 + 3.0 * (1.0 - intro_t / INTRO_WARN), 0.0, 1.0, col, 0.0, 0.0, 1, 1.0, true)
	if intro_t <= 0.0:
		var k := intro_k
		intro_k = -1
		spawn(k, true)


## 착지: 충격파 고리, 파편, 번쩍임, 주변 몬스터와 주인공을 밀어낸다. 포효하는 동안은 무적
func _land(i: int, k: int) -> void:
	var m: Monsters = g.monsters
	var bp := m.pos[i]
	var col: Color = Data.BOSS_COLORS[k]
	inv_t = INTRO_ROAR
	roar_sfx = 0.3
	m.flash[i] = 0.45
	_pose("skill", 130.0)
	g.skills._aoe(bp, 210.0 * g.area, 1.0, 460.0)
	var away: Vector2 = g.ppos - bp
	if away.length() < 150.0:
		g.ppos += (away.normalized() if away.length() > 0.1 else Vector2.RIGHT) * (150.0 - away.length())
	g.skills.rings.add(bp, 20.0, 420.0, 0.55, Color(1.0, 1.0, 1.0, 0.9), 10.0)
	g.skills.rings.add(bp, 20.0, 320.0, 0.75, Color(col.r, col.g, col.b, 0.85), 7.0, 0.08)
	g.skills.rings.add(bp, 20.0, 240.0, 0.95, Color(1.0, 0.3, 0.2, 0.7), 5.0, 0.16)
	g.fx_under.play("fx_ground_crack", bp + Vector2(0, 30), 90.0, 2.4, 0.0, 1.0, Color.WHITE, 3.0, 0.8, 1, 1.0, true)
	g.fx_under.play("fx_spawn", bp + Vector2(0, 30), 70.0, 6.0, 0.0, 1.0, col, 0.0, 0.0, 1, 1.0, true)
	g.fx_over.play("fx_hit_ring", bp - Vector2(0, 20), 60.0, 4.5, 0.0, 1.0, col, 0.0, 0.0, 1, 1.0, true)
	g.fx_over.play("fx_boss_warn", g.ppos - Vector2(0, 150), 120.0, 1.5, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 4, 1.0, true)
	for n in 10:
		var ang := TAU * n / 10.0
		g.fx.death_burst(bp.x + cos(ang) * 60.0, bp.y + 20.0 + sin(ang) * 34.0, Color(0.55, 0.5, 0.45), true)
	g.iframes = maxf(g.iframes, 1.0)
	g.fx.add_hitstop(0.14)
	g.cam_punch(0.1)
	g.vibrate(320)
	g.sfx.skill("boss_land", "boom", 0.0)
	g.ui.screen_flash(Color(1.0, 0.95, 0.9), 0.55, 0.35)
	g.ui.boss_title(TranslationServer.translate(Data.BOSS_NAMES[k]), TranslationServer.translate(Data.BOSS_TITLES[k]), col, INTRO_ROAR + 0.7)


func spawn(k: int, landed: bool = false) -> void:
	var m: Monsters = g.monsters
	if m.n >= Cfg.MAX_MONSTERS:
		m.n -= 1
	var a := randf() * TAU
	m.spawn(Data.BOSS_FIRST + k, intro_pos if landed else g.ppos + Vector2(cos(a), sin(a)) * g.view_radius() * 0.9, g.boss_hp_mult(), false)
	var i := m.n - 1
	uid = m.uid[i]
	max_hp = m.hp[i]
	kind = k
	active = true
	t1 = 3.0
	t2 = 6.0
	t3 = 4.0
	state = 0
	zones.clear()
	_reset_special()
	if k == 0:
		_call_guards(bp_of(i), 4)
	kit = Data.boss_kit(g.stage)
	cdm = Data.stage_mod(g.stage, "bcd")
	tm.clear()
	for j in kit.size():
		tm.append([3.0, 6.0, 4.0, 8.0, 10.0][mini(j, 4)])
	cast_t = 0.0
	vort_t = 0.0
	spiral_t = 0.0
	chase_n = 0
	var nm: String = TranslationServer.translate(Data.BOSS_NAMES[k])
	g.ui.show_boss(nm)
	g.bgm.play("boss_%d" % k)
	_land(i, k)


## 자세 애니메이션: 정식 그림이 있으면 그것, 없으면 임시로 빌린 보스 그림(색을 입혀)
func _pose(anim: String, ms: float, from: int = 0, to: int = -1, loop: bool = false) -> void:
	var t := Data.BOSS_FIRST + kind
	var own: String = IDS[kind]
	if g.atlas.has_anim(own + "_walk"):
		g.monsters.set_pose(uid, own + "_" + anim, ms, from, to, loop, Data.BOSS_DRAW)
	else:
		var alt: String = Data.MON_SPRITE[t]
		g.monsters.set_pose(uid, alt + "_" + anim, ms, from, to, loop, Data.BOSS_DRAW * Data.MON_SCALE[t], Data.MON_TINT[t])


func bp_of(i: int) -> Vector2:
	return g.monsters.pos[i]


## 수호병(해골왕: 정예 크기가 아닌 튼튼한 해골) / 하수인(마왕: 임프). 보스 둘레에 고리로 표시된다.
func _call_guards(bp: Vector2, n: int) -> void:
	var m: Monsters = g.monsters
	var t := 1 if kind == 0 else 4
	for j in n:
		if m.n >= Cfg.MAX_MONSTERS:
			break
		var a := float(j) / n * TAU
		var p := bp + Vector2(cos(a), sin(a)) * 150.0
		m.spawn(t, p, g.hp_mult() * (8.0 if kind == 0 else 6.0) * (1.0 + 0.5 * phase), false)
		m.spd[m.n - 1] = 0.6
		guards.append(m.uid[m.n - 1])
		g.fx_under.play("fx_summon_portal", p + Vector2(0, 10), 70.0, 1.1, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 1, 1.0, true)
	guard_scan = 0.0
	g.sfx.play("dark", -2.0)
	g.toast(TranslationServer.translate("수호병을 쓰러뜨려 보호막을 깨라!") if kind == 0 else TranslationServer.translate("하수인을 모두 처치해야 마왕이 다친다!"), Color(1.0, 0.6, 0.4))


## 살아 있는 수호병 위치를 0.2초마다 갱신한다 (몬스터 전체를 한 번 훑는다)
func _scan_guards(dt: float) -> void:
	if guards.is_empty():
		return
	guard_scan -= dt
	if guard_scan > 0.0:
		return
	guard_scan = 0.2
	var m: Monsters = g.monsters
	var alive: Array[int] = []
	guard_pos.clear()
	for i in m.n:
		if m.hp[i] > 0.0 and guards.has(m.uid[i]):
			alive.append(m.uid[i])
			guard_pos.append(m.pos[i])
	if alive.is_empty() and not guards.is_empty():
		g.toast(TranslationServer.translate("보호막이 깨졌다!"), Color(1.0, 0.9, 0.5))
		g.sfx.play("explode", -2.0)
		g.fx.add_hitstop(0.1)
	guards = alive


func _phase_up(i: int, bp: Vector2) -> void:
	phase += 1
	inv_t = 1.4
	var m: Monsters = g.monsters
	m.flash[i] = 0.3
	_pose("skill", 110.0)
	# 충격파: 주인공을 밀어내고 사방으로 탄을 뿜는다
	_radial(bp, 16 + 8 * phase, 190.0, 0 if kind >= 4 else 2, randf())
	var away: Vector2 = g.ppos - bp
	if away.length() < 260.0:
		g.ppos += away.normalized() * (260.0 - away.length())
	g.skills.rings.add(bp, 40.0, 320.0, 0.6, Color(1.0, 0.4, 0.3), 8.0)
	g.fx_over.play("fx_boss_warn", g.ppos - Vector2(0, 150), 120.0, 1.2, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 2, 1.0, true)
	g.sfx.boss()
	g.sfx.layer("boss_phase", -2.0)
	g.fx.add_hitstop(0.15)
	g.ui.screen_flash(Color(1.0, 0.3, 0.2), 0.3, 0.4)
	var nm: String = TranslationServer.translate(Data.BOSS_NAMES[kind])
	g.toast((TranslationServer.translate("%s 2단계! 더 사나워졌다") if phase == 1 else TranslationServer.translate("%s 최종 단계! 모든 힘을 쏟는다")) % nm, Color(1.0, 0.35, 0.3))
	for j in tm.size():
		tm[j] = minf(tm[j], 1.5 + j)
	if kind == 0 or kind == 5:
		_call_guards(bp, 4 + 2 * phase)
	sp_t = minf(sp_t, 2.0)


## 보스 고유 특수 능력 (단계가 오를수록 자주)
func _update_special(i: int, bp: Vector2, dt: float) -> void:
	var m: Monsters = g.monsters
	var pp: Vector2 = g.ppos
	var fast := PHASE_CD[phase]
	sp_t -= dt
	match kind:
		0:  # 해골왕: 수호병이 다 쓰러지면 일정 시간 뒤 다시 부른다
			if guards.is_empty() and sp_t <= 0.0:
				sp_t = 26.0 * fast
				_call_guards(bp, 3 + phase)
			elif not guards.is_empty():
				sp_t = maxf(sp_t, 10.0)
		1:  # 도살자: 갈고리 (예고선 0.8초 → 끌어당김)
			if hook_t > 0.0:
				hook_t -= dt
				if hook_t <= 0.0:
					var d := bp - pp
					if d.length() > 90.0:
						g.ppos = pp + d * 0.7
						g.slow_player(0.6)
						g.skills.rings.add_line(bp, pp, 0.25, Color(0.8, 0.8, 0.85), 4.0)
						g.sfx.play("swing", -2.0)
			elif sp_t <= 0.0 and (pp - bp).length() > 200.0:
				sp_t = 7.0 * fast
				hook_t = 0.8
		2:  # 거미 여왕: 알을 낳는다. 밟으면 깨지고, 놔두면 부화한다
			if sp_t <= 0.0:
				sp_t = 9.0 * fast
				for j in 2 + phase:
					eggs.append({"p": bp + Vector2.from_angle(randf() * TAU) * randf_range(80.0, 220.0), "t": 5.5})
			var w := 0
			for e in eggs:
				e["t"] -= dt
				var ep: Vector2 = e["p"]
				if (pp - ep).length() < 34.0:
					g.fx_play(true, [["fx_death_bug", 0.35], ["fx_hit_ring", 0.8, Boss.POISON]], ep, 40.0)
					g.sfx.play("hit", -4.0)
					continue
				if e["t"] <= 0.0:
					_summon(2, ep, 5, 30.0)
					_pool(ep, 60.0, 4.0, 5.0, POISON, 0.8)
					continue
				eggs[w] = e
				w += 1
			eggs.resize(w)
		3:  # 리치: 순간이동 + 얼음 탑(분신)
			if sp_t <= 0.0:
				sp_t = 8.0 * fast
				_blast(bp, 110.0, 0.5, 14.0, ICE, 1.5)
				totems.append({"p": bp, "t": 6.0, "cd": 0.5})
				if phase >= 1:
					totems.append({"p": bp + Vector2.from_angle(randf() * TAU) * 160.0, "t": 6.0, "cd": 0.9})
				var np := pp + Vector2.from_angle(randf() * TAU) * 280.0
				m.pos[i] = np
				g.fx_under.play("fx_spawn", np + Vector2(0, 30), 70.0, 3.0, 0.0, 1.0, Color(0.6, 0.85, 1.0), 0.0, 0.0, 1, 1.0, true)
				g.sfx.play("ice", -2.0)
			var w := 0
			for tt in totems:
				tt["t"] -= dt
				tt["cd"] -= dt
				if tt["t"] <= 0.0:
					continue
				if tt["cd"] <= 0.0:
					tt["cd"] = 1.1
					_radial(tt["p"], 6 + 2 * phase, 160.0, 4, randf())
				totems[w] = tt
				w += 1
			totems.resize(w)
		4:  # 화염 골렘: 지나간 자리에 용암, 가끔 불 보호막(가까우면 탄다)
			trail_t -= dt
			if trail_t <= 0.0:
				trail_t = 0.7 * fast
				if zones.size() < 40:
					_pool(bp + Vector2(0, 30), 50.0, 4.0, 4.0, FIRE, 0.2)
			if shield_t > 0.0:
				shield_t -= dt
				sp2_t -= dt
				if sp2_t <= 0.0:
					sp2_t = 0.5
					if (pp - bp).length() < 170.0 and g.iframes <= 0.0 and g.state == Main.State.PLAYING:
						g._damage_player(6.0 * g.dmg_mult() * g.res_mult)
			elif sp_t <= 0.0:
				sp_t = 12.0 * fast
				shield_t = 4.0
				sp2_t = 0.5
				g.toast(TranslationServer.translate("화염 보호막! 가까이 가면 탄다"), FIRE)
				g.sfx.play("fire", -2.0)
		5:  # 마왕: 하수인 결계는 단계마다(_phase_up), 평소에는 임프를 부른다
			if sp_t <= 0.0:
				sp_t = 14.0 * fast
				_summon(4, bp, 6 + 2 * phase, 130.0)
	_scan_guards(dt)


func find() -> int:
	var m: Monsters = g.monsters
	for i in m.n:
		if m.uid[i] == uid:
			return i
	return -1


func _summon(t: int, center: Vector2, n: int, r: float) -> void:
	var m: Monsters = g.monsters
	for k in n:
		var a := float(k) / n * TAU
		var sp := center + Vector2(cos(a), sin(a)) * r
		m.spawn(t, sp, g.hp_mult(), false)
		if k % 2 == 0:
			g.fx_under.play("fx_summon_portal", sp + Vector2(0, 10), 70.0, 0.9, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 1, 1.0, true)
	g.fx_under.play("fx_summon_rune", center + Vector2(0, 30), 100.0, 2.4, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 2, 1.0, true)
	g.sfx.play("dark", -2.0)


func _radial(p: Vector2, n: int, speed: float, k: int, off: float = 0.0) -> void:
	for j in n:
		var a := off + float(j) / n * TAU
		shots.fire(p, Vector2(cos(a), sin(a)) * speed, k)


func _aimed(p: Vector2, n: int, spread: float, speed: float, k: int) -> void:
	var base: float = (g.ppos - p).angle()
	for j in n:
		var d := (j - (n - 1) / 2.0) * spread
		shots.fire(p, Vector2.from_angle(base + d) * speed, k)


## 예고 후 터지는 원. delay초 뒤 원 안에 있으면 피해(+ slow초 동안 느려짐)
func _blast(p: Vector2, r: float, delay: float, dmg: float, col: Color, slow: float = 0.0) -> void:
	zones.append({"pos": p, "r": r, "delay": delay, "life": 0.0, "kind": "blast", "dmg": dmg, "slow": slow, "col": col, "tick": 0.0})


## 남아서 계속 피해를 주는 웅덩이
func _pool(p: Vector2, r: float, life: float, dmg: float, col: Color, slow: float) -> void:
	zones.append({"pos": p, "r": r, "delay": 0.6, "life": life, "kind": "pool", "dmg": dmg, "slow": slow, "col": col, "tick": 0.0})


func update(dt: float) -> void:
	_update_zones(dt)
	if intro_k >= 0:
		_update_intro(dt)
	if roar_sfx >= 0.0 and active:
		roar_sfx -= dt
		if roar_sfx < 0.0:
			g.sfx.skill("boss_roar_%d" % kind, "boss", 0.0)
			g.sfx.duck_bgm(1.6)
	if not active:
		return
	var i := find()
	if i < 0:
		active = false
		zones.clear()
		g.ui.hide_boss()
		g.bgm.play(g.stage_bgm())
		return
	var m: Monsters = g.monsters
	g.ui.set_boss_hp(clampf(m.hp[i] / max_hp, 0.0, 1.0))
	var bp := m.pos[i]
	var r := m.hp[i] / max_hp
	if phase < PHASE_AT.size() and r < PHASE_AT[phase]:
		_phase_up(i, bp)
	if inv_t > 0.0:
		inv_t -= dt
	_update_special(i, bp, dt)
	bp = m.pos[i]
	# 마지막 기술(분노)은 2단계(체력 70%)부터
	var enraged := phase >= 1
	var pp: Vector2 = g.ppos
	fx_t -= dt
	if enraged and fx_t <= 0.0:
		fx_t = 0.32
		g.fx_under.play("fx_enrage_aura", bp - Vector2(0, 50), 80.0, 2.6, 0.0, 1.0, Color(1, 1, 1, 0.85), 0.0, 0.0, 1, 1.0, true)
	cast_t -= dt
	# 돌진 중에는 다른 기술을 쓰지 않는다
	if kit.has("dash") and (kit.find("dash") < kit.size() - 1 or enraged):
		t1 -= dt
		_butcher_dash(i, bp, dt)
	_update_spiral(bp, dt)
	_update_chase(dt)
	for j in kit.size():
		var id: String = kit[j]
		if id == "dash":
			continue
		if j == kit.size() - 1 and not enraged:
			continue
		tm[j] -= dt
		if tm[j] > 0.0 or state != 0:
			continue
		# 기술이 한꺼번에 겹치지 않도록 0.6초 간격
		if cast_t > 0.0 and id != "vortex":
			continue
		var d: Dictionary = Data.BOSS_SKILL_DEFS[id]
		tm[j] = float(d.get("cd_r", d["cd"]) if enraged else d["cd"]) * cdm * PHASE_CD[phase]
		if id != "vortex":
			cast_t = 0.6
		_cast(id, i, bp, pp, enraged)


## 기술 하나 쓰기 (기술 풀: Data.BOSS_SKILL_DEFS)
func _cast(id: String, _i: int, bp: Vector2, pp: Vector2, enraged: bool) -> void:
	match id:
		"summon_skel":
			_pose("skill", 110.0)
			_summon(1, bp, 14, 100.0)
		"bone_fan":
			_pose("atk", 90.0)
			_aimed(bp, 5, 0.18, 260.0, 2)
			g.sfx.play("swing", -4.0)
		"bone_jail":
			for k in 4:
				_blast(pp + Vector2.from_angle(TAU * k / 4.0 + randf()) * randf_range(0.0, 120.0), 70.0, 1.3, 16.0, Color(0.9, 0.85, 1.0))
		"slam":
			_pose("atk", 100.0)
			_blast(bp, 170.0, 1.0, 22.0, RED)
		"summon_ghoul":
			_summon(5, bp, 8, 110.0)
		"web":
			_pose("atk", 90.0)
			_aimed(bp, 3, 0.22, 240.0, 4)
			g.sfx.play("magic", -4.0)
		"brood":
			_pose("skill", 110.0)
			_summon(2, bp, 12, 90.0)
		"poison":
			for k in 4:
				_pool(pp + Vector2.from_angle(randf() * TAU) * randf_range(40.0, 220.0), 80.0, 5.0, 6.0, POISON, 1.0)
		"frost_ring":
			_pose("atk", 90.0)
			angle_off += 0.3
			_radial(bp, 20, 200.0, 4, angle_off)
			g.sfx.play("ice", -4.0)
		"blizzard":
			_pose("skill", 110.0)
			for k in 3:
				_blast(pp + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 90.0), 95.0, 1.4, 14.0, ICE, 2.0)
		"vortex":
			angle_off += 0.42
			_radial(bp, 3, 170.0, 4, angle_off)
			vort_t -= 0.25
			if vort_t <= 0.0:
				vort_t = 10.0
				_summon(1, bp, 10, 110.0)
		"fire_ring":
			_pose("atk", 100.0)
			angle_off += 0.25
			_radial(bp, 18, 210.0, 0, angle_off)
			g.sfx.play("fire", -4.0)
		"meteor":
			_pose("skill", 110.0)
			for k in 6:
				_blast(pp + Vector2.from_angle(TAU * k / 6.0) * randf_range(30.0, 170.0), 75.0, 1.2 + 0.1 * k, 18.0, FIRE)
		"hellfire":
			_pose("skill", 100.0)
			angle_off += 0.37
			_radial(bp, 24 if enraged else 16, 220.0, 0, angle_off)
			g.fx_over.play("fx_hit_ring", bp - Vector2(0, 30), 50.0, 3.0, 0.0, 1.0, Color(1, 0.6, 0.3), 0.0, 0.0, 1, 1.0, true)
		"aim3":
			_aimed(bp, 3, 0.2, 320.0, 1)
		"doom":
			for k in 5:
				_blast(pp + Vector2.from_angle(randf() * TAU) * randf_range(20.0, 180.0), 80.0, 1.3, 20.0, FIRE)
			_summon(4, bp, 8, 120.0)
		"cage":
			# 주인공 둘레에 원 여러 개. 한 곳만 비어 있어 그쪽으로 빠져나가야 한다
			_pose("skill", 110.0)
			var gap := randi() % 9
			var a0 := randf() * TAU
			for k in 9:
				if k != gap:
					_blast(pp + Vector2.from_angle(a0 + TAU * k / 9.0) * 120.0, 58.0, 1.6, 18.0, Color(0.85, 0.5, 1.0))
			_blast(pp, 62.0, 1.6, 18.0, Color(0.85, 0.5, 1.0))
		"spiral":
			_pose("atk", 90.0)
			spiral_t = 2.4
			g.sfx.play("magic", -4.0)
		"chase":
			chase_n = 5
			chase_t = 0.0


## 나선 탄막: 2.4초 동안 회전하며 두 갈래로 쏜다
func _update_spiral(bp: Vector2, dt: float) -> void:
	if spiral_t <= 0.0:
		return
	spiral_t -= dt
	spiral_cd -= dt
	if spiral_cd <= 0.0:
		spiral_cd = 0.11
		angle_off += 0.33
		_radial(bp, 2, 190.0, 1, angle_off)


## 추적 낙하: 주인공이 있던 자리에 원이 차례로 떨어진다
func _update_chase(dt: float) -> void:
	if chase_n <= 0:
		return
	chase_t -= dt
	if chase_t <= 0.0:
		chase_t = 0.45
		chase_n -= 1
		_blast(g.ppos, 72.0, 1.0, 16.0, Color(1.0, 0.45, 0.85))


## 도살자, 화염 골렘(분노): 예고선 → 돌진 → 멈춤
func _butcher_dash(i: int, bp: Vector2, dt: float) -> void:
	var m: Monsters = g.monsters
	match state:
		0:
			m.spd[i] = 1.0
			if t1 <= 0.0:
				state = 1
				st_t = 0.9
				tele_dir = (g.ppos - bp).normalized()
				_pose("skill", 450.0, 0, 1, true)
				var reach := 680.0 * 0.7
				var tw: float = g.atlas.world_size("fx_telegraph_dash_0").x if g.atlas.has_frame("fx_telegraph_dash_0") else 128.0
				g.fx_under.play("fx_telegraph_dash", bp + tele_dir * reach * 0.5, 80.0, 1.0, tele_dir.angle(), 1.0, Color(1, 1, 1, 0.6), 0.0, 0.0, 3, reach / tw, true)
		1:
			m.spd[i] = 0.1
			m.flash[i] = 0.06
			st_t -= dt
			if st_t <= 0.0:
				state = 2
				st_t = 0.7
				dash_dir = (g.ppos - bp).normalized()
				_pose("skill", 100.0, 2, 3, true)
		_:
			m.spd[i] = 0.2
			m.kn[i] = dash_dir * 680.0
			st_t -= dt
			fx_t -= dt
			if fx_t <= 0.0:
				fx_t = 0.09
				g.fx_under.play("fx_dash_trail", bp - dash_dir * 50.0 + Vector2(0, 20), 50.0, 1.6, dash_dir.angle(), 1.0, Color.WHITE, 0.0, 0.0, 1, 1.0, true)
			if st_t <= 0.0:
				state = 0
				t1 = 4.5
				_pose("skill", 220.0, 4, 4)
				g.fx_under.play("fx_ground_crack", bp + Vector2(0, 30), 80.0, 2.0, 0.0, 1.0, Color.WHITE, 0.3, 0.0, 1, 1.0, true)
func _update_zones(dt: float) -> void:
	if zones.is_empty():
		return
	var pp: Vector2 = g.ppos
	var w := 0
	for z in zones:
		var p: Vector2 = z["pos"]
		var r: float = z["r"]
		var inside := (pp - p).length() < r + Cfg.PLAYER_RADIUS * 0.5
		if z["delay"] > 0.0:
			z["delay"] -= dt
			if z["delay"] <= 0.0 and z["kind"] == "blast":
				if inside and g.iframes <= 0.0 and g.state == Main.State.PLAYING:
					g._damage_player(float(z["dmg"]) * g.dmg_mult() * g.res_mult)
					if z["slow"] > 0.0:
						g.slow_player(float(z["slow"]))
				var col: Color = z["col"]
				g.fx_play(true, [["ult_meteor_hit", r / 70.0], ["fx_death_fire", r / 40.0, col]], p, 40.0, 0.0, 1.0, 0.0, 0.0, 1, true)
				g.skills.rings.add(p, r * 0.3, r, 0.3, col, 6.0)
				g.sfx.play("explode", -6.0, 80)
				continue
		elif z["kind"] == "pool":
			z["life"] -= dt
			if z["life"] <= 0.0:
				continue
			z["tick"] -= dt
			if z["tick"] <= 0.0:
				z["tick"] = 0.5
				if inside and g.iframes <= 0.0 and g.state == Main.State.PLAYING:
					g._damage_player(float(z["dmg"]) * g.dmg_mult() * g.res_mult)
					g.slow_player(float(z["slow"]))
		zones[w] = z
		w += 1
	zones.resize(w)


## 바닥 공격 예고 그리기 (skills.render가 부른다)
func draw(sk) -> void:
	var r: Skills.RingNode = sk.rings
	if active:
		_draw_special(r)
	if zones.is_empty():
		return
	for z in zones:
		var col: Color = z["col"]
		var rad: float = z["r"]
		if z["kind"] == "blast":
			# 바깥 원 + 점점 차오르는 안쪽 원
			var k := clampf(1.0 - float(z["delay"]) / 1.4, 0.0, 1.0)
			r.circle(z["pos"], rad, Color(col.r, col.g, col.b, 0.75), 3.0)
			r.circle(z["pos"], maxf(4.0, rad * k), Color(col.r, col.g, col.b, 0.45), 2.0)
		else:
			var a := 0.6 if z["delay"] <= 0.0 else 0.3
			r.circle(z["pos"], rad, Color(col.r, col.g, col.b, a), 4.0)
			r.circle(z["pos"], rad * 0.6, Color(col.r, col.g, col.b, a * 0.5), 2.0)


func _draw_special(r: Skills.RingNode) -> void:
	var i := find()
	if i < 0:
		return
	var bp: Vector2 = g.monsters.pos[i]
	var t: float = g.time
	if not guards.is_empty():
		var col := Color(0.85, 0.6, 1.0) if kind == 5 else Color(0.75, 0.9, 1.0)
		r.circle(bp, 95.0 + 4.0 * sin(t * 5.0), Color(col, 0.8), 4.0)
		r.circle(bp, 105.0, Color(col, 0.3), 8.0)
		for gp in guard_pos:
			r.seg(bp, gp, Color(col, 0.55), 2.0)
			r.circle(gp, 26.0, Color(col, 0.9), 3.0)
	if inv_t > 0.0:
		r.circle(bp, 120.0, Color(1, 1, 1, 0.6 * inv_t), 6.0)
	if hook_t > 0.0:
		r.seg(bp, g.ppos, Color(1.0, 0.25, 0.2, 0.9), 3.0 + 3.0 * (0.8 - hook_t))
	if shield_t > 0.0:
		r.circle(bp, 170.0, Color(1.0, 0.5, 0.15, 0.55 + 0.2 * sin(t * 10.0)), 5.0)
		r.circle(bp, 100.0, Color(1.0, 0.8, 0.3, 0.6), 3.0)
	for e in eggs:
		var k: float = 1.0 - float(e["t"]) / 5.5
		r.circle(e["p"], 18.0 + 4.0 * sin(t * (6.0 + 10.0 * k)), Color(0.85, 1.0, 0.6, 0.9), 4.0)
		r.circle(e["p"], 30.0, Color(POISON, 0.35 + 0.4 * k), 2.0)
	for tt in totems:
		r.circle(tt["p"], 30.0, Color(ICE, 0.85), 4.0)
		r.circle(tt["p"], 14.0, Color(1, 1, 1, 0.8), 3.0)
