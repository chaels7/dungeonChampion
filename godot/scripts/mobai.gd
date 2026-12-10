class_name MobAI
extends RefCounted
## 일반 몬스터 행동 (2026-12-09 난이도 개편). 몬스터 수천 마리에서도 느려지지 않도록
## 매 프레임 SCAN마리만 돌아가며(라운드로빈) 검사한다. 몬스터마다 다음 행동 시각은 Monsters.act_at.
## 종류(Data.MON_IDS 번호)마다 행동:
## - 해골 궁수(7): 화살 / 임프(4): 화염탄 / 서큐버스(9): 맞으면 느려지는 마력탄 / 어인(8): 세 갈래 물줄기(느려짐)
## - 늑대(6), 구울(5): 가까우면 달려든다 / 사령술사(10): 해골을 부른다 / 박쥐(2): 지그재그로 파고든다
## - 좀비(3): 죽으면 독 웅덩이
## - 새 몬스터(17~28): 망령 순간이동, 해골 방패병 튼튼함, 구더기 떼 작고 많음, 돼지 도살꾼·지옥견 돌진, 독두꺼비·독거미·얼음 정령 느려지는 탄,
##   설인 덮치기 + 땅 울림, 불도마뱀 화염탄, 마그마 슬라임 죽으면 폭발, 악마 마법사 조준 3연발
## 장(chapter)마다 특성이 더해진다(Data.CHAPTER_TRAITS): 2장 분열, 3장 죽을 때 폭발, 4장 사격 강화.
## 바닥 공격은 보스의 zones(예고 원, 웅덩이)를 같이 쓴다.

const SCAN := 140
## 화면 안(대략)일 때만 행동한다
const ACT_R := 520.0
## 몬스터가 만든 바닥 공격 최대 개수 (보스 zones에 섞인다)
const ZONE_CAP := 24
## 사령술사가 부를 수 있는 몬스터 수 한도
const SUMMON_CAP_LEFT := 300

## 쏘는 몬스터 (임프, 해골 궁수, 어인, 서큐버스, 독두꺼비, 독거미, 얼음 정령, 불도마뱀, 악마 마법사)
const SHOOTERS := [4, 7, 8, 9, 21, 22, 23, 25, 28]
## 쏘는 몬스터 쿨타임 배율 (너무 많이 쏜다는 피드백, 2026-12-09)
const SHOOT_CD := 1.5
## 몬스터 전체가 1초에 쏠 수 있는 횟수: 처음 SHOT_RATE_START에서 SHOT_RATE_RAMP초에 걸쳐 SHOT_RATE_END로, 장마다 ×(1 + 0.15 × (장-1))
const SHOT_RATE_START := 0.7
const SHOT_RATE_END := 2.2
const SHOT_RATE_RAMP := 600.0
## 장소(place 1~6)마다 사격 배율: 쏘는 몬스터가 많은 장소(3 늪: 7종 중 4종)는 줄인다
const PLACE_SHOOT := [1.0, 1.0, 0.5, 1.0, 0.75, 0.8]
## 모아 둘 수 있는 횟수 (한꺼번에 쏘는 양)
const SHOT_BURST := 3.0
## 몬스터 탄환이 화면에 이만큼 있으면 더 쏘지 않는다
const SHOT_LIVE_CAP := 30
## 예산이 없어서 못 쏜 몬스터는 이만큼 뒤에 다시 본다
const SHOT_RETRY := 0.6

## [쿨타임(초), 사거리] — 0이면 행동 없음
const ACT := {
	2: [2.6, 260.0],  # 박쥐: 파고들기
	4: [4.2, 360.0],  # 임프: 화염탄
	5: [3.6, 200.0],  # 구울: 덮치기
	6: [3.0, 240.0],  # 늑대: 달려들기
	7: [3.2, 420.0],  # 해골 궁수: 화살
	8: [4.6, 320.0],  # 어인: 물줄기 세 갈래
	9: [3.8, 380.0],  # 서큐버스: 마력탄(느려짐)
	10: [8.0, 460.0],  # 사령술사: 해골 소환
	# 새 몬스터 (장소마다 2종, docs/atlas/53)
	17: [4.0, 420.0],  # 망령: 가까이 순간이동
	20: [4.2, 260.0],  # 돼지 도살꾼: 육중한 돌진
	21: [4.0, 330.0],  # 독두꺼비: 독침(느려짐)
	22: [3.4, 300.0],  # 독거미: 거미줄(느려짐)
	23: [3.6, 360.0],  # 얼음 정령: 서리탄 두 발(느려짐)
	24: [4.5, 230.0],  # 설인: 덮쳐서 땅을 울린다
	25: [3.4, 340.0],  # 불도마뱀: 화염탄
	27: [2.8, 260.0],  # 지옥견: 빠른 돌진
	28: [3.6, 420.0],  # 악마 마법사: 조준 3연발
}

