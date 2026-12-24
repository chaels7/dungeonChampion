class_name MidBoss
extends RefCounted
## 중간 보스 (2026-12-09). 1장 3~6스테이지와 2장부터 모든 스테이지에서, 처치 목표의 절반을 채우면 한 번 나온다(Data.stage_mid).
## 장소마다 다른 중간 보스(Data.MIDBOSSES): 기술 3개를 돌아가며 쓴다. 바닥 공격·탄막은 보스(boss.gd)의 함수와 zones를 같이 쓴다.
## 체력 = 그 스테이지 보스 체력 × Data.MID_HP_K. 잡으면 기술서·부적 2개 + 상자 + 골드.
## 그림은 정식 mid_* 그림이 없으면 정예 그림에 색을 입혀 크게 쓴다(Data.MON_SPRITE, docs/atlas/54).

var g
var active := false
var done := false
var t := 0
var uid := 0
var max_hp := 1.0
var tm: Array[float] = [2.5, 5.0, 8.0]
var cur := 0
## 돌진: 예고 남은 시간, 돌진 남은 시간, 방향
var ch_wait := 0.0
var ch_t := 0.0
var ch_dir := Vector2.ZERO
var ang := 0.0


func _init(game) -> void:
	g = game


func reset() -> void:
	active = false
	done = false
	ch_wait = 0.0
	ch_t = 0.0


## 처치 목표의 절반에서 부른다
func spawn(type_id: int) -> void:
	var m: Monsters = g.monsters
	if m.n >= Cfg.MAX_MONSTERS:
		m.n -= 1
	t = type_id
	done = true
	var a := randf() * TAU
	var b := int(Data.STAGES[g.stage - 1]["boss"])
	var target: float = g.boss_hp_mult() * Data.MON_HP[Data.BOSS_FIRST + b] * Data.MID_HP_K
	m.spawn(t, g.ppos + Vector2(cos(a), sin(a)) * g.view_radius() * 0.85, target / Data.MON_HP[t], false)
	var i := m.n - 1
	uid = m.uid[i]
	max_hp = m.hp[i]
	active = true
	tm = [2.5, 5.0, 8.0]
	cur = 0
	var d: Dictionary = Data.MIDBOSSES[t - Data.MID_FIRST]
	var nm: String = TranslationServer.translate(d["name"])
	if not g.boss.active:
		g.ui.show_boss(nm)
	g.toast(TranslationServer.translate("중간 보스 %s 출현!") % nm, Color(1.0, 0.6, 0.3))
	if g.log_on:
		print("  MID %s spawn at t=%ds hp=%d" % [d["name"], int(g.time), int(max_hp)])
	g.sfx.boss()
	g.sfx.layer("mid_warn", -2.0)
	g.vibrate(150)
	g.fx_under.play("fx_spawn", m.pos[i] + Vector2(0, 20), 70.0, 3.0, 0.0, 1.0, d["col"], 0.0, 0.0, 1, 1.0, true)


func find() -> int:
	var m: Monsters = g.monsters
	for i in m.n:
		if m.uid[i] == uid:
			return i
	return -1


func update(dt: float) -> void:
	if not active:
		return
	var i := find()
	if i < 0:
		active = false
		if not g.boss.active:
			g.ui.hide_boss()
		return
	var m: Monsters = g.monsters
	if not g.boss.active:
		g.ui.set_boss_hp(clampf(m.hp[i] / max_hp, 0.0, 1.0))
	var bp := m.pos[i]
	var d: Dictionary = Data.MIDBOSSES[t - Data.MID_FIRST]
	var col: Color = d["col"]
	var angry := m.hp[i] < max_hp * 0.5
	# 돌진 중
	if ch_wait > 0.0:
		ch_wait -= dt
		m.spd[i] = 0.1
		m.flash[i] = 0.05
		g.skills.rings.seg(bp, bp + ch_dir * 420.0, Color(1.0, 0.3, 0.25, 0.8), 4.0)
		if ch_wait <= 0.0:
			ch_t = 0.55
		return
	if ch_t > 0.0:
		ch_t -= dt
		m.kn[i] = ch_dir * 700.0
		if ch_t <= 0.0:
			m.spd[i] = 1.0
			g.boss._blast(m.pos[i], 90.0, 0.25, 14.0, col)
		return
	var skills: Array = d["skills"]
	for k in skills.size():
		tm[k] -= dt * (1.35 if angry else 1.0)
	if tm[cur] > 0.0:
		return
	var sk: String = skills[cur]
	tm[cur] = [4.5, 6.5, 9.0][cur]
	cur = (cur + 1) % skills.size()
	_cast(sk, i, bp, d, angry)


func _cast(sk: String, i: int, bp: Vector2, d: Dictionary, angry: bool) -> void:
	var boss: Boss = g.boss
	var pp: Vector2 = g.ppos
	var col: Color = d["col"]
	var shot := int(d["shot"])
	match sk:
		"radial":
			ang += 0.4
			boss._radial(bp, 14 if not angry else 20, 190.0, shot, ang)
		"aimed":
			boss._aimed(bp, 3 if not angry else 5, 0.2, 260.0, shot)
		"blast":
			for k in (3 if not angry else 5):
				boss._blast(pp + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 150.0), 70.0, 1.2, 15.0, col)
		"pool":
			for k in 3:
				boss._pool(pp + Vector2.from_angle(randf() * TAU) * randf_range(30.0, 180.0), 70.0, 5.0, 5.0, col, 0.8)
		"summon":
			boss._summon(int(d["summon"]), bp, 6 if not angry else 9, 90.0)
		"charge":
			ch_dir = (pp - bp).normalized()
			ch_wait = 0.7
	g.monsters.flash[i] = 0.1


## 중간 보스가 죽었을 때 (main._on_death)
func on_death(p: Vector2) -> void:
	active = false
	var d: Dictionary = Data.MIDBOSSES[t - Data.MID_FIRST]
	if g.log_on:
		print("  MID %s defeated at t=%ds" % [d["name"], int(g.time)])
	if not g.boss.active:
		g.ui.hide_boss()
	g.toast(TranslationServer.translate("중간 보스 %s 처치!") % TranslationServer.translate(d["name"]), Color(1.0, 0.86, 0.3))
	g.loot.drop_upgrade(p + Vector2(-30, 20))
	g.loot.drop_upgrade(p + Vector2(30, 20))
	g.loot.coins(p, 40 + 10 * g.stage, 8)
	g.fx.add_hitstop(0.1)
	g.sfx.play("boom", -3.0)
	g.skills.rings.add(p, 20.0, 220.0, 0.6, d["col"], 8.0)
