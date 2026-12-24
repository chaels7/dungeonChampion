class_name Data

# ---------- 몬스터 (0~10 일반, 11~16 보스, 17~28 새 일반(장소마다 2종), 29~34 중간 보스) ----------
## 일반 몬스터는 스테이지마다 등장 목록(STAGES[].mons)이 다르다. 보스는 스테이지마다 1명.
const MON_IDS: Array[String] = [
	"mon_goblin", "mon_skeleton", "mon_bat", "mon_zombie", "mon_imp",
	"mon_ghoul", "mon_wolf", "mon_skeleton_archer", "mon_fishman", "mon_succubus", "mon_necromancer",
	"boss_skeleton_king", "boss_butcher", "boss_spider_queen", "boss_frost_lich", "boss_flame_golem", "boss_demon_lord",
	"mon_wraith", "mon_bone_guard", "mon_maggot", "mon_pig_butcher", "mon_toad", "mon_spider",
	"mon_ice_wisp", "mon_yeti", "mon_salamander", "mon_magma_slime", "mon_hellhound", "mon_demon_mage",
	"mid_gravekeeper", "mid_flesh_golem", "mid_bog_witch", "mid_frost_knight", "mid_lava_drake", "mid_hell_knight"]
## 정식 그림(`{id}_move`/`_walk`)이 아틀라스에 없으면 대신 쓰는 임시 그림. boss_로 시작하면 다른 보스의 정식 그림에 색을 입혀 쓴다.
const MON_SPRITE: Array[String] = [
	"mon_goblin", "mon_skeleton", "mon_bat", "mon_zombie", "mon_imp",
	"mon_zombie", "mon_bat", "mon_skeleton", "mon_zombie", "mon_imp", "mon_skeleton",
	"mon_skeleton", "mon_zombie", "boss_butcher", "boss_skeleton_king", "boss_demon_lord", "mon_imp",
	"mon_necromancer", "mon_skeleton", "mon_zombie", "mon_ghoul", "mon_fishman", "mon_wolf",
	"mon_succubus", "mon_ghoul", "mon_wolf", "mon_zombie", "mon_wolf", "mon_necromancer",
	"mon_zombie_elite", "mon_ghoul_elite", "mon_necromancer_elite", "mon_skeleton_elite", "mon_imp_elite", "mon_skeleton_archer_elite"]
## 임시 그림을 쓸 때의 확대 배율(2프레임 옛 그림) 또는 다른 보스 그림 배율
const MON_SCALE: Array[float] = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 4.0, 4.5, 1.0, 1.0, 1.0, 5.0,
	1.0, 1.2, 0.7, 1.25, 1.0, 0.9, 0.9, 1.4, 1.0, 0.9, 1.15, 1.05,
	1.6, 1.7, 1.6, 1.6, 1.7, 1.6]
const MON_TINT: Array[Color] = [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE,
	Color(0.7, 1.0, 0.7), Color(0.8, 0.8, 0.9), Color(1.0, 0.9, 0.7), Color(0.6, 0.9, 1.0), Color(1.0, 0.6, 0.9), Color(0.7, 1.0, 0.8),
	Color(0.85, 0.7, 1.0), Color(1.0, 0.55, 0.5), Color(0.75, 0.55, 1.0), Color(0.6, 0.85, 1.0), Color(1.0, 0.6, 0.3), Color(0.9, 0.35, 0.5),
	Color(0.7, 0.95, 1.0, 0.8), Color(0.9, 0.82, 0.65), Color(0.95, 0.9, 0.7), Color(1.0, 0.6, 0.6), Color(0.6, 1.0, 0.45), Color(0.45, 0.42, 0.5),
	Color(0.6, 0.85, 1.0), Color(0.92, 0.97, 1.1), Color(1.0, 0.5, 0.3), Color(1.0, 0.45, 0.2), Color(0.8, 0.3, 0.25), Color(1.0, 0.45, 0.45),
	Color(0.75, 0.7, 0.6), Color(1.0, 0.55, 0.55), Color(0.55, 0.95, 0.5), Color(0.6, 0.8, 1.1), Color(1.0, 0.55, 0.25), Color(0.85, 0.35, 0.35)]
## 정식 그림을 그릴 때 배율. 보스는 보스답게 크게 그린다.
const BOSS_DRAW := 1.6
const MON_SPEED: Array[float] = [95.0, 70.0, 135.0, 48.0, 112.0, 85.0, 150.0, 60.0, 80.0, 120.0, 55.0, 62.0, 88.0, 70.0, 58.0, 50.0, 72.0,
	90.0, 45.0, 125.0, 75.0, 60.0, 140.0, 85.0, 70.0, 105.0, 65.0, 160.0, 65.0,
	62.0, 70.0, 58.0, 68.0, 75.0, 66.0]
## 중간 보스(29~34) 체력은 스테이지 보스 체력의 비율(MID_HP_K)로 다시 정한다(midboss.gd)
## 쏘는 몬스터(mobai.SHOOTERS: 4 임프, 7 해골 궁수, 8 어인, 9 서큐버스, 21 독두꺼비, 22 독거미, 23 얼음 정령, 25 불도마뱀, 28 악마 마법사)는
## 근접 몬스터보다 체력이 낮다(2026-12-10 사용자 요청). 떼로 나오는 박쥐·구더기만 더 낮다. 테스트가 확인한다
const MON_HP: Array[float] = [12.0, 22.0, 8.0, 60.0, 9.0, 40.0, 18.0, 10.0, 11.0, 10.0, 70.0, 2400.0, 16000.0, 32000.0, 55000.0, 85000.0, 130000.0,
	24.0, 90.0, 5.0, 55.0, 10.0, 8.0, 9.0, 95.0, 10.0, 45.0, 30.0, 11.0,
	1000.0, 1000.0, 1000.0, 1000.0, 1000.0, 1000.0]
const MON_DMG: Array[float] = [5.0, 7.0, 4.0, 10.0, 9.0, 8.0, 6.0, 7.0, 9.0, 10.0, 9.0, 18.0, 26.0, 28.0, 30.0, 34.0, 38.0,
	7.0, 9.0, 3.0, 12.0, 8.0, 6.0, 8.0, 13.0, 9.0, 10.0, 11.0, 10.0,
	16.0, 18.0, 15.0, 17.0, 18.0, 19.0]
const MON_R: Array[float] = [14.0, 16.0, 12.0, 18.0, 15.0, 16.0, 14.0, 15.0, 17.0, 15.0, 16.0, 62.0, 72.0, 70.0, 66.0, 80.0, 80.0,
	14.0, 18.0, 9.0, 19.0, 15.0, 13.0, 13.0, 22.0, 15.0, 15.0, 16.0, 16.0,
	34.0, 38.0, 32.0, 34.0, 38.0, 36.0]
const MON_XP: Array[int] = [1, 1, 1, 2, 2, 2, 1, 2, 2, 2, 3, 150, 300, 400, 500, 600, 800,
	2, 3, 1, 2, 2, 1, 2, 3, 2, 2, 2, 3,
	60, 70, 80, 90, 100, 120]
## 스테이지 안에서 이 시간(초) 이후부터 등장 (보스는 일반 스폰 대상이 아님)
const MON_MINT: Array[float] = [0.0, 0.0, 40.0, 90.0, 150.0, 60.0, 30.0, 100.0, 80.0, 140.0, 200.0, 1.0e9, 1.0e9, 1.0e9, 1.0e9, 1.0e9, 1.0e9,
	50.0, 110.0, 20.0, 90.0, 60.0, 30.0, 50.0, 120.0, 60.0, 100.0, 40.0, 110.0,
	1.0e9, 1.0e9, 1.0e9, 1.0e9, 1.0e9, 1.0e9]