var g
var cur := 0
var chapter := 1
var shoot_k := 1.0
var cd_mult := 1.0
var extra_shot := 0
var split_p := 0.0
var blast_p := 0.0
var zones_made := 0
## 지금 쏠 수 있는 횟수 (초마다 차오른다)
var shot_budget := 1.0


func _init(game) -> void:
	g = game


## 판 시작 때 (스테이지가 정해진 뒤)
func setup(stage: int) -> void:
	var st: Dictionary = Data.STAGES[clampi(stage, 1, Data.STAGES.size()) - 1]
	chapter = int(st["chapter"])
	shoot_k = PLACE_SHOOT[clampi(int(st.get("place", 1)), 1, PLACE_SHOOT.size()) - 1]
	var trt: Dictionary = Data.CHAPTER_TRAITS[clampi(chapter, 1, Data.CHAPTER_TRAITS.size()) - 1]
	cd_mult = float(trt.get("cd", 1.0))
	extra_shot = int(trt.get("shot", 0))
	split_p = float(trt.get("split", 0.0))
	blast_p = float(trt.get("blast", 0.0))
	cur = 0
	shot_budget = 1.0


func shot_rate() -> float:
	var k := clampf(float(g.time) / SHOT_RATE_RAMP, 0.0, 1.0)
	return lerpf(SHOT_RATE_START, SHOT_RATE_END, k) * (1.0 + 0.15 * mini(chapter - 1, 3)) * shoot_k


func update(dt: float) -> void:
	shot_budget = minf(shot_budget + shot_rate() * dt, SHOT_BURST)
	var m: Monsters = g.monsters
	var n := m.n
	if n == 0:
		return
	var now: float = m.clock
	var pp: Vector2 = g.ppos
	var r2 := ACT_R * ACT_R
	var cnt := mini(SCAN, n)
	for _k in cnt:
		if cur >= n:
			cur = 0
		var i := cur
		cur += 1
		var t := int(m.type[i])
		if not ACT.has(t) or now < m.act_at[i] or m.held(i):
			continue
		var d := pp - m.pos[i]
		var d2 := d.length_squared()
		if d2 > r2:
			continue
		var a: Array = ACT[t]
		var rng: float = a[1]
		if d2 > rng * rng:
			continue
		var el := m.elite[i] == 1
		var shooter := SHOOTERS.has(t)
		if shooter:
			if shot_budget < 1.0 or g.eshots.n >= SHOT_LIVE_CAP:
				m.act_at[i] = now + SHOT_RETRY * randf_range(0.7, 1.4)
				continue
			shot_budget -= 1.0
		var cdv: float = float(a[0]) * (SHOOT_CD if shooter else 1.0) * cd_mult * randf_range(0.8, 1.25) * (0.7 if el else 1.0)
		m.act_at[i] = now + cdv
		_act(t, i, d, el)


func _act(t: int, i: int, d: Vector2, el: bool) -> void:
	var m: Monsters = g.monsters
	var p := m.pos[i]
	var dir := d.normalized()
	var shots: EnemyShots = g.eshots
	var more := extra_shot + (1 if el else 0)
	match t:
		2:  # 박쥐: 옆으로 비틀며 파고든다
			var side := Vector2(-dir.y, dir.x) * (1.0 if randf() < 0.5 else -1.0)
			m.kn[i] += (dir * 0.8 + side * 0.6).normalized() * 380.0
		4:  # 임프: 화염탄
			_fan(shots, p, dir, 1 + more, 0.22, 230.0, 0)
		5, 6:  # 구울, 늑대: 예고(번쩍) 후 달려든다
			m.flash[i] = 0.12
			m.kn[i] += dir * (520.0 if t == 6 else 420.0)
		7:  # 해골 궁수: 화살
			_fan(shots, p, dir, 1 + more, 0.16, 300.0, 3)
		8:  # 어인: 세 갈래 물줄기 (느려짐)
			_fan(shots, p, dir, 3 + more, 0.28, 210.0, 4)
		9:  # 서큐버스: 마력탄 (느려짐)
			_fan(shots, p, dir, 1 + more, 0.2, 250.0, 4)
		17:  # 망령: 주인공 쪽으로 순간이동
			g.fx_over.play("fx_death_smoke", p, 50.0, 0.8, 0.0, 1.0, Color(0.7, 0.9, 1.0))
			if d.length() > 150.0:
				m.pos[i] = p + dir * minf(d.length() - 90.0, 180.0)
		20:  # 돼지 도살꾼
			m.flash[i] = 0.15
			m.kn[i] += dir * 620.0
		21:  # 독두꺼비
			_fan(shots, p, dir, 1 + more, 0.25, 210.0, 4)
		22:  # 독거미
			_fan(shots, p, dir, 2 + more, 0.3, 240.0, 4)
		23:  # 얼음 정령
			_fan(shots, p, dir, 2 + more, 0.35, 200.0, 4)
		24:  # 설인: 덮친 자리에 예고 원
			m.kn[i] += dir * 480.0
			_zone(func(): g.boss._blast(p + dir * 70.0, 60.0, 0.7, 12.0, Color(0.7, 0.9, 1.0), 0.8))
		25:  # 불도마뱀
			_fan(shots, p, dir, 1 + more, 0.2, 240.0, 0)
		27:  # 지옥견
			m.flash[i] = 0.1
			m.kn[i] += dir * 560.0
		28:  # 악마 마법사
			_fan(shots, p, dir, 3 + more, 0.14, 280.0, 1)
		10:  # 사령술사: 해골 소환
			if m.n < Cfg.MAX_MONSTERS - SUMMON_CAP_LEFT:
				var k := 3 + (2 if el else 0) + mini(chapter, 5) / 2
				for j in k:
					var ang := float(j) / k * TAU
					m.spawn(1, p + Vector2(cos(ang), sin(ang)) * 46.0, g.hp_mult() * 0.6, false)
				g.fx_under.play("fx_summon_rune", p + Vector2(0, 20), 80.0, 1.2, 0.0, 1.0, Color(0.7, 1.0, 0.7), 0.0, 0.0, 1, 1.0, true)


func _fan(shots: EnemyShots, p: Vector2, dir: Vector2, n: int, spread: float, speed: float, k: int) -> void:
	var base := dir.angle()
	for j in n:
		var a := base + (j - (n - 1) / 2.0) * spread
		shots.fire(p, Vector2.from_angle(a) * speed, k)


## 몬스터가 죽을 때 (main._on_death, 일반 처치만): 좀비 독 웅덩이, 장 특성(분열, 폭발)
func on_death(t: int, p: Vector2, el: bool) -> void:
	var boss: Boss = g.boss
	if t == 26 and randf() < (1.0 if el else 0.35):  # 마그마 슬라임: 터진다
		_zone(func(): boss._blast(p, 55.0 if not el else 90.0, 0.6, 12.0, Color(1.0, 0.45, 0.15)))
	if t == 3 and randf() < (0.5 if el else 0.12):
		_zone(func(): boss._pool(p, 46.0 if not el else 80.0, 4.0, 5.0, Boss.POISON, 0.6))
	if blast_p > 0.0 and randf() < blast_p * (3.0 if el else 1.0):
		_zone(func(): boss._blast(p, 58.0 if not el else 95.0, 0.8, 12.0, Color(1.0, 0.5, 0.25)))
	if split_p > 0.0 and t != 2 and randf() < split_p:
		var m: Monsters = g.monsters
		if m.n < Cfg.MAX_MONSTERS - SUMMON_CAP_LEFT:
			for j in 2:
				m.spawn(2, p + Vector2(-14.0 + 28.0 * j, 0.0), g.hp_mult() * 0.8, false)


func _zone(f: Callable) -> void:
	var boss: Boss = g.boss
	if boss.zones.size() >= ZONE_CAP + (20 if boss.active else 0):
		return
	f.call()