const MON_WEIGHT: Array[float] = [6.0, 6.0, 3.0, 3.0, 3.0, 4.0, 4.0, 3.0, 3.0, 3.0, 2.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
	3.0, 2.0, 5.0, 3.0, 3.0, 4.0, 3.0, 2.0, 3.0, 3.0, 4.0, 2.0,
	0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
const MON_BONE: Array[bool] = [false, true, false, false, false, false, false, true, false, false, false, true, false, false, true, false, false,
	false, true, false, false, false, false, false, false, false, false, false, false,
	true, false, false, false, false, false]

const BOSS_FIRST := 11
const BOSS_NAMES: Array[String] = ["해골왕", "도살자", "거미 여왕", "서리 리치", "화염 골렘", "마왕"]
## 등장 이름 카드의 작은 글(boss._land → ui.boss_title)과 이름 색
const BOSS_TITLES: Array[String] = ["무덤의 지배자", "피에 굶주린 백정", "늪의 어미", "얼어붙은 망자의 왕", "불타는 바위의 심장", "던전의 주인"]
const BOSS_COLORS: Array[Color] = [Color(0.92, 0.9, 0.78), Color(1.0, 0.35, 0.3), Color(0.6, 1.0, 0.45), Color(0.55, 0.85, 1.0), Color(1.0, 0.6, 0.25), Color(0.85, 0.45, 1.0)]
## 보스 기술 설명 (스테이지 선택 화면). 세 번째 기술은 체력 50% 이하에서 쓴다.
const BOSS_SKILLS: Array[String] = [
	"해골 소환: 주위에 해골 무리를 불러낸다\n뼈 부채: 뼈 다섯 개를 부채꼴로 던진다\n(분노) 뼈 감옥: 발밑에 원이 그려지고 잠시 뒤 터진다",
	"돌진: 붉은 선으로 예고한 뒤 빠르게 돌진한다\n내려찍기: 자기 주위 넓은 원을 내려찍는다\n(분노) 구울 소환: 굶주린 구울 떼를 부른다",
	"거미줄: 맞으면 느려지는 거미줄을 세 갈래로 쏜다\n새끼 거미: 박쥐 같은 새끼들을 풀어 놓는다\n(분노) 독 웅덩이: 밟으면 느려지고 계속 다친다",
	"서리 고리: 사방으로 얼음 구슬을 퍼뜨린다\n눈보라: 예고 원이 터지면 크게 느려진다\n(분노) 서리 소용돌이 + 해골 소환",
	"화염 고리: 사방으로 불덩이를 뿜는다\n운석 낙하: 주위 여섯 곳에 차례로 운석이 떨어진다\n(분노) 용암 돌진: 예고 뒤 돌진한다",
	"지옥불: 회전하는 불덩이 고리\n조준 사격: 세 갈래 화염탄을 노려 쏜다\n(분노) 종말: 운석을 떨어뜨리고 임프 군단을 부른다",
]
## 몬스터 죽는 소리(2026-12-12 "몬스터마다 다르게"): [묶음, 높낮이]. 묶음 파일 sfx_mdie_<묶음>_N (tools/make_sfx_mdie.py)
## 같은 묶음도 높낮이를 달리해 종류마다 다르게 들린다. 인덱스 = 몬스터 종류(일반 0~10, 보스 11~16, 새 일반 17~28, 중간 보스 29~34)
const MON_DIE: Array = [
	["goblin", 1.0], ["bone", 1.0], ["bat", 1.0], ["zombie", 1.0], ["goblin", 1.3], ["zombie", 1.2], ["beast", 1.0],
	["bone", 1.15], ["frog", 0.85], ["female", 1.0], ["caster", 1.0],
	["boss", 1.1], ["boss", 0.9], ["boss", 1.25], ["boss", 1.05], ["boss", 0.8], ["boss", 0.7],
	["ghost", 1.0], ["bone", 0.85], ["bug", 1.0], ["big", 1.15], ["frog", 1.1], ["bug", 0.8], ["ghost", 1.25],
	["big", 0.95], ["lizard", 1.0], ["slime", 1.0], ["beast", 0.8], ["caster", 0.85],
	["big", 0.85], ["big", 0.75], ["female", 0.85], ["big", 1.05], ["lizard", 0.7], ["big", 0.7],
]


## 일반 몬스터 이름 (MON_IDS 0~10)
const MON_NAMES: Array[String] = ["고블린", "해골", "박쥐", "좀비", "임프", "구울", "늑대", "해골 궁수", "어인", "서큐버스", "사령술사"]
## 새 일반 몬스터(17~28) 이름
const MON_NAMES2: Array[String] = ["망령", "해골 방패병", "구더기 떼", "돼지 도살꾼", "독두꺼비", "독거미", "얼음 정령", "설인", "불도마뱀", "마그마 슬라임", "지옥견", "악마 마법사"]
const MON_NEW_FIRST := 17
## 중간 보스 (29~34, 장소 1~6에 하나씩). 처치 목표의 절반에서 나온다(main._director). 기술은 midboss.gd
## skills: radial(사방 탄) aimed(조준 부채) blast(예고 원) pool(웅덩이) summon(부하) charge(돌진)
const MID_FIRST := 29
const MIDBOSSES: Array[Dictionary] = [
	{"name": "무덤지기", "desc": "거대한 삽으로 땅을 내리치고 해골을 깨운다", "skills": ["blast", "summon", "radial"], "summon": 1, "shot": 2, "col": Color(0.85, 0.8, 0.65)},
	{"name": "고기 골렘", "desc": "꿰맨 살덩이. 돌진하고 피 웅덩이를 남긴다", "skills": ["charge", "pool", "summon"], "summon": 5, "shot": 0, "col": Color(1.0, 0.4, 0.4)},
	{"name": "늪 마녀", "desc": "독을 세 갈래로 뿌리고 독 웅덩이를 만든다", "skills": ["aimed", "pool", "summon"], "summon": 21, "shot": 4, "col": Color(0.55, 1.0, 0.35)},
	{"name": "서리 기사", "desc": "얼음 고리를 퍼뜨리고 돌진한다", "skills": ["radial", "charge", "blast"], "summon": 23, "shot": 4, "col": Color(0.55, 0.85, 1.0)},
	{"name": "용암 드레이크", "desc": "불을 뿜고 운석을 떨어뜨린다", "skills": ["aimed", "blast", "radial"], "summon": 25, "shot": 0, "col": Color(1.0, 0.55, 0.2)},
	{"name": "지옥 기사", "desc": "불타는 검으로 돌진하고 지옥견을 부른다", "skills": ["charge", "aimed", "summon"], "summon": 27, "shot": 1, "col": Color(0.95, 0.3, 0.35)},
]
## 중간 보스 체력 = 그 스테이지 보스 체력 × MID_HP_K
const MID_HP_K := 0.28


static func is_mid(t: int) -> bool:
	return t >= MID_FIRST


## 몬스터 이름 (일반, 새 일반, 중간 보스, 보스)
static func mon_name(t: int) -> String:
	if t < MON_NAMES.size():
		return MON_NAMES[t]
	if is_mid(t):
		return MIDBOSSES[t - MID_FIRST]["name"]
	if t >= MON_NEW_FIRST:
		return MON_NAMES2[t - MON_NEW_FIRST]
	return BOSS_NAMES[t - BOSS_FIRST]


## 중간 보스가 나오는 스테이지: 1장 3~6스테이지, 2장부터는 모두. 장소마다 다른 중간 보스.
static func stage_mid(stage: int) -> int:
	var st: Dictionary = STAGES[clampi(stage, 1, STAGES.size()) - 1]
	if int(st["chapter"]) == 1 and int(st["place"]) < 3:
		return -1
	return MID_FIRST + int(st["place"]) - 1


# ---------- 스테이지 ----------
## 한 판 = 한 스테이지. boss_t초에 보스가 나오고, 보스를 잡으면 클리어 + 다음 스테이지가 열린다.
## mons: 등장하는 일반 몬스터, boss: BOSS_NAMES 번호, hp/dmg: 몬스터 체력·공격 배율, floor: 바닥 색
## 스테이지: 장(chapter) 단위로 늘린다. 1장 = 6개 장소, 2장 "악몽" = 같은 장소를 훨씬 어렵게.
## kills: 이만큼 처치하면 보스가 나온다(한 판의 목표). boss_t: 처치가 모자라도 이 시각 + BOSS_LATE초에는 보스가 나온다(안전장치).
## place: 장소 번호 1~6 (바닥 그림 assets/floors/stage_<place>.png, 스테이지 아이콘, 희귀 장비 드롭표)
## 1~6장 × 6 = 36개. 새 장을 넣을 때: 같은 형식으로 6개를 덧붙이고 chapter를 올린다. 난이도는 hp/dmg 배율로 계속 오른다.
## bkit: 보스 기술 목록(BOSS_SKILL_DEFS, 마지막은 분노 때만, 없으면 BOSS_KITS), mods: 변이(STAGE_MODS). 그림은 그대로 쓰고 바닥·몬스터 색(CHAPTER_TINT)만 바꾼다.
const STAGES: Array[Dictionary] = [
	{"name": "버려진 지하묘지", "desc": "해골과 고블린이 들끓는 무덤 아래 통로", "mons": [0, 1, 2, 3, 4, 17, 18], "boss": 0, "boss_t": 420.0, "kills": 3000, "hp": 1.0, "dmg": 1.15, "floor": Color(1.0, 1.0, 1.0), "place": 1, "chapter": 1},
	{"name": "피의 도살장", "desc": "구울과 늑대가 고기 냄새를 따라 몰려온다", "mons": [0, 5, 6, 3, 4, 19, 20], "boss": 1, "boss_t": 450.0, "kills": 3500, "hp": 1.5, "dmg": 1.3, "floor": Color(1.0, 0.75, 0.72), "place": 2, "chapter": 1},
	{"name": "독거미 늪", "desc": "어인과 박쥐가 사는 축축한 늪지대", "mons": [2, 6, 8, 5, 7, 21, 22], "boss": 2, "boss_t": 480.0, "kills": 4000, "hp": 2.2, "dmg": 1.5, "floor": Color(0.75, 0.95, 0.75), "place": 3, "chapter": 1},
	{"name": "얼어붙은 성채", "desc": "얼음에 갇힌 망자와 사령술사의 성", "mons": [1, 7, 3, 10, 5, 23, 24], "boss": 3, "boss_t": 510.0, "kills": 4500, "hp": 3.2, "dmg": 1.65, "floor": Color(0.75, 0.88, 1.1), "place": 4, "chapter": 1},
	{"name": "용암 협곡", "desc": "불타는 바위와 서큐버스가 기다리는 협곡", "mons": [4, 9, 6, 5, 8, 25, 26], "boss": 4, "boss_t": 540.0, "kills": 5000, "hp": 4.6, "dmg": 1.9, "floor": Color(1.1, 0.72, 0.55), "place": 5, "chapter": 1},
	{"name": "마왕의 옥좌", "desc": "던전의 가장 깊은 곳. 마왕이 기다린다", "mons": [9, 10, 4, 7, 5, 1, 27, 28], "boss": 5, "boss_t": 570.0, "kills": 5500, "hp": 6.5, "dmg": 2.2, "floor": Color(0.85, 0.6, 0.85), "place": 6, "chapter": 1},
	{"name": "악몽: 버려진 지하묘지", "desc": "되살아난 해골왕이 더 강한 군대를 이끈다", "mons": [0, 1, 2, 3, 4, 7, 17, 18], "boss": 0, "boss_t": 480.0, "kills": 4000, "hp": 8.0, "dmg": 2.4, "floor": Color(0.8, 0.7, 0.9), "place": 1, "chapter": 2, "bkit": ["summon_skel", "bone_fan", "chase", "bone_jail"], "mods": ["horde"]},
	{"name": "악몽: 피의 도살장", "desc": "피 냄새가 짙어졌다. 도살자가 배고프다", "mons": [0, 5, 6, 3, 4, 9, 19, 20], "boss": 1, "boss_t": 510.0, "kills": 4500, "hp": 10.0, "dmg": 2.55, "floor": Color(0.85, 0.55, 0.6), "place": 2, "chapter": 2, "bkit": ["dash", "slam", "bone_fan", "summon_ghoul"], "mods": ["swift"]},
	{"name": "악몽: 독거미 늪", "desc": "늪 전체가 거미줄로 뒤덮였다", "mons": [2, 6, 8, 5, 7, 10, 21, 22], "boss": 2, "boss_t": 540.0, "kills": 5000, "hp": 12.5, "dmg": 2.75, "floor": Color(0.6, 0.8, 0.6), "place": 3, "chapter": 2, "bkit": ["web", "brood", "cage", "poison"], "mods": ["elite"]},
	{"name": "악몽: 얼어붙은 성채", "desc": "영원한 겨울. 리치의 힘이 성채를 삼켰다", "mons": [1, 7, 3, 10, 5, 8, 23, 24], "boss": 3, "boss_t": 570.0, "kills": 5500, "hp": 15.0, "dmg": 2.95, "floor": Color(0.6, 0.75, 1.0), "place": 4, "chapter": 2, "bkit": ["frost_ring", "blizzard", "chase", "vortex"], "mods": ["horde"]},
	{"name": "악몽: 용암 협곡", "desc": "협곡이 무너지며 용암이 솟구친다", "mons": [4, 9, 6, 5, 8, 10, 25, 26], "boss": 4, "boss_t": 600.0, "kills": 6000, "hp": 18.0, "dmg": 3.15, "floor": Color(1.0, 0.6, 0.45), "place": 5, "chapter": 2, "bkit": ["fire_ring", "meteor", "slam", "dash"], "mods": ["swift"]},
	{"name": "악몽: 마왕의 옥좌", "desc": "진정한 힘을 되찾은 마왕", "mons": [9, 10, 4, 7, 5, 1, 8, 27, 28], "boss": 5, "boss_t": 630.0, "kills": 6500, "hp": 22.0, "dmg": 3.4, "floor": Color(0.7, 0.45, 0.75), "place": 6, "chapter": 2, "bkit": ["hellfire", "aim3", "cage", "doom"], "mods": ["elite"]},
	{"name": "지옥: 불타는 지하묘지", "desc": "지옥불이 무덤을 삼켰다. 해골왕이 불꽃을 다룬다", "mons": [0, 1, 2, 3, 4, 7, 9, 17, 18], "boss": 0, "boss_t": 600.0, "kills": 6000, "hp": 27.6, "dmg": 5.2, "floor": Color(1.0, 0.55, 0.45), "place": 1, "chapter": 3, "bkit": ["summon_skel", "hellfire", "spiral", "bone_jail"], "mods": ["swift", "horde"]},
	{"name": "지옥: 피의 도살장", "desc": "도살자가 불타는 갈고리를 휘두른다", "mons": [0, 5, 6, 3, 4, 9, 10, 19, 20], "boss": 1, "boss_t": 610.0, "kills": 6200, "hp": 31.0, "dmg": 5.35, "floor": Color(1.0, 0.45, 0.4), "place": 2, "chapter": 3, "bkit": ["dash", "fire_ring", "meteor", "summon_ghoul"], "mods": ["horde", "elite"]},
	{"name": "지옥: 독거미 늪", "desc": "끓는 독 늪. 여왕의 숨결이 얼음처럼 차다", "mons": [2, 6, 8, 5, 7, 10, 4, 21, 22], "boss": 2, "boss_t": 620.0, "kills": 6400, "hp": 34.5, "dmg": 5.5, "floor": Color(0.85, 0.75, 0.4), "place": 3, "chapter": 3, "bkit": ["web", "frost_ring", "poison", "cage"], "mods": ["swift", "elite"]},
	{"name": "지옥: 얼어붙은 성채", "desc": "얼음과 불이 함께 몰아친다", "mons": [1, 7, 3, 10, 5, 8, 9, 23, 24], "boss": 3, "boss_t": 630.0, "kills": 6600, "hp": 37.9, "dmg": 5.64, "floor": Color(0.9, 0.6, 0.75), "place": 4, "chapter": 3, "bkit": ["frost_ring", "spiral", "blizzard", "vortex"], "mods": ["horde", "frenzy"]},
	{"name": "지옥: 용암 협곡", "desc": "용암이 쫓아온다. 멈추면 끝이다", "mons": [4, 9, 6, 5, 8, 10, 3, 25, 26], "boss": 4, "boss_t": 640.0, "kills": 6800, "hp": 41.4, "dmg": 5.8, "floor": Color(1.1, 0.5, 0.35), "place": 5, "chapter": 3, "bkit": ["fire_ring", "meteor", "chase", "dash"], "mods": ["swift", "frenzy"]},
	{"name": "지옥: 마왕의 옥좌", "desc": "지옥의 왕좌. 마왕이 모든 불꽃을 부린다", "mons": [9, 10, 4, 7, 5, 1, 8, 6, 27, 28], "boss": 5, "boss_t": 650.0, "kills": 7000, "hp": 46.0, "dmg": 5.94, "floor": Color(0.9, 0.4, 0.5), "place": 6, "chapter": 3, "bkit": ["hellfire", "aim3", "spiral", "doom"], "mods": ["horde", "elite", "frenzy"]},
	{"name": "심연: 버려진 지하묘지", "desc": "빛이 닿지 않는 심연의 묘지", "mons": [0, 1, 2, 3, 4, 7, 9, 10, 17, 18], "boss": 0, "boss_t": 660.0, "kills": 7200, "hp": 50.6, "dmg": 6.92, "floor": Color(0.55, 0.55, 0.85), "place": 1, "chapter": 4, "bkit": ["summon_skel", "bone_fan", "cage", "chase", "bone_jail"], "mods": ["swift", "horde", "elite"]},
	{"name": "심연: 피의 도살장", "desc": "끝없는 굶주림. 도살자가 모든 기술을 쓴다", "mons": [0, 5, 6, 3, 4, 9, 10, 8, 19, 20], "boss": 1, "boss_t": 670.0, "kills": 7400, "hp": 55.2, "dmg": 7.09, "floor": Color(0.7, 0.4, 0.6), "place": 2, "chapter": 4, "bkit": ["dash", "slam", "spiral", "web", "summon_ghoul"], "mods": ["swift", "horde", "frenzy"]},
	{"name": "심연: 독거미 늪", "desc": "하늘에서 운석이, 땅에서 독이", "mons": [2, 6, 8, 5, 7, 10, 4, 9, 21, 22], "boss": 2, "boss_t": 680.0, "kills": 7600, "hp": 59.8, "dmg": 7.25, "floor": Color(0.45, 0.7, 0.6), "place": 3, "chapter": 4, "bkit": ["web", "brood", "meteor", "chase", "poison"], "mods": ["horde", "elite", "frenzy"]},
	{"name": "심연: 얼어붙은 성채", "desc": "시간마저 얼어붙은 성", "mons": [1, 7, 3, 10, 5, 8, 9, 6, 23, 24], "boss": 3, "boss_t": 690.0, "kills": 7800, "hp": 64.4, "dmg": 7.43, "floor": Color(0.5, 0.6, 1.0), "place": 4, "chapter": 4, "bkit": ["frost_ring", "blizzard", "cage", "aim3", "vortex"], "mods": ["swift", "elite", "frenzy"]},
	{"name": "심연: 용암 협곡", "desc": "심연의 불길은 검다", "mons": [4, 9, 6, 5, 8, 10, 3, 7, 25, 26], "boss": 4, "boss_t": 700.0, "kills": 8000, "hp": 69.0, "dmg": 7.6, "floor": Color(0.75, 0.4, 0.5), "place": 5, "chapter": 4, "bkit": ["fire_ring", "meteor", "spiral", "slam", "dash"], "mods": ["swift", "horde", "frenzy"]},
	{"name": "심연: 마왕의 옥좌", "desc": "모든 것의 끝. 진정한 마왕", "mons": [9, 10, 4, 7, 5, 1, 8, 6, 3, 27, 28], "boss": 5, "boss_t": 720.0, "kills": 8500, "hp": 74.8, "dmg": 7.76, "floor": Color(0.55, 0.3, 0.65), "place": 6, "chapter": 4, "bkit": ["hellfire", "aim3", "cage", "chase", "doom"], "mods": ["swift", "horde", "elite", "frenzy"]},
	{"name": "혼돈: 뒤틀린 지하묘지", "desc": "무덤이 뒤틀려 다른 장소의 괴물이 새어 나온다", "mons": [0, 1, 2, 3, 4, 7, 9, 10, 17, 18, 23], "boss": 0, "boss_t": 730.0, "kills": 8600, "hp": 75.5, "dmg": 7.78, "floor": Color(0.6, 0.85, 0.8), "place": 1, "chapter": 5, "bkit": ["summon_skel", "frost_ring", "web", "bone_jail", "vortex"], "mods": ["storm", "elite"]},
	{"name": "혼돈: 뒤집힌 도살장", "desc": "갈고리가 사방에서 날아든다. 늑대가 불을 뿜는다", "mons": [0, 5, 6, 3, 4, 9, 10, 8, 19, 20, 25], "boss": 1, "boss_t": 740.0, "kills": 8700, "hp": 76.5, "dmg": 7.80, "floor": Color(0.85, 0.75, 0.45), "place": 2, "chapter": 5, "bkit": ["dash", "bone_fan", "meteor", "chase", "slam"], "mods": ["titan", "frenzy"]},
	{"name": "혼돈: 썩은 하늘 늪", "desc": "하늘이 썩어 내린다. 거미 여왕이 얼음을 부린다", "mons": [2, 6, 8, 5, 7, 10, 4, 9, 21, 22, 27], "boss": 2, "boss_t": 750.0, "kills": 8800, "hp": 77.5, "dmg": 7.83, "floor": Color(0.55, 0.85, 0.5), "place": 3, "chapter": 5, "bkit": ["web", "blizzard", "spiral", "brood", "poison"], "mods": ["storm", "horde"]},
	{"name": "혼돈: 불타는 빙성", "desc": "얼음 성이 불타는데 녹지 않는다", "mons": [1, 7, 3, 10, 5, 8, 9, 6, 23, 24, 26], "boss": 3, "boss_t": 760.0, "kills": 8900, "hp": 78.5, "dmg": 7.86, "floor": Color(0.95, 0.7, 0.95), "place": 4, "chapter": 5, "bkit": ["frost_ring", "fire_ring", "cage", "hellfire", "vortex"], "mods": ["titan", "swift"]},
	{"name": "혼돈: 얼음 용암 협곡", "desc": "불과 얼음이 번갈아 솟구친다", "mons": [4, 9, 6, 5, 8, 10, 3, 7, 25, 26, 24], "boss": 4, "boss_t": 770.0, "kills": 9000, "hp": 79.5, "dmg": 7.90, "floor": Color(0.5, 0.75, 1.05), "place": 5, "chapter": 5, "bkit": ["fire_ring", "blizzard", "meteor", "aim3", "dash"], "mods": ["storm", "elite", "frenzy"]},
	{"name": "혼돈: 무너진 옥좌", "desc": "옥좌가 무너지고 마왕이 혼돈을 부른다", "mons": [9, 10, 4, 7, 5, 1, 8, 6, 3, 27, 28, 18], "boss": 5, "boss_t": 780.0, "kills": 9100, "hp": 81.0, "dmg": 7.94, "floor": Color(0.7, 0.85, 0.55), "place": 6, "chapter": 5, "bkit": ["hellfire", "summon_skel", "spiral", "cage", "doom"], "mods": ["titan", "storm", "frenzy"]},
	{"name": "종말: 마지막 지하묘지", "desc": "모든 죽음이 돌아오는 곳", "mons": [0, 1, 2, 3, 4, 7, 9, 10, 17, 18, 21, 27], "boss": 0, "boss_t": 790.0, "kills": 9200, "hp": 82.0, "dmg": 7.98, "floor": Color(0.5, 0.45, 0.45), "place": 1, "chapter": 6, "bkit": ["summon_skel", "bone_fan", "hellfire", "cage", "chase", "bone_jail"], "mods": ["storm", "horde", "elite"]},
	{"name": "종말: 재가 된 도살장", "desc": "재 속에서 도살자가 다시 일어선다", "mons": [0, 5, 6, 3, 4, 9, 10, 8, 19, 20, 25, 28], "boss": 1, "boss_t": 800.0, "kills": 9300, "hp": 83.5, "dmg": 8.02, "floor": Color(0.65, 0.5, 0.45), "place": 2, "chapter": 6, "bkit": ["dash", "slam", "meteor", "spiral", "bone_jail", "summon_ghoul"], "mods": ["titan", "swift", "frenzy"]},
	{"name": "종말: 검은 늪", "desc": "검은 물이 모든 것을 삼킨다", "mons": [2, 6, 8, 5, 7, 10, 4, 9, 21, 22, 17, 26], "boss": 2, "boss_t": 810.0, "kills": 9400, "hp": 85.0, "dmg": 8.06, "floor": Color(0.4, 0.55, 0.45), "place": 3, "chapter": 6, "bkit": ["web", "brood", "frost_ring", "aim3", "cage", "poison"], "mods": ["storm", "elite", "frenzy"]},
	{"name": "종말: 부서진 성채", "desc": "성채가 부서지며 겨울이 끝없이 쏟아진다", "mons": [1, 7, 3, 10, 5, 8, 9, 6, 23, 24, 19, 22], "boss": 3, "boss_t": 820.0, "kills": 9500, "hp": 86.5, "dmg": 8.10, "floor": Color(0.55, 0.55, 0.75), "place": 4, "chapter": 6, "bkit": ["frost_ring", "blizzard", "spiral", "chase", "meteor", "vortex"], "mods": ["titan", "horde", "frenzy"]},
	{"name": "종말: 꺼져 가는 협곡", "desc": "꺼져 가는 불길이 마지막으로 타오른다", "mons": [4, 9, 6, 5, 8, 10, 3, 7, 25, 26, 20, 23], "boss": 4, "boss_t": 830.0, "kills": 9650, "hp": 88.0, "dmg": 8.15, "floor": Color(0.7, 0.45, 0.35), "place": 5, "chapter": 6, "bkit": ["fire_ring", "meteor", "hellfire", "slam", "web", "dash"], "mods": ["storm", "titan", "elite"]},
	{"name": "종말: 끝의 옥좌", "desc": "세상의 끝. 마왕이 모든 보스의 힘을 쓴다", "mons": [9, 10, 4, 7, 5, 1, 8, 6, 3, 27, 28, 20], "boss": 5, "boss_t": 840.0, "kills": 9800, "hp": 90.0, "dmg": 8.20, "floor": Color(0.45, 0.25, 0.35), "place": 6, "chapter": 6, "bkit": ["hellfire", "aim3", "bone_jail", "blizzard", "dash", "cage", "doom"], "mods": ["storm", "titan", "frenzy"]},
]
const CHAPTER_NAMES: Array[String] = ["", "1장 던전", "2장 악몽", "3장 지옥", "4장 심연", "5장 혼돈", "6장 종말"]
## 장마다 일반 몬스터 색 (같은 그림을 다른 몬스터처럼)
const CHAPTER_TINT: Array[Color] = [Color.WHITE, Color.WHITE, Color(0.88, 0.82, 1.0), Color(1.0, 0.72, 0.62), Color(0.7, 0.72, 1.0), Color(0.72, 1.0, 0.78), Color(0.85, 0.62, 0.7)]
## 장마다 일반 몬스터 특성 (mobai.gd): cd 행동 쿨타임 배율, shot 탄 추가, split 죽으면 박쥐 둘로 갈라질 확률, blast 죽을 때 폭발 확률
const CHAPTER_TRAITS: Array[Dictionary] = [
	{"name": "", "cd": 1.0},
	{"name": "분열", "desc": "몬스터가 죽으면 박쥐 둘로 갈라지기도 한다", "cd": 0.9, "split": 0.06},
	{"name": "폭발", "desc": "몬스터가 죽을 때 터지기도 한다", "cd": 0.8, "shot": 1, "split": 0.05, "blast": 0.03},
	{"name": "심연", "desc": "몬스터가 더 자주, 더 많이 쏜다", "cd": 0.7, "shot": 1, "split": 0.06, "blast": 0.05},
	{"name": "혼돈", "desc": "몬스터가 자주 갈라진다", "cd": 0.7, "shot": 1, "split": 0.12, "blast": 0.05},
	{"name": "종말", "desc": "몬스터가 더 자주 행동하고 쏜다", "cd": 0.66, "shot": 1, "split": 0.08, "blast": 0.05},
]
## 보스 기술 풀. cd 쿨타임(초), cd_r 분노 때 쿨타임. 스테이지의 "bkit"(없으면 BOSS_KITS[보스])에서 고른다.
const BOSS_SKILL_DEFS := {
	"summon_skel": {"name": "해골 소환", "desc": "주위에 해골 무리를 불러낸다", "cd": 7.0},
	"bone_fan": {"name": "뼈 부채", "desc": "뼈 다섯 개를 부채꼴로 던진다", "cd": 4.5},
	"bone_jail": {"name": "뼈 감옥", "desc": "발밑에 원이 그려지고 잠시 뒤 터진다", "cd": 6.0},
	"dash": {"name": "돌진", "desc": "붉은 선으로 예고한 뒤 빠르게 돌진한다", "cd": 4.5},
	"slam": {"name": "내려찍기", "desc": "자기 주위 넓은 원을 내려찍는다", "cd": 6.5},
	"summon_ghoul": {"name": "구울 소환", "desc": "굶주린 구울 떼를 부른다", "cd": 9.0},
	"web": {"name": "거미줄", "desc": "맞으면 느려지는 거미줄을 세 갈래로 쏜다", "cd": 3.8, "cd_r": 3.2},
	"brood": {"name": "새끼 거미", "desc": "새끼들을 풀어 놓는다", "cd": 8.0},
	"poison": {"name": "독 웅덩이", "desc": "밟으면 느려지고 계속 다친다", "cd": 5.0},
	"frost_ring": {"name": "서리 고리", "desc": "사방으로 얼음 구슬을 퍼뜨린다", "cd": 3.0},
	"blizzard": {"name": "눈보라", "desc": "예고 원이 터지면 크게 느려진다", "cd": 6.0},
	"vortex": {"name": "서리 소용돌이", "desc": "얼음 구슬을 쉬지 않고 흩뿌리며 해골을 부른다", "cd": 0.25},
	"fire_ring": {"name": "화염 고리", "desc": "사방으로 불덩이를 뿜는다", "cd": 3.4},
	"meteor": {"name": "운석 낙하", "desc": "주위 여섯 곳에 차례로 운석이 떨어진다", "cd": 6.5},
	"hellfire": {"name": "지옥불", "desc": "회전하는 불덩이 고리", "cd": 2.8, "cd_r": 2.0},
	"aim3": {"name": "조준 사격", "desc": "세 갈래 화염탄을 노려 쏜다", "cd": 2.2, "cd_r": 0.9},
	"doom": {"name": "종말", "desc": "운석을 떨어뜨리고 임프 군단을 부른다", "cd": 7.0},
	"cage": {"name": "우리", "desc": "주위를 원으로 둘러싼다. 비어 있는 한 곳으로 빠져나가야 한다", "cd": 8.0},
	"spiral": {"name": "나선 탄막", "desc": "몸을 돌리며 탄을 소용돌이처럼 뿜는다", "cd": 9.0},
	"chase": {"name": "추적 낙하", "desc": "서 있던 자리에 원이 다섯 번 따라 떨어진다", "cd": 8.0},
}
## 1장 기본 조합 (보스 0~5). 마지막 기술은 분노 때만.
const BOSS_KITS: Array = [
	["summon_skel", "bone_fan", "bone_jail"],
	["dash", "slam", "summon_ghoul"],
	["web", "brood", "poison"],
	["frost_ring", "blizzard", "vortex"],
	["fire_ring", "meteor", "dash"],
	["hellfire", "aim3", "doom"],
]
## 스테이지 변이: 몬스터 이동속도(spd), 무리 크기(rate), 정예 빈도(elite), 보스 기술 쿨타임(bcd)
const STAGE_MODS := {
	"swift": {"name": "질주", "desc": "몬스터 이동속도 +15%", "spd": 1.15},
	"horde": {"name": "대군", "desc": "몬스터 수 +25%", "rate": 1.25},
	"elite": {"name": "정예 군단", "desc": "정예가 두 배로 자주 나온다", "elite": 2.0},
	"frenzy": {"name": "광란", "desc": "보스 기술 쿨타임 -20%", "bcd": 0.8},
	"storm": {"name": "폭풍", "desc": "몬스터 이동속도 +10%, 몬스터 수 +15%", "spd": 1.1, "rate": 1.15},
	"titan": {"name": "거인의 땅", "desc": "정예가 더 자주 나오고 보스 기술 쿨타임 -10%", "elite": 1.6, "bcd": 0.9},
}


static func boss_kit(stage: int) -> Array:
	var st: Dictionary = STAGES[clampi(stage, 1, STAGES.size()) - 1]
	return st["bkit"] if st.has("bkit") else BOSS_KITS[int(st["boss"])]


## 스테이지 변이 값 곱 (없으면 1)
static func stage_mod(stage: int, key: String) -> float:
	var st: Dictionary = STAGES[clampi(stage, 1, STAGES.size()) - 1]
	var v := 1.0
	for m in st.get("mods", []):
		v *= float(STAGE_MODS[m].get(key, 1.0))
	return v


## 스테이지 선택 화면의 보스 기술 설명
static func boss_skill_text(stage: int) -> String:
	var tr_ := TranslationServer
	var kit := boss_kit(stage)
	var out: Array[String] = []
	for j in kit.size():
		var d: Dictionary = BOSS_SKILL_DEFS[kit[j]]
		var pre: String = tr_.translate("(분노) ") if j == kit.size() - 1 else ""
		out.append("%s%s: %s" % [pre, tr_.translate(d["name"]), tr_.translate(d["desc"])])
	return "\n".join(out)


static func mods_text(stage: int) -> String:
	var tr_ := TranslationServer
	var st: Dictionary = STAGES[clampi(stage, 1, STAGES.size()) - 1]
	var out: Array[String] = []
	var ct: Dictionary = CHAPTER_TRAITS[clampi(int(st["chapter"]), 1, CHAPTER_TRAITS.size()) - 1]
	if String(ct["name"]) != "":
		out.append("%s(%s)" % [tr_.translate(ct["name"]), tr_.translate(ct["desc"])])
	for m in st.get("mods", []):
		out.append("%s(%s)" % [tr_.translate(STAGE_MODS[m]["name"]), tr_.translate(STAGE_MODS[m]["desc"])])
	return ", ".join(out)

## 처치 목표를 못 채워도 boss_t + BOSS_LATE초가 지나면 보스가 나온다
const BOSS_LATE := 150.0
## 스테이지별 보스 실제 체력. 예전엔 보스 기본 체력 × 스테이지 배율이라 1→2스테이지가 10배, 6스테이지 84만, 7스테이지 2만(급락), 12스테이지 286만으로 들쭉날쭉했다.
const BOSS_HP: Array[float] = [9000.0, 30000.0, 70000.0, 125000.0, 220000.0, 360000.0, 300000.0, 420000.0, 560000.0, 720000.0, 900000.0, 1100000.0,
	1560000.0, 1690000.0, 1885000.0, 2080000.0, 2275000.0, 2470000.0, 2600000.0, 2795000.0, 2990000.0, 3250000.0, 3510000.0, 3900000.0,
	3950000.0, 4050000.0, 4150000.0, 4250000.0, 4400000.0, 4600000.0, 4700000.0, 4850000.0, 5000000.0, 5150000.0, 5350000.0, 5700000.0]


## 아틀라스 애니메이션 접두어 (docs/atlas). 몬스터는 _move, 보스는 _walk
static func move_anim(id: String) -> String:
	return id + ("_walk" if id.begins_with("boss_") else "_move")
static func die_anim(id: String, is_elite: bool) -> String:
	return id + ("_elite_die" if is_elite else "_die")
## 처치 이펙트 (docs/atlas/13_fx_death.md 2장)
const DEATH_FX := {
	"mon_goblin": "fx_death_flesh", "mon_skeleton": "fx_death_bone", "mon_bat": "fx_death_smoke",
	"mon_zombie": "fx_death_soul", "mon_imp": "fx_death_fire",
	"mon_ghoul": "fx_death_flesh", "mon_wolf": "fx_death_flesh", "mon_skeleton_archer": "fx_death_bone",
	"mon_fishman": "fx_death_flesh", "mon_succubus": "fx_death_fire", "mon_necromancer": "fx_death_soul",
	"mon_wraith": "fx_death_soul", "mon_bone_guard": "fx_death_bone", "mon_maggot": "fx_death_flesh", "mon_pig_butcher": "fx_death_flesh",
	"mon_toad": "fx_death_flesh", "mon_spider": "fx_death_smoke", "mon_ice_wisp": "fx_death_smoke", "mon_yeti": "fx_death_flesh",
	"mon_salamander": "fx_death_fire", "mon_magma_slime": "fx_death_fire", "mon_hellhound": "fx_death_fire", "mon_demon_mage": "fx_death_soul",
	"mid_gravekeeper": "fx_death_bone", "mid_flesh_golem": "fx_death_flesh", "mid_bog_witch": "fx_death_soul",
	"mid_frost_knight": "fx_death_smoke", "mid_lava_drake": "fx_death_fire", "mid_hell_knight": "fx_death_fire",
}
static func is_boss(t: int) -> bool:
	return t >= BOSS_FIRST and t < MON_NEW_FIRST


# ---------- 무기 ----------
const WEAPON_MAX := 8
## weapons.gd가 처리하는 기본 무기. 레벨업 카드에는 직업 무기(CLASS_WEAPONS)만 나온다:
## 검격은 전사, 관통 화살은 엘프 무기이고, 연쇄 번개는 어느 직업에도 나오지 않는다(--no-class 비교와 --stress용).
## 회전 검(orbit)은 판 안에서 줍는 유물(RELICS)이다.
const WEAPON_IDS: Array[String] = ["slash", "arrow", "lightning"]
const WEAPONS := {
	"slash": {"name": "광휘의 검격", "kind": "근접", "icon": "icon_slash", "desc": "바라보는 방향으로 넓게 베어 적을 날려버린다."},
	"orbit": {"name": "회전 검", "kind": "근접", "icon": "icon_orbit_blade", "desc": "몸 주위를 도는 검이 닿는 적을 갈아버린다."},
	"arrow": {"name": "관통 화살", "kind": "원거리", "icon": "icon_arrow", "desc": "가까운 적에게 자동으로 쏘고 여러 적을 꿰뚫는다."},
	"lightning": {"name": "연쇄 번개", "kind": "원거리", "icon": "icon_lightning", "desc": "적 사이를 튀며 연쇄로 감전시킨다."},
	# 직업 전용 무기 (해당 직업일 때만 레벨업 카드에 나온다). color: 임시 아이콘 색
	"axe": {"name": "투척 도끼", "kind": "근접", "icon": "proj_orbit_blade", "color": Color(1.0, 0.75, 0.5), "desc": "포물선으로 날아가 닿는 적을 모두 벤다."},
	"fissure": {"name": "대지 가르기", "kind": "근접", "icon": "fx_ground_crack_2", "color": Color(1.0, 0.7, 0.4), "desc": "가까운 적 쪽으로 땅을 내리쳐 일직선으로 갈라 버린다."},
	"shield": {"name": "방패 돌진", "kind": "근접", "icon": "fx_guard_0", "color": Color(0.7, 0.85, 1.0), "desc": "이동 방향으로 돌진해 적을 밀쳐내며 잠깐 무적이 된다."},
	"fireball": {"name": "화염구", "kind": "원거리", "icon": "es_fireball_0", "desc": "맞으면 폭발하고 바닥에 불길을 남긴다."},
	"frost": {"name": "서리 고리", "kind": "원거리", "icon": "fx_hit_ring_1", "color": Color(0.55, 0.85, 1.0), "desc": "주변을 얼려 적을 느리게 만든다."},
	"trap": {"name": "가시 덫", "kind": "원거리", "icon": "fx_summon_rune_0", "color": Color(0.55, 1.0, 0.55), "desc": "발밑에 덫을 깔아 밟은 적을 묶고 터뜨린다."},
	"wolf": {"name": "늑대 소환", "kind": "근접", "icon": "mon_wolf_move_0", "color": Color(0.8, 1.0, 0.85), "desc": "늑대가 적을 쫓아가 물어뜯는다."},
	"orb": {"name": "원소 구", "kind": "원거리", "icon": "fx_puff", "color": Color(0.7, 0.6, 1.0), "desc": "불, 얼음, 번개 구를 번갈아 쏜다. 다른 원소로 연달아 맞히면 반응이 터진다."},
	"hammer": {"name": "신성 망치", "kind": "근접", "icon": "proj_orbit_blade", "color": Color(1.0, 0.9, 0.5), "desc": "던지면 적을 때리고 다시 돌아오며 한 번 더 때린다."},
	"aura": {"name": "심판의 오라", "kind": "근접", "icon": "fx_hit_ring_1", "color": Color(1.0, 0.86, 0.4), "desc": "주위의 적을 태우고, 맞힌 만큼 체력을 회복한다."},
	"sanctuary": {"name": "축복의 빛", "kind": "원거리", "icon": "fx_summon_rune_0", "color": Color(1.0, 0.9, 0.5), "desc": "발밑에 성역을 깔아 적을 느리게 하고 받는 피해를 줄인다."},
	"bonespear": {"name": "뼈 창", "kind": "원거리", "icon": "es_bone_0", "color": Color(0.8, 1.0, 0.8), "desc": "직선으로 날아가며 여러 적을 꿰뚫는다."},
	"skeleton": {"name": "시체 일으키기", "kind": "근접", "icon": "mon_skeleton_move_0", "color": Color(0.6, 1.0, 0.6), "desc": "쿨타임마다 가까운 시체를 해골 병사로 일으켜 함께 싸운다. 시체가 없으면 땅에서 불러낸다."},
	"corpse": {"name": "시체 폭발", "kind": "원거리", "icon": "fx_death_bone_0", "color": Color(0.6, 1.0, 0.6), "desc": "주변 시체를 터뜨려 큰 범위 피해를 준다."},
}
## 진화: 무기 Lv8 + 해당 종류 장비(kind)를 착용하거나, 지정 패시브(passive)를 가지면 진화한다.
const EVO := {
	"slash": {"kind": "gloves", "name": "참수의 대검", "desc": "양쪽을 동시에 가르는 거대한 검기"},
	"orbit": {"kind": "armor", "name": "칼날 폭풍", "desc": "불꽃이 붙은 큰 검 8개가 회전한다"},
	"arrow": {"kind": "boots", "name": "폭풍 화살비", "desc": "불타는 화살 7발이 모든 적을 꿰뚫는다"},
	"lightning": {"kind": "ring", "name": "뇌신의 심판", "desc": "굵은 번개 3줄기가 연쇄로 내리친다"},
	"fissure": {"passive": "vitality", "name": "대지 분열", "desc": "세 갈래로 더 길게 갈라지고 끝에서 땅이 터진다"},
	"axe": {"passive": "might", "name": "회전 전투도끼", "desc": "사방으로 거대한 도끼 6개를 던진다"},
	"fireball": {"passive": "area", "name": "지옥불", "desc": "화염구 6개, 넓고 오래 타는 불길"},
	"trap": {"passive": "crit", "name": "독가시 덫밭", "desc": "덫이 사라지지 않고 주변을 계속 찌르며 묶는다"},
	"orb": {"passive": "swift", "name": "원소 폭풍", "desc": "한 번에 세 원소를 모두 쏘아 반응을 연달아 터뜨린다"},
	"hammer": {"passive": "vitality", "name": "천벌의 망치", "desc": "망치 3개, 돌아올 때 빛이 폭발한다"},
	"skeleton": {"passive": "might", "name": "해골 군주", "desc": "낫을 든 해골 군주를 일으킨다. 더 강하고 더 많다"}
}

# ---------- 유물 (판 안에서만) ----------
## 엘리트(RELIC_ELITE 확률)와 보스(항상)가 떨어뜨린다. 주우면 그 직업의 유물 하나가 Lv1로 생기거나, 가진 유물이 레벨업한다.
## 직업마다 움직이는 방식(mode)이 모두 다르다(relics.gd 머리말). 도는 것은 전사의 회전 검 하나뿐.
## n: Lv1 개수(2레벨마다 +1, 최대 +3), r: 회전 반지름 또는 사거리, cd: 발동 간격(초), dmg: Lv1 피해, size: 판정/폭발 반지름
const RELIC_MAX := 8
const RELIC_ELITE := 0.2
const RELICS := {
	# 전사: 몸으로 부딪치는 근접 (회전, 부메랑, 내려찍기)
	"blade": {"cls": "warrior", "mode": "orbit", "name": "회전 검", "desc": "몸 주위를 도는 검이 닿는 적을 벤다", "n": 2, "r": 82.0, "spd": 3.4, "dmg": 14.0, "size": 18.0, "color": Color(0.85, 0.9, 1.0)},
	"axe_ring": {"cls": "warrior", "mode": "boomerang", "name": "부메랑 도끼", "desc": "가까운 적에게 도끼를 던진다. 돌아오는 길에도 벤다", "n": 1, "r": 300.0, "cd": 2.2, "dmg": 20.0, "size": 24.0, "color": Color(1.0, 0.75, 0.5)},
	"flail": {"cls": "warrior", "mode": "smash", "name": "사슬 철퇴", "desc": "바라보는 쪽 땅을 철퇴로 내리찍어 기절시킨다", "n": 1, "r": 95.0, "cd": 3.0, "dmg": 44.0, "size": 70.0, "color": Color(0.7, 0.7, 0.8)},
	# 마법사: 멀리서 원소를 쏟는다 (포물선 폭발, 유도 결정, 떠도는 번개)
	"fire_orb": {"cls": "mage", "mode": "lob", "name": "화염 구슬", "desc": "멀리 있는 적에게 불덩이를 던져 터뜨린다 (불 원소)", "n": 1, "r": 340.0, "cd": 2.4, "dmg": 24.0, "size": 58.0, "color": Color(1.0, 0.5, 0.2)},
	"frost_shard": {"cls": "mage", "mode": "turret", "name": "서리 결정", "desc": "머리 위에 뜬 얼음 결정이 적을 따라가는 조각을 쏜다 (얼음 원소, 둔화)", "n": 2, "r": 320.0, "cd": 0.8, "dmg": 10.0, "size": 14.0, "color": Color(0.55, 0.85, 1.0)},
	"spark_orb": {"cls": "mage", "mode": "wander", "name": "번개 구체", "desc": "번개 구체가 적에게 흘러가며 주변을 계속 감전시킨다 (번개 원소)", "n": 1, "r": 300.0, "cd": 4.0, "dmg": 7.0, "size": 80.0, "color": Color(1.0, 0.92, 0.4)},
	# 엘프: 움직이며 사냥한다 (이동 흔적, 덫 씨앗, 매)
	"wind_leaf": {"cls": "elf", "mode": "trail", "name": "바람 잎날", "desc": "움직이는 동안 지나간 자리에 잎날이 남아 적을 벤다", "n": 1, "r": 0.0, "cd": 0.22, "dmg": 7.0, "size": 26.0, "color": Color(0.6, 1.0, 0.6)},
	"thorn_seed": {"cls": "elf", "mode": "seed", "name": "가시 씨앗", "desc": "적 발밑에 씨앗을 심는다. 잠시 뒤 가시가 터져 묶는다", "n": 2, "r": 280.0, "cd": 2.6, "dmg": 16.0, "size": 52.0, "color": Color(0.5, 0.9, 0.3)},
	"hawk_feather": {"cls": "elf", "mode": "hawk", "name": "사냥 매", "desc": "매가 가장 강한 적(보스, 정예)에게 내리꽂힌다. 30% 확률 두 배 피해", "n": 1, "r": 420.0, "cd": 3.0, "dmg": 48.0, "size": 20.0, "color": Color(0.85, 0.95, 1.0)},
	# 성전사: 지키고 심판한다 (하늘의 망치, 앞쪽 방패, 치유 파동)
	"light_hammer": {"cls": "paladin", "mode": "strike", "name": "심판의 망치", "desc": "적이 가장 많은 곳에 빛의 망치가 떨어진다", "n": 1, "r": 320.0, "cd": 3.4, "dmg": 40.0, "size": 72.0, "color": Color(1.0, 0.9, 0.5)},
	"holy_shield": {"cls": "paladin", "mode": "guard", "name": "수호의 방패", "desc": "앞쪽에 뜬 방패가 적 탄환을 막고 적을 밀쳐낸다. 방패마다 받는 피해 -3%", "n": 1, "r": 46.0, "dmg": 10.0, "size": 24.0, "color": Color(1.0, 0.95, 0.75)},
	"stigma_orb": {"cls": "paladin", "mode": "nova", "name": "성흔 구슬", "desc": "주기적으로 빛의 파동을 내 주변 적을 태우고 체력을 회복한다", "n": 1, "r": 0.0, "cd": 4.0, "dmg": 16.0, "size": 115.0, "color": Color(1.0, 0.85, 0.4)},
	# 네크로맨서: 죽음을 부린다 (쫓아가는 해골, 시체의 영혼, 땅속 뼈)
	"skull": {"cls": "necromancer", "mode": "seeker", "name": "굶주린 해골", "desc": "해골 머리가 스스로 적을 쫓아가 물어뜯고 생명을 조금 빼앗는다", "n": 1, "r": 0.0, "dmg": 22.0, "size": 20.0, "color": Color(0.85, 1.0, 0.85)},
	"soul_flame": {"cls": "necromancer", "mode": "soul", "name": "영혼 불꽃", "desc": "처치한 적에게서 영혼 불꽃이 일어나 다른 적에게 날아가 생명을 빨아들인다", "n": 1, "r": 0.0, "dmg": 14.0, "size": 16.0, "color": Color(0.5, 1.0, 0.6)},
	"bone_blade": {"cls": "necromancer", "mode": "spikes", "name": "뼈 가시", "desc": "적 발밑에서 뼈 가시가 솟아 꿰뚫고 느리게 한다", "n": 3, "r": 290.0, "cd": 2.0, "dmg": 15.0, "size": 34.0, "color": Color(0.95, 0.95, 0.85)},
}


static func relics_for(char_id: String) -> Array[String]:
	var out: Array[String] = []
	for k in RELICS:
		if RELICS[k]["cls"] == char_id:
			out.append(k)
	return out


# ---------- 패시브 ----------
const PASSIVE_IDS: Array[String] = ["might", "haste", "vitality", "magnet", "swift", "area", "crit", "time", "luck"]
const PASSIVES := {
	"might": {"name": "전사의 힘", "desc": "모든 공격력 +12%", "max": 5, "color": Color(1.0, 0.45, 0.3)},
	"haste": {"name": "신속의 장화", "desc": "이동속도 +8%", "max": 5, "color": Color(0.6, 0.9, 0.5)},
	"vitality": {"name": "생명의 심장", "desc": "최대 체력 +25, 체력 회복", "max": 5, "color": Color(1.0, 0.3, 0.4)},
	"magnet": {"name": "자석 반지", "desc": "자석 능력 +35%: 쿨타임마다 넓게 보석을 끌어온다", "max": 5, "color": Color(0.4, 0.7, 1.0)},
	"swift": {"name": "질풍의 장갑", "desc": "무기 쿨다운 -8%", "max": 5, "color": Color(1.0, 0.85, 0.3)},
	"area": {"name": "확장의 투구", "desc": "공격 범위 +10%", "max": 5, "color": Color(0.8, 0.6, 1.0)},
	"crit": {"name": "살육의 부적", "desc": "치명타 확률 +6%", "max": 5, "color": Color(1.0, 0.6, 0.2)},
	"time": {"name": "시간의 모래시계", "desc": "기술·궁극기 쿨타임 -8%", "max": 5, "color": Color(0.7, 0.8, 1.0)},
	"luck": {"name": "행운의 클로버", "desc": "행운 +12 (드롭, 골드, 무기 등급, 치명타)", "max": 5, "color": Color(0.4, 1.0, 0.5), "icon": "icon_luck", "tmp": "icon_gold"},
}
## 기술 가속 출처별 수치 (곱해진다): 모래시계 패시브 레벨마다, 투구 등급마다, 명상 강화 레벨마다
const SCDR_PASSIVE := 0.92
const SCDR_HELM := 0.03
const SCDR_SHOP := 0.04

# ---------- 장비 ----------
## 장비 칸 8개: 머리·몸·손·발·보조는 직업 전용, 반지 2개·목걸이는 모든 직업 공용 (Save.gear는 직업마다 따로)
const SLOTS: Array[String] = ["helm", "armor", "gloves", "boots", "offhand", "ring1", "ring2", "neck"]
const SLOT_KIND := {"helm": "helm", "armor": "armor", "gloves": "gloves", "boots": "boots", "offhand": "offhand", "ring1": "ring", "ring2": "ring", "neck": "neck"}
const KINDS: Array[String] = ["helm", "armor", "gloves", "boots", "offhand", "ring", "neck"]
const CLASS_KINDS: Array[String] = ["helm", "armor", "gloves", "boots", "offhand"]
const COMMON_KINDS: Array[String] = ["ring", "neck"]
const KIND_LABEL := {"helm": "투구", "armor": "갑옷", "gloves": "장갑", "boots": "장화", "offhand": "보조 장비", "ring": "반지", "neck": "목걸이"}
const ITEM_NAMES := {
	"helm": ["가죽 모자", "철 투구", "뿔 투구", "왕관", "용왕의 투구"],
	"armor": ["가죽 조끼", "사슬 갑옷", "판금 갑옷", "전설의 판금 갑옷", "신화의 갑주"],
	"gloves": ["천 장갑", "가죽 건틀릿", "강철 건틀릿", "황금 갈퀴 장갑", "파멸의 손아귀"],
	"boots": ["낡은 장화", "가죽 장화", "강철 정강이받이", "황금 날개 장화", "질풍신의 장화"],
	"ring": ["구리 반지", "은 반지", "금 반지", "화려한 금 반지", "태초의 반지"],
}
## 1 일반, 2 마법, 3 희귀, 4 전설, 5 신화. 신화는 대장간 합성으로만 만든다(상자에서는 4까지).
const TIER_NAMES: Array[String] = ["일반", "마법", "희귀", "전설", "신화"]
const TIER_COLORS: Array[Color] = [Color(0.78, 0.78, 0.78), Color(0.25, 0.63, 0.94), Color(0.97, 0.82, 0.25), Color(0.94, 0.54, 0.16), Color(1.0, 0.3, 0.5)]
const MAX_TIER := 5
## 대장간: 같은 장비(종류, 등급) FORGE_N개 -> 한 등급 위 1개
const FORGE_N := 3


## tier는 1~5
static func item_name(kind: String, tier: int) -> String:
	return ITEM_NAMES[kind][tier - 1]


## 장착 장비(슬롯 -> 등급)의 능력치 합계
static func gear_stats(gear: Dictionary, gu: Dictionary = {}, cls: String = "") -> Dictionary:
	var r := {"area": 0.0, "crit": 0.0, "hp": 0.0, "might": 0.0, "cdr": 1.0, "speed": 0.0, "magnet": 0.0, "scdr": 1.0, "luck": 0.0}
	# 희귀 장비 추가 능력치와 세트: 장비 능력치 키는 더하고, 특수 효과는 "sp"로 넘긴다(main._recalc가 무기 효과와 합친다)
	var sp := {}
	var core := {}
	var ub := unique_bonus(gu, cls)
	var aff: Dictionary = CLASS_AFFINITY.get(cls, {})
	for k in ub:
		if CORE_STATS.has(k) and k != "luck":
			core[k] = float(core.get(k, 0.0)) + float(ub[k])
		elif k == "scdr":
			r["scdr"] *= 1.0 - float(ub[k])
		elif GEAR_STAT_KEYS.has(k):
			r[k] += float(ub[k])
		else:
			sp[k] = ub[k]
	r["sp"] = sp
	r["core"] = core
	for slot in SLOTS:
		var t0 := int(gear.get(slot, 0))
		if t0 == 0:
			continue
		# 칸 효과에 직업 배율(아이템 빨)을 등급처럼 곱한다
		var t := float(t0) * float(aff.get("slot", {}).get(SLOT_KIND[slot], 1.0))
		match SLOT_KIND[slot]:
			"helm":
				r["area"] += 0.06 * t
				r["crit"] += 0.02 * t
				r["scdr"] *= 1.0 - SCDR_HELM * t
			"armor":
				r["hp"] += 20.0 * t
			"gloves":
				r["might"] += 0.05 * t
				r["cdr"] *= 1.0 - 0.04 * t
			"boots":
				r["speed"] += 0.06 * t
			"offhand":
				r["hp"] += 10.0 * t
				r["scdr"] *= 1.0 - 0.015 * t
			"neck":
				r["luck"] += 2.0 * t
				r["crit"] += 0.01 * t
			_:
				r["magnet"] += 0.15 * t
				r["crit"] += 0.03 * t
				r["luck"] += 3.0 * t
	r["luck"] *= float(aff.get("luck", 1.0))
	return r


static func gear_summary(gear: Dictionary, gu: Dictionary = {}, cls: String = "") -> String:
	var r := gear_stats(gear, gu, cls)
	var parts: Array[String] = []
	if r["hp"] > 0.0: parts.append(TranslationServer.translate("체력 +%d") % int(r["hp"]))
	if r["might"] > 0.0: parts.append(TranslationServer.translate("공격력 +%d%%") % roundi(r["might"] * 100.0))
	if r["cdr"] < 1.0: parts.append(TranslationServer.translate("쿨다운 -%d%%") % roundi((1.0 - r["cdr"]) * 100.0))
	if r["scdr"] < 1.0: parts.append(TranslationServer.translate("기술 쿨타임 -%d%%") % roundi((1.0 - r["scdr"]) * 100.0))
	if r["area"] > 0.0: parts.append(TranslationServer.translate("범위 +%d%%") % roundi(r["area"] * 100.0))
	if r["crit"] > 0.0: parts.append(TranslationServer.translate("치명타 +%d%%") % roundi(r["crit"] * 100.0))
	if r["speed"] > 0.0: parts.append(TranslationServer.translate("이동속도 +%d%%") % roundi(r["speed"] * 100.0))
	if r["magnet"] > 0.0: parts.append(TranslationServer.translate("자석 +%d%%") % roundi(r["magnet"] * 100.0))
	if r["luck"] > 0.0: parts.append(TranslationServer.translate("행운 +%d") % int(r["luck"]))
	for k in r["sp"]:
		parts.append(_sp_text(k, float(r["sp"][k])) if WEAPON_SP.has(k) else k)
	return "장착 효과: " + (", ".join(parts) if not parts.is_empty() else "없음")


static func equip_effect(kind: String, tier: int) -> String:
	match kind:
		"helm": return TranslationServer.translate("공격 범위 +%d%%, 치명타 +%d%%, 기술 쿨타임 -%d%%") % [6 * tier, 2 * tier, roundi(SCDR_HELM * 100.0) * tier]
		"armor": return TranslationServer.translate("최대 체력 +%d") % (20 * tier)
		"gloves": return TranslationServer.translate("공격력 +%d%%, 쿨다운 -%d%%") % [5 * tier, 4 * tier]
		"boots": return TranslationServer.translate("이동속도 +%d%%") % (6 * tier)
		"offhand": return TranslationServer.translate("최대 체력 +%d, 기술 쿨타임 -%.1f%%") % [10 * tier, 1.5 * tier]
		"neck": return TranslationServer.translate("행운 +%d, 치명타 +%d%%") % [2 * tier, tier]
		_: return TranslationServer.translate("자석 +%d%%, 치명타 +%d%%, 행운 +%d") % [15 * tier, 3 * tier, 3 * tier]


# ---------- 직업 무기 아이템 (영구 가방 + 장착) ----------
## 등급 1~6: 하, 중, 상, 레어, 유니크, 전설. 전설은 대장간 합성과 상점에서만 얻는다(드롭 안 됨).
## 직업마다 자기 무기만 낀다(Save.wequip[직업]). 처음에는 하 등급 기본 무기(STARTER_WEAPON)를 낀다.
## 직업마다 종류 8개: 원래 4개 × 등급 5개 + 전설 2개, 추가 4개 × 등급 5개(이름은 등급 접두어 WGRADE_PRE + 종류 이름) = 42개. type: 무기 종류(WTYPES, 종류 특성)
## atk: 공격력 +%, spd: 공격 속도 +%(무기 쿨다운 감소), buff: 능력치와 특수 효과(종류 특성과 더해진다)
##   능력치: crit(치명타 확률), area(범위), hp(최대 체력), speed(이동속도), magnet(자석 능력), scdr(기술 쿨타임 감소), regen(초당 회복)
##   특수 효과(★, WEAPON_SP): crit_dmg, elite, kb, execute, burn, chain, stun, frost, crit_heal, rage, kill_heal,
##   kill_burst, kill_scd, xp, gold, dodge, thorns, shield(초)
const WGRADE_NAMES: Array[String] = ["하", "중", "상", "레어", "유니크", "전설"]
const WGRADE_COLORS: Array[Color] = [Color(0.62, 0.62, 0.62), Color(0.92, 0.92, 0.92), Color(0.45, 0.9, 0.45), Color(0.35, 0.62, 1.0), Color(0.97, 0.78, 0.25), Color(1.0, 0.42, 0.2)]
const WGRADE_MAX := 6
## 추가 종류 무기 이름 앞에 붙는 등급 말 (gpre 1~5)
const WGRADE_PRE: Array[String] = ["낡은", "튼튼한", "정예", "명장의", "영웅의"]
## 상점 가격 (등급별)
## 2026-12-09 골드 경제 조정으로 1.5배
const WGRADE_PRICE: Array[int] = [90, 270, 680, 1650, 4200, 10500]
const WEAPON_ITEMS: Array[Dictionary] = [
	# 전사
	{"id": "w_war_1a", "cls": "warrior", "type": "sword", "g": 1, "name": "녹슨 장검", "atk": 4, "spd": 0, "buff": {}},
	{"id": "w_war_1b", "cls": "warrior", "type": "axe", "g": 1, "name": "낡은 손도끼", "atk": 6, "spd": -2, "buff": {}},
	{"id": "w_war_1c", "cls": "warrior", "type": "spear", "g": 1, "name": "훈련용 창", "atk": 4, "spd": 1, "buff": {}},
	{"id": "w_war_1d", "cls": "warrior", "type": "greatsword", "g": 1, "name": "무딘 대검", "atk": 7, "spd": -6, "buff": {}},
	{"id": "w_war_2a", "cls": "warrior", "type": "sword", "g": 2, "name": "병사의 브로드소드", "atk": 9, "spd": 3, "buff": {}},
	{"id": "w_war_2b", "cls": "warrior", "type": "axe", "g": 2, "name": "벌목꾼의 도끼", "atk": 12, "spd": 0, "buff": {"hp": 10}},
	{"id": "w_war_2c", "cls": "warrior", "type": "spear", "g": 2, "name": "경비병의 창", "atk": 9, "spd": 2, "buff": {"area": 0.03}},
	{"id": "w_war_2d", "cls": "warrior", "type": "greatsword", "g": 2, "name": "용병의 양손검", "atk": 14, "spd": -6, "buff": {"hp": 10}},
	{"id": "w_war_3a", "cls": "warrior", "type": "sword", "g": 3, "name": "기사의 바스타드 소드", "atk": 17, "spd": 6, "buff": {"crit": 0.03, "rage": 0.15}},
	{"id": "w_war_3b", "cls": "warrior", "type": "axe", "g": 3, "name": "피울음 도끼", "atk": 21, "spd": 3, "buff": {"hp": 20, "kill_heal": 0.3}},
	{"id": "w_war_3c", "cls": "warrior", "type": "spear", "g": 3, "name": "근위대 미늘창", "atk": 18, "spd": 4, "buff": {"stun": 0.05}},
	{"id": "w_war_3d", "cls": "warrior", "type": "greatsword", "g": 3, "name": "처형인의 대검", "atk": 23, "spd": -5, "buff": {"execute": 0.05}},
	{"id": "w_war_4a", "cls": "warrior", "type": "greatsword", "g": 4, "name": "선조의 대검", "atk": 27, "spd": 2, "buff": {"area": 0.08, "crit": 0.04, "crit_dmg": 0.3}},
	{"id": "w_war_4b", "cls": "warrior", "type": "axe", "g": 4, "name": "파멸인도자", "atk": 31, "spd": 6, "buff": {"hp": 30, "kill_heal": 0.5}},
	{"id": "w_war_4c", "cls": "warrior", "type": "spear", "g": 4, "name": "천둥 창", "atk": 28, "spd": 8, "buff": {"area": 0.06, "chain": 0.08}},
	{"id": "w_war_4d", "cls": "warrior", "type": "sword", "g": 4, "name": "그림자 송곳니", "atk": 26, "spd": 12, "buff": {"crit": 0.05, "crit_heal": 0.4}},
	{"id": "w_war_5a", "cls": "warrior", "type": "sword", "g": 5, "name": "서리울음", "atk": 38, "spd": 12, "buff": {"crit": 0.06, "frost": 0.15}},
	{"id": "w_war_5b", "cls": "warrior", "type": "axe", "g": 5, "name": "재의 인도자", "atk": 42, "spd": 10, "buff": {"area": 0.12, "hp": 30, "kill_burst": 0.1}},
	{"id": "w_war_5c", "cls": "warrior", "type": "spear", "g": 5, "name": "용사냥꾼의 창", "atk": 40, "spd": 10, "buff": {"area": 0.1, "elite": 0.25}},
	{"id": "w_war_5d", "cls": "warrior", "type": "greatsword", "g": 5, "name": "거인살해자", "atk": 46, "spd": 0, "buff": {"hp": 40, "execute": 0.05, "rage": 0.2}},
	{"id": "w_war_6", "cls": "warrior", "type": "greatsword", "g": 6, "name": "파멸망치", "atk": 55, "spd": 16, "buff": {"luck": 15, "area": 0.15, "hp": 50, "crit": 0.06, "kill_burst": 0.1, "rage": 0.2}},
	{"id": "w_war_6b", "cls": "warrior", "type": "spear", "g": 6, "name": "영겁의 창", "atk": 55, "spd": 18, "buff": {"luck": 15, "area": 0.2, "crit": 0.05, "chain": 0.12, "elite": 0.2}},
	# warrior 추가 종류 (2026-12-09, 이름은 등급 접두어 + 종류 이름)
	{"id": "w_war_1e", "cls": "warrior", "type": "katana", "g": 1, "gpre": 1, "name": "태도", "atk": 5, "spd": 6, "buff": {}},
	{"id": "w_war_2e", "cls": "warrior", "type": "katana", "g": 2, "gpre": 2, "name": "태도", "atk": 11, "spd": 8, "buff": {"crit": 0.027}},
	{"id": "w_war_3e", "cls": "warrior", "type": "katana", "g": 3, "gpre": 3, "name": "태도", "atk": 20, "spd": 10, "buff": {"crit": 0.036, "crit_dmg": 0.21}},
	{"id": "w_war_4e", "cls": "warrior", "type": "katana", "g": 4, "gpre": 4, "name": "태도", "atk": 29, "spd": 13, "buff": {"crit": 0.048, "crit_dmg": 0.28, "speed": 0.048}},
	{"id": "w_war_5e", "cls": "warrior", "type": "katana", "g": 5, "gpre": 5, "name": "태도", "atk": 40, "spd": 17, "buff": {"crit": 0.06, "crit_dmg": 0.35, "speed": 0.06}},
	{"id": "w_war_1f", "cls": "warrior", "type": "flail", "g": 1, "gpre": 1, "name": "도리깨", "atk": 7, "spd": -3, "buff": {}},
	{"id": "w_war_2f", "cls": "warrior", "type": "flail", "g": 2, "gpre": 2, "name": "도리깨", "atk": 13, "spd": -1, "buff": {"stun": 0.036}},
	{"id": "w_war_3f", "cls": "warrior", "type": "flail", "g": 3, "gpre": 3, "name": "도리깨", "atk": 24, "spd": 1, "buff": {"stun": 0.048, "area": 0.06}},
	{"id": "w_war_4f", "cls": "warrior", "type": "flail", "g": 4, "gpre": 4, "name": "도리깨", "atk": 33, "spd": 4, "buff": {"stun": 0.064, "area": 0.08, "hp": 24}},
	{"id": "w_war_5f", "cls": "warrior", "type": "flail", "g": 5, "gpre": 5, "name": "도리깨", "atk": 46, "spd": 8, "buff": {"stun": 0.08, "area": 0.1, "hp": 30}},
	{"id": "w_war_1g", "cls": "warrior", "type": "halberd", "g": 1, "gpre": 1, "name": "미늘도끼", "atk": 8, "spd": -4, "buff": {}},
	{"id": "w_war_2g", "cls": "warrior", "type": "halberd", "g": 2, "gpre": 2, "name": "미늘도끼", "atk": 14, "spd": -2, "buff": {"elite": 0.113}},
	{"id": "w_war_3g", "cls": "warrior", "type": "halberd", "g": 3, "gpre": 3, "name": "미늘도끼", "atk": 26, "spd": 0, "buff": {"elite": 0.15, "kb": 0.3}},
	{"id": "w_war_4g", "cls": "warrior", "type": "halberd", "g": 4, "gpre": 4, "name": "미늘도끼", "atk": 35, "spd": 3, "buff": {"elite": 0.2, "kb": 0.4, "area": 0.064}},
	{"id": "w_war_5g", "cls": "warrior", "type": "halberd", "g": 5, "gpre": 5, "name": "미늘도끼", "atk": 49, "spd": 7, "buff": {"elite": 0.25, "kb": 0.5, "area": 0.08}},
	{"id": "w_war_1h", "cls": "warrior", "type": "gauntlet", "g": 1, "gpre": 1, "name": "건틀릿", "atk": 4, "spd": 10, "buff": {}},
	{"id": "w_war_2h", "cls": "warrior", "type": "gauntlet", "g": 2, "gpre": 2, "name": "건틀릿", "atk": 10, "spd": 12, "buff": {"res_gain": 0.09}},
	{"id": "w_war_3h", "cls": "warrior", "type": "gauntlet", "g": 3, "gpre": 3, "name": "건틀릿", "atk": 18, "spd": 14, "buff": {"res_gain": 0.12, "dodge": 0.036}},
	{"id": "w_war_4h", "cls": "warrior", "type": "gauntlet", "g": 4, "gpre": 4, "name": "건틀릿", "atk": 27, "spd": 17, "buff": {"res_gain": 0.16, "dodge": 0.048, "hp": 24}},
	{"id": "w_war_5h", "cls": "warrior", "type": "gauntlet", "g": 5, "gpre": 5, "name": "건틀릿", "atk": 37, "spd": 21, "buff": {"res_gain": 0.2, "dodge": 0.06, "hp": 30}},
	# 마법사
	{"id": "w_mag_1a", "cls": "mage", "type": "staff", "g": 1, "name": "떡갈나무 지팡이", "atk": 4, "spd": 0, "buff": {}},
	{"id": "w_mag_1b", "cls": "mage", "type": "wand", "g": 1, "name": "견습생의 완드", "atk": 3, "spd": 3, "buff": {}},
	{"id": "w_mag_1c", "cls": "mage", "type": "orb", "g": 1, "name": "금 간 수정 구슬", "atk": 3, "spd": 2, "buff": {}},
	{"id": "w_mag_1d", "cls": "mage", "type": "tome", "g": 1, "name": "낡은 주문서", "atk": 4, "spd": 1, "buff": {}},
	{"id": "w_mag_2a", "cls": "mage", "type": "staff", "g": 2, "name": "마력 깃든 지팡이", "atk": 10, "spd": 2, "buff": {"area": 0.04}},
	{"id": "w_mag_2b", "cls": "mage", "type": "orb", "g": 2, "name": "수정 구슬", "atk": 8, "spd": 4, "buff": {"scdr": 0.04}},
	{"id": "w_mag_2c", "cls": "mage", "type": "wand", "g": 2, "name": "불씨 완드", "atk": 9, "spd": 5, "buff": {}},
	{"id": "w_mag_2d", "cls": "mage", "type": "tome", "g": 2, "name": "견습 마법사의 마도서", "atk": 9, "spd": 2, "buff": {"magnet": 0.1}},
	{"id": "w_mag_3a", "cls": "mage", "type": "staff", "g": 3, "name": "대마법사의 지팡이", "atk": 18, "spd": 5, "buff": {"area": 0.08, "kill_burst": 0.05}},
	{"id": "w_mag_3b", "cls": "mage", "type": "wand", "g": 3, "name": "서리불꽃 완드", "atk": 16, "spd": 8, "buff": {"scdr": 0.06, "frost": 0.1}},
	{"id": "w_mag_3c", "cls": "mage", "type": "orb", "g": 3, "name": "예언자의 구슬", "atk": 16, "spd": 5, "buff": {"scdr": 0.04, "xp": 0.1}},
	{"id": "w_mag_3d", "cls": "mage", "type": "tome", "g": 3, "name": "불꽃의 서", "atk": 17, "spd": 4, "buff": {"burn": 0.08}},
	{"id": "w_mag_4a", "cls": "mage", "type": "staff", "g": 4, "name": "메디안의 지팡이", "atk": 28, "spd": 8, "buff": {"area": 0.1, "scdr": 0.06, "chain": 0.06}},
	{"id": "w_mag_4b", "cls": "mage", "type": "orb", "g": 4, "name": "살가르의 눈", "atk": 30, "spd": 6, "buff": {"crit": 0.05, "frost": 0.15}},
	{"id": "w_mag_4c", "cls": "mage", "type": "wand", "g": 4, "name": "폭풍술사의 완드", "atk": 27, "spd": 12, "buff": {"chain": 0.1}},
	{"id": "w_mag_4d", "cls": "mage", "type": "tome", "g": 4, "name": "금지된 마도서", "atk": 29, "spd": 6, "buff": {"kill_scd": 0.03, "rage": 0.15}},
	{"id": "w_mag_5a", "cls": "mage", "type": "staff", "g": 5, "name": "아티에른", "atk": 40, "spd": 12, "buff": {"area": 0.15, "scdr": 0.08, "kill_burst": 0.1}},
	{"id": "w_mag_5b", "cls": "mage", "type": "orb", "g": 5, "name": "오큘라", "atk": 36, "spd": 14, "buff": {"scdr": 0.12, "magnet": 0.2, "gold": 0.5}},
	{"id": "w_mag_5c", "cls": "mage", "type": "wand", "g": 5, "name": "유성의 완드", "atk": 38, "spd": 16, "buff": {"crit": 0.05, "burn": 0.12}},
	{"id": "w_mag_5d", "cls": "mage", "type": "tome", "g": 5, "name": "솔로몬의 열쇠", "atk": 40, "spd": 8, "buff": {"xp": 0.15, "kill_scd": 0.05}},
	{"id": "w_mag_6", "cls": "mage", "type": "staff", "g": 6, "name": "아크몬의 홀", "atk": 55, "spd": 16, "buff": {"luck": 15, "area": 0.2, "scdr": 0.12, "kill_burst": 0.1, "chain": 0.08}},
	{"id": "w_mag_6b", "cls": "mage", "type": "tome", "g": 6, "name": "영원의 서", "atk": 55, "spd": 14, "buff": {"luck": 15, "scdr": 0.1, "xp": 0.2, "kill_scd": 0.06, "burn": 0.1}},
	# mage 추가 종류 (2026-12-09, 이름은 등급 접두어 + 종류 이름)
	{"id": "w_mag_1e", "cls": "mage", "type": "rod", "g": 1, "gpre": 1, "name": "뇌전봉", "atk": 5, "spd": 4, "buff": {}},
	{"id": "w_mag_2e", "cls": "mage", "type": "rod", "g": 2, "gpre": 2, "name": "뇌전봉", "atk": 11, "spd": 6, "buff": {"chain": 0.045}},
	{"id": "w_mag_3e", "cls": "mage", "type": "rod", "g": 3, "gpre": 3, "name": "뇌전봉", "atk": 20, "spd": 8, "buff": {"chain": 0.06, "crit": 0.024}},
	{"id": "w_mag_4e", "cls": "mage", "type": "rod", "g": 4, "gpre": 4, "name": "뇌전봉", "atk": 29, "spd": 11, "buff": {"chain": 0.08, "crit": 0.032, "scdr": 0.048}},
	{"id": "w_mag_5e", "cls": "mage", "type": "rod", "g": 5, "gpre": 5, "name": "뇌전봉", "atk": 40, "spd": 15, "buff": {"chain": 0.1, "crit": 0.04, "scdr": 0.06}},
	{"id": "w_mag_1f", "cls": "mage", "type": "crystal", "g": 1, "gpre": 1, "name": "얼음 수정", "atk": 4, "spd": 2, "buff": {}},
	{"id": "w_mag_2f", "cls": "mage", "type": "crystal", "g": 2, "gpre": 2, "name": "얼음 수정", "atk": 10, "spd": 4, "buff": {"frost": 0.045}},
	{"id": "w_mag_3f", "cls": "mage", "type": "crystal", "g": 3, "gpre": 3, "name": "얼음 수정", "atk": 18, "spd": 6, "buff": {"frost": 0.06, "area": 0.048}},
	{"id": "w_mag_4f", "cls": "mage", "type": "crystal", "g": 4, "gpre": 4, "name": "얼음 수정", "atk": 27, "spd": 9, "buff": {"frost": 0.08, "area": 0.064, "hp": 20}},
	{"id": "w_mag_5f", "cls": "mage", "type": "crystal", "g": 5, "gpre": 5, "name": "얼음 수정", "atk": 37, "spd": 13, "buff": {"frost": 0.1, "area": 0.08, "hp": 25}},
	{"id": "w_mag_1g", "cls": "mage", "type": "lantern", "g": 1, "gpre": 1, "name": "불꽃 등불", "atk": 6, "spd": 0, "buff": {}},
	{"id": "w_mag_2g", "cls": "mage", "type": "lantern", "g": 2, "gpre": 2, "name": "불꽃 등불", "atk": 12, "spd": 2, "buff": {"burn": 0.036}},
	{"id": "w_mag_3g", "cls": "mage", "type": "lantern", "g": 3, "gpre": 3, "name": "불꽃 등불", "atk": 22, "spd": 4, "buff": {"burn": 0.048, "regen": 0.24}},
	{"id": "w_mag_4g", "cls": "mage", "type": "lantern", "g": 4, "gpre": 4, "name": "불꽃 등불", "atk": 31, "spd": 7, "buff": {"burn": 0.064, "regen": 0.32, "area": 0.048}},
	{"id": "w_mag_5g", "cls": "mage", "type": "lantern", "g": 5, "gpre": 5, "name": "불꽃 등불", "atk": 43, "spd": 11, "buff": {"burn": 0.08, "regen": 0.4, "area": 0.06}},
	{"id": "w_mag_1h", "cls": "mage", "type": "scroll", "g": 1, "gpre": 1, "name": "마법 두루마리", "atk": 7, "spd": -2, "buff": {}},
	{"id": "w_mag_2h", "cls": "mage", "type": "scroll", "g": 2, "gpre": 2, "name": "마법 두루마리", "atk": 13, "spd": 0, "buff": {"scdr": 0.036}},
	{"id": "w_mag_3h", "cls": "mage", "type": "scroll", "g": 3, "gpre": 3, "name": "마법 두루마리", "atk": 24, "spd": 2, "buff": {"scdr": 0.048, "xp": 0.072}},
	{"id": "w_mag_4h", "cls": "mage", "type": "scroll", "g": 4, "gpre": 4, "name": "마법 두루마리", "atk": 33, "spd": 5, "buff": {"scdr": 0.064, "xp": 0.096, "elite": 0.12}},
	{"id": "w_mag_5h", "cls": "mage", "type": "scroll", "g": 5, "gpre": 5, "name": "마법 두루마리", "atk": 46, "spd": 9, "buff": {"scdr": 0.08, "xp": 0.12, "elite": 0.15}},
	# 엘프
	{"id": "w_elf_1a", "cls": "elf", "type": "shortbow", "g": 1, "name": "사냥꾼의 짧은 활", "atk": 3, "spd": 3, "buff": {}},
	{"id": "w_elf_1b", "cls": "elf", "type": "longbow", "g": 1, "name": "단풍나무 활", "atk": 5, "spd": 0, "buff": {}},
	{"id": "w_elf_1c", "cls": "elf", "type": "crossbow", "g": 1, "name": "녹슨 석궁", "atk": 6, "spd": -3, "buff": {}},
	{"id": "w_elf_1d", "cls": "elf", "type": "twinblade", "g": 1, "name": "정찰병의 쌍검", "atk": 4, "spd": 2, "buff": {}},
	{"id": "w_elf_2a", "cls": "elf", "type": "longbow", "g": 2, "name": "숲지기의 장궁", "atk": 10, "spd": 3, "buff": {"crit": 0.02}},
	{"id": "w_elf_2b", "cls": "elf", "type": "crossbow", "g": 2, "name": "쌍현 석궁", "atk": 12, "spd": 0, "buff": {"speed": 0.03}},
	{"id": "w_elf_2c", "cls": "elf", "type": "shortbow", "g": 2, "name": "버드나무 단궁", "atk": 8, "spd": 6, "buff": {}},
	{"id": "w_elf_2d", "cls": "elf", "type": "twinblade", "g": 2, "name": "순찰대의 쌍검", "atk": 10, "spd": 3, "buff": {"hp": 10}},
	{"id": "w_elf_3a", "cls": "elf", "type": "shortbow", "g": 3, "name": "은빛 바람의 활", "atk": 16, "spd": 8, "buff": {"speed": 0.05, "dodge": 0.05}},
	{"id": "w_elf_3b", "cls": "elf", "type": "longbow", "g": 3, "name": "독수리 깃 장궁", "atk": 19, "spd": 5, "buff": {"crit": 0.05, "rage": 0.15}},
	{"id": "w_elf_3c", "cls": "elf", "type": "crossbow", "g": 3, "name": "연발 석궁", "atk": 20, "spd": 4, "buff": {"elite": 0.15}},
	{"id": "w_elf_3d", "cls": "elf", "type": "twinblade", "g": 3, "name": "달그림자 쌍검", "atk": 17, "spd": 7, "buff": {"crit_heal": 0.3}},
	{"id": "w_elf_4a", "cls": "elf", "type": "shortbow", "g": 4, "name": "바람길잡이의 활", "atk": 27, "spd": 10, "buff": {"speed": 0.08, "magnet": 0.15, "dodge": 0.05}},
	{"id": "w_elf_4b", "cls": "elf", "type": "longbow", "g": 4, "name": "로크델란", "atk": 31, "spd": 7, "buff": {"crit": 0.07, "kill_heal": 0.5}},
	{"id": "w_elf_4c", "cls": "elf", "type": "crossbow", "g": 4, "name": "무쇠심장 석궁", "atk": 32, "spd": 5, "buff": {"hp": 20, "stun": 0.06}},
	{"id": "w_elf_4d", "cls": "elf", "type": "twinblade", "g": 4, "name": "가시 덩굴 쌍검", "atk": 28, "spd": 10, "buff": {"thorns": 1.0}},
	{"id": "w_elf_5a", "cls": "elf", "type": "shortbow", "g": 5, "name": "질풍의 힘", "atk": 38, "spd": 15, "buff": {"speed": 0.1, "crit": 0.06, "gold": 0.5}},
	{"id": "w_elf_5b", "cls": "elf", "type": "longbow", "g": 5, "name": "토리달린", "atk": 42, "spd": 12, "buff": {"crit": 0.1, "frost": 0.15}},
	{"id": "w_elf_5c", "cls": "elf", "type": "crossbow", "g": 5, "name": "용뼈 석궁", "atk": 44, "spd": 8, "buff": {"elite": 0.25, "kill_burst": 0.08}},
	{"id": "w_elf_5d", "cls": "elf", "type": "twinblade", "g": 5, "name": "쌍월검", "atk": 40, "spd": 14, "buff": {"chain": 0.1, "crit_heal": 0.4}},
	{"id": "w_elf_6", "cls": "elf", "type": "longbow", "g": 6, "name": "실바렌의 비탄", "atk": 55, "spd": 18, "buff": {"luck": 15, "crit": 0.12, "speed": 0.1, "kill_burst": 0.1, "crit_dmg": 0.3}},
	{"id": "w_elf_6b", "cls": "elf", "type": "twinblade", "g": 6, "name": "세계수의 쌍검", "atk": 55, "spd": 20, "buff": {"luck": 15, "speed": 0.08, "chain": 0.12, "dodge": 0.08}},
	# elf 추가 종류 (2026-12-09, 이름은 등급 접두어 + 종류 이름)
	{"id": "w_elf_1e", "cls": "elf", "type": "recurve", "g": 1, "gpre": 1, "name": "곡궁", "atk": 5, "spd": 5, "buff": {}},
	{"id": "w_elf_2e", "cls": "elf", "type": "recurve", "g": 2, "gpre": 2, "name": "곡궁", "atk": 11, "spd": 7, "buff": {"crit": 0.023}},
	{"id": "w_elf_3e", "cls": "elf", "type": "recurve", "g": 3, "gpre": 3, "name": "곡궁", "atk": 20, "spd": 9, "buff": {"crit": 0.03, "speed": 0.036}},
	{"id": "w_elf_4e", "cls": "elf", "type": "recurve", "g": 4, "gpre": 4, "name": "곡궁", "atk": 29, "spd": 12, "buff": {"crit": 0.04, "speed": 0.048, "dodge": 0.04}},
	{"id": "w_elf_5e", "cls": "elf", "type": "recurve", "g": 5, "gpre": 5, "name": "곡궁", "atk": 40, "spd": 16, "buff": {"crit": 0.05, "speed": 0.06, "dodge": 0.05}},
	{"id": "w_elf_1f", "cls": "elf", "type": "javelin", "g": 1, "gpre": 1, "name": "투창", "atk": 8, "spd": -3, "buff": {}},
	{"id": "w_elf_2f", "cls": "elf", "type": "javelin", "g": 2, "gpre": 2, "name": "투창", "atk": 14, "spd": -1, "buff": {"elite": 0.09}},
	{"id": "w_elf_3f", "cls": "elf", "type": "javelin", "g": 3, "gpre": 3, "name": "투창", "atk": 26, "spd": 1, "buff": {"elite": 0.12, "kb": 0.3}},
	{"id": "w_elf_4f", "cls": "elf", "type": "javelin", "g": 4, "gpre": 4, "name": "투창", "atk": 35, "spd": 4, "buff": {"elite": 0.16, "kb": 0.4, "crit_dmg": 0.24}},
	{"id": "w_elf_5f", "cls": "elf", "type": "javelin", "g": 5, "gpre": 5, "name": "투창", "atk": 49, "spd": 8, "buff": {"elite": 0.2, "kb": 0.5, "crit_dmg": 0.3}},
	{"id": "w_elf_1g", "cls": "elf", "type": "blowgun", "g": 1, "gpre": 1, "name": "독침 대롱", "atk": 3, "spd": 8, "buff": {}},
	{"id": "w_elf_2g", "cls": "elf", "type": "blowgun", "g": 2, "gpre": 2, "name": "독침 대롱", "atk": 9, "spd": 10, "buff": {"kill_burst": 0.027}},
	{"id": "w_elf_3g", "cls": "elf", "type": "blowgun", "g": 3, "gpre": 3, "name": "독침 대롱", "atk": 16, "spd": 12, "buff": {"kill_burst": 0.036, "res_gain": 0.09}},
	{"id": "w_elf_4g", "cls": "elf", "type": "blowgun", "g": 4, "gpre": 4, "name": "독침 대롱", "atk": 25, "spd": 15, "buff": {"kill_burst": 0.048, "res_gain": 0.12, "speed": 0.04}},
	{"id": "w_elf_5g", "cls": "elf", "type": "blowgun", "g": 5, "gpre": 5, "name": "독침 대롱", "atk": 34, "spd": 19, "buff": {"kill_burst": 0.06, "res_gain": 0.15, "speed": 0.05}},
	{"id": "w_elf_1h", "cls": "elf", "type": "chakram", "g": 1, "gpre": 1, "name": "차크람", "atk": 6, "spd": 4, "buff": {}},
	{"id": "w_elf_2h", "cls": "elf", "type": "chakram", "g": 2, "gpre": 2, "name": "차크람", "atk": 12, "spd": 6, "buff": {"chain": 0.036}},
	{"id": "w_elf_3h", "cls": "elf", "type": "chakram", "g": 3, "gpre": 3, "name": "차크람", "atk": 22, "spd": 8, "buff": {"chain": 0.048, "area": 0.048}},
	{"id": "w_elf_4h", "cls": "elf", "type": "chakram", "g": 4, "gpre": 4, "name": "차크람", "atk": 31, "spd": 11, "buff": {"chain": 0.064, "area": 0.064, "crit": 0.032}},
	{"id": "w_elf_5h", "cls": "elf", "type": "chakram", "g": 5, "gpre": 5, "name": "차크람", "atk": 43, "spd": 15, "buff": {"chain": 0.08, "area": 0.08, "crit": 0.04}},
	# 성전사
	{"id": "w_pal_1a", "cls": "paladin", "type": "mace", "g": 1, "name": "낡은 철퇴", "atk": 5, "spd": 0, "buff": {}},
	{"id": "w_pal_1b", "cls": "paladin", "type": "hammer", "g": 1, "name": "수습 기사의 망치", "atk": 4, "spd": 0, "buff": {"hp": 5}},
	{"id": "w_pal_1c", "cls": "paladin", "type": "lance", "g": 1, "name": "수습 성창", "atk": 4, "spd": 2, "buff": {}},
	{"id": "w_pal_1d", "cls": "paladin", "type": "sceptre", "g": 1, "name": "나무 성홀", "atk": 3, "spd": 2, "buff": {}},
	{"id": "w_pal_2a", "cls": "paladin", "type": "mace", "g": 2, "name": "성전사의 메이스", "atk": 10, "spd": 2, "buff": {"hp": 10}},
	{"id": "w_pal_2b", "cls": "paladin", "type": "hammer", "g": 2, "name": "축복받은 망치", "atk": 9, "spd": 2, "buff": {"regen": 0.2}},
	{"id": "w_pal_2c", "cls": "paladin", "type": "lance", "g": 2, "name": "순례자의 성창", "atk": 9, "spd": 3, "buff": {"area": 0.04}},
	{"id": "w_pal_2d", "cls": "paladin", "type": "sceptre", "g": 2, "name": "사제의 성홀", "atk": 8, "spd": 3, "buff": {"scdr": 0.04}},
	{"id": "w_pal_3a", "cls": "paladin", "type": "hammer", "g": 3, "name": "은빛 손의 망치", "atk": 18, "spd": 5, "buff": {"hp": 25, "kill_heal": 0.3}},
	{"id": "w_pal_3b", "cls": "paladin", "type": "sceptre", "g": 3, "name": "빛의 심판봉", "atk": 17, "spd": 5, "buff": {"regen": 0.4, "area": 0.05, "stun": 0.04}},
	{"id": "w_pal_3c", "cls": "paladin", "type": "lance", "g": 3, "name": "여명의 성창", "atk": 18, "spd": 5, "buff": {"crit": 0.03, "elite": 0.15}},
	{"id": "w_pal_3d", "cls": "paladin", "type": "mace", "g": 3, "name": "정화의 철퇴", "atk": 19, "spd": 3, "buff": {"hp": 15, "rage": 0.15}},
	{"id": "w_pal_4a", "cls": "paladin", "type": "hammer", "g": 4, "name": "우테르의 망치", "atk": 28, "spd": 7, "buff": {"hp": 40, "regen": 0.4, "thorns": 0.5}},
	{"id": "w_pal_4b", "cls": "paladin", "type": "mace", "g": 4, "name": "티로스의 손", "atk": 30, "spd": 6, "buff": {"area": 0.1, "kill_heal": 0.5}},
	{"id": "w_pal_4c", "cls": "paladin", "type": "lance", "g": 4, "name": "수호자의 성창", "atk": 28, "spd": 8, "buff": {"hp": 30, "dodge": 0.06}},
	{"id": "w_pal_4d", "cls": "paladin", "type": "sceptre", "g": 4, "name": "대주교의 성홀", "atk": 26, "spd": 8, "buff": {"regen": 0.5, "crit_heal": 0.3}},
	{"id": "w_pal_5a", "cls": "paladin", "type": "hammer", "g": 5, "name": "셰이퍼의 망치", "atk": 40, "spd": 12, "buff": {"hp": 50, "crit": 0.05, "kill_burst": 0.1}},
	{"id": "w_pal_5b", "cls": "paladin", "type": "mace", "g": 5, "name": "빛의 공의", "atk": 37, "spd": 10, "buff": {"regen": 0.8, "hp": 40, "kill_heal": 0.5}},
	{"id": "w_pal_5c", "cls": "paladin", "type": "lance", "g": 5, "name": "심판의 성창", "atk": 40, "spd": 12, "buff": {"crit": 0.06, "chain": 0.08, "elite": 0.15}},
	{"id": "w_pal_5d", "cls": "paladin", "type": "sceptre", "g": 5, "name": "왕의 성홀", "atk": 38, "spd": 10, "buff": {"scdr": 0.1, "regen": 0.6, "shield": 15}},
	{"id": "w_pal_6", "cls": "paladin", "type": "hammer", "g": 6, "name": "나아룬의 망치", "atk": 55, "spd": 14, "buff": {"luck": 15, "hp": 80, "regen": 1.0, "area": 0.12, "kill_heal": 0.5, "stun": 0.06}},
	{"id": "w_pal_6b", "cls": "paladin", "type": "lance", "g": 6, "name": "여명의 인도자", "atk": 55, "spd": 16, "buff": {"luck": 15, "crit": 0.08, "elite": 0.25, "chain": 0.1, "thorns": 1.0}},
	# paladin 추가 종류 (2026-12-09, 이름은 등급 접두어 + 종류 이름)
	{"id": "w_pal_1e", "cls": "paladin", "type": "morningstar", "g": 1, "gpre": 1, "name": "모닝스타", "atk": 7, "spd": -2, "buff": {}},
	{"id": "w_pal_2e", "cls": "paladin", "type": "morningstar", "g": 2, "gpre": 2, "name": "모닝스타", "atk": 13, "spd": 0, "buff": {"stun": 0.027}},
	{"id": "w_pal_3e", "cls": "paladin", "type": "morningstar", "g": 3, "gpre": 3, "name": "모닝스타", "atk": 24, "spd": 2, "buff": {"stun": 0.036, "crit_dmg": 0.18}},
	{"id": "w_pal_4e", "cls": "paladin", "type": "morningstar", "g": 4, "gpre": 4, "name": "모닝스타", "atk": 33, "spd": 5, "buff": {"stun": 0.048, "crit_dmg": 0.24, "hp": 20}},
	{"id": "w_pal_5e", "cls": "paladin", "type": "morningstar", "g": 5, "gpre": 5, "name": "모닝스타", "atk": 46, "spd": 9, "buff": {"stun": 0.06, "crit_dmg": 0.3, "hp": 25}},
	{"id": "w_pal_1f", "cls": "paladin", "type": "towershield", "g": 1, "gpre": 1, "name": "대방패", "atk": 3, "spd": -4, "buff": {}},
	{"id": "w_pal_2f", "cls": "paladin", "type": "towershield", "g": 2, "gpre": 2, "name": "대방패", "atk": 9, "spd": -2, "buff": {"thorns": 0.36}},
	{"id": "w_pal_3f", "cls": "paladin", "type": "towershield", "g": 3, "gpre": 3, "name": "대방패", "atk": 16, "spd": 0, "buff": {"thorns": 0.48, "hp": 24}},
	{"id": "w_pal_4f", "cls": "paladin", "type": "towershield", "g": 4, "gpre": 4, "name": "대방패", "atk": 25, "spd": 3, "buff": {"thorns": 0.64, "hp": 32, "dodge": 0.04}},
	{"id": "w_pal_5f", "cls": "paladin", "type": "towershield", "g": 5, "gpre": 5, "name": "대방패", "atk": 34, "spd": 7, "buff": {"thorns": 0.8, "hp": 40, "dodge": 0.05}},
	{"id": "w_pal_1g", "cls": "paladin", "type": "censer", "g": 1, "gpre": 1, "name": "향로", "atk": 4, "spd": 2, "buff": {}},
	{"id": "w_pal_2g", "cls": "paladin", "type": "censer", "g": 2, "gpre": 2, "name": "향로", "atk": 10, "spd": 4, "buff": {"regen": 0.225}},
	{"id": "w_pal_3g", "cls": "paladin", "type": "censer", "g": 3, "gpre": 3, "name": "향로", "atk": 18, "spd": 6, "buff": {"regen": 0.3, "res_gain": 0.09}},
	{"id": "w_pal_4g", "cls": "paladin", "type": "censer", "g": 4, "gpre": 4, "name": "향로", "atk": 27, "spd": 9, "buff": {"regen": 0.4, "res_gain": 0.12, "luck": 6}},
	{"id": "w_pal_5g", "cls": "paladin", "type": "censer", "g": 5, "gpre": 5, "name": "향로", "atk": 37, "spd": 13, "buff": {"regen": 0.5, "res_gain": 0.15, "luck": 8}},
	{"id": "w_pal_1h", "cls": "paladin", "type": "holysword", "g": 1, "gpre": 1, "name": "성검", "atk": 6, "spd": 5, "buff": {}},
	{"id": "w_pal_2h", "cls": "paladin", "type": "holysword", "g": 2, "gpre": 2, "name": "성검", "atk": 12, "spd": 7, "buff": {"crit": 0.023}},
	{"id": "w_pal_3h", "cls": "paladin", "type": "holysword", "g": 3, "gpre": 3, "name": "성검", "atk": 22, "spd": 9, "buff": {"crit": 0.03, "elite": 0.12}},
	{"id": "w_pal_4h", "cls": "paladin", "type": "holysword", "g": 4, "gpre": 4, "name": "성검", "atk": 31, "spd": 12, "buff": {"crit": 0.04, "elite": 0.16, "chain": 0.048}},
	{"id": "w_pal_5h", "cls": "paladin", "type": "holysword", "g": 5, "gpre": 5, "name": "성검", "atk": 43, "spd": 16, "buff": {"crit": 0.05, "elite": 0.2, "chain": 0.06}},
	# 네크로맨서
	{"id": "w_nec_1a", "cls": "necromancer", "type": "dagger", "g": 1, "name": "뼈 단검", "atk": 4, "spd": 2, "buff": {}},
	{"id": "w_nec_1b", "cls": "necromancer", "type": "scythe", "g": 1, "name": "녹슨 낫", "atk": 5, "spd": 0, "buff": {}},
	{"id": "w_nec_1c", "cls": "necromancer", "type": "skullstaff", "g": 1, "name": "금 간 해골 홀", "atk": 4, "spd": 1, "buff": {}},
	{"id": "w_nec_1d", "cls": "necromancer", "type": "grimoire", "g": 1, "name": "찢어진 사령서", "atk": 3, "spd": 2, "buff": {}},
	{"id": "w_nec_2a", "cls": "necromancer", "type": "skullstaff", "g": 2, "name": "사령술사의 지팡이", "atk": 9, "spd": 2, "buff": {"scdr": 0.04}},
	{"id": "w_nec_2b", "cls": "necromancer", "type": "scythe", "g": 2, "name": "망자의 낫", "atk": 11, "spd": 0, "buff": {"magnet": 0.1}},
	{"id": "w_nec_2c", "cls": "necromancer", "type": "dagger", "g": 2, "name": "독니 단검", "atk": 9, "spd": 5, "buff": {}},
	{"id": "w_nec_2d", "cls": "necromancer", "type": "grimoire", "g": 2, "name": "무덤지기의 사령서", "atk": 8, "spd": 3, "buff": {}},
	{"id": "w_nec_3a", "cls": "necromancer", "type": "dagger", "g": 3, "name": "죽음의 속삭임", "atk": 17, "spd": 6, "buff": {"crit": 0.04, "rage": 0.15}},
	{"id": "w_nec_3b", "cls": "necromancer", "type": "scythe", "g": 3, "name": "영혼 수확자의 낫", "atk": 19, "spd": 4, "buff": {"scdr": 0.06, "kill_scd": 0.02}},
	{"id": "w_nec_3c", "cls": "necromancer", "type": "skullstaff", "g": 3, "name": "역병 해골 홀", "atk": 17, "spd": 5, "buff": {"burn": 0.08}},
	{"id": "w_nec_3d", "cls": "necromancer", "type": "grimoire", "g": 3, "name": "저주받은 사령서", "atk": 16, "spd": 6, "buff": {"xp": 0.1}},
	{"id": "w_nec_4a", "cls": "necromancer", "type": "skullstaff", "g": 4, "name": "켈투잔의 홀", "atk": 28, "spd": 8, "buff": {"scdr": 0.08, "area": 0.06, "frost": 0.15}},
	{"id": "w_nec_4b", "cls": "necromancer", "type": "dagger", "g": 4, "name": "트랑가울의 손", "atk": 30, "spd": 6, "buff": {"hp": 25, "kill_heal": 0.5}},
	{"id": "w_nec_4c", "cls": "necromancer", "type": "scythe", "g": 4, "name": "피에 굶주린 낫", "atk": 29, "spd": 8, "buff": {"crit_heal": 0.4}},
	{"id": "w_nec_4d", "cls": "necromancer", "type": "grimoire", "g": 4, "name": "망령의 사령서", "atk": 27, "spd": 8, "buff": {"chain": 0.08}},
	{"id": "w_nec_5a", "cls": "necromancer", "type": "scythe", "g": 5, "name": "라스마르의 낫", "atk": 40, "spd": 12, "buff": {"scdr": 0.1, "crit": 0.05, "kill_burst": 0.1}},
	{"id": "w_nec_5b", "cls": "necromancer", "type": "skullstaff", "g": 5, "name": "흑요 해골 홀", "atk": 37, "spd": 10, "buff": {"magnet": 0.25, "scdr": 0.08, "gold": 0.5}},
	{"id": "w_nec_5c", "cls": "necromancer", "type": "dagger", "g": 5, "name": "독사의 송곳니", "atk": 40, "spd": 16, "buff": {"crit": 0.08, "execute": 0.08}},
	{"id": "w_nec_5d", "cls": "necromancer", "type": "grimoire", "g": 5, "name": "죽음의 서", "atk": 38, "spd": 10, "buff": {"xp": 0.15, "kill_scd": 0.05}},
	{"id": "w_nec_6", "cls": "necromancer", "type": "scythe", "g": 6, "name": "망령왕의 대낫", "atk": 55, "spd": 15, "buff": {"luck": 15, "scdr": 0.15, "area": 0.12, "hp": 40, "kill_burst": 0.1, "kill_scd": 0.03}},
	{"id": "w_nec_6b", "cls": "necromancer", "type": "grimoire", "g": 6, "name": "리치왕의 사령서", "atk": 55, "spd": 14, "buff": {"luck": 15, "scdr": 0.12, "xp": 0.2, "chain": 0.1, "frost": 0.1}},
	# necromancer 추가 종류 (2026-12-09, 이름은 등급 접두어 + 종류 이름)
	{"id": "w_nec_1e", "cls": "necromancer", "type": "bonewand", "g": 1, "gpre": 1, "name": "뼈 완드", "atk": 5, "spd": 4, "buff": {}},
	{"id": "w_nec_2e", "cls": "necromancer", "type": "bonewand", "g": 2, "gpre": 2, "name": "뼈 완드", "atk": 11, "spd": 6, "buff": {"res_gain": 0.068}},
	{"id": "w_nec_3e", "cls": "necromancer", "type": "bonewand", "g": 3, "gpre": 3, "name": "뼈 완드", "atk": 20, "spd": 8, "buff": {"res_gain": 0.09, "crit": 0.024}},
	{"id": "w_nec_4e", "cls": "necromancer", "type": "bonewand", "g": 4, "gpre": 4, "name": "뼈 완드", "atk": 29, "spd": 11, "buff": {"res_gain": 0.12, "crit": 0.032, "scdr": 0.04}},
	{"id": "w_nec_5e", "cls": "necromancer", "type": "bonewand", "g": 5, "gpre": 5, "name": "뼈 완드", "atk": 40, "spd": 15, "buff": {"res_gain": 0.15, "crit": 0.04, "scdr": 0.05}},
	{"id": "w_nec_1f", "cls": "necromancer", "type": "soulchain", "g": 1, "gpre": 1, "name": "영혼 사슬", "atk": 6, "spd": 0, "buff": {}},
	{"id": "w_nec_2f", "cls": "necromancer", "type": "soulchain", "g": 2, "gpre": 2, "name": "영혼 사슬", "atk": 12, "spd": 2, "buff": {"kb": 0.18}},
	{"id": "w_nec_3f", "cls": "necromancer", "type": "soulchain", "g": 3, "gpre": 3, "name": "영혼 사슬", "atk": 22, "spd": 4, "buff": {"kb": 0.24, "kill_heal": 0.18}},
	{"id": "w_nec_4f", "cls": "necromancer", "type": "soulchain", "g": 4, "gpre": 4, "name": "영혼 사슬", "atk": 31, "spd": 7, "buff": {"kb": 0.32, "kill_heal": 0.24, "hp": 20}},
	{"id": "w_nec_5f", "cls": "necromancer", "type": "soulchain", "g": 5, "gpre": 5, "name": "영혼 사슬", "atk": 43, "spd": 11, "buff": {"kb": 0.4, "kill_heal": 0.3, "hp": 25}},
	{"id": "w_nec_1g", "cls": "necromancer", "type": "urn", "g": 1, "gpre": 1, "name": "유골함", "atk": 4, "spd": 2, "buff": {}},
	{"id": "w_nec_2g", "cls": "necromancer", "type": "urn", "g": 2, "gpre": 2, "name": "유골함", "atk": 10, "spd": 4, "buff": {"magnet": 0.068}},
	{"id": "w_nec_3g", "cls": "necromancer", "type": "urn", "g": 3, "gpre": 3, "name": "유골함", "atk": 18, "spd": 6, "buff": {"magnet": 0.09, "kill_heal": 0.15}},
	{"id": "w_nec_4g", "cls": "necromancer", "type": "urn", "g": 4, "gpre": 4, "name": "유골함", "atk": 27, "spd": 9, "buff": {"magnet": 0.12, "kill_heal": 0.2, "xp": 0.08}},
	{"id": "w_nec_5g", "cls": "necromancer", "type": "urn", "g": 5, "gpre": 5, "name": "유골함", "atk": 37, "spd": 13, "buff": {"magnet": 0.15, "kill_heal": 0.25, "xp": 0.1}},
	{"id": "w_nec_1h", "cls": "necromancer", "type": "doll", "g": 1, "gpre": 1, "name": "저주 인형", "atk": 7, "spd": 3, "buff": {}},
	{"id": "w_nec_2h", "cls": "necromancer", "type": "doll", "g": 2, "gpre": 2, "name": "저주 인형", "atk": 13, "spd": 5, "buff": {"crit": 0.018}},
	{"id": "w_nec_3h", "cls": "necromancer", "type": "doll", "g": 3, "gpre": 3, "name": "저주 인형", "atk": 24, "spd": 7, "buff": {"crit": 0.024, "luck": 5}},
	{"id": "w_nec_4h", "cls": "necromancer", "type": "doll", "g": 4, "gpre": 4, "name": "저주 인형", "atk": 33, "spd": 10, "buff": {"crit": 0.032, "luck": 6, "elite": 0.12}},
	{"id": "w_nec_5h", "cls": "necromancer", "type": "doll", "g": 5, "gpre": 5, "name": "저주 인형", "atk": 46, "spd": 14, "buff": {"crit": 0.04, "luck": 8, "elite": 0.15}},
]
## 무기 종류: 직업마다 8종. 종류 특성(buff)은 그 종류의 모든 무기에 붙는다(등급 하부터).
## 아이템의 buff와 더해 쓴다(Data.wbuff). shield만 더하지 않고 짧은 쪽을 쓴다.
const WTYPES := {
	"sword": {"name": "검", "buff": {"crit": 0.05, "crit_dmg": 0.25, "luck": 5}},
	"axe": {"name": "도끼", "buff": {"elite": 0.2, "res_gain": 0.1}},
	"spear": {"name": "창", "buff": {"area": 0.1, "kb": 0.5}},
	"greatsword": {"name": "대검", "buff": {"execute": 0.1}},
	"staff": {"name": "지팡이", "buff": {"area": 0.1, "pierce": 1}},
	"wand": {"name": "완드", "buff": {"burn": 0.06, "no_pierce": 0.2}},
	"orb": {"name": "구슬", "buff": {"scdr": 0.06, "res_gain": 0.15, "res_max": 10}},
	"tome": {"name": "마도서", "buff": {"xp": 0.08, "kill_scd": 0.02, "luck": 6}},
	"shortbow": {"name": "단궁", "buff": {"speed": 0.05, "dodge": 0.05, "res_gain": 0.1, "no_pierce": 0.3}},
	"longbow": {"name": "장궁", "buff": {"crit": 0.05, "crit_dmg": 0.2, "pierce": 1}},
	"crossbow": {"name": "석궁", "buff": {"kb": 0.6, "elite": 0.1, "pierce": 2}},
	"twinblade": {"name": "쌍검", "buff": {"chain": 0.06, "luck": 8}},
	"mace": {"name": "철퇴", "buff": {"stun": 0.06, "res_gain": 0.1}},
	"hammer": {"name": "망치", "buff": {"kb": 0.5, "hp": 10}},
	"lance": {"name": "성창", "buff": {"thorns": 1.0}},
	"sceptre": {"name": "성홀", "buff": {"regen": 0.3, "shield": 20, "luck": 6}},
	"dagger": {"name": "단검", "buff": {"crit": 0.04, "crit_heal": 0.3, "luck": 8}},
	"scythe": {"name": "낫", "buff": {"area": 0.08, "kill_heal": 0.2, "no_pierce": 0.3}},
	"skullstaff": {"name": "해골 홀", "buff": {"scdr": 0.06, "res_gain": 0.15, "res_max": 10}},
	"grimoire": {"name": "사령서", "buff": {"magnet": 0.15, "xp": 0.08, "pierce": 1}},
	# 추가 종류: 그림이 없으면 icon[0] 종류의 같은 등급 그림에 icon[1] 색을 입힌다(Data.wicon_base)
	"katana": {"name": "태도", "buff": {"crit": 0.04, "speed": 0.04, "luck": 4}, "icon": ["sword", Color(0.75, 0.95, 1.0)]},
	"flail": {"name": "도리깨", "buff": {"stun": 0.05, "area": 0.06}, "icon": ["mace", Color(0.9, 0.75, 0.6)]},
	"halberd": {"name": "미늘도끼", "buff": {"kb": 0.4, "elite": 0.1}, "icon": ["spear", Color(1.0, 0.8, 0.55)]},
	"gauntlet": {"name": "건틀릿", "buff": {"res_gain": 0.1, "dodge": 0.04, "hp": 10}, "icon": ["axe", Color(0.85, 0.85, 0.95)]},
	"rod": {"name": "뇌전봉", "buff": {"chain": 0.06}, "icon": ["wand", Color(1.0, 0.95, 0.5)]},
	"crystal": {"name": "얼음 수정", "buff": {"frost": 0.06, "area": 0.05}, "icon": ["orb", Color(0.6, 0.9, 1.0)]},
	"lantern": {"name": "불꽃 등불", "buff": {"burn": 0.05, "regen": 0.2}, "icon": ["staff", Color(1.0, 0.6, 0.35)]},
	"scroll": {"name": "마법 두루마리", "buff": {"scdr": 0.05, "xp": 0.05}, "icon": ["tome", Color(1.0, 0.85, 0.6)]},
	"recurve": {"name": "곡궁", "buff": {"crit": 0.03, "speed": 0.04}, "icon": ["shortbow", Color(1.0, 0.85, 0.6)]},
	"javelin": {"name": "투창", "buff": {"kb": 0.4, "pierce": 1}, "icon": ["spear", Color(0.7, 1.0, 0.7)]},
	"blowgun": {"name": "독침 대롱", "buff": {"kill_burst": 0.04, "res_gain": 0.1}, "icon": ["longbow", Color(0.6, 1.0, 0.45)]},
	"chakram": {"name": "차크람", "buff": {"area": 0.06, "chain": 0.04}, "icon": ["twinblade", Color(0.6, 0.95, 1.0)]},
	"morningstar": {"name": "모닝스타", "buff": {"stun": 0.04, "crit_dmg": 0.2}, "icon": ["mace", Color(1.0, 0.9, 0.55)]},
	"towershield": {"name": "대방패", "buff": {"shield": 25, "thorns": 0.6, "hp": 15}, "icon": ["hammer", Color(0.8, 0.85, 1.0)]},
	"censer": {"name": "향로", "buff": {"regen": 0.3, "res_gain": 0.1}, "icon": ["sceptre", Color(0.95, 0.8, 1.0)]},
	"holysword": {"name": "성검", "buff": {"crit": 0.04, "elite": 0.12}, "icon": ["sword", Color(1.0, 0.95, 0.7)]},
	"bonewand": {"name": "뼈 완드", "buff": {"pierce": 1, "res_gain": 0.1}, "icon": ["skullstaff", Color(0.95, 0.95, 0.85)]},
	"soulchain": {"name": "영혼 사슬", "buff": {"kill_heal": 0.15, "kb": 0.3}, "icon": ["scythe", Color(0.6, 0.9, 1.0)]},
	"urn": {"name": "유골함", "buff": {"magnet": 0.1, "kill_heal": 0.15}, "icon": ["grimoire", Color(0.75, 1.0, 0.75)]},
	"doll": {"name": "저주 인형", "buff": {"crit": 0.03, "luck": 6}, "icon": ["dagger", Color(1.0, 0.6, 0.75)]},
}
## 무기 기술: 장착한 무기 종류마다 저절로 나가는 기술(wtech.gd). cd 초, 무기 등급이 높을수록 세고 자주 나온다.
const WTECH := {
	"sword": {"name": "검기", "cd": 4.0, "desc": "앞으로 꿰뚫는 검기를 날린다"},
	"axe": {"name": "쪼개기", "cd": 5.0, "desc": "가장 센 적을 내려찍는다. 정예·보스 피해 2배, 분노 +8"},
	"spear": {"name": "삼연 찌르기", "cd": 4.5, "desc": "길게 세 번 찔러 멀리 밀어낸다"},
	"greatsword": {"name": "대지 가르기", "cd": 7.0, "desc": "앞으로 땅을 갈라 차례로 폭발시킨다"},
	"staff": {"name": "마력 폭발", "cd": 6.0, "desc": "잠깐 모은 뒤 주변을 크게 터뜨린다(불)"},
	"wand": {"name": "마법 화살", "cd": 3.5, "desc": "가까운 적 다섯에게 번개 화살"},
	"orb": {"name": "중력 구체", "cd": 7.0, "desc": "적 무리를 한곳으로 끌어당긴 뒤 터뜨린다"},
	"tome": {"name": "서리 룬", "cd": 6.5, "desc": "적 무리 셋에 룬을 새겨 얼리며 터뜨린다"},
	"shortbow": {"name": "부채 사격", "cd": 3.5, "desc": "화살 다섯 발을 부채꼴로 쏜다"},
	"longbow": {"name": "저격", "cd": 6.0, "desc": "가장 센 적을 길게 관통하는 큰 한 발"},
	"crossbow": {"name": "폭발 볼트", "cd": 5.0, "desc": "적 무리에 볼트를 박아 터뜨린다"},
	"twinblade": {"name": "칼날 춤", "cd": 5.5, "desc": "주변을 순식간에 네 번 벤다"},
	"mace": {"name": "심판", "cd": 6.0, "desc": "주변 적을 내리쳐 기절시킨다"},
	"hammer": {"name": "천둥 망치", "cd": 5.0, "desc": "적 셋에게 하늘에서 번개가 떨어진다"},
	"lance": {"name": "빛의 창", "cd": 4.5, "desc": "빛의 창을 던져 꿰뚫고, 맞힌 수만큼 회복"},
	"sceptre": {"name": "축복의 빛", "cd": 8.0, "desc": "체력을 회복하고 주변 적을 태운다, 신앙 +10"},
	"dagger": {"name": "급소 찌르기", "cd": 3.0, "desc": "가까운 적에게 큰 일격, 처치하면 쿨타임 절반 반환"},
	"scythe": {"name": "영혼 수확", "cd": 5.0, "desc": "앞쪽 넓게 베고, 처치마다 영혼 +3"},
	"skullstaff": {"name": "시체 폭발", "cd": 5.5, "desc": "주변 시체 셋을 터뜨린다(없으면 해골탄)"},
	"grimoire": {"name": "생명 흡수", "cd": 6.0, "desc": "적 여섯의 생명을 빨아 체력을 회복한다"},
	"katana": {"name": "발도", "cd": 3.5, "desc": "앞으로 빠르게 베고 지나간 자리의 적에게 출혈"},
	"flail": {"name": "철구 회전", "cd": 6.0, "desc": "철구를 크게 두 바퀴 휘둘러 맞은 적을 기절시킨다"},
	"halberd": {"name": "회오리 베기", "cd": 5.5, "desc": "몸을 돌려 주변을 크게 베고 멀리 밀어낸다"},
	"gauntlet": {"name": "연타", "cd": 3.0, "desc": "가까운 적을 다섯 번 두들기고 마지막에 날려 보낸다"},
	"rod": {"name": "연쇄 번개", "cd": 4.5, "desc": "번개가 적 사이를 일곱 번 튀어 다닌다"},
	"crystal": {"name": "얼음 감옥", "cd": 7.0, "desc": "주변 적을 통째로 얼려 버린다"},
	"lantern": {"name": "불꽃 고리", "cd": 6.0, "desc": "불꽃 고리가 세 겹으로 퍼져 나간다"},
	"scroll": {"name": "운석 소환", "cd": 8.0, "desc": "적 무리 위로 운석을 떨어뜨린다"},
	"recurve": {"name": "화살 회오리", "cd": 5.0, "desc": "사방으로 화살 열 발을 쏜다"},
	"javelin": {"name": "꿰뚫는 투창", "cd": 6.0, "desc": "가장 센 적에게 창을 던져 꿰뚫고 묶어 둔다"},
	"blowgun": {"name": "독침", "cd": 3.5, "desc": "가까운 적 여섯에게 독침을 꽂는다"},
	"chakram": {"name": "차크람", "cd": 4.5, "desc": "날아갔다 돌아오는 원반으로 두 번 벤다"},
	"morningstar": {"name": "별의 심판", "cd": 6.5, "desc": "주변 네 곳에 빛의 별이 떨어진다"},
	"towershield": {"name": "방패 강타", "cd": 5.0, "desc": "앞쪽을 방패로 밀쳐 기절시킨다"},
	"censer": {"name": "정화의 향", "cd": 7.0, "desc": "주변 적에게 저주를 걸고 체력을 회복한다"},
	"holysword": {"name": "십자 베기", "cd": 5.0, "desc": "네 방향으로 빛의 검기를 날린다"},
	"bonewand": {"name": "뼈 파편", "cd": 4.0, "desc": "앞으로 뼈 파편 일곱 갈래를 쏜다"},
	"soulchain": {"name": "영혼 사슬", "cd": 6.0, "desc": "적 다섯을 사슬로 묶고 생명을 빼앗는다"},
	"urn": {"name": "망령 해방", "cd": 7.0, "desc": "망령 여섯이 풀려나 적을 차례로 덮친다"},
	"doll": {"name": "저주", "cd": 6.0, "desc": "주변 적 여덟에게 저주와 공포를 건다"},
}

## 직업별 무기 종류 순서 (무기고 표시용)
const CLASS_WTYPES := {
	"warrior": ["sword", "axe", "spear", "greatsword", "katana", "flail", "halberd", "gauntlet"],
	"mage": ["staff", "wand", "orb", "tome", "rod", "crystal", "lantern", "scroll"],
	"elf": ["shortbow", "longbow", "crossbow", "twinblade", "recurve", "javelin", "blowgun", "chakram"],
	"paladin": ["mace", "hammer", "lance", "sceptre", "morningstar", "towershield", "censer", "holysword"],
	"necromancer": ["dagger", "scythe", "skullstaff", "grimoire", "bonewand", "soulchain", "urn", "doll"],
}
## 특수 효과(★) 설명. 값 형식: p=백분율, f=소수 한 자리, s=초, n=값 없음
const WEAPON_SP := {
	"crit_dmg": ["치명타 피해 +%d%%", "p"], "elite": ["정예·보스 피해 +%d%%", "p"], "kb": ["넉백 +%d%%", "p"],
	"execute": ["체력 %d%% 이하 일반 적 즉시 처치", "p"], "burn": ["맞힐 때 %d%% 확률로 작은 폭발", "p"],
	"chain": ["맞힐 때 %d%% 확률로 번개가 옆 적에게 튄다", "p"], "stun": ["맞힌 적을 %d%% 확률로 기절", "p"],
	"frost": ["맞힌 적을 %d%% 확률로 잠깐 얼린다", "p"], "crit_heal": ["치명타 때 체력 %.1f 회복", "f"],
	"rage": ["체력 절반 이하일 때 공격력 +%d%%", "p"], "kill_heal": ["처치할 때마다 체력 %.1f 회복", "f"],
	"kill_burst": ["처치 시 %d%% 확률로 주변 폭발", "p"], "kill_scd": ["처치할 때마다 기술 쿨타임 %.2f초 감소", "f2"],
	"xp": ["경험치 +%d%%", "p"], "gold": ["골드 획득 +%d%%", "p"], "dodge": ["%d%% 확률로 공격 회피", "p"],
	"thorns": ["맞으면 주변 적에게 반격 (위력 %d%%)", "p"], "shield": ["%d초마다 피해 1회를 막는 보호막", "s"],
	"luck": ["행운 +%d", "s"], "res_gain": ["기술 게이지 회복 +%d%%", "p"], "res_max": ["기술 게이지 최대 +%d", "s"],
	"pierce": ["관통 +%d (화살·뼈창·화염구가 적을 더 꿰뚫는다)", "s"], "no_pierce": ["관통 불가: 첫 적에서 멈추는 대신 투사체 피해 +%d%%", "p"],
}
## 관통이 의미 있는 직업(투사체: 엘프 화살, 마법사 화염구, 네크로맨서 뼈창). "꿰뚫는" 변종은 이 직업 무기에만 붙는다.
const PIERCE_CLASSES := ["elf", "mage", "necromancer"]
## 무기 무게: 맞힐 때 진동 세기에 곱한다(무거울수록 묵직하게)
const WTYPE_WEIGHT := {"greatsword": 1.4, "hammer": 1.4, "axe": 1.25, "mace": 1.25, "lance": 1.2, "scythe": 1.2, "crossbow": 1.15,
	"spear": 1.1, "sword": 1.0, "longbow": 0.9, "staff": 0.9, "skullstaff": 0.9, "sceptre": 0.9, "twinblade": 0.85,
	"shortbow": 0.75, "orb": 0.7, "tome": 0.7, "grimoire": 0.7, "wand": 0.65, "dagger": 0.7,
	"katana": 1.0, "flail": 1.3, "halberd": 1.3, "gauntlet": 1.05, "rod": 0.85, "crystal": 0.7, "lantern": 0.75, "scroll": 0.65, "recurve": 0.8, "javelin": 1.15, "blowgun": 0.6, "chakram": 0.9, "morningstar": 1.25, "towershield": 1.2, "censer": 0.8, "holysword": 1.0, "bonewand": 0.65, "soulchain": 1.1, "urn": 0.7, "doll": 0.6}
const STARTER_WEAPON := {"warrior": "w_war_1a", "mage": "w_mag_1a", "elf": "w_elf_1a", "paladin": "w_pal_1a", "necromancer": "w_nec_1a"}


## 무기 색 변종: 같은 그림에 색만 바꾸고(아이콘·주인공 테두리) 특수 효과를 하나 더한다. id는 "<기본 id>~<변종>".
## buff 값은 등급에 따라 (0.6 + 0.2 × 등급)배. price: 상점·판매 가격 배율
const WVARIANTS := {
	"flame": {"pre": "불꽃의", "color": Color(1.0, 0.45, 0.25), "buff": {"burn": 0.05}},
	"frost": {"pre": "얼어붙은", "color": Color(0.5, 0.85, 1.0), "buff": {"frost": 0.05}},
	"storm": {"pre": "폭풍의", "color": Color(1.0, 0.95, 0.4), "buff": {"chain": 0.05}},
	"venom": {"pre": "맹독의", "color": Color(0.55, 1.0, 0.35), "buff": {"kill_burst": 0.04}},
	"shadow": {"pre": "그림자의", "color": Color(0.62, 0.45, 0.95), "buff": {"crit_dmg": 0.2}},
	"blood": {"pre": "핏빛", "color": Color(0.95, 0.22, 0.3), "buff": {"kill_heal": 0.15}},
	"radiant": {"pre": "찬란한", "color": Color(1.0, 0.95, 0.75), "buff": {"shield": 45}},
	"fortune": {"pre": "황금빛", "color": Color(1.0, 0.78, 0.2), "buff": {"luck": 8, "gold": 0.1}},
	# 관통 수: 등급 1~2는 +1, 3~5는 +2, 6(전설)은 +3. 투사체 직업 무기에만 붙는다(PIERCE_CLASSES)
	"piercing": {"pre": "꿰뚫는", "color": Color(0.7, 1.0, 0.92), "buff": {"pierce": 1}},
}
const WVARIANT_IDS: Array[String] = ["flame", "frost", "storm", "venom", "shadow", "blood", "radiant", "fortune", "piercing"]
const WVARIANT_PRICE := 1.5
static var _wcache := {}


static func witem(id: String) -> Dictionary:
	if _wcache.is_empty():
		for w in WEAPON_ITEMS:
			_wcache[w["id"]] = w
	if _wcache.has(id):
		return _wcache[id]
	var parts := id.split("~")
	if parts.size() != 2 or not _wcache.has(parts[0]) or not WVARIANTS.has(parts[1]):
		return {}
	var base: Dictionary = _wcache[parts[0]]
	var vd: Dictionary = WVARIANTS[parts[1]]
	var w := base.duplicate(true)
	var k := 0.6 + 0.2 * int(base["g"])
	var bf: Dictionary = w["buff"]
	for key in vd["buff"]:
		var v := float(vd["buff"][key])
		if key == "pierce":
			v = 1.0 + float(int(base["g"]) / 3)
		elif key == "shield":
			v = roundf(v / k)
		elif key == "luck":
			v = roundf(v * k)
		else:
			v *= k
		bf[key] = minf(float(bf[key]), v) if key == "shield" and bf.has(key) else float(bf.get(key, 0.0)) + v
	w["id"] = id
	w["var"] = parts[1]
	w["pre"] = vd["pre"]
	_wcache[id] = w
	return w


## 무기 이름(번역). 변종이면 "접두어 이름"
static func wname(w: Dictionary) -> String:
	if w.is_empty():
		return ""
	var nm := TranslationServer.translate(w["name"])
	if w.has("gpre"):
		nm = "%s %s" % [TranslationServer.translate(WGRADE_PRE[int(w["gpre"]) - 1]), nm]
	if w.has("pre"):
		nm = "%s %s" % [TranslationServer.translate(w["pre"]), nm]
	return nm


## 그림이 없는 추가 종류 무기가 빌려 쓸 그림: [같은 등급의 기본 종류 무기 id, 색]. 빌릴 것이 없으면 []
static var _wicon_cache := {}
static func wicon_base(w: Dictionary) -> Array:
	var t := String(w.get("type", ""))
	var ic: Array = WTYPES.get(t, {}).get("icon", [])
	if ic.is_empty():
		return []
	var key := "%s:%d" % [t, int(w["g"])]
	if not _wicon_cache.has(key):
		var best := ""
		for x in WEAPON_ITEMS:
			if x["type"] == ic[0] and (best == "" or int(x["g"]) == int(w["g"])):
				best = x["id"]
				if int(x["g"]) == int(w["g"]):
					break
		_wicon_cache[key] = best
	return [_wicon_cache[key], ic[1]]


## 무기 색: 변종 색, 아니면 등급 색
static func wcolor(w: Dictionary) -> Color:
	if w.has("var"):
		return WVARIANTS[w["var"]]["color"]
	return WGRADE_COLORS[int(w.get("g", 1)) - 1]


## 기본 무기 id에 확률 p로 무작위 변종을 붙인다
static func vary(id: String, p: float) -> String:
	if randf() >= p or id.contains("~"):
		return id
	var ids := variant_ids(String(witem(id).get("cls", "")))
	return id + "~" + ids[randi() % ids.size()]


## 그 직업 무기에 붙을 수 있는 변종 (꿰뚫는 변종은 투사체 직업만)
static func variant_ids(cls: String) -> Array[String]:
	if PIERCE_CLASSES.has(cls):
		return WVARIANT_IDS
	var out: Array[String] = []
	for v in WVARIANT_IDS:
		if v != "piercing":
			out.append(v)
	return out


## 무기 전체 개수 (기본 + 변종)
static func weapon_total() -> int:
	var n := 0
	for w in WEAPON_ITEMS:
		n += 1 + variant_ids(String(w["cls"])).size()
	return n


static func wprice(w: Dictionary) -> int:
	var p := float(WGRADE_PRICE[int(w["g"]) - 1])
	return int(p * (WVARIANT_PRICE if w.has("var") else 1.0))


# ---------- 판매, 융합 ----------
## 팔 때는 산 값의 15%(감가상각). 30%였을 때 판마다 줍는 장비를 팔면 상자 골드보다 많이 벌었다.
const SELL_RATE := 0.15
## 일반 장비 가치(등급별, 판매 가격 계산용)
const GEAR_VALUE: Array[int] = [30, 90, 270, 800, 2400]
## 세트 희귀 장비 가치
const SET_VALUE := 5000


static func sell_price(base: int) -> int:
	return maxi(1, int(base * SELL_RATE))


## 융합 재료 (Save.items). 융합석은 꼭 하나 필요하고, 나머지는 하나씩 더 넣을 수 있다.
const FUSE_MATS: Array[String] = ["fuse_star", "fuse_fate", "fuse_ward"]
const FUSE_MIN := 2
const FUSE_MAX := 5


## 융합 결과 확률. n: 넣은 아이템 수, mats: 함께 쓰는 재료(fuse_star 성공↑, fuse_fate 유니크↑, fuse_ward 너프 없음)
## 반환 {nerf, similar, up, unique} (합 1)
static func fuse_odds(n: int, mats: Array) -> Dictionary:
	var e := float(clampi(n, FUSE_MIN, FUSE_MAX) - FUSE_MIN)
	var uq := (0.03 + 0.025 * e) * (3.0 if mats.has("fuse_fate") else 1.0)
	var up := 0.2 + 0.08 * e + (0.15 if mats.has("fuse_star") else 0.0)
	var nerf := 0.0 if mats.has("fuse_ward") else maxf(0.05, 0.3 - 0.05 * e - (0.1 if mats.has("fuse_star") else 0.0))
	var sim := maxf(0.0, 1.0 - uq - up - nerf)
	return {"nerf": nerf, "similar": sim, "up": up, "unique": uq}


static func roll_fuse(odds: Dictionary) -> String:
	var r := randf()
	for k in ["unique", "up", "nerf", "similar"]:
		r -= float(odds[k])
		if r < 0.0:
			return k
	return "similar"


static func witems(cls: String, grade: int = 0) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for w in WEAPON_ITEMS:
		if w["cls"] == cls and (grade == 0 or int(w["g"]) == grade):
			out.append(w)
	return out


## 무기 등급 뽑기. stage: 1~, boss: 보스 드롭(조금 좋음), shop: 상점(전설 가능)
## 기본 가중치 하 60, 중 28, 상 9, 레어 2.5, 유니크 0.4(아주 드묾). 스테이지마다 높은 등급 쪽이 조금씩 늘어난다.
## 스테이지마다 나올 수 있는 가장 높은 등급(2026-12-24 "처음부터 좋은 아이템이 나오면 안 된다"). 깬 스테이지가 아니라 그 판의 스테이지 기준.
## 밸런스 측정의 "그때 장비"(main.LOADOUTS)와 맞춘다. 장비: 1~2스테이지 1등급, 3~4 2등급, 5~8 3등급, 9부터 4등급
static func gear_cap(stage: int) -> int:
	return 1 if stage <= 2 else (2 if stage <= 4 else (3 if stage <= 8 else 4))


## 무기: 1~2스테이지 중, 3~6 상, 7~10 레어, 11부터 유니크
static func wgrade_cap(stage: int) -> int:
	return 2 if stage <= 2 else (3 if stage <= 6 else (4 if stage <= 10 else 5))


## 세트 장비 드롭 배율: 1~2스테이지는 안 나오고 3~4스테이지는 드물다
static func unique_k(stage: int) -> float:
	return 0.0 if stage <= 2 else (0.3 if stage <= 4 else 1.0)


static func roll_wgrade(stage: int, boss: bool, shop: bool = false, luck: float = 0.0) -> int:
	var s := float(maxi(stage, 1) - 1)
	var w: Array[float] = [60.0, 28.0, 9.0 + 2.0 * s, 2.5 + 1.0 * s, 0.4 + 0.25 * s, 0.0]
	# 행운: 상 이상 등급 가중치가 행운%만큼 늘어난다
	var lm := luck_mult(luck)
	for i in [2, 3, 4]:
		w[i] *= lm
	if boss:
		w[0] = 10.0
		w[1] = 40.0
		w[2] *= 2.5
		w[3] *= 2.0
		w[4] *= 2.0
	if shop and stage >= 4:
		w[5] = 0.5 + 0.3 * (s - 3.0)
	var total := 0.0
	for v in w:
		total += v
	var r := randf() * total
	for i in w.size():
		r -= w[i]
		if r <= 0.0:
			return mini(i + 1, wgrade_cap(maxi(stage, 1)))
	return 1


## 종류 특성 + 아이템 buff를 합친 것 (shield는 짧은 쪽)
static func wbuff(w: Dictionary) -> Dictionary:
	var out := {}
	if w.is_empty():
		return out
	var srcs: Array = [WTYPES.get(w.get("type", ""), {}).get("buff", {}), w["buff"]]
	for b in srcs:
		for k in b:
			if k == "shield" and out.has(k):
				out[k] = minf(float(out[k]), float(b[k]))
			else:
				out[k] = float(out.get(k, 0.0)) + float(b[k])
	return out


static func wtype_name(w: Dictionary) -> String:
	return String(WTYPES.get(w.get("type", ""), {}).get("name", ""))


static func _sp_text(k: String, v: float) -> String:
	var d: Array = WEAPON_SP[k]
	var f := TranslationServer.translate(d[0])
	match d[1]:
		"p": return f % roundi(v * 100.0)
		"s": return f % roundi(v)
		_: return f % v


## 무기 능력치 설명 (번역된 문구로 만든다). 1줄: [종류] 능력치, 2줄~: ★ 특수 효과
static func weapon_stat_text(w: Dictionary) -> String:
	if w.is_empty():
		return ""
	var tr_ := TranslationServer
	var b := wbuff(w)
	var parts: Array[String] = []
	parts.append(tr_.translate("공격력 +%d%%") % int(w["atk"]))
	if int(w["spd"]) != 0:
		parts.append(tr_.translate("공격 속도 %+d%%") % int(w["spd"]))
	if b.has("crit"): parts.append(tr_.translate("치명타 +%d%%") % roundi(float(b["crit"]) * 100.0))
	if b.has("area"): parts.append(tr_.translate("범위 +%d%%") % roundi(float(b["area"]) * 100.0))
	if b.has("hp"): parts.append(tr_.translate("체력 +%d") % int(b["hp"]))
	if b.has("speed"): parts.append(tr_.translate("이동속도 +%d%%") % roundi(float(b["speed"]) * 100.0))
	if b.has("magnet"): parts.append(tr_.translate("자석 +%d%%") % roundi(float(b["magnet"]) * 100.0))
	if b.has("scdr"): parts.append(tr_.translate("기술 쿨타임 -%d%%") % roundi(float(b["scdr"]) * 100.0))
	if b.has("regen"): parts.append(tr_.translate("초당 회복 +%.1f") % float(b["regen"]))
	var tn := wtype_name(w)
	var out := ("[%s] " % tr_.translate(tn) if tn != "" else "") + ", ".join(parts)
	var sps: Array[String] = []
	for k in WEAPON_SP:
		if b.has(k):
			sps.append(_sp_text(k, float(b[k])))
	if not sps.is_empty():
		out += "\n★ " + ", ".join(sps)
	var tk: Dictionary = WTECH.get(w.get("type", ""), {})
	if not tk.is_empty():
		out += "\n◆ %s: %s" % [tr_.translate(tk["name"]), tr_.translate(tk["desc"])]
	return out


# ---------- 영구 강화 ----------
const UPGRADE_IDS: Array[String] = ["hp", "might", "speed", "magnet", "xp", "cooldown", "revive", "ult_cap", "luck", "res", "bag"]
const UPGRADES := {
	"cooldown": {"name": "명상", "desc": "기술·궁극기 쿨타임 -4%", "max": 5, "base": 300},
	"hp": {"name": "강인한 체력", "desc": "시작 체력 +10", "max": 5, "base": 200},
	"might": {"name": "단련된 근력", "desc": "공격력 +5%", "max": 5, "base": 300},
	"speed": {"name": "가벼운 발", "desc": "이동속도 +3%", "max": 5, "base": 240},
	"magnet": {"name": "탐욕", "desc": "자석 범위 +10%", "max": 3, "base": 200},
	"xp": {"name": "배움의 속도", "desc": "경험치 획득 +8%", "max": 5, "base": 300},
	"revive": {"name": "불사의 서약", "desc": "사망 시 체력 50%로 1회 부활", "max": 1, "base": 1200},
	"ult_cap": {"name": "궁극 수련", "desc": "판마다 궁극기 사용 +1회", "max": 3, "base": 1200},
	"luck": {"name": "행운", "desc": "행운 +5", "max": 5, "base": 400},
	"res": {"name": "기의 그릇", "desc": "기술 게이지 최대 +10, 게이지 회복 +10%", "max": 5, "base": 600},
	"bag": {"name": "큰 가방", "desc": "모든 직업 가방 +10칸", "max": 5, "base": 300},
}


# ---------- 가방 (직업마다 따로, 용량이 다르다) ----------
## 직업마다 가방 용량(칸). 힘 센 근접 직업이 많이 든다. 강화 "큰 가방" 1단계마다 +BAG_UPGRADE
const BAG_CAP := {"warrior": 60, "paladin": 55, "necromancer": 50, "elf": 45, "mage": 40}
const BAG_UPGRADE := 10
## 아이템 크기(칸): 무기는 종류, 장비는 부위마다. 낀 것은 가방을 차지하지 않는다
const WEAPON_SIZE := {"sword": 2, "axe": 2, "spear": 3, "greatsword": 3, "staff": 2, "wand": 1, "orb": 1, "tome": 1,
	"shortbow": 2, "longbow": 3, "crossbow": 2, "twinblade": 2, "mace": 2, "hammer": 3, "lance": 3, "sceptre": 2,
	"dagger": 1, "scythe": 3, "skullstaff": 2, "grimoire": 1,
	"katana": 2, "flail": 2, "halberd": 3, "gauntlet": 1, "rod": 2, "crystal": 1, "lantern": 1, "scroll": 1, "recurve": 2, "javelin": 3, "blowgun": 1, "chakram": 2, "morningstar": 2, "towershield": 3, "censer": 1, "holysword": 2, "bonewand": 1, "soulchain": 2, "urn": 1, "doll": 1}
const GEAR_SIZE := {"armor": 3, "helm": 2, "boots": 2, "offhand": 2, "gloves": 1, "ring": 1, "neck": 1}


## 아이템 하나의 크기. kind "w" 무기, "u" 장비
static func item_size(kind: String, id: String) -> int:
	if kind == "w":
		var w := witem(id)
		return int(WEAPON_SIZE.get(str(w.get("type", "")), 2)) if not w.is_empty() else 0
	var u := unique(id)
	return int(GEAR_SIZE.get(str(u.get("kind", "")), 1)) if not u.is_empty() else 0


static func upgrade_cost(id: String, lvl: int) -> int:
	return int(UPGRADES[id]["base"]) * (lvl + 1)


static func weapon_level_desc(id: String, l: int) -> String:
	match id:
		"slash":
			return "양쪽으로 벤다" if l == 4 else "공격력과 범위 증가"
		"orbit":
			return "검 1개 추가" if l % 2 == 0 else "공격력과 회전속도 증가"
		"arrow":
			if l % 3 == 0:
				return "화살 1발 추가, 관통 +1"
			return "공격력 증가"
		"lightning":
			return "연쇄 +1, 공격력 증가"
		"axe":
			return "도끼 1개 추가" if l % 3 == 0 else "공격력 증가"
		"fissure":
			return "갈래 1개 추가" if l % 3 == 0 else "길이와 공격력 증가, 쿨다운 감소"
		"shield":
			return "공격력, 밀쳐내기 증가, 쿨다운 감소"
		"fireball":
			return "화염구 1개 추가" if l % 3 == 0 else "폭발 범위와 불길 증가"
		"frost":
			return "얼음 폭발 1개 추가" if l % 3 == 0 else "범위와 둔화 증가"
		"trap":
			return "한 번에 던지는 덫 +1" if l % 3 == 0 else "최대 덫 +1, 피해와 속박 시간 증가"
		"wolf":
			return "늑대 1마리 추가" if l % 3 == 0 else "공격력과 속도 증가"
		"orb":
			return "구 1개 추가" if l % 3 == 0 else "공격력과 폭발 범위 증가"
		"hammer":
			return "망치 1개 추가" if l % 3 == 0 else "공격력과 거리 증가"
		"aura":
			return "범위, 피해, 회복 증가"
		"sanctuary":
			return "작은 성역 1개 추가" if l % 3 == 0 else "성역 범위와 지속 시간 증가"
		"bonespear":
			return "창 1개 추가" if l % 3 == 0 else "공격력과 관통 증가"
		"skeleton":
			if l == 3:
				return "해골 전사로 진화: 공격력 ×1.4, 더 오래 산다"
			if l == 5:
				return "해골 기사로 진화: 공격력 ×1.9, 내려치면 둘레도 맞는다"
			return "한 번에 일으키는 시체 +1, 최대 수 +1" if l % 3 == 0 else "해골 공격력 증가, 쿨타임 감소"
		"corpse":
			return "동시 폭발 +1" if l % 3 == 0 else "폭발 피해 증가"
		_:
			return "공격력 증가"


## 레벨 25부터 필요 경험치를 더 가파르게(2026-12-14 "스테이지 후반에 데미지가 너무 높아진다"):
## 뒤 스테이지는 처치 수가 많아 한 판에 레벨 100~230까지 올랐고, 레벨마다 오르는 능력치 때문에 공격력이 10~30배가 됐다.
## 1스테이지(레벨 25~30에 끝)는 거의 그대로다.
const XP_LATE_LV := 25
const XP_LATE_K := 1.0
static func xp_needed(level: int) -> int:
	var late := maxf(0.0, float(level - XP_LATE_LV))
	return int(4 + level * 4 + pow(level, 1.5) + XP_LATE_K * late * late)


# ---------- 업적 ----------
## kind가 있으면 수치(goal)로 자동 판정하고, 없으면 해당 이벤트에서 Ach.unlock(id)을 직접 호출한다.
const ACHIEVEMENTS: Array[Dictionary] = [
	{"id": "first_blood", "name": "첫 사냥", "desc": "몬스터를 처음 처치한다", "kind": "total_kills", "goal": 1},
	{"id": "kills_1000", "name": "사냥꾼", "desc": "누적 1,000마리 처치", "kind": "total_kills", "goal": 1000},
	{"id": "kills_10000", "name": "학살자", "desc": "누적 10,000마리 처치", "kind": "total_kills", "goal": 10000},
	{"id": "run_kills_500", "name": "한 판의 폭풍", "desc": "한 판에서 500마리 처치", "kind": "run_kills", "goal": 500},
	{"id": "elite_10", "name": "엘리트 사냥꾼", "desc": "엘리트 몬스터 누적 10마리 처치", "kind": "elites", "goal": 10},
	{"id": "survive_5", "name": "버티기", "desc": "한 판에서 5분 생존", "kind": "run_time", "goal": 300},
	{"id": "survive_10", "name": "생존 전문가", "desc": "한 판에서 10분 생존", "kind": "run_time", "goal": 600},
	{"id": "level_10", "name": "성장하는 사냥꾼", "desc": "한 판에서 레벨 10 달성", "kind": "run_level", "goal": 10},
	{"id": "level_25", "name": "경지에 오른 자", "desc": "한 판에서 레벨 25 달성", "kind": "run_level", "goal": 25},
	{"id": "rich", "name": "부자", "desc": "누적 골드 1,000G 획득", "kind": "total_gold", "goal": 1000},
	{"id": "max_weapon", "name": "무기 마스터", "desc": "무기 하나를 Lv8로 강화한다"},
	{"id": "evolve_1", "name": "첫 진화", "desc": "무기를 진화시킨다", "kind": "evolve_count", "goal": 1},
	{"id": "evolve_all", "name": "모든 진화", "desc": "서로 다른 무기 3종을 진화시킨다(누적)", "kind": "evolve_count", "goal": 3},
	{"id": "full_gear", "name": "완전 무장", "desc": "장비 6칸을 모두 채운다"},
	{"id": "legend_item", "name": "전설의 수집가", "desc": "전설 등급 장비를 착용한다"},
	{"id": "forge_1", "name": "대장장이", "desc": "대장간에서 장비를 처음 합성한다"},
	{"id": "ult_1", "name": "필살", "desc": "궁극기를 처음 사용한다"},
	{"id": "mythic", "name": "신화의 탄생", "desc": "신화 등급 장비를 만든다"},
	{"id": "revive", "name": "불사의 서약", "desc": "부활 능력으로 되살아난다"},
	{"id": "boss_0", "name": "해골왕 처치", "desc": "해골왕을 쓰러뜨린다"},
	{"id": "boss_1", "name": "도살자 처치", "desc": "도살자를 쓰러뜨린다"},
	{"id": "boss_2", "name": "거미 여왕 처치", "desc": "거미 여왕을 쓰러뜨린다"},
	{"id": "boss_3", "name": "서리 리치 처치", "desc": "서리 리치를 쓰러뜨린다"},
	{"id": "boss_4", "name": "화염 골렘 처치", "desc": "화염 골렘을 쓰러뜨린다"},
	{"id": "boss_5", "name": "마왕 처치", "desc": "마왕을 쓰러뜨린다"},
	{"id": "stage_1", "name": "첫 정복", "desc": "스테이지를 처음 클리어한다", "kind": "victories", "goal": 1},
	{"id": "clear", "name": "던전 정복", "desc": "마지막 스테이지 마왕의 옥좌를 클리어한다"},
	{"id": "spirit_1", "name": "정령의 친구", "desc": "정령과 처음 계약한다"},
	{"id": "spirit_max", "name": "각성", "desc": "정령 하나를 Lv5 각성 모습까지 키운다"},
	{"id": "unique_w", "name": "전설의 무기고", "desc": "유니크 등급 이상의 무기를 얻는다"},
]


# ---------- 캐릭터 ----------
## 캐릭터 추가: 이 배열에 항목을 넣으면 선택 화면과 게임에 자동 반영된다.
## sprite: 아틀라스 애니메이션 접두어(`{sprite}_idle_0` 등). 없으면 전사 스프라이트에 tint를 입혀 임시로 쓴다.
## 능력치: hp(+최대 체력), might/speed/area/magnet(+비율), cdr(쿨다운 배율), crit(+확률), taken(받는 피해 배율)
const CHARACTERS: Array[Dictionary] = [
	{"id": "warrior", "name": "전사", "desc": "단단한 갑옷을 두른 근접 전사", "trait": "강인함: 최대 체력 +80, 받는 피해 -15%",
		"weapon": "slash", "cost": 0, "sprite": "hero", "tint": Color(1, 1, 1),
		"hp": 80.0, "might": 0.0, "speed": 0.0, "area": 0.0, "magnet": 0.0, "cdr": 1.0, "crit": 0.0, "taken": 0.85},
	{"id": "mage", "name": "마법사", "desc": "넓은 범위를 휩쓰는 원소술사", "trait": "마력: 공격력 +10%, 범위 +10%, 쿨다운 -5%, 최대 체력 -30. 마나 방패: 받는 피해 35%를 마나로 막는다",
		"weapon": "orb", "cost": 800, "sprite": "hero_mage", "tint": Color(0.78, 0.62, 1.0),
		"hp": -30.0, "might": 0.1, "speed": 0.0, "area": 0.1, "magnet": 0.0, "cdr": 0.95, "crit": 0.0, "taken": 1.0},
	{"id": "elf", "name": "엘프", "desc": "날렵한 숲의 궁수", "trait": "명사수: 치명타 +10%, 이동속도 +12%, 자석 범위 +30%, 최대 체력 +20",
		"weapon": "arrow", "cost": 1200, "sprite": "hero_elf", "tint": Color(0.62, 1.0, 0.62),
		"hp": 20.0, "might": 0.0, "speed": 0.12, "area": 0.0, "magnet": 0.3, "cdr": 1.0, "crit": 0.0, "taken": 1.0},
	{"id": "paladin", "name": "성전사", "desc": "불굴의 수호자. 버티며 반격한다", "trait": "수호: 최대 체력 +120, 받는 피해 -10%, 공격력 +25%, 이동속도 -10%",
		"weapon": "hammer", "cost": 1600, "sprite": "hero_paladin", "tint": Color(1.0, 0.92, 0.65),
		"hp": 120.0, "might": 0.25, "speed": -0.1, "area": 0.0, "magnet": 0.0, "cdr": 1.0, "crit": 0.0, "taken": 0.9},
	{"id": "necromancer", "name": "네크로맨서", "desc": "군단을 부리는 사령술사. 혼자는 약하다", "trait": "사령: 공격력 -10%, 자석 범위 +20%",
		"weapon": "skeleton", "cost": 2000, "sprite": "hero_necromancer", "tint": Color(0.62, 0.95, 0.68),
		"hp": 0.0, "might": -0.1, "speed": 0.0, "area": 0.0, "magnet": 0.2, "cdr": 1.0, "crit": 0.0, "taken": 1.0}
]


## 직업 전용 무기
## 강화 점수를 받는 레벨(2026-12-13): 직업마다 다르다. 표 뒤로는 main.GROW_LATE_STEP 레벨마다 하나.
## 전사 꾸준히, 마법사 초반 느리고 중반부터, 엘프 초반 빠르고 뒤로 갈수록 드물게, 성전사 초반 빠름(판이 길다), 네크로맨서 늦게 시작(군단이 대신 싸운다)
const CLASS_GROW_LV := {
	"warrior": [3, 6, 9, 13, 17, 21, 26, 31, 36, 42, 48, 55],
	"mage": [4, 7, 10, 13, 16, 20, 24, 28, 33, 38, 44, 50],
	"elf": [2, 4, 7, 10, 14, 18, 23, 29, 35, 42, 50, 58],
	"paladin": [2, 4, 6, 9, 12, 16, 20, 25, 30, 36, 43, 50],
	"necromancer": [5, 8, 11, 14, 18, 22, 26, 31, 36, 42, 48, 55],
}
const CLASS_WEAPONS := {
	"warrior": ["slash", "axe", "fissure"], "mage": ["orb", "fireball", "frost"], "elf": ["arrow", "trap", "wolf"],
	"paladin": ["hammer", "aura", "sanctuary"], "necromancer": ["bonespear", "skeleton", "corpse"],
}
## 직업마다 치명타(2026-12-12): p 기본 확률(공통 8%에 더함), x 치명타 피해 배율(무기·장비 치명타 피해는 여기에 더함),
## col 치명타 숫자·섬광 색, desc 특징(선택 화면). 특징 동작은 main.hit
const CLASS_CRIT := {
	"warrior": {"p": 0.04, "x": 2.2, "col": Color(1.0, 0.42, 0.22), "desc": "분노가 찰수록 치명타 확률이 오른다(최대 +12%)"},
	"mage": {"p": 0.0, "x": 2.6, "col": Color(0.78, 0.55, 1.0), "desc": "치명타가 드물지만 한 방이 가장 크다"},
	"elf": {"p": 0.10, "x": 1.9, "col": Color(0.55, 1.0, 0.4), "desc": "치명타가 가장 잦고, 멀리 있는 적일수록 치명타 피해가 크다(최대 +40%)"},
	"paladin": {"p": 0.03, "x": 2.0, "col": Color(1.0, 0.88, 0.45), "desc": "치명타를 넣을 때 체력을 조금 회복한다"},
	"necromancer": {"p": 0.05, "x": 2.0, "col": Color(0.45, 1.0, 0.6), "desc": "치명타를 맞은 적은 저주에 걸려 3초 동안 더 아프게 맞는다"},
}
## 직업 고유 시스템 (선택 화면과 HUD 게이지에 표시)
const CLASS_SYSTEM := {
	"warrior": {"name": "분노", "color": Color(1.0, 0.3, 0.2),
		"desc": "피해를 받거나 가까이서 처치하면 분노가 쌓인다. 분노가 높을수록 공격력과 공격 속도가 오른다. 가득 차는 순간 포효 충격파로 주변을 밀쳐낸다. 가만히 있으면 식는다.",
		"play": "적 무리 한가운데로 뛰어든다", "weak": "원거리 공격이 약하다"},
	"mage": {"name": "원소", "color": Color(0.7, 0.6, 1.0),
		"desc": "불, 얼음, 번개가 적에게 남는다. 다른 원소로 연달아 맞히면 반응이 터진다 (불+얼음 증기 폭발, 불+번개 과부하, 얼음+번개 초전도).",
		"play": "거리를 두고 반응을 터뜨린다", "weak": "체력이 가장 낮다"},
	"elf": {"name": "집중", "color": Color(0.5, 0.85, 1.0),
		"desc": "멈춰 있으면 집중이 빨리 쌓이고, 가득 차면 강한 관통 사격을 쏜다. 계속 달리면 점점 빨라진다.",
		"play": "치고 빠지며 적을 끌고 다닌다", "weak": "둘러싸이면 위험하다"},
	"paladin": {"name": "신앙", "color": Color(1.0, 0.86, 0.3),
		"desc": "처치할 때마다 신앙이 쌓이고, 공격을 받는 순간 신앙을 써서 피해를 막는다(2초마다 한 번).",
		"play": "제자리를 지키며 적을 오라 안으로 끌어들인다", "weak": "느리고 사거리가 짧다"},
	"necromancer": {"name": "시체", "color": Color(0.55, 1.0, 0.55),
		"desc": "적이 죽은 자리에 시체가 남는다. 시체로 해골 병사를 일으키거나 터뜨린다. 공격을 받으면 가까운 해골이 부서지며 피해를 대신 받는다.",
		"play": "하수인 뒤에 숨어 시체를 관리한다", "weak": "본인 공격이 가장 약하다"},
}
## 궁극기: 별도 키(Space, F)로 쓴다. cd: 기본 쿨타임(초). 판을 시작할 때와 보스가 나올 때 바로 준비된다.
const ULT_KEY := "Space"
const ULTS := {
	"quake": {"name": "대지 분쇄", "cd": 90.0, "desc": "내리찍어 주변 적에게 큰 피해를 주고 기절시킨다. 분노를 모두 써서 더 강해진다"},
	"meteor": {"name": "메테오", "cd": 120.0, "desc": "3초간 화면 곳곳에 운석을 떨어뜨린다"},
	"storm": {"name": "화살 폭풍", "cd": 110.0, "desc": "4초간 주변 모든 적에게 화살을 쏟아붓는다"},
	"divine": {"name": "신의 심판", "cd": 100.0, "desc": "3초간 무적, 적들 위로 빛기둥이 떨어진다"},
	"legion": {"name": "사령의 군단", "cd": 120.0, "desc": "8초간 해골 대군을 불러낸다"},
}
const CHAR_ULT := {"warrior": "quake", "mage": "meteor", "elf": "storm", "paladin": "divine", "necromancer": "legion"}

## 직업 기술: 직업마다 3개, 별도 키(Q, E, R 또는 1, 2, 3)로 쓴다. actives.gd가 처리한다.
## cd: 기본 쿨타임(초). 기술 가속(시간의 모래시계, 투구, 명상)이 줄인다.
## 아이콘: 정식 그림 `skill_icon_<id>`가 아틀라스에 있으면 그것, 없으면 tmp 그림에 color를 입혀 쓴다.
const SKILL_KEYS: Array[String] = ["Q", "E", "R"]
## 기술 칸이 열리는 레벨은 직업마다 다르다: SKILL_LV (아래)
## 기술 자원: 기술은 쿨타임과 함께 자원을 쓴다. 직업마다 자원의 성격이 다르다.
##   투기(전사, 성전사): 싸우면 차오른다(처치, 적중, 피격). 싸움을 멈추면 천천히 식는다.
##   마나(마법사, 엘프): 저절로 천천히 차고, 마나 물약(정예·일반 처치 드롭, 물약 주머니)으로 채운다.
##   영혼(네크로맨서): 가까이에서 죽은 적의 영혼을 거둔다. 저절로 차지 않고 식지도 않는다.
##   가득 차면(full): 다음 기술 1회는 자원을 쓰지 않고 위력 +30%, 그리고 가득 찬 동안 직업마다 다른 효과가 켜진다.
const RESOURCES := {
	"fury": {"name": "투기", "color": Color(1.0, 0.55, 0.2), "desc": "싸우면 차오른다(처치·피격). 싸움을 멈추면 식는다.",
		"full": "투기 해방: 1.5초마다 몸에서 검기 충격파"},
	"holy": {"name": "신성력", "color": Color(1.0, 0.9, 0.45), "desc": "적을 쓰러뜨리고 공격을 버틸수록 쌓인다. 식지 않는다.",
		"full": "축복: 초당 체력 1.5% 회복"},
	"mana": {"name": "마나", "color": Color(0.35, 0.6, 1.0), "desc": "천천히 차오르고 마나 물약으로 채운다.",
		"full": "마력 과충전: 1.2초마다 가까운 적에게 비전 화살"},
	"stamina": {"name": "기력", "color": Color(0.5, 1.0, 0.55), "desc": "움직이면 빨리 차고 멈추면 천천히 찬다.",
		"full": "질풍: 이동속도 +15%, 치명타 +10%"},
	"soul": {"name": "영혼", "color": Color(0.6, 1.0, 0.65), "desc": "가까이에서 죽은 적의 영혼을 거둔다. 저절로 차지 않는다.",
		"full": "영혼 폭풍: 1초마다 영혼이 가까운 적을 덮친다"},
}
const CLASS_RES := {"warrior": "fury", "paladin": "holy", "mage": "mana", "elf": "stamina", "necromancer": "soul"}
## 기술 칸마다 드는 자원 (Q, E, R)
const SKILL_COST: Array[float] = [20.0, 35.0, 50.0]
const RES_MAX := 100.0
## 마나 물약 하나로 채우는 마나, 물약 주머니에 가져가는 최대 개수
const POTION_MANA := 45.0
## 판 중에 줍는 회복 물약: 최대 체력의 25%를 바로 회복 (모든 직업)
const POTION_HEAL := 0.25
## 직업 기본 체력 회복(초당). 근접·신성 직업은 버티며 싸우고, 원거리·마법 직업은 거의 회복하지 않는다.
## 체력 능력치(vit)도 1당 +0.02/초를 더하고, 체력 성장은 직업마다 다르다(CLASS_STATS)
const CLASS_REGEN := {"warrior": 0.45, "paladin": 0.6, "elf": 0.25, "mage": 0.12, "necromancer": 0.08}
const POTION_BELT := 3

## 궁극기 횟수: 판마다 정해진 횟수만 쓸 수 있다(쿨타임도 있다).
## 늘리는 법: 궁극 수련(영구 강화), 궁극 두루마리(상점 소모품, 다음 판), 보스 출현(+1), 궁극의 결정(정예·보스 드롭)
const ULT_BASE_CHARGES := 3
const ULT_CHARGE_CAP := 9

## 행운: 1점마다 드롭 확률 +1%(무기, 유물, 장비 상자, 물약, 궁극의 결정), 골드 +0.5%, 치명타 +0.05%, 무기 등급이 조금 좋아진다.
## 출처: 행운의 클로버(패시브 카드), 행운(영구 강화), 반지, 무기 종류·전설 무기, 행운의 부적(상점 소모품), 출석 보상
static func luck_mult(luck: float) -> float:
	return 1.0 + maxf(luck, 0.0) / 100.0

## 상점 소모품: Save.items에 개수로 쌓인다. 판을 시작할 때 쓴다.
const CONSUMABLES := {
	"ult_scroll": {"name": "궁극 두루마리", "desc": "다음 판 궁극기 사용 +1회", "cost": 520},
	"potion": {"name": "기술 물약", "desc": "물약 주머니에 넣어 간다(판마다 3개). 기술 게이지가 모자라면 자동으로 마신다", "cost": 80},
	"luck_charm": {"name": "행운의 부적", "desc": "다음 판 행운 +25", "cost": 380},
	"fuse_stone": {"name": "융합석", "desc": "대장간 융합에 꼭 필요하다(한 번에 1개). 보스가 떨어뜨린다", "cost": 220, "fuse": true},
	"fuse_star": {"name": "별빛 촉매", "desc": "융합할 때 넣으면 등급 상승 +15%, 너프 -10%", "cost": 600, "fuse": true},
	"fuse_fate": {"name": "운명의 촉매", "desc": "융합할 때 넣으면 유니크 확률 3배", "cost": 1350, "fuse": true},
	"fuse_ward": {"name": "보호 부적", "desc": "융합할 때 넣으면 너프가 나오지 않는다", "cost": 900, "fuse": true},
	"spirit_call": {"name": "정령의 부름", "desc": "무료 3판 뒤에도 정령과 한 판 더. 판 중에 주우면 바로 돌아온다", "cost": 450},
}
## 정령은 하루에 SPIRIT_DAILY판까지 무료로 데려간다. 그 뒤로는 판마다 정령의 부름 1개(상점, 정예·보스 드롭)
const SPIRIT_DAILY := 3
const CONSUMABLE_IDS: Array[String] = ["ult_scroll", "potion", "luck_charm", "spirit_call", "fuse_stone", "fuse_star", "fuse_fate", "fuse_ward"]
## 직업 기술 후보: 직업마다 칸(Q, E, R)마다 4개, 모두 60개. 칸이 열리면 후보 4개 중 무작위 3장을 보여 주고 하나를 고른다.
## 기술마다 진화가 한 번 있다(evo, evo_desc). 고른 기술·진화는 그 판에서만 유지된다. 설계: docs/plans/2026-12-09-class-skills-list.md
## 아이콘: 정식 그림 `skill_icon_<id>`, 없으면 tmp 그림에 color. 카드 장면 그림: res://assets/skillart/<id>.png
const SKILL_DEFS := {
	"bash": {"id": "bash", "cls": "warrior", "slot": 0, "name": "방패 돌진", "cd": 10.0, "tmp": "icon_shield", "color": Color(0.75, 0.88, 1.0),
		"desc": "이동하는 방향으로 돌진해 부딪힌 적을 크게 밀쳐내고 기절시킨다. 돌진 중 무적. 분노 +10",
		"evo": "성채 돌진", "evo_desc": "거리 1.5배, 끝에서 충격파, 기절 2배"},
	"hook": {"id": "hook", "cls": "warrior", "slot": 0, "name": "사슬 갈고리", "cd": 10.0, "tmp": "icon_shield", "color": Color(0.85, 0.8, 0.75),
		"desc": "가장 센 적(정예 우선)을 끌어와 기절시킨다. 분노 +15",
		"evo": "쌍사슬", "evo_desc": "두 마리를 끌어오고, 끌려온 자리에서 충격이 터진다"},
	"rift": {"id": "rift", "cls": "warrior", "slot": 0, "name": "대지 가르기", "cd": 9.0, "tmp": "icon_might", "color": Color(1.0, 0.6, 0.35),
		"desc": "앞으로 땅을 갈라 일직선 충격파를 보낸다",
		"evo": "대지 균열", "evo_desc": "세 갈래 충격파, 갈라진 땅이 2초 남아 피해"},
	"parry": {"id": "parry", "cls": "warrior", "slot": 0, "name": "철벽 반격", "cd": 10.0, "tmp": "icon_shield", "color": Color(0.9, 0.9, 1.0),
		"desc": "1.5초간 방패를 든다. 그동안 맞으면 피해를 막고 주변을 반격 베기. 분노 +15",
		"evo": "완벽한 반격", "evo_desc": "막는 동안 무적, 반격 범위 2배"},
	"whirl": {"id": "whirl", "cls": "warrior", "slot": 1, "name": "회오리 베기", "cd": 22.0, "tmp": "icon_orbit_blade", "color": Color(1.0, 0.8, 0.55),
		"desc": "3초간 돌며 주변을 계속 벤다. 이동속도 +20%",
		"evo": "폭풍 칼날", "evo_desc": "5초, 범위 +40%, 주변 적을 안쪽으로 끌어당긴다"},
	"slam": {"id": "slam", "cls": "warrior", "slot": 1, "name": "대지 강타", "cd": 20.0, "tmp": "icon_might", "color": Color(1.0, 0.7, 0.4),
		"desc": "땅을 내리쳐 큰 원형 충격을 일으키고 2초 기절시킨다",
		"evo": "지각 붕괴", "evo_desc": "두 번 내리친다(두 번째가 더 크다)"},
	"bloodlust": {"id": "bloodlust", "cls": "warrior", "slot": 1, "name": "피의 갈증", "cd": 24.0, "tmp": "icon_might", "color": Color(1.0, 0.3, 0.35),
		"desc": "6초간 때릴 때마다 체력을 흡수한다. 분노가 많을수록 강하다",
		"evo": "피의 군주", "evo_desc": "흡수량 2배, 체력이 가득 차면 넘친 만큼 보호막"},
	"combo": {"id": "combo", "cls": "warrior", "slot": 1, "name": "연속 베기", "cd": 18.0, "tmp": "icon_might", "color": Color(1.0, 0.5, 0.45),
		"desc": "앞으로 세 번 연달아 베고 마지막 타격에 충격파",
		"evo": "광폭 연격", "evo_desc": "다섯 번 베기, 마지막 충격파 2배"},
	"warcry": {"id": "warcry", "cls": "warrior", "slot": 2, "name": "전투 함성", "cd": 36.0, "tmp": "icon_might", "color": Color(1.0, 0.4, 0.3),
		"desc": "주변 적을 밀쳐내고 분노 +50, 5초간 받는 피해 -30%",
		"evo": "군주의 함성", "evo_desc": "범위 +50%, 7초간 피해 -40%, 주변 적이 겁먹고 도망"},
	"berserk": {"id": "berserk", "cls": "warrior", "slot": 2, "name": "광전사", "cd": 40.0, "tmp": "icon_might", "color": Color(1.0, 0.25, 0.2),
		"desc": "8초간 공격속도 +50%, 이동속도 +20%, 받는 피해 +20%",
		"evo": "불멸의 광전사", "evo_desc": "지속 중 체력이 1 아래로 떨어지지 않고, 받는 피해 증가가 없다"},
	"execute": {"id": "execute", "cls": "warrior", "slot": 2, "name": "처형", "cd": 38.0, "tmp": "icon_crit", "color": Color(0.95, 0.85, 0.7),
		"desc": "주변에서 체력 30% 이하인 적을 즉사시킨다(정예·보스는 큰 피해). 처치마다 쿨타임 감소",
		"evo": "단두대", "evo_desc": "기준 40%, 처형할 때마다 분노 +5"},
	"banner": {"id": "banner", "cls": "warrior", "slot": 2, "name": "전쟁 깃발", "cd": 40.0, "tmp": "icon_might", "color": Color(1.0, 0.45, 0.3),
		"desc": "깃발을 꽂아 8초간 그 안에서 공격력 +30%, 분노가 계속 찬다",
		"evo": "정복자의 깃발", "evo_desc": "범위 2배, 안의 적은 느려진다"},
	"blink": {"id": "blink", "cls": "mage", "slot": 0, "name": "점멸", "cd": 12.0, "tmp": "icon_lightning", "color": Color(1.0, 0.92, 0.4),
		"desc": "이동 방향으로 순간이동한다. 떠난 자리에 번개가 터진다",
		"evo": "번개 이동", "evo_desc": "두 번 연속 쓸 수 있고(충전 2), 떠난 자리 폭발 2배"},
	"firewall": {"id": "firewall", "cls": "mage", "slot": 0, "name": "화염 장벽", "cd": 12.0, "tmp": "icon_fireball", "color": Color(1.0, 0.55, 0.25),
		"desc": "뒤쪽에 4초간 불길 벽을 세운다. 지나는 적은 화상",
		"evo": "지옥불 고리", "evo_desc": "벽 대신 주변을 두르는 불길 고리 5초"},
	"manashield": {"id": "manashield", "cls": "mage", "slot": 0, "name": "마나 방패", "cd": 14.0, "tmp": "icon_orb", "color": Color(0.45, 0.7, 1.0),
		"desc": "3초간 받는 피해를 마나로 막는다",
		"evo": "비전 거울", "evo_desc": "막은 피해의 일부를 마력탄으로 되쏜다"},
	"iceslide": {"id": "iceslide", "cls": "mage", "slot": 0, "name": "얼음 미끄럼", "cd": 11.0, "tmp": "icon_frost", "color": Color(0.6, 0.88, 1.0),
		"desc": "앞으로 빠르게 미끄러지며 지나간 자리에 얼음 길을 남긴다(적 느려짐)",
		"evo": "빙결 질주", "evo_desc": "지나간 길 위의 적을 1초 얼린다"},
	"ball": {"id": "ball", "cls": "mage", "slot": 1, "name": "번개 구체", "cd": 20.0, "tmp": "icon_orb", "color": Color(1.0, 0.95, 0.5),
		"desc": "천천히 나아가며 4초간 주변 적을 감전시키는 구체",
		"evo": "뇌운", "evo_desc": "구체 2개, 지나간 길에 번개가 떨어진다"},
	"chain": {"id": "chain", "cls": "mage", "slot": 1, "name": "연쇄 번개", "cd": 18.0, "tmp": "icon_lightning", "color": Color(0.95, 0.95, 0.55),
		"desc": "적 12마리를 튕겨 다닌다. 튕길수록 강해진다",
		"evo": "폭풍 사슬", "evo_desc": "20마리, 맞은 적 1초 기절"},
	"pillar": {"id": "pillar", "cls": "mage", "slot": 1, "name": "불기둥", "cd": 20.0, "tmp": "icon_fireball", "color": Color(1.0, 0.5, 0.2),
		"desc": "적이 모인 곳에 불기둥 5개를 차례로 세운다",
		"evo": "화산 분출", "evo_desc": "불기둥 8개, 기둥 자리에 용암 웅덩이 3초"},
	"missile": {"id": "missile", "cls": "mage", "slot": 1, "name": "비전 미사일", "cd": 16.0, "tmp": "icon_orb", "color": Color(0.75, 0.5, 1.0),
		"desc": "가까운 적들을 쫓아가는 마력탄 8발",
		"evo": "비전 폭풍", "evo_desc": "16발, 맞힐 때마다 마나 회복"},
	"prison": {"id": "prison", "cls": "mage", "slot": 2, "name": "얼음 감옥", "cd": 30.0, "tmp": "icon_frost", "color": Color(0.55, 0.85, 1.0),
		"desc": "주변 적을 2초간 얼리고 얼음 원소를 남긴다",
		"evo": "영구 동토", "evo_desc": "3초 얼림, 얼음이 깨질 때 파편 피해"},
	"blizzard": {"id": "blizzard", "cls": "mage", "slot": 2, "name": "눈보라", "cd": 34.0, "tmp": "icon_frost", "color": Color(0.75, 0.9, 1.0),
		"desc": "6초간 넓은 눈보라. 적을 느리게 하고 계속 피해",
		"evo": "절대 영도", "evo_desc": "9초, 끝날 때 범위 안 적을 모두 얼린다"},
	"overload": {"id": "overload", "cls": "mage", "slot": 2, "name": "원소 폭주", "cd": 40.0, "tmp": "icon_orb", "color": Color(1.0, 0.6, 0.9),
		"desc": "8초간 원소 효과 2배, 마나 소모 0",
		"evo": "원소 지배", "evo_desc": "12초, 공격마다 세 원소가 모두 적용된다"},
	"gravity": {"id": "gravity", "cls": "mage", "slot": 2, "name": "중력 구체", "cd": 38.0, "tmp": "icon_orb", "color": Color(0.65, 0.35, 1.0),
		"desc": "4초간 적을 한곳으로 빨아들인 뒤 폭발",
		"evo": "사건의 지평선", "evo_desc": "6초, 폭발 피해 2배"},
	"vault": {"id": "vault", "cls": "elf", "slot": 0, "name": "후퇴 사격", "cd": 12.0, "tmp": "icon_arrow", "color": Color(0.7, 1.0, 0.7),
		"desc": "적에게서 뒤로 뛰며 부채꼴로 관통 화살 7발을 쏜다",
		"evo": "바람의 춤", "evo_desc": "화살 12발, 뛰는 거리 +50%"},
	"windwalk": {"id": "windwalk", "cls": "elf", "slot": 0, "name": "바람 걸음", "cd": 12.0, "tmp": "icon_arrow", "color": Color(0.75, 1.0, 0.85),
		"desc": "3초간 이동속도 +50%, 그동안 공격을 회피한다",
		"evo": "질풍", "evo_desc": "5초, 지나간 자리에 바람 칼날"},
	"bombtrap": {"id": "bombtrap", "cls": "elf", "slot": 0, "name": "폭발 덫", "cd": 11.0, "tmp": "icon_trap", "color": Color(1.0, 0.85, 0.4),
		"desc": "발밑에 덫 3개를 깐다. 밟으면 폭발",
		"evo": "덫의 달인", "evo_desc": "덫 5개, 폭발 뒤 뿌리가 1초 묶는다"},
	"shadowroll": {"id": "shadowroll", "cls": "elf", "slot": 0, "name": "그림자 구르기", "cd": 10.0, "tmp": "icon_arrow", "color": Color(0.75, 0.5, 1.0),
		"desc": "이동 방향으로 구르며 잔상을 남긴다. 적이 잔상을 노린다",
		"evo": "환영 분신", "evo_desc": "잔상이 3초간 화살을 쏜다"},
	"snipe": {"id": "snipe", "cls": "elf", "slot": 1, "name": "관통 저격", "cd": 24.0, "tmp": "icon_crit", "color": Color(0.6, 0.9, 1.0),
		"desc": "가장 강한 적에게 강한 관통 사격 3발. 집중이 가득 찬다",
		"evo": "사냥꾼의 일격", "evo_desc": "5발, 정예·보스 피해 +50%"},
	"arrowrain": {"id": "arrowrain", "cls": "elf", "slot": 1, "name": "화살비", "cd": 20.0, "tmp": "icon_arrow", "color": Color(0.85, 1.0, 0.6),
		"desc": "적이 모인 곳에 3초간 화살 폭우",
		"evo": "별똥 화살비", "evo_desc": "5초, 범위 +50%"},
	"poisonarrow": {"id": "poisonarrow", "cls": "elf", "slot": 1, "name": "독 화살", "cd": 22.0, "tmp": "icon_arrow", "color": Color(0.6, 1.0, 0.35),
		"desc": "5초간 모든 화살이 독을 남기고 주변으로 퍼진다",
		"evo": "맹독", "evo_desc": "독이 최대 5번 겹쳐 쌓여 피해가 커진다"},
	"bigarrow": {"id": "bigarrow", "cls": "elf", "slot": 1, "name": "거대 관통 화살", "cd": 18.0, "tmp": "icon_arrow", "color": Color(0.8, 1.0, 0.5),
		"desc": "일직선으로 거대한 화살을 쏜다. 꿰뚫을수록 강해진다",
		"evo": "용 사냥 화살", "evo_desc": "크기 2배, 끝에서 폭발"},
	"vines": {"id": "vines", "cls": "elf", "slot": 2, "name": "덩굴 올가미", "cd": 28.0, "tmp": "icon_trap", "color": Color(0.5, 1.0, 0.45),
		"desc": "적이 모인 곳을 3초간 덩굴로 묶고 계속 찌른다",
		"evo": "숲의 분노", "evo_desc": "5초, 묶인 적 주변으로 가시가 퍼진다"},
	"wolfking": {"id": "wolfking", "cls": "elf", "slot": 2, "name": "늑대 왕", "cd": 40.0, "tmp": "icon_trap", "color": Color(0.75, 0.85, 1.0),
		"desc": "10초간 거대한 늑대가 함께 싸운다",
		"evo": "달의 무리", "evo_desc": "15초, 늑대 왕 + 작은 늑대 4마리"},
	"hawkeye": {"id": "hawkeye", "cls": "elf", "slot": 2, "name": "매의 눈", "cd": 36.0, "tmp": "icon_crit", "color": Color(1.0, 0.9, 0.45),
		"desc": "8초간 모든 화살이 치명타, 사거리 +50%",
		"evo": "독수리 눈", "evo_desc": "12초, 화살이 모든 적을 관통"},
	"grove": {"id": "grove", "cls": "elf", "slot": 2, "name": "정령의 숲", "cd": 42.0, "tmp": "icon_heal", "color": Color(0.55, 1.0, 0.5),
		"desc": "나무 정령 2기가 10초간 덩굴 채찍으로 싸운다",
		"evo": "고대 수목", "evo_desc": "거대한 나무 정령 1기 + 주변 체력 회복"},
	"nova": {"id": "nova", "cls": "paladin", "slot": 0, "name": "정화의 빛", "cd": 18.0, "tmp": "icon_heal", "color": Color(1.0, 0.9, 0.5),
		"desc": "주변에 빛을 터뜨리고 체력 12%를 회복한다. 신앙 +10",
		"evo": "성스러운 빛", "evo_desc": "회복 20%, 적 피해 2배, 신앙 +20"},
	"holydash": {"id": "holydash", "cls": "paladin", "slot": 0, "name": "신성 돌진", "cd": 12.0, "tmp": "icon_shield", "color": Color(1.0, 0.92, 0.6),
		"desc": "앞으로 돌진한다. 지나간 자리에 3초간 빛의 길",
		"evo": "심판 돌진", "evo_desc": "끝에서 망치로 내리쳐 주변을 기절시킨다"},
	"lightchain": {"id": "lightchain", "cls": "paladin", "slot": 0, "name": "빛의 사슬", "cd": 14.0, "tmp": "icon_sanctuary", "color": Color(1.0, 0.85, 0.45),
		"desc": "가까운 적 6마리를 2초간 묶는다",
		"evo": "천상의 쇠사슬", "evo_desc": "10마리 3초, 묶인 적은 받는 피해 +30%"},
	"hammerthrow": {"id": "hammerthrow", "cls": "paladin", "slot": 0, "name": "망치 투척", "cd": 12.0, "tmp": "icon_might", "color": Color(1.0, 0.8, 0.4),
		"desc": "망치를 앞으로 던져 땅에 박히며 충격파, 맞은 적 기절",
		"evo": "천둥 망치", "evo_desc": "박힌 자리에서 번개가 주변 적 5마리를 잇는다"},
	"taunt": {"id": "taunt", "cls": "paladin", "slot": 1, "name": "도발", "cd": 26.0, "tmp": "icon_shield", "color": Color(0.8, 0.85, 1.0),
		"desc": "주변 적을 끌어당기고 3초간 받는 피해 -50%",
		"evo": "불굴", "evo_desc": "피해 -70%, 끝날 때 끌어온 적에게 빛 폭발"},
	"judgment": {"id": "judgment", "cls": "paladin", "slot": 1, "name": "천벌", "cd": 22.0, "tmp": "icon_sanctuary", "color": Color(1.0, 0.95, 0.6),
		"desc": "하늘에서 빛기둥 5개가 떨어진다",
		"evo": "최후의 심판", "evo_desc": "빛기둥 9개, 정예·보스를 먼저 노린다"},
	"reflect": {"id": "reflect", "cls": "paladin", "slot": 1, "name": "반사의 방패", "cd": 26.0, "tmp": "icon_shield", "color": Color(1.0, 0.95, 0.8),
		"desc": "5초간 받은 피해를 주변 적에게 되돌린다",
		"evo": "성스러운 거울", "evo_desc": "되돌리는 피해 2배, 지속 중 느려지지 않는다"},
	"purge": {"id": "purge", "cls": "paladin", "slot": 1, "name": "정화 장막", "cd": 24.0, "tmp": "icon_sanctuary", "color": Color(1.0, 0.9, 0.7),
		"desc": "6초간 주변 적에게 계속 빛 피해, 그동안 체력이 조금씩 찬다",
		"evo": "성광 장막", "evo_desc": "범위 +50%, 회복 2배"},
	"release": {"id": "release", "cls": "paladin", "slot": 2, "name": "신앙 해방", "cd": 32.0, "tmp": "icon_sanctuary", "color": Color(1.0, 0.8, 0.3),
		"desc": "신앙을 모두 써서 빛의 파동을 일으킨다. 신앙이 많을수록 강하다",
		"evo": "신앙의 폭풍", "evo_desc": "파동이 세 번 연속"},
	"guardian": {"id": "guardian", "cls": "paladin", "slot": 2, "name": "수호 천사", "cd": 60.0, "tmp": "icon_heal", "color": Color(1.0, 0.95, 0.75),
		"desc": "다음 60초 안에 죽을 피해를 한 번 막고 체력 30% 회복",
		"evo": "대천사", "evo_desc": "막을 때 체력 60% 회복 + 주변 빛 폭발, 쿨타임 45"},
	"sanctum": {"id": "sanctum", "cls": "paladin", "slot": 2, "name": "성역 확장", "cd": 38.0, "tmp": "icon_sanctuary", "color": Color(1.0, 0.88, 0.5),
		"desc": "10초간 발밑 성역이 2배, 안의 적은 느려진다",
		"evo": "천국의 문", "evo_desc": "성역 3배, 안에 있으면 체력 재생"},
	"martyr": {"id": "martyr", "cls": "paladin", "slot": 2, "name": "순교자의 결의", "cd": 40.0, "tmp": "icon_might", "color": Color(1.0, 0.5, 0.4),
		"desc": "체력 20%를 바쳐 10초간 공격력 +60%",
		"evo": "성자의 결의", "evo_desc": "체력 대신 신앙을 쓰고, 끝날 때 체력 회복"},
	"harvest": {"id": "harvest", "cls": "necromancer", "slot": 0, "name": "영혼 수확", "cd": 16.0, "tmp": "icon_corpse", "color": Color(0.6, 1.0, 0.6),
		"desc": "주변 시체에서 영혼을 뽑아 적을 치고 체력을 회복한다",
		"evo": "영혼 폭풍", "evo_desc": "범위 2배, 뽑은 영혼이 적을 쫓아간다"},
	"corpseboom": {"id": "corpseboom", "cls": "necromancer", "slot": 0, "name": "시체 폭발", "cd": 12.0, "tmp": "icon_corpse", "color": Color(0.75, 1.0, 0.35),
		"desc": "주변 시체를 모두 터뜨린다",
		"evo": "연쇄 폭발", "evo_desc": "폭발로 죽은 적도 다시 터진다"},
	"bonewall": {"id": "bonewall", "cls": "necromancer", "slot": 0, "name": "뼈 벽", "cd": 14.0, "tmp": "icon_bonespear", "color": Color(0.92, 0.9, 0.8),
		"desc": "앞에 뼈 벽을 세워 4초간 적을 막는다",
		"evo": "뼈 요새", "evo_desc": "주변을 두르는 뼈 벽, 닿은 적은 피해"},
	"corpsestep": {"id": "corpsestep", "cls": "necromancer", "slot": 0, "name": "시체 걸음", "cd": 11.0, "tmp": "icon_corpse", "color": Color(0.55, 0.95, 0.55),
		"desc": "가장 가까운 시체 자리로 순간이동하고 떠난 자리에 독",
		"evo": "영혼 도약", "evo_desc": "두 번 연속, 도착한 자리에서 영혼이 터진다"},
	"plague": {"id": "plague", "cls": "necromancer", "slot": 1, "name": "역병 구름", "cd": 22.0, "tmp": "icon_bonespear", "color": Color(0.7, 0.95, 0.3),
		"desc": "적이 모인 곳에 5초간 독구름. 계속 피해를 주고 느리게 한다",
		"evo": "흑사병", "evo_desc": "구름이 적을 따라가고, 구름 안에서 죽은 적에게서 새 구름"},
	"bonevolley": {"id": "bonevolley", "cls": "necromancer", "slot": 1, "name": "뼈 창 일제", "cd": 18.0, "tmp": "icon_bonespear", "color": Color(0.95, 0.92, 0.8),
		"desc": "사방으로 뼈 창 12개를 쏜다",
		"evo": "뼈 폭풍", "evo_desc": "뼈 창 24개를 두 번"},
	"drain": {"id": "drain", "cls": "necromancer", "slot": 1, "name": "생명 흡수", "cd": 22.0, "tmp": "icon_corpse", "color": Color(1.0, 0.35, 0.45),
		"desc": "가장 강한 적과 4초간 이어져 체력을 빼앗는다",
		"evo": "영혼 착취", "evo_desc": "세 마리와 동시에 이어진다"},
	"curse": {"id": "curse", "cls": "necromancer", "slot": 1, "name": "약화의 저주", "cd": 20.0, "tmp": "icon_corpse", "color": Color(0.75, 0.45, 1.0),
		"desc": "주변 적을 6초간 저주: 받는 피해 +30%, 죽으면 영혼 2배",
		"evo": "파멸의 저주", "evo_desc": "저주받은 적이 죽으면 주변으로 저주가 옮는다"},
	"golem": {"id": "golem", "cls": "necromancer", "slot": 2, "name": "뼈 골렘", "cd": 48.0, "tmp": "icon_skeleton", "color": Color(0.8, 1.0, 0.8),
		"desc": "15초간 거대한 뼈 골렘을 일으킨다. 내리쳐 주변을 부순다",
		"evo": "뼈 거인", "evo_desc": "25초, 크기 1.5배, 내리칠 때 뼈 파편"},
	"scythe": {"id": "scythe", "cls": "necromancer", "slot": 2, "name": "죽음의 낫", "cd": 30.0, "tmp": "icon_bonespear", "color": Color(0.6, 1.0, 0.6),
		"desc": "앞쪽 부채꼴을 거대한 낫으로 벤다. 처치마다 영혼",
		"evo": "사신의 낫", "evo_desc": "주변 전체를 베고, 벤 적이 해골로 일어난다"},
	"lich": {"id": "lich", "cls": "necromancer", "slot": 2, "name": "리치 변신", "cd": 50.0, "tmp": "icon_skeleton", "color": Color(0.55, 1.0, 0.55),
		"desc": "10초간 리치로 변해 공격이 강해지고 받는 피해 -40%",
		"evo": "리치 왕", "evo_desc": "15초, 지속 중 주변 시체를 자동으로 수확"},
	"deadgate": {"id": "deadgate", "cls": "necromancer", "slot": 2, "name": "망자의 문", "cd": 44.0, "tmp": "icon_corpse", "color": Color(0.6, 1.0, 0.75),
		"desc": "땅에 문을 열어 8초간 유령이 나와 적을 덮친다",
		"evo": "지옥문", "evo_desc": "12초, 유령 2배, 문 근처 적 느려짐"},
}
## 직업마다 칸별 후보 (첫 번째가 예전 기본 기술)
const SKILL_SLOTS := {
	"warrior": [["bash", "hook", "rift", "parry"], ["whirl", "slam", "bloodlust", "combo"], ["warcry", "berserk", "execute", "banner"]],
	"mage": [["blink", "firewall", "manashield", "iceslide"], ["ball", "chain", "pillar", "missile"], ["prison", "blizzard", "overload", "gravity"]],
	"elf": [["vault", "windwalk", "bombtrap", "shadowroll"], ["snipe", "arrowrain", "poisonarrow", "bigarrow"], ["vines", "wolfking", "hawkeye", "grove"]],
	"paladin": [["nova", "holydash", "lightchain", "hammerthrow"], ["taunt", "judgment", "reflect", "purge"], ["release", "guardian", "sanctum", "martyr"]],
	"necromancer": [["harvest", "corpseboom", "bonewall", "corpsestep"], ["plague", "bonevolley", "drain", "curse"], ["golem", "scythe", "lich", "deadgate"]],
}
## 직업마다 칸이 열리는 레벨(open), 진화 레벨(evo), 궁극기 진화 레벨(ult)
const SKILL_LV := {
	"warrior": {"open": [2, 7, 15], "evo": [12, 20, 28], "ult": 38, "awk": [26, 34, 42]},
	"mage": {"open": [4, 9, 16], "evo": [14, 22, 30], "ult": 42, "awk": [28, 36, 44]},
	"elf": {"open": [3, 7, 14], "evo": [12, 19, 26], "ult": 36, "awk": [25, 32, 40]},
	"paladin": {"open": [2, 8, 14], "evo": [11, 20, 26], "ult": 36, "awk": [24, 33, 40]},
	"necromancer": {"open": [3, 8, 13], "evo": [13, 20, 25], "ult": 35, "awk": [26, 33, 40]},
}
## 각성 레벨(awk): 진화한 기술이 한 번 더 깨어난다(actives.awaken).
## 궁극기 진화 (한 번, SKILL_LV.ult 레벨). 궁극기 그림 아이콘: ult_icon_<icon>
const ULT_EVO := {
	"quake": {"name": "세계 분쇄", "icon": "worldbreak", "desc": "세 번 연달아 내리찍는다(점점 넓게). 갈라진 땅에서 3초간 용암이 솟아 계속 피해"},
	"meteor": {"name": "별의 종말", "icon": "starfall", "desc": "5초간 운석 2배, 마지막에 거대 운석이 적 무리에 떨어진다. 떨어진 자리는 불·얼음·번개 원소를 남긴다"},
	"storm": {"name": "천공의 사냥", "icon": "skyhunt", "desc": "6초, 화살이 모두 관통하고 정예·보스를 먼저 노린다. 끝날 때 늑대 무리가 남은 적을 덮친다"},
	"divine": {"name": "신의 강림", "icon": "descent", "desc": "5초간 무적, 빛기둥 2배. 끝날 때 체력 50% 회복 + 신앙 가득"},
	"legion": {"name": "죽음의 군주", "icon": "deathlord", "desc": "12초, 해골 대군 + 뼈 골렘 2기. 군단이 처치한 적도 해골로 일어나 합류한다"},
}


static func skill_def(id: String) -> Dictionary:
	return SKILL_DEFS.get(id, {})


static func skill_lv(char_id: String) -> Dictionary:
	return SKILL_LV.get(char_id, {"open": [3, 8, 15], "evo": [12, 20, 28], "ult": 40})


## 칸마다 첫 번째 후보 (직업 설명 화면 등)
static func actives(char_id: String) -> Array:
	var out: Array = []
	for ids in SKILL_SLOTS.get(char_id, []):
		out.append(SKILL_DEFS[ids[0]])
	return out


## 레벨업 카드에 나오는 무기: 그 직업의 무기만 (공용 무기는 모든 직업에 똑같이 나오지 않는다)
static func weapon_pool(char_id: String) -> Array[String]:
	var out: Array[String] = []
	for w in CLASS_WEAPONS.get(char_id, []):
		out.append(w)
	return out


static func char_def(id: String) -> Dictionary:
	for c in CHARACTERS:
		if c["id"] == id:
			return c
	return CHARACTERS[0]


# ---------- 정령 ----------
## 정령은 던전에서 아주 드물게 만난다. 대화 뒤 계약하면 영구히 함께하고, 같은 정령을 다시 만나면 레벨이 오른다(최대 SPIRIT_MAX).
## 계약한 정령 중 하나를 골라 데려간다(정령 메뉴). 처음에는 정령이 없다.
const SPIRIT_MAX := 5
## 만남은 행운이 부른다: 판 중 행운이 SPIRIT_LUCK_GATE 이상이어야 하고, SPIRIT_MEET_T초 이후 30초마다
## spirit_meet_p(행운) 확률, 한 판에 한 번. 행운이 낮으면 정령은 나타나지 않는다(행운 카드, 행운 강화, 장비, 행운의 부적).
## 나타나면 주인공 곁에 빛이 내려오고 잠시 뒤 대화창이 열린다. 대화하지 않고 두면 SPIRIT_MEET_LIFE초 뒤 사라진다.
const SPIRIT_MEET_T := 90.0
const SPIRIT_LUCK_GATE := 20.0
const SPIRIT_MEET_LIFE := 45.0


static func spirit_meet_p(luck: float) -> float:
	if luck < SPIRIT_LUCK_GATE:
		return 0.0
	return minf(0.5, 0.08 + (luck - SPIRIT_LUCK_GATE) * 0.005)
## 대화: 처음 만날 때와 다시 만날 때. who: "s"(정령) / "h"(주인공)
const SPIRIT_TALK := {
	"fire": [
		[["s", "...어둠 속에서 꺼지지 않는 불씨가 있었군."], ["h", "불꽃이 말을 해? 넌 누구지?"], ["s", "나는 불의 정령. 네 안의 투지가 내 불꽃과 닮았어."], ["s", "나와 계약하겠나? 앞을 막는 것은 모두 태워 주지."]],
		[["s", "또 만났군. 네 불꽃이 더 뜨거워졌어."], ["h", "덕분에 여기까지 왔지."], ["s", "계약을 더 깊게 하자. 내 불꽃도 더 커질 거야."]],
	],
	"water": [
		[["s", "쉿... 놀라지 마. 다친 곳이 많구나."], ["h", "물방울이... 말을 하네?"], ["s", "나는 물의 정령. 이 던전에 흐르던 샘이 말라 버렸어."], ["s", "나와 계약하면 네 상처를 씻어 줄게. 대신 샘을 되찾아 줘."]],
		[["s", "다시 만났네. 약속을 잊지 않았구나."], ["h", "네 물 덕분에 살아남았어."], ["s", "그럼 더 깊이 흘러 볼까? 계약을 새로 하자."]],
	],
	"wind": [
		[["s", "하하! 느려, 느려! 그렇게 걸어서야 잡아먹히겠어."], ["h", "누구야! 어디 있어?"], ["s", "바람의 정령이지. 네 발걸음이 답답해서 와 봤어."], ["s", "나랑 계약할래? 발이 가벼워지는 건 보장할게."]],
		[["s", "또 만났다! 이번엔 좀 빨라졌네?"], ["h", "네 바람 덕분이야."], ["s", "좋아, 더 세게 불어 줄게. 계약을 올리자!"]],
	],
	"earth": [
		[["s", "...오랜만이군. 이 깊은 곳까지 내려온 자는."], ["h", "바위가... 움직였어?"], ["s", "나는 대지의 정령. 이 던전의 벽과 바닥이 모두 나다."], ["s", "계약하겠는가. 너에게 닿는 칼날을 내가 막아 주겠다."]],
		[["s", "다시 왔군. 네 발밑은 여전히 내가 지킨다."], ["h", "든든하네. 고마워."], ["s", "계약을 더 단단히 하자. 방패도 더 두꺼워질 것이다."]],
	],
}
const SPIRITS: Array[Dictionary] = [
	{"id": "fire", "name": "불의 정령", "desc": "가까운 적에게 화염탄을 쏘아 폭발시킨다", "cost": 0, "color": Color(1.0, 0.5, 0.18)},
	{"id": "water", "name": "물의 정령", "desc": "주기적으로 체력을 회복시킨다", "cost": 300, "color": Color(0.35, 0.72, 1.0)},
	{"id": "wind", "name": "바람의 정령", "desc": "이동속도를 높이고 돌풍으로 적을 밀쳐낸다", "cost": 300, "color": Color(0.5, 1.0, 0.62)},
	{"id": "earth", "name": "대지의 정령", "desc": "공격을 한 번 막는 보호막을 만든다", "cost": 300, "color": Color(0.9, 0.7, 0.38)},
]


static func spirit_def(id: String) -> Dictionary:
	for c in SPIRITS:
		if c["id"] == id:
			return c
	return SPIRITS[0]


## ---------- 정령 성장 ----------
## 데려간 정령은 처치로 유대 경험치를 얻는다. 일반 1, 정예 20, 보스 300×스테이지. 같은 정령을 다시 만나면 다음 레벨 필요량의 25%.
## SPIRIT_XP[lv-1] = lv → lv+1 필요량. SPIRIT_GATE[lv-1] = 그 레벨로 오르려면 깨야 하는 스테이지 수(시련).
## 대략 Lv2 1~2판, Lv3 약 6판, Lv4 약 16판, Lv5 약 40판.
const SPIRIT_XP: Array[int] = [4000, 12000, 30000, 70000]
const SPIRIT_GATE: Array[int] = [0, 0, 2, 4]
const SPIRIT_XP_ELITE := 20
const SPIRIT_XP_BOSS := 300
const SPIRIT_MEET_BONUS := 0.25
## 정령은 늘 곁에 있지 않다: SPIRIT_ACTIVE초 동안 나타나 싸우고(발현), SPIRIT_REST초 동안 사라진다(쿨타임). 레벨이 오를수록 길게 머물고 자주 온다.
const SPIRIT_ACTIVE: Array[float] = [10.0, 12.0, 14.0, 16.0, 20.0]
const SPIRIT_REST: Array[float] = [30.0, 26.0, 22.0, 18.0, 14.0]
## 기본 마법은 모습 단계마다 진화한다(이름, 크기, 위력)
const SPIRIT_MAGIC := {
	"fire": ["화염탄", "화염구", "불사조의 불꽃"],
	"water": ["치유의 물방울", "샘물의 축복", "생명의 파도"],
	"wind": ["돌풍", "질풍", "폭풍"],
	"earth": ["돌 방패", "바위 방패", "거인의 방패"],
}
## 모습 단계: Lv1~2 아기(0), Lv3~4 성장(1), Lv5 각성(2). 단계마다 이름
const SPIRIT_FORMS := {
	"fire": ["불씨 꼬마", "불꽃 정령", "불사조 이그니스"],
	"water": ["물방울 아기", "샘의 정령", "파도의 여왕 마리스"],
	"wind": ["산들바람 꼬마", "질풍의 정령", "폭풍왕 실바"],
	"earth": ["조약돌 아기", "바위 정령", "대지의 거인 테라곤"],
}
## 레벨마다 하나씩 열리는 기술 [레벨, 이름, 설명]
const SPIRIT_SKILLS := {
	"fire": [
		[1, "화염탄", "가까운 적에게 화염탄을 쏘아 폭발시킨다"],
		[2, "큰 불꽃", "폭발 범위와 피해가 커진다"],
		[3, "쌍화염", "화염탄을 두 발씩 쏜다"],
		[4, "화염 고리", "8초마다 주인공 둘레에 불꽃 고리가 터진다"],
		[5, "불사조 강하", "(각성) 14초마다 불사조가 되어 적 무리를 꿰뚫고 날아가며 길을 불태운다"],
	],
	"water": [
		[1, "치유의 물", "6초마다 최대 체력의 일부를 회복한다"],
		[2, "잔물결", "회복할 때 물결이 퍼져 주변 적을 느리게 한다"],
		[3, "물의 장막", "체력이 30% 아래면 받는 피해 -30%"],
		[4, "해일", "10초마다 큰 파도가 주변 적을 밀어내고 느리게 한다"],
		[5, "생명의 샘", "(각성) 한 판에 한 번, 쓰러질 피해를 막고 체력 50% 회복"],
	],
	"wind": [
		[1, "순풍", "이동속도가 오르고 돌풍으로 주변 적을 밀쳐낸다"],
		[2, "강풍", "돌풍 범위와 피해가 커진다"],
		[3, "바람 칼날", "2.5초마다 가까운 적 3명에게 바람 칼날을 날린다"],
		[4, "회오리", "9초마다 회오리를 일으켜 적을 끌어모으며 벤다"],
		[5, "폭풍의 눈", "(각성) 주인공 둘레에 폭풍이 일어 1초마다 번개가 떨어진다"],
	],
	"earth": [
		[1, "돌 방패", "공격을 한 번 막는 보호막을 만든다"],
		[2, "단단한 몸", "받는 피해가 줄어든다"],
		[3, "파편 방패", "보호막 2개. 보호막이 깨질 때 돌 파편이 터진다"],
		[4, "지진", "12초마다 땅을 울려 주변 적을 기절시킨다"],
		[5, "거인의 갑옷", "(각성) 보호막 3개, 지진이 두 배로 강해진다"],
	],
}


static func spirit_form(lv: int) -> int:
	return 2 if lv >= 5 else (1 if lv >= 3 else 0)


static func spirit_form_name(id: String, lv: int) -> String:
	return TranslationServer.translate(SPIRIT_FORMS[id][spirit_form(lv)])


## 레벨 lv까지 열린 기술 목록 설명 (정령 메뉴). ● 열림, ○ 잠김
static func spirit_level_desc(id: String, lv: int) -> String:
	var out: Array[String] = []
	for sk in SPIRIT_SKILLS[id]:
		var on: bool = int(sk[0]) <= lv
		out.append("%s Lv%d %s: %s" % ["●" if on else "○", int(sk[0]), TranslationServer.translate(sk[1]), TranslationServer.translate(sk[2])])
	return "\n".join(out)



# ---------- 계속하게 만드는 것: 일일 임무, 출석, 직업 숙련도, 스테이지 첫 클리어 ----------
## 보상 형식: {"gold": n, "item": 소모품 id, "n": 개수, "weapon": 등급(지금 직업의 그 등급 무기 하나)}
## 일일 임무: 기기 날짜(오프라인)로 하루 3개. 키는 판에서 쌓는 진행 값.
const DAILY_POOL := [
	{"key": "kills", "name": "몬스터 %d마리 처치", "n": [1500, 3000], "gold": 70},
	{"key": "elites", "name": "정예 몬스터 %d마리 처치", "n": [8, 15], "gold": 90},
	{"key": "minutes", "name": "합계 %d분 생존", "n": [12, 20], "gold": 70},
	{"key": "skills", "name": "직업 기술 %d회 사용", "n": [30, 60], "gold": 70},
	{"key": "ults", "name": "궁극기 %d회 사용", "n": [3, 6], "gold": 100},
	{"key": "bosses", "name": "보스 %d마리 처치", "n": [1, 2], "gold": 120},
	{"key": "clears", "name": "스테이지 %d번 클리어", "n": [1, 2], "gold": 150},
	{"key": "gold", "name": "골드 %d 벌기", "n": [100, 250], "gold": 60},
	{"key": "runs", "name": "%d판 출정", "n": [2, 3], "gold": 60},
	{"key": "relics", "name": "유물 %d번 줍기", "n": [3, 6], "gold": 70},
]
const DAILY_N := 3
## 세 임무를 모두 받으면 주는 보너스
const DAILY_BONUS := {"gold": 100, "item": "ult_scroll", "n": 1}
## 출석: 하루 처음 켤 때 받는다. 7일 주기로 돈다.
const ATTEND := [
	{"gold": 100},
	{"item": "potion", "n": 3},
	{"item": "luck_charm", "n": 1},
	{"gold": 200},
	{"item": "ult_scroll", "n": 1},
	{"weapon": 3},
	{"gold": 500, "item": "ult_scroll", "n": 2},
]
## 직업 숙련도: 그 직업으로 싸우면 오른다. 레벨마다 그 직업 공격력 +1%, 정해진 레벨에 보상.
const MASTERY_MAX := 20
const MASTERY_MIGHT := 0.01
const MASTERY_REWARD := {
	2: {"gold": 100}, 3: {"item": "ult_scroll", "n": 1}, 4: {"gold": 150}, 5: {"item": "luck_charm", "n": 2},
	6: {"gold": 200}, 7: {"item": "potion", "n": 5}, 8: {"weapon": 4}, 9: {"gold": 300}, 10: {"item": "ult_scroll", "n": 2},
	12: {"gold": 400}, 14: {"item": "luck_charm", "n": 3}, 15: {"weapon": 5}, 17: {"gold": 600}, 18: {"item": "ult_scroll", "n": 3},
	20: {"weapon": 6},
}


## 숙련도 lv → lv+1에 필요한 경험치
static func mastery_need(lv: int) -> int:
	return 100 + 70 * lv


## 한 판에서 얻는 숙련도 경험치 (판 진행 값으로 계산)
static func mastery_xp_of(p: Dictionary) -> int:
	return int(float(p.get("kills", 0)) / 40.0 + 3.0 * float(p.get("elites", 0)) + 6.0 * float(p.get("minutes_f", 0.0)) + 40.0 * float(p.get("bosses", 0)) + 80.0 * float(p.get("clears", 0)))


## 스테이지 첫 클리어 보상
static func first_clear_reward(stage: int) -> Dictionary:
	return {"gold": 60 * stage, "item": "ult_scroll", "n": 1}


static func reward_text(r: Dictionary, cls: String = "") -> String:
	var tr_ := TranslationServer
	var parts: Array[String] = []
	if r.has("gold"):
		parts.append("%dG" % int(r["gold"]))
	if r.has("item"):
		parts.append("%s ×%d" % [tr_.translate(CONSUMABLES[r["item"]]["name"]), int(r.get("n", 1))])
	if r.has("weapon"):
		parts.append(tr_.translate("[%s] 무기") % tr_.translate(WGRADE_NAMES[int(r["weapon"]) - 1]))
	return ", ".join(parts)



# ---------- 희귀 장비 (고유 이름, 장소마다 3개 = 세트) ----------
## 상자에서 나오는 일반 장비(등급 1~5)와 다르다. 그 장소의 보스(1장 25%, 악몽 50%)와 정예(0.3%, 악몽 0.8%)만 떨어뜨린다(행운 적용).
## 칸에는 전설(4) 등급으로 들어가고(진화 조건, 칸 색), 여기 적힌 추가 능력치(st)가 더해진다. 같은 세트 2개·3개를 끼면 세트 효과.
## st 키: 장비 능력치(might, crit, hp, speed, area, magnet, luck, scdr=기술 쿨타임 감소) + 무기 특수 효과(WEAPON_SP 키)
const UNIQUE_TIER := 4
const UNIQUE_COLOR := Color(1.0, 0.45, 0.85)
const UNIQUE_BOSS := [0.25, 0.5]
const UNIQUE_ELITE := [0.003, 0.008]
const UNIQUE_GEAR: Array[Dictionary] = [
	{"id": "u_lich_crown", "kind": "helm", "place": 1, "set": "skeleton", "name": "해골왕의 왕관", "st": {"crit": 0.05, "scdr": 0.05}},
	{"id": "u_bone_plate", "kind": "armor", "place": 1, "set": "skeleton", "name": "망자의 뼈갑주", "st": {"hp": 60.0, "thorns": 0.6}},
	{"id": "u_grave_ring", "kind": "ring", "place": 1, "set": "skeleton", "name": "무덤지기의 반지", "st": {"luck": 10.0, "kill_heal": 0.2}},
	{"id": "u_hook_gloves", "kind": "gloves", "place": 2, "set": "butcher", "name": "피 묻은 갈고리 장갑", "st": {"might": 0.12, "crit_dmg": 0.3}},
	{"id": "u_slaughter_boots", "kind": "boots", "place": 2, "set": "butcher", "name": "도살장 장화", "st": {"speed": 0.08, "rage": 0.2}},
	{"id": "u_apron", "kind": "armor", "place": 2, "set": "butcher", "name": "도살자의 앞치마", "st": {"hp": 50.0, "kill_heal": 0.3}},
	{"id": "u_eight_eyes", "kind": "helm", "place": 3, "set": "spider", "name": "여덟 눈 투구", "st": {"area": 0.1, "crit": 0.04}},
	{"id": "u_fang_gloves", "kind": "gloves", "place": 3, "set": "spider", "name": "독니 장갑", "st": {"might": 0.08, "stun": 0.05}},
	{"id": "u_silk_boots", "kind": "boots", "place": 3, "set": "spider", "name": "비단 신발", "st": {"speed": 0.12, "dodge": 0.06}},
	{"id": "u_frost_crown", "kind": "helm", "place": 4, "set": "frost", "name": "서리 왕관", "st": {"scdr": 0.08, "area": 0.06}},
	{"id": "u_ice_heart", "kind": "ring", "place": 4, "set": "frost", "name": "얼음 심장 반지", "st": {"frost": 0.06, "crit": 0.04}},
	{"id": "u_cold_robe", "kind": "armor", "place": 4, "set": "frost", "name": "냉기 로브", "st": {"hp": 40.0, "shield": 25.0}},
	{"id": "u_lava_fist", "kind": "gloves", "place": 5, "set": "golem", "name": "용암 주먹", "st": {"might": 0.15, "burn": 0.08}},
	{"id": "u_obsidian", "kind": "armor", "place": 5, "set": "golem", "name": "흑요석 갑옷", "st": {"hp": 90.0, "thorns": 1.0}},
	{"id": "u_ember_ring", "kind": "ring", "place": 5, "set": "golem", "name": "불씨 반지", "st": {"luck": 12.0, "kill_burst": 0.05}},
	{"id": "u_demon_horns", "kind": "helm", "place": 6, "set": "demon", "name": "마왕의 뿔관", "st": {"might": 0.1, "crit": 0.06, "scdr": 0.06}},
	{"id": "u_shadow_step", "kind": "boots", "place": 6, "set": "demon", "name": "그림자 걸음", "st": {"speed": 0.15, "dodge": 0.08}},
	{"id": "u_dominion", "kind": "ring", "place": 6, "set": "demon", "name": "지배의 반지", "st": {"luck": 20.0, "crit_dmg": 0.4}},
]
## 세트 효과: 2개, 3개
const GEAR_SETS := {
	"skeleton": {"name": "해골왕의 유산", "2": {"hp": 30.0}, "3": {"kill_burst": 0.06, "luck": 10.0}},
	"butcher": {"name": "도살자의 도구", "2": {"might": 0.05}, "3": {"execute": 0.06, "kill_heal": 0.2}},
	"spider": {"name": "거미 여왕의 비단", "2": {"luck": 10.0}, "3": {"chain": 0.08, "speed": 0.05}},
	"frost": {"name": "서리 리치의 유물", "2": {"scdr": 0.05}, "3": {"frost": 0.05, "res_gain": 0.15}},
	"golem": {"name": "용암의 핵", "2": {"hp": 40.0}, "3": {"burn": 0.06, "elite": 0.2}},
	"demon": {"name": "마왕의 권능", "2": {"might": 0.08}, "3": {"crit_dmg": 0.3, "kill_scd": 0.03}},
}
## 장비 능력치로 바로 더하는 키 (나머지는 무기 특수 효과로 넘긴다)
const GEAR_STAT_KEYS: Array[String] = ["might", "crit", "hp", "speed", "area", "magnet", "luck", "scdr"]


## 장비 id → 정의. 생성 장비(g_*), 직업 세트(u_*@직업), 예전 세트 원본(u_*, 저장 변환용), 예전 이름 장비(n_*, 저장 변환용)
static func unique(id: String) -> Dictionary:
	if id.begins_with("g_"):
		return gitem(id)
	if _ucache.is_empty():
		for u in UNIQUE_GEAR:
			_ucache[u["id"]] = u
		for u in named_gear():
			_ucache[u["id"]] = u
	if not _ucache.has(id) and id.contains("@"):
		var si := _set_item(id)
		if not si.is_empty():
			_ucache[id] = si
	return _ucache.get(id, {})


static var _ucache := {}


## 희귀·이름 장비가 칸에 들어갈 때의 등급(세트 장비는 UNIQUE_TIER)
static func utier(id: String) -> int:
	return int(unique(id).get("tier", UNIQUE_TIER))


static func is_set_item(id: String) -> bool:
	return unique(id).has("set")


# ---------- 능력치 6개 ----------
## 힘(str), 민첩(dex), 마력(int), 체력(vit), 항마력(res), 행운(luck = 지금의 행운과 같은 값)
## 직업마다 기본치(base), 판 중 레벨당 증가(grow), 숙련 레벨당 증가(mastery), 공격력을 올리는 주 능력치(primary)가 다르다.
## 효과는 기본치보다 늘어난 만큼만 붙는다(stat_effects). 그래서 Lv1에는 지금 밸런스와 같고, 레벨·숙련·장비로 강해진다.
const CORE_STATS: Array[String] = ["str", "dex", "int", "vit", "res", "luck"]
const STAT_NAMES := {"str": "힘", "dex": "민첩", "int": "마력", "vit": "체력", "res": "항마력", "luck": "행운"}
const STAT_COLORS := {"str": Color(1.0, 0.5, 0.4), "dex": Color(0.5, 1.0, 0.55), "int": Color(0.6, 0.65, 1.0), "vit": Color(1.0, 0.75, 0.45), "res": Color(0.8, 0.6, 1.0), "luck": Color(0.4, 1.0, 0.75)}
const CLASS_STATS := {
	"warrior": {"base": {"str": 10, "dex": 5, "int": 2, "vit": 8, "res": 4, "luck": 3}, "grow": {"str": 0.35, "vit": 0.3, "dex": 0.12, "res": 0.12, "int": 0.03, "luck": 0.04}, "mastery": {"str": 1.0, "vit": 0.5}, "primary": {"str": 1.0}},
	"mage": {"base": {"str": 2, "dex": 4, "int": 11, "vit": 4, "res": 7, "luck": 4}, "grow": {"int": 0.35, "res": 0.18, "vit": 0.12, "dex": 0.08, "luck": 0.04}, "mastery": {"int": 1.0, "res": 0.5}, "primary": {"int": 1.0}},
	"elf": {"base": {"str": 4, "dex": 11, "int": 4, "vit": 5, "res": 4, "luck": 6}, "grow": {"dex": 0.35, "luck": 0.1, "vit": 0.15, "str": 0.08, "res": 0.06}, "mastery": {"dex": 1.0, "luck": 0.5}, "primary": {"dex": 1.0}},
	"paladin": {"base": {"str": 8, "dex": 3, "int": 5, "vit": 10, "res": 7, "luck": 3}, "grow": {"vit": 0.3, "str": 0.25, "res": 0.2, "int": 0.1, "luck": 0.03}, "mastery": {"str": 1.0, "vit": 0.5}, "primary": {"str": 1.7, "vit": 0.8}},
	"necromancer": {"base": {"str": 3, "dex": 4, "int": 10, "vit": 6, "res": 6, "luck": 4}, "grow": {"int": 0.35, "vit": 0.18, "res": 0.15, "dex": 0.06, "luck": 0.04}, "mastery": {"int": 1.0, "vit": 0.5}, "primary": {"int": 1.0}},
}


## 레벨업 한 번에 오르는 능력치 점수 (직업 성향대로 자동 분배)
const LEVEL_POINTS := 3.0
## 직업 능력치: 기본치 + 판 중 레벨(1부터) + 숙련 레벨(1부터) + 장비(gear_core). luck은 장비 행운을 따로 더하므로 여기서는 직업 몫만.
## 판 중 레벨이 능력치로 바뀌는 양(레벨 수): STAT_FULL_LV까지는 레벨마다 1, 그 뒤로는 STAT_LATE_K만큼만(후반 공격력 폭주 억제)
const STAT_FULL_LV := 40
const STAT_LATE_K := 0.5
static func run_level_points(run_lv: int) -> float:
	var l := float(maxi(0, run_lv - 1))
	var full := float(STAT_FULL_LV - 1)
	return l if l <= full else full + (l - full) * STAT_LATE_K


static func class_stats(cls: String, run_lv: int, mastery_lv: int, gear_core: Dictionary = {}) -> Dictionary:
	var cs: Dictionary = CLASS_STATS.get(cls, CLASS_STATS["warrior"])
	var out := {}
	var gsum := 0.0
	for k in cs["grow"]:
		gsum += float(cs["grow"][k])
	for k in CORE_STATS:
		var v := float(cs["base"].get(k, 0))
		# 판 중 레벨업: 레벨마다 능력치 LEVEL_POINTS점을 직업 성향(grow 비율)대로 나눈다 (레벨업 카드가 없어진 뒤 2026-12-09)
		v += float(cs["grow"].get(k, 0.0)) / maxf(gsum, 0.01) * LEVEL_POINTS * run_level_points(run_lv)
		v += float(cs["mastery"].get(k, 0.0)) * maxi(0, mastery_lv - 1)
		v += float(gear_core.get(k, 0.0))
		out[k] = v
	return out


## 능력치 효과 (기본치보다 늘어난 만큼). 반환: might(곱), hp(더함), speed, crit, cdr(곱), scdr(곱), area, res_gain, regen, res_taken(곱), luck(더함)
static func stat_effects(st: Dictionary, cls: String) -> Dictionary:
	var cs: Dictionary = CLASS_STATS.get(cls, CLASS_STATS["warrior"])
	var d := {}
	for k in CORE_STATS:
		d[k] = maxf(0.0, float(st.get(k, 0.0)) - float(cs["base"].get(k, 0)))
	var prim := 0.0
	for k in cs["primary"]:
		prim += float(d[k]) * float(cs["primary"][k])
	return {
		"might": 1.0 + 0.01 * prim,
		"hp": d["str"] * 1.0 + d["vit"] * 3.0,
		"speed": minf(0.4, d["dex"] * 0.003),
		"crit": d["dex"] * 0.0015,
		"cdr": 1.0 - minf(0.4, d["dex"] * 0.002),
		"scdr": 1.0 - minf(0.4, d["int"] * 0.0025),
		"area": d["int"] * 0.003,
		"res_gain": d["int"] * 0.005,
		"regen": d["vit"] * 0.02,
		"res_taken": 1.0 - minf(0.6, d["res"] * 0.006),
		"luck": d["luck"],
	}


# ---------- 직업 장비 카탈로그 (그림은 칸 그림 그대로, 이름·색·능력치로 구분) ----------
## 부위마다 기본형 5종 + 직업 전용 반지·목걸이 2종씩: [명사, 능력치 비중, 보조 옵션]. 능력치 = 비중 × GEAR_CORE[등급], 보조 옵션 = 값 × GEAR_SEC[등급]
## id: g_<직업|any>_<부위>_<종>_<등급>[~접두어]. 칸 기본 효과(equip_effect)는 등급대로 그대로 붙는다.
const GEAR_CORE: Array[float] = [3.0, 6.0, 10.0, 14.0, 18.0]
const GEAR_SEC: Array[float] = [1.0, 1.5, 2.0, 2.6, 3.3]
const CLASS_GEAR := {
	"warrior": {
		"helm": [["철 투구", {"str": 0.6, "vit": 0.4}, {"res_max": 4.0}], ["뿔 투구", {"str": 0.8, "res": 0.2}, {"crit_dmg": 0.05}], ["기사의 면갑", {"vit": 0.6, "res": 0.4}, {"thorns": 0.2}], ["대장 투구", {"str": 0.5, "vit": 0.3, "luck": 0.2}, {"elite": 0.03}], ["광전사 두건", {"str": 0.9}, {"rage": 0.03}]],
		"armor": [["판금 갑옷", {"vit": 0.8, "str": 0.2}, {}], ["사슬 갑옷", {"vit": 0.5, "dex": 0.3, "str": 0.2}, {"dodge": 0.01}], ["전쟁 갑주", {"str": 0.6, "vit": 0.6}, {"rage": 0.03}], ["가죽 흉갑", {"dex": 0.4, "str": 0.4}, {"speed": 0.02}], ["용비늘 갑옷", {"vit": 0.6, "res": 0.5}, {"thorns": 0.2}]],
		"gloves": [["건틀릿", {"str": 0.8}, {"kb": 0.05}], ["가죽 손목대", {"str": 0.4, "dex": 0.4}, {}], ["강철 주먹", {"str": 0.6, "vit": 0.2}, {"crit_dmg": 0.05}], ["검투사 장갑", {"str": 0.6, "dex": 0.3}, {"crit": 0.01}], ["피 묻은 장갑", {"str": 0.7}, {"kill_heal": 0.05}]],
		"boots": [["철 장화", {"vit": 0.5, "dex": 0.3}, {"res_gain": 0.05}], ["돌격 장화", {"dex": 0.5, "str": 0.3}, {"speed": 0.02}], ["강철 각반", {"vit": 0.4, "res": 0.4}, {}], ["전투 장화", {"str": 0.4, "vit": 0.4}, {}], ["질풍 장화", {"dex": 0.7}, {"speed": 0.03}]],
		"offhand": [["철 방패", {"vit": 0.6, "res": 0.4}, {}], ["가시 방패", {"str": 0.5, "vit": 0.3}, {"thorns": 0.3}], ["탑 방패", {"vit": 0.8, "res": 0.4}, {}], ["버클러", {"dex": 0.5, "vit": 0.3}, {"dodge": 0.01}], ["용 문양 방패", {"vit": 0.6, "res": 0.6}, {"shield": 30.0}]],
		"ring": [["전사의 인장", {"str": 0.7}, {"crit_dmg": 0.05}], ["투사의 반지", {"str": 0.4, "vit": 0.4}, {"rage": 0.02}]],
		"neck": [["전쟁 훈장", {"str": 0.5, "vit": 0.3}, {"elite": 0.03}], ["늑대 이빨 목걸이", {"str": 0.4, "dex": 0.4}, {"crit": 0.01}]],
	},
	"mage": {
		"helm": [["마법사 모자", {"int": 0.8, "luck": 0.2}, {"res_max": 4.0}], ["별빛 고깔", {"int": 0.6, "res": 0.3}, {"scdr": 0.01}], ["현자의 관", {"int": 0.5, "res": 0.5}, {"xp": 0.02}], ["대마법사 두건", {"int": 0.9}, {"area": 0.02}], ["불꽃 왕관", {"int": 0.7, "str": 0.2}, {"burn": 0.01}]],
		"armor": [["로브", {"int": 0.5, "vit": 0.4, "res": 0.3}, {}], ["비단 법의", {"int": 0.7, "dex": 0.2}, {}], ["마력 망토", {"int": 0.5, "res": 0.6}, {"res_gain": 0.05}], ["대마법사의 옷", {"int": 0.8, "res": 0.3}, {"scdr": 0.01}], ["얼음 비단 옷", {"int": 0.6, "vit": 0.4}, {"frost": 0.01}]],
		"gloves": [["비단 장갑", {"int": 0.7, "dex": 0.2}, {}], ["룬 장갑", {"int": 0.6, "res": 0.2}, {"burn": 0.01}], ["마력 손싸개", {"int": 0.8}, {"crit": 0.01}], ["불꽃 장갑", {"int": 0.7}, {"burn": 0.01}], ["별빛 장갑", {"int": 0.5, "luck": 0.3}, {"xp": 0.02}]],
		"boots": [["마법 신발", {"dex": 0.4, "int": 0.4}, {"res_gain": 0.05}], ["순간이동 신발", {"dex": 0.6}, {"speed": 0.02}], ["별 걸음", {"int": 0.5, "res": 0.3}, {}], ["구름 신발", {"dex": 0.5, "int": 0.3}, {"dodge": 0.01}], ["룬 장화", {"int": 0.4, "vit": 0.4}, {}]],
		"offhand": [["마력 구슬", {"int": 0.9}, {"scdr": 0.01}], ["수정 구슬", {"int": 0.6, "luck": 0.3}, {"crit": 0.01}], ["원소 오브", {"int": 0.7, "res": 0.3}, {"frost": 0.01}], ["마도서", {"int": 0.8, "res": 0.2}, {"area": 0.02}], ["번개 구슬", {"int": 0.7, "dex": 0.2}, {"chain": 0.01}]],
		"ring": [["마력 반지", {"int": 0.7}, {"res_gain": 0.05}], ["원소 반지", {"int": 0.5, "res": 0.3}, {"burn": 0.01}]],
		"neck": [["마나 수정 목걸이", {"int": 0.6, "res": 0.3}, {"scdr": 0.01}], ["별의 펜던트", {"int": 0.4, "luck": 0.4}, {"xp": 0.02}]],
	},
	"elf": {
		"helm": [["두건", {"dex": 0.7, "luck": 0.3}, {"res_max": 4.0}], ["사냥꾼 모자", {"dex": 0.6, "str": 0.2}, {"elite": 0.03}], ["잎사귀 관", {"dex": 0.5, "int": 0.3}, {"crit": 0.01}], ["바람 두건", {"dex": 0.7}, {"speed": 0.02}], ["달빛 관", {"dex": 0.5, "res": 0.3}, {"crit": 0.01}]],
		"armor": [["가죽 갑옷", {"dex": 0.5, "vit": 0.4}, {}], ["숲의 망토", {"dex": 0.6, "luck": 0.3}, {"dodge": 0.01}], ["비늘 조끼", {"vit": 0.5, "res": 0.3, "dex": 0.2}, {}], ["엘프 사슬옷", {"dex": 0.5, "vit": 0.3, "res": 0.2}, {}], ["달빛 로브", {"dex": 0.6, "int": 0.3}, {"res_gain": 0.05}]],
		"gloves": [["궁수 장갑", {"dex": 0.8}, {"crit": 0.01}], ["사냥 손목대", {"dex": 0.5, "str": 0.3}, {}], ["바람 장갑", {"dex": 0.7}, {"chain": 0.01}], ["독사 장갑", {"dex": 0.6, "int": 0.2}, {"burn": 0.01}], ["매 장갑", {"dex": 0.7, "luck": 0.2}, {"elite": 0.03}]],
		"boots": [["숲 장화", {"dex": 0.7}, {"speed": 0.02}], ["사슴 가죽 신", {"dex": 0.5, "vit": 0.3}, {"res_gain": 0.05}], ["바람 걸음", {"dex": 0.6, "luck": 0.2}, {"dodge": 0.01}], ["그림자 장화", {"dex": 0.6}, {"dodge": 0.01}], ["나무뿌리 신", {"vit": 0.5, "dex": 0.3}, {"kill_heal": 0.05}]],
		"offhand": [["화살통", {"dex": 0.8}, {"crit": 0.01}], ["독 화살통", {"dex": 0.6, "int": 0.2}, {"burn": 0.01}], ["정령 화살통", {"dex": 0.5, "luck": 0.4}, {"chain": 0.01}], ["번개 화살통", {"dex": 0.7}, {"chain": 0.01}], ["사냥꾼 화살통", {"dex": 0.6, "str": 0.3}, {"crit_dmg": 0.05}]],
		"ring": [["궁수의 반지", {"dex": 0.7}, {"crit": 0.01}], ["숲의 반지", {"dex": 0.4, "luck": 0.4}, {}]],
		"neck": [["나뭇잎 목걸이", {"dex": 0.5, "vit": 0.3}, {"speed": 0.02}], ["정령석 목걸이", {"dex": 0.4, "luck": 0.5}, {}]],
	},
	"paladin": {
		"helm": [["성기사 투구", {"str": 0.4, "vit": 0.4, "res": 0.2}, {"res_max": 4.0}], ["후광 투구", {"res": 0.5, "int": 0.3}, {"shield": 45.0}], ["십자군 면갑", {"vit": 0.6, "str": 0.3}, {}], ["천사 날개 투구", {"res": 0.5, "vit": 0.4}, {"kill_heal": 0.05}], ["심판관 투구", {"str": 0.7, "res": 0.2}, {"stun": 0.01}]],
		"armor": [["성갑", {"vit": 0.8, "res": 0.3}, {}], ["축복받은 사슬갑옷", {"vit": 0.5, "res": 0.5}, {}], ["순례자 법의", {"int": 0.4, "vit": 0.4}, {"res_gain": 0.05}], ["성스러운 갑옷", {"vit": 0.7, "str": 0.3, "res": 0.3}, {}], ["빛의 판금", {"str": 0.5, "vit": 0.5}, {"thorns": 0.2}]],
		"gloves": [["성스러운 손목", {"str": 0.6, "vit": 0.3}, {}], ["기도 장갑", {"int": 0.4, "res": 0.4}, {}], ["심판의 건틀릿", {"str": 0.8}, {"stun": 0.01}], ["축복 건틀릿", {"str": 0.5, "vit": 0.4}, {"kill_heal": 0.05}], ["빛의 손목", {"int": 0.4, "str": 0.4}, {"res_gain": 0.05}]],
		"boots": [["순례자 장화", {"vit": 0.5, "dex": 0.3}, {"res_gain": 0.05}], ["성전 각반", {"vit": 0.4, "res": 0.4}, {}], ["은빛 장화", {"dex": 0.5, "res": 0.3}, {"speed": 0.02}], ["천사 장화", {"dex": 0.4, "vit": 0.4}, {"speed": 0.02}], ["심판 각반", {"str": 0.5, "res": 0.3}, {}]],
		"offhand": [["성서", {"int": 0.5, "res": 0.5}, {}], ["성방패", {"vit": 0.7, "res": 0.4}, {}], ["성유물함", {"luck": 0.4, "res": 0.4}, {"kill_heal": 0.05}], ["빛의 방패", {"vit": 0.6, "res": 0.5}, {"shield": 30.0}], ["기도서", {"int": 0.5, "res": 0.4}, {"res_gain": 0.05}]],
		"ring": [["성스러운 반지", {"vit": 0.5, "res": 0.3}, {}], ["맹세의 반지", {"str": 0.6, "vit": 0.2}, {"stun": 0.01}]],
		"neck": [["성스러운 목걸이", {"vit": 0.5, "res": 0.4}, {"kill_heal": 0.05}], ["십자가 목걸이", {"str": 0.4, "res": 0.4}, {"shield": 20.0}]],
	},
	"necromancer": {
		"helm": [["해골 두건", {"int": 0.7, "vit": 0.2}, {"res_max": 4.0}], ["망령 가면", {"int": 0.6, "res": 0.3}, {"crit": 0.01}], ["뼈 왕관", {"int": 0.5, "vit": 0.4}, {}], ["사신 두건", {"int": 0.7}, {"execute": 0.01}], ["역병 가면", {"int": 0.6, "vit": 0.3}, {"burn": 0.01}]],
		"armor": [["망자의 로브", {"int": 0.5, "vit": 0.5}, {}], ["수의", {"int": 0.6, "res": 0.3}, {}], ["뼈 흉갑", {"vit": 0.7, "str": 0.3}, {}], ["역병 로브", {"int": 0.7, "vit": 0.3}, {"burn": 0.01}], ["어둠 망토", {"int": 0.5, "dex": 0.3}, {"dodge": 0.01}]],
		"gloves": [["뼈 손아귀", {"int": 0.7, "str": 0.2}, {}], ["시체 장갑", {"int": 0.6, "vit": 0.3}, {"kill_heal": 0.05}], ["저주 손싸개", {"int": 0.8}, {"frost": 0.01}], ["영혼 장갑", {"int": 0.6, "luck": 0.2}, {"res_gain": 0.05}], ["사신의 손", {"int": 0.7, "str": 0.2}, {"execute": 0.01}]],
		"boots": [["그림자 신발", {"dex": 0.5, "int": 0.3}, {"res_gain": 0.05}], ["무덤 장화", {"vit": 0.5, "int": 0.3}, {}], ["영혼 걸음", {"dex": 0.4, "res": 0.4}, {}], ["해골 장화", {"vit": 0.4, "res": 0.4}, {}], ["안개 걸음", {"dex": 0.6}, {"speed": 0.02}]],
		"offhand": [["해골 부적", {"int": 0.8, "vit": 0.2}, {}], ["영혼 단지", {"int": 0.6, "luck": 0.3}, {"res_gain": 0.05}], ["저주 인형", {"int": 0.7}, {"execute": 0.01}], ["사령서", {"int": 0.8}, {"area": 0.02}], ["뼈 지팡이 부적", {"int": 0.6, "vit": 0.3}, {"kill_heal": 0.05}]],
		"ring": [["해골 반지", {"int": 0.6, "vit": 0.2}, {}], ["영혼 반지", {"int": 0.5, "luck": 0.3}, {"res_gain": 0.05}]],
		"neck": [["뼈 목걸이", {"int": 0.5, "vit": 0.4}, {}], ["망령 펜던트", {"int": 0.6, "res": 0.3}, {"frost": 0.01}]],
	},
}
## 모든 직업 공용: 반지 4종, 목걸이 4종
const COMMON_GEAR := {
	"ring": [["힘의 반지", {"str": 0.6, "vit": 0.2}, {}], ["민첩의 반지", {"dex": 0.6, "luck": 0.2}, {}], ["지혜의 반지", {"int": 0.6, "res": 0.2}, {}], ["행운의 반지", {"luck": 0.8}, {}]],
	"neck": [["수호 목걸이", {"res": 0.6, "vit": 0.3}, {}], ["생명 목걸이", {"vit": 0.7}, {}], ["마력 목걸이", {"int": 0.4, "dex": 0.2, "str": 0.2}, {"scdr": 0.01}], ["사냥꾼 목걸이", {"dex": 0.3, "str": 0.3, "luck": 0.3}, {"crit": 0.01}]],
}
## 보조 칸 아이콘(직업마다), 목걸이는 반지 그림에 색
const OFFHAND_ICON := {"warrior": "icon_shield", "mage": "icon_orb", "elf": "icon_arrow", "paladin": "icon_sanctuary", "necromancer": "icon_skeleton"}
## 기본형마다 조금씩 다른 색 (같은 그림을 다른 아이템처럼)
const GEAR_TYPE_TINT: Array[Color] = [Color.WHITE, Color(0.85, 0.92, 1.0), Color(1.0, 0.9, 0.78), Color(0.88, 1.0, 0.86), Color(1.0, 0.85, 0.92)]
## 접두어 10종: [id, 접두어, 색, 더하는 능력치(× GEAR_SEC)]. 드롭 25%(행운 적용), 상점·합성에도 나온다
const GEAR_AFFIXES := [
	["fire", "화염의", Color(1.0, 0.55, 0.3), {"burn": 0.02, "str": 2.0}],
	["frost", "서리의", Color(0.55, 0.85, 1.0), {"frost": 0.02, "int": 2.0}],
	["storm", "폭풍의", Color(1.0, 0.95, 0.45), {"chain": 0.02, "dex": 2.0}],
	["shadow", "그림자의", Color(0.65, 0.55, 0.95), {"dodge": 0.02, "dex": 2.0}],
	["sage", "현자의", Color(0.5, 0.9, 1.0), {"xp": 0.04, "int": 3.0}],
	["giant", "거인의", Color(0.95, 0.75, 0.5), {"str": 3.0, "vit": 3.0}],
	["wind", "바람의", Color(0.6, 1.0, 0.8), {"speed": 0.03, "dex": 2.0}],
	["lucky", "행운의", Color(0.4, 1.0, 0.55), {"luck": 5.0}],
	["ward", "수호의", Color(0.85, 0.9, 1.0), {"res": 5.0, "thorns": 0.2}],
	["time", "시간의", Color(0.6, 0.75, 1.0), {"scdr": 0.02, "int": 2.0}],
	["keen", "예리한", Color(1.0, 0.85, 0.3), {"crit": 0.03, "dex": 1.0}],
	["deadly", "치명의", Color(1.0, 0.35, 0.3), {"crit_dmg": 0.2, "crit": 0.01}],
]
const GEAR_AFFIX_P := 0.25


## 상점 장비 가격 = 장비 값 × GSHOP_MARKUP (판매는 장비 값의 15%라 되팔아 남길 수 없다)
const GSHOP_MARKUP := 3.5


## 상점·보상 장비 등급: 깬 스테이지와 행운이 높을수록 위 등급
static func roll_shop_tier(stage_lv: int, luck: float) -> int:
	var lm := luck_mult(luck)
	var w: Array[float] = [40.0, 35.0 + 2.0 * stage_lv, (12.0 + 2.0 * stage_lv) * lm, (3.0 + 1.0 * stage_lv) * lm]
	var r := randf() * (w[0] + w[1] + w[2] + w[3])
	for i in 4:
		r -= w[i]
		if r <= 0.0:
			return mini(i + 1, gear_cap(maxi(stage_lv, 1)))
	return gear_cap(maxi(stage_lv, 1))


## 장비 값(상점 가격 기준, 판매는 SELL_RATE): 등급 값 × 접두어 1.3, 세트는 SET_VALUE
static func gear_price(id: String) -> int:
	var u := unique(id)
	if u.is_empty():
		return 0
	if u.has("set"):
		return SET_VALUE
	if u.has("grade"):
		return NAMED_PRICE[int(u["grade"])]
	return roundi(GEAR_VALUE[clampi(int(u["tier"]), 1, MAX_TIER) - 1] * (1.3 if str(u.get("affix", "")) != "" else 1.0))
static var _gcache := {}


static func _gear_types(cls: String, kind: String) -> Array:
	if cls == "any":
		return COMMON_GEAR.get(kind, [])
	return CLASS_GEAR.get(cls, {}).get(kind, [])


static func gear_id(cls: String, kind: String, ti: int, tier: int, affix: String = "") -> String:
	return "g_%s_%s_%d_%d%s" % [cls, kind, ti, tier, ("~" + affix) if affix != "" else ""]


static func _affix(id: String) -> Array:
	for a in GEAR_AFFIXES:
		if a[0] == id:
			return a
	return []


## 생성형 장비 하나. 없는 id면 빈 사전
static func gitem(id: String) -> Dictionary:
	if _gcache.has(id):
		return _gcache[id]
	if not id.begins_with("g_"):
		return {}
	var base := id
	var ax := ""
	if id.contains("~"):
		base = id.get_slice("~", 0)
		ax = id.get_slice("~", 1)
	var p := base.split("_")
	# necromancer 같은 이름에 _가 없으므로 g, cls, kind, ti, tier 5조각
	if p.size() != 5:
		return {}
	var cls := p[1]
	var kind := p[2]
	var ti := int(p[3])
	var tier := int(p[4])
	var types := _gear_types(cls, kind)
	if ti < 0 or ti >= types.size() or tier < 1 or tier > MAX_TIER:
		return {}
	var a: Array = []
	if ax != "":
		a = _affix(ax)
		if a.is_empty():
			return {}
	var tp: Array = types[ti]
	var st := {}
	for k in tp[1]:
		st[k] = roundf(float(tp[1][k]) * GEAR_CORE[tier - 1])
	for k in tp[2]:
		st[k] = float(st.get(k, 0.0)) + (float(tp[2][k]) if k == "shield" else float(tp[2][k]) * GEAR_SEC[tier - 1])
	var col: Color = GEAR_TYPE_TINT[ti % GEAR_TYPE_TINT.size()]
	var ax_st := {}
	if not a.is_empty():
		for k in a[3]:
			var v := float(a[3][k]) * GEAR_SEC[tier - 1]
			if CORE_STATS.has(k):
				v = roundf(v)
			st[k] = float(st.get(k, 0.0)) + v
			ax_st[k] = v
		col = a[2]
	var icon := ""
	if kind == "offhand":
		icon = OFFHAND_ICON.get(cls, "icon_shield")
	var g := {"id": id, "cls": cls, "kind": kind, "tier": tier, "ti": ti, "noun": tp[0], "pre": a[1] if not a.is_empty() else "",
		"name": tp[0], "st": st, "ax_st": ax_st, "color": col, "icon": icon, "affix": ax}
	_gcache[id] = g
	return g


## 직업이 낄 수 있는 장비인가 (공용은 모든 직업)
static func can_wear(id: String, cls: String) -> bool:
	var u := unique(id)
	if u.is_empty():
		return false
	var c := str(u.get("cls", "any"))
	return c == "any" or c == cls


## 장비 하나 뽑기: 지금 직업 부위 70%, 공용 30%. 접두어 25%(행운 적용)
static func roll_gear(cls: String, tier: int, luck: float = 0.0) -> String:
	var c := cls
	var kind: String
	if randf() < 0.3:
		kind = COMMON_KINDS[randi() % COMMON_KINDS.size()]
		# 반지·목걸이: 절반은 그 직업 전용 장신구, 절반은 공용
		if _gear_types(cls, kind).is_empty() or randf() < 0.5:
			c = "any"
	else:
		kind = CLASS_KINDS[randi() % CLASS_KINDS.size()]
	var types := _gear_types(c, kind)
	var ax := ""
	if randf() < GEAR_AFFIX_P * luck_mult(luck):
		ax = GEAR_AFFIXES[randi() % GEAR_AFFIXES.size()][0]
	return gear_id(c, kind, randi() % types.size(), clampi(tier, 1, MAX_TIER), ax)


## 이 직업이 쓸 수 있는 장비 id 전부(접두어 없는 것). 테스트·디버그용
static func gear_ids(cls: String, with_affix: bool = false) -> Array[String]:
	var out: Array[String] = []
	for c in [cls, "any"]:
		for kind in (CLASS_KINDS + COMMON_KINDS if c != "any" else COMMON_KINDS):
			for ti in _gear_types(c, kind).size():
				for t in range(1, MAX_TIER + 1):
					out.append(gear_id(c, kind, ti, t))
					if with_affix:
						for a in GEAR_AFFIXES:
							out.append(gear_id(c, kind, ti, t, a[0]))
	return out


## 세트 장비는 직업 전용: u_<기존>@<직업>. 반지 부위는 보조 칸으로, 이름은 세트 접두어 + 그 직업 명사
const SET_PRE := {"skeleton": "해골왕의", "butcher": "도살자의", "spider": "거미 여왕의", "frost": "서리 리치의", "golem": "화염 골렘의", "demon": "마왕의"}


static func _set_item(id: String) -> Dictionary:
	var base := id.get_slice("@", 0)
	var cls := id.get_slice("@", 1)
	if not CLASS_GEAR.has(cls):
		return {}
	var tpl := {}
	for u in UNIQUE_GEAR:
		if u["id"] == base:
			tpl = u
	if tpl.is_empty():
		return {}
	var kind: String = tpl["kind"]
	if kind == "ring":
		kind = "offhand"
	var tp: Array = CLASS_GEAR[cls][kind][0]
	var st := {}
	for k in tp[1]:
		st[k] = roundf(float(tp[1][k]) * GEAR_CORE[UNIQUE_TIER - 1])
	for k in tpl["st"]:
		st[k] = float(st.get(k, 0.0)) + float(tpl["st"][k])
	return {"id": id, "cls": cls, "kind": kind, "place": tpl["place"], "set": tpl["set"], "name": SET_PRE[tpl["set"]] + " " + tp[0],
		"pre": SET_PRE[tpl["set"]], "noun": tp[0], "st": st, "icon": OFFHAND_ICON.get(cls, "") if kind == "offhand" else "", "base": base}


# ---------- 이름 장비 (300개): 이름마다 기능이 다르다 ----------
## 효과 20종 × 부위 5종 × 등급 3(마법, 희귀, 영웅). 이름 = 효과 접두어 + 부위·등급 명사 (예: 화염의 두건 / 화염의 투구 / 화염의 왕관).
## 칸에는 등급(2, 3, 4)의 기본 장비 효과가 들어가고, 이름의 효과(st)가 더해진다. 세트 효과는 없다.
## 얻는 곳: 상점 "장비" 탭(골드, 8칸 진열, 판이 끝나면 교체), 정예 2%, 보스 1개(희귀 이상). 행운 적용.
const NAMED_EFFECTS := [
	["crit_dmg", "파괴의", 0.15], ["elite", "사냥꾼의", 0.12], ["kb", "강타의", 0.3], ["execute", "처형자의", 0.04],
	["burn", "화염의", 0.04], ["chain", "뇌전의", 0.04], ["stun", "천둥의", 0.03], ["frost", "서리의", 0.03],
	["crit_heal", "흡혈귀의", 0.3], ["rage", "광전사의", 0.12], ["kill_heal", "포식자의", 0.15], ["kill_burst", "폭발의", 0.03],
	["kill_scd", "시간술사의", 0.015], ["xp", "현자의", 0.06], ["gold", "탐욕의", 0.08], ["dodge", "환영의", 0.03],
	["thorns", "가시의", 0.4], ["shield", "수호자의", 40.0], ["luck", "행운의", 8.0], ["res_gain", "기공의", 0.08],
]
const NAMED_NOUNS := {
	"helm": ["두건", "투구", "왕관"], "armor": ["조끼", "갑옷", "판금갑주"], "gloves": ["장갑", "건틀릿", "손아귀"],
	"boots": ["신발", "장화", "전투화"], "ring": ["반지", "인장", "성반지"],
}
## 이름 장비 아이콘 색(효과마다). 같은 칸 그림에 색만 입혀 다른 장비처럼 보이게 한다
const SP_COLORS := {
	"crit_dmg": Color(1.0, 0.4, 0.35), "elite": Color(0.95, 0.6, 0.3), "kb": Color(0.8, 0.7, 0.55), "execute": Color(0.7, 0.2, 0.25),
	"burn": Color(1.0, 0.5, 0.2), "chain": Color(1.0, 0.95, 0.45), "stun": Color(0.95, 0.85, 0.5), "frost": Color(0.55, 0.85, 1.0),
	"crit_heal": Color(0.85, 0.25, 0.45), "rage": Color(0.95, 0.3, 0.2), "kill_heal": Color(0.5, 0.95, 0.5), "kill_burst": Color(1.0, 0.65, 0.3),
	"kill_scd": Color(0.6, 0.75, 1.0), "xp": Color(0.5, 0.9, 1.0), "gold": Color(1.0, 0.82, 0.25), "dodge": Color(0.75, 0.65, 1.0),
	"thorns": Color(0.6, 0.85, 0.4), "shield": Color(0.85, 0.9, 1.0), "luck": Color(0.4, 1.0, 0.55), "res_gain": Color(0.7, 0.55, 1.0),
}


## 희귀·이름 장비의 아이콘 색
static func ucolor(id: String) -> Color:
	var u := unique(id)
	if u.is_empty():
		return Color.WHITE
	if u.has("color"):
		return u["color"]
	if not u.has("grade"):
		return UNIQUE_COLOR
	return SP_COLORS.get(u["st"].keys()[0], Color.WHITE)


const NAMED_GRADES: Array[String] = ["마법", "희귀", "영웅"]
const NAMED_MULT: Array[float] = [1.0, 1.6, 2.3]
const NAMED_PRICE: Array[int] = [200, 600, 1600]
## 정예가 이름 장비를 떨어뜨릴 확률
const NAMED_ELITE := 0.02
static var _named: Array[Dictionary] = []


static func named_gear() -> Array[Dictionary]:
	if not _named.is_empty():
		return _named
	for e in NAMED_EFFECTS:
		for kind in NAMED_NOUNS:
			for gi in 3:
				var key: String = e[0]
				var v: float = float(e[2]) * NAMED_MULT[gi]
				if key == "shield":
					v = [40.0, 30.0, 22.0][gi]
				elif key == "luck":
					v = roundf(v)
				_named.append({"id": "n_%s_%s_%d" % [kind, key, gi + 1], "kind": kind, "tier": gi + 2, "grade": gi,
					"name": "%s %s" % [e[1], NAMED_NOUNS[kind][gi]], "pre": e[1], "noun": NAMED_NOUNS[kind][gi], "st": {key: v}})
	return _named


## 이름 장비 하나 뽑기. 깬 스테이지가 높고 행운이 높을수록 희귀·영웅이 잘 나온다. min_grade: 0 마법, 1 희귀
static func roll_named(stage_lv: int, luck: float, min_grade: int = 0) -> Dictionary:
	var lm := luck_mult(luck)
	var w: Array[float] = [70.0, (25.0 + 3.0 * stage_lv) * lm, (5.0 + 1.5 * stage_lv) * lm]
	for i in min_grade:
		w[i] = 0.0
	var r := randf() * (w[0] + w[1] + w[2])
	var gi := 0
	for i in 3:
		r -= w[i]
		if r <= 0.0:
			gi = i
			break
	var pool: Array[Dictionary] = []
	for u in named_gear():
		if int(u["grade"]) == gi:
			pool.append(u)
	return pool[randi() % pool.size()]


static func uname(id: String) -> String:
	var u := unique(id)
	if u.is_empty():
		return ""
	var nm := TranslationServer.translate(u["name"])
	if u.has("pre"):
		# 이름 장비: 접두어와 이름을 따로 번역해 붙인다
		nm = "%s %s" % [TranslationServer.translate(u["pre"]), TranslationServer.translate(u["noun"])]
	if u.has("grade"):
		nm += " [%s]" % TranslationServer.translate(NAMED_GRADES[int(u["grade"])])
	elif id.begins_with("g_"):
		nm = TranslationServer.translate(u["noun"]) if u["pre"] == "" else "%s %s" % [TranslationServer.translate(u["pre"]), TranslationServer.translate(u["noun"])]
		nm += " [%s]" % TranslationServer.translate(TIER_NAMES[int(u["tier"]) - 1])
	return nm


## 이 장소의 세트 장비 3개 (cls를 주면 그 직업 것, 아니면 원본 템플릿)
static func uniques_of(place: int, cls: String = "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for u in UNIQUE_GEAR:
		if int(u["place"]) == place:
			out.append(u if cls == "" else unique(u["id"] + "@" + cls))
	return out


## 장착한 희귀 장비(칸 -> id)의 추가 능력치 + 세트 효과를 한 사전으로 합친다
static func unique_bonus(gu: Dictionary, cls: String = "") -> Dictionary:
	var out := {}
	var sets := {}
	var aff: Dictionary = CLASS_AFFINITY.get(cls, {})
	for sl in gu:
		var id := str(gu[sl])
		var u := unique(id)
		if u.is_empty():
			continue
		_add_stats(out, _scaled_st(u, cls))
		if u.has("set"):
			sets[u["set"]] = int(sets.get(u["set"], 0)) + 1
	var sb := float(aff.get("set_bonus", 1.0))
	for k in sets:
		var sd: Dictionary = GEAR_SETS[k]
		if int(sets[k]) >= 2:
			_add_stats(out, _mul_st(sd["2"], sb))
		if int(sets[k]) >= 3:
			_add_stats(out, _mul_st(sd["3"], sb))
	return out


# ---------- 직업마다 아이템 빨: 어떤 장비에서 더 큰 힘을 얻는가 ----------
## slot: 그 부위 칸 기본 효과와 장비 능력치 배율, luck: 장비 행운 배율, set_item: 세트 장비 능력치, set_bonus: 세트 효과, affix: 접두어 효과
const CLASS_AFFINITY := {
	"warrior": {"name": "중무장", "desc": "투구·갑옷·보조(방패)의 칸 효과와 능력치 ×1.4", "slot": {"helm": 1.4, "armor": 1.4, "offhand": 1.4}},
	"mage": {"name": "장신구 공명", "desc": "반지·목걸이의 칸 효과와 능력치 ×1.6", "slot": {"ring": 1.6, "neck": 1.6}},
	"elf": {"name": "행운아", "desc": "장비의 행운 ×2, 장갑·장화의 칸 효과와 능력치 ×1.3", "slot": {"gloves": 1.3, "boots": 1.3}, "luck": 2.0},
	"paladin": {"name": "성물 수호", "desc": "세트 장비 능력치 ×1.4, 세트 효과 ×1.6", "set_item": 1.4, "set_bonus": 1.6},
	"necromancer": {"name": "저주 증폭", "desc": "접두어(화염의, 서리의 등) 효과 ×2", "affix": 2.0},
}


## 이 직업이 이 장비에서 받는 배율 (기본 능력치, 접두어 능력치)
static func affinity_mult(cls: String, id: String) -> Vector2:
	var aff: Dictionary = CLASS_AFFINITY.get(cls, {})
	var u := unique(id)
	if aff.is_empty() or u.is_empty():
		return Vector2.ONE
	var fb := float(aff.get("slot", {}).get(u["kind"], 1.0))
	if u.has("set"):
		fb *= float(aff.get("set_item", 1.0))
	return Vector2(fb, float(aff.get("affix", 1.0)))


## 직업 배율을 적용한 장비 능력치(보호막 값은 그대로)
static func _scaled_st(u: Dictionary, cls: String) -> Dictionary:
	var m := affinity_mult(cls, u["id"])
	if m == Vector2.ONE:
		return u["st"]
	var ax: Dictionary = u.get("ax_st", {})
	var out := {}
	for k in u["st"]:
		if k == "shield":
			out[k] = u["st"][k]
			continue
		var a := float(ax.get(k, 0.0))
		out[k] = (float(u["st"][k]) - a) * m.x + a * m.y
	return out


static func _mul_st(st: Dictionary, f: float) -> Dictionary:
	if f == 1.0:
		return st
	var out := {}
	for k in st:
		out[k] = st[k] if k == "shield" else float(st[k]) * f
	return out


static func _add_stats(out: Dictionary, st: Dictionary) -> void:
	for k in st:
		if k == "shield" and out.has(k):
			out[k] = minf(float(out[k]), float(st[k]))
		else:
			out[k] = float(out.get(k, 0.0)) + float(st[k])


static func _stat_line(k: String, v: float) -> String:
	var tr_ := TranslationServer
	match k:
		"might": return tr_.translate("공격력 +%d%%") % roundi(v * 100.0)
		"crit": return tr_.translate("치명타 +%d%%") % roundi(v * 100.0)
		"hp": return tr_.translate("체력 +%d") % int(v)
		"speed": return tr_.translate("이동속도 +%d%%") % roundi(v * 100.0)
		"area": return tr_.translate("범위 +%d%%") % roundi(v * 100.0)
		"magnet": return tr_.translate("자석 +%d%%") % roundi(v * 100.0)
		"luck": return tr_.translate("행운 +%d") % int(v)
		"scdr": return tr_.translate("기술 쿨타임 -%d%%") % roundi(v * 100.0)
		"str": return tr_.translate("힘 +%d") % int(v)
		"dex": return tr_.translate("민첩 +%d") % int(v)
		"int": return tr_.translate("마력 +%d") % int(v)
		"vit": return tr_.translate("체력(능력치) +%d") % int(v)
		"res": return tr_.translate("항마력 +%d") % int(v)
	if WEAPON_SP.has(k):
		return _sp_text(k, v)
	return k


static func stats_text(st: Dictionary) -> String:
	var parts: Array[String] = []
	for k in st:
		parts.append(_stat_line(k, float(st[k])))
	return ", ".join(parts)


## 희귀 장비 설명: 이름, 기본(전설 등급) 효과 + 추가 능력치 + 세트
static func unique_text(id: String) -> String:
	var u := unique(id)
	if u.is_empty():
		return ""
	var tr_ := TranslationServer
	var base := "%s  (%s)\n%s\n★ %s" % [uname(id), tr_.translate(KIND_LABEL[u["kind"]]), equip_effect(u["kind"], utier(id)), stats_text(u["st"])]
	if not u.has("set"):
		return base
	var sd: Dictionary = GEAR_SETS[u["set"]]
	return base + "\n%s: 2 %s / 3 %s" % [tr_.translate(sd["name"]), stats_text(sd["2"]), stats_text(sd["3"])]
