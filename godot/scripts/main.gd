class_name Main
extends Node2D
## 게임 루프, 전투/성장, 장비와 진화, 보스, 영구 강화

enum State { TITLE, PLAYING, LEVELUP, DEAD, PAUSED, DYING }

const BLOOD := Color(0.69, 0.125, 0.125)
const BONE_COL := Color(0.91, 0.88, 0.78)
const CHEST_CAP := 32
## 초당 체력 자연 회복
const REGEN := 0.25

## 직업 게이지 옆 아이콘 (docs/atlas/35_ui_classes.md)
const CLASS_GAUGE_ICON := {"warrior": "ui_gauge_icon_rage", "mage": "ui_gauge_icon_element", "elf": "ui_gauge_icon_focus", "paladin": "ui_gauge_icon_faith", "necromancer": "ui_gauge_icon_corpse"}
var state := State.TITLE
## 이번 판의 캐릭터와 정령
var char_id := "warrior"
var spirit_id := "fire"
var spirit: Spirit
var skills: Skills
var cls: ClassSys
## 직업 기술 3개 (Q, E, R)
var actives: Actives
## 유물 (판 안에서 줍는 특수 아이템)
var relics: Relics
## 무기 기술 (장착한 무기 종류마다 다른 자동 기술)
var wtech: WTech
var loot: Loot
var mobai: MobAI
var midboss: MidBoss
var events: Events
var fun: Fun
var dbg_goblin := false
var dbg_altar := false
## _recalc()가 계산한 기본값. 매 프레임 직업 시스템 배율(분노, 달리기 등)을 곱해 might/cdr/haste를 만든다
var base_might := 1.0
var base_cdr := 1.0
var base_haste := 1.0
var dmg_taken := 1.0
var hero_base := "hero"
var hero_tint := Color.WHITE
## 메인 화면이 떠 있는지 (Android 뒤로 가기: 메인이면 종료, 하위 메뉴면 메인으로)
var at_main := false
## 이번 판에서 얻은 장비 [종류, 등급]. 판이 끝나면(또는 자동 저장 때) 가방에 넣는다.
var run_loot: Array = []
var banked_loot := 0
## 이번 판에 끼고 있는 직업 무기 아이템(Data.WEAPON_ITEMS 한 항목)과 이번 판에 얻은 무기 id들
var wpn: Dictionary = {}
var run_wloot: Array[String] = []
var banked_wloot := 0
## 무기 아이템의 초당 회복
var wregen := 0.0
## 디버그: --witem=<무기 아이템 id> 로 이번 판 무기를 정한다
var dbg_witem := ""
## --free-skill: 기술 자원을 쓰지 않는다, --luck=N: 행운 더하기 (확인용)
var dbg_free_skill := false
var dbg_luck := 0.0
## 행운 (Data.luck_mult), 이번 판 행운의 부적 보너스
var luck := 0.0
var run_luck := 0.0
## 이번 판 보스 처치 수, 일일 임무·숙련도에 이미 반영한 진행 값
var run_bosses := 0
var run_won := false
## 죽음 연출: 쓰러진 뒤 흐른 시간 (State.DYING). DYING_SEC 뒤 게임 오버 화면
var dying_t := 0.0
const DYING_SEC := 2.4
## 클리어 세리머니: 남은 시간, 다음 폭죽까지
var cele_t := 0.0
var cele_fx_t := 0.0
const CELE_SEC := 4.0
var bank_p := {}
## 판 끝 화면에 보여 줄 숙련도·임무·첫 클리어 알림
var run_notes: Array[String] = []
## 메인 화면 알림 (출석 보상). 게임을 시작하면 지운다
var title_notice := ""
## 무기 특수 효과 (Data.wbuff를 _recalc에서 풀어 둔다. hit()가 자주 불리므로 딕셔너리를 보지 않는다)
var w_crit_dmg := 2.0
var w_elite := 1.0
var w_kb := 1.0
var w_execute := 0.0
var w_burn := 0.0
var w_chain := 0.0
var w_stun := 0.0
var w_frost := 0.0
var w_crit_heal := 0.0
var w_rage := 0.0
var w_kill_heal := 0.0
var w_kill_burst := 0.0
var w_kill_scd := 0.0
var w_gold := 0.0
var w_dodge := 0.0
var w_thorns := 0.0
var w_shield := 0.0
var w_pierce := 0        # 무기 관통 +N (화살·뼈창·화염구)
var w_no_pierce := 0.0   # 관통 불가 무기: 투사체가 첫 적에서 멈추고 피해 +이만큼
var w_power := 0.5       # 무기 세기 0~1.5 (등급·공격력·무게) → 맞힐 때 진동 세기
var buzz_ms := 0         # 마지막 타격 진동 시각
var last_gold := -1      # 돈 소리: 지난 프레임의 보유 골드
var last_run_gold := 0   # 돈 소리: 지난 프레임의 판 골드
var w_shield_t := 0.0
var w_thorn_t := 0.0
## 맞힐 때 확률 효과가 하나라도 있는지, 효과 안에서 다시 효과가 터지지 않게 막는 잠금
var w_proc := false
var _w_lock := false
## 정령 만남: 나타난 정령 id(""=없음), 위치, 남은 시간, 다음 확률 굴림 시각
var meet_id := ""
var meet_pos := Vector2.ZERO
var meet_life := 0.0
var meet_roll_t := 0.0
var meet_done := false
## 정령이 나타난 뒤 대화창이 저절로 열리기까지 (초)
var meet_auto_t := 0.0
## 이번 판에 "행운이 정령을 부른다" 알림을 했는지
var luck_hint := false
var dbg_meet := false
var dbg_tired := false
var dbg_epic := false
## --mid: 3초 뒤 이 스테이지의 중간 보스(없으면 장소 1의 무덤지기)
var dbg_mid := false
## 확인용: 2초 뒤 판 중 장비·아이템 화면을 연다(--bagview)
var dbg_bag := false
## 확인용: 2초 뒤 강화 창을 연다(--statview, 강화 점수 6)
var dbg_stat := false
## 확인용: 2초 뒤부터 기술 1칸을 누른 채 끄는 것처럼 방향 표시(--aimview)
var dbg_aim := false
var dbg_aim_k := 0
## 확인용: 그 칸 기술을 준비되는 대로 계속 쓴다(--castview=칸, 움직이지 않음)
var dbg_cast_k := -1
## 디버그 인자로 지정한 캐릭터/정령/첫 화면
var dbg_char := ""
var dbg_spirit := ""
## 확인용 정령 레벨(--spirit-lv=N, 메모리에만)
var dbg_spirit_lv := 0
## 정령 시련 알림을 이번 판에 했는지
var spirit_gate_told := false
## 하루 횟수를 다 써서 정령 없이 시작한 판(정령의 부름을 주우면 돌아온다)
var spirit_tired := ""
var dbg_menu := ""
var dbg_mode := ""
var stuck_t := 0.0
var dbg_loadout := -1
## 진행 단계별 예상 장비 [무기 등급, 변종, 장비 등급, 영구 강화 레벨]. 밸런스 측정(--loadout=N, tools/balance_stages.sh)용
const LOADOUTS := [[1, false, 0, 0], [2, false, 1, 1], [3, true, 2, 2], [3, true, 3, 3], [4, true, 3, 4], [4, true, 4, 5], [5, true, 4, 5], [6, true, 5, 99]]


## 메모리에만: 직업마다 그 등급 무기(변종이면 불꽃), 모든 칸 장비, 영구 강화
func _apply_loadout(n: int) -> void:
	var lo: Array = LOADOUTS[clampi(n, 0, LOADOUTS.size() - 1)]
	for cd in Data.CHARACTERS:
		var pool := Data.witems(cd["id"], int(lo[0]))
		var wid: String = pool[0]["id"] + ("~flame" if lo[1] else "")
		Save.wequip[cd["id"]] = wid
	# 직업마다 모든 칸에 그 등급 장비 (기본형 0번, 반지·목걸이는 공용)
	var keep := Save.gear_cls
	for cd in Data.CHARACTERS:
		Save.use_class(cd["id"])
		Save.gear = {}
		Save.gear_u = {}
		if int(lo[2]) > 0:
			for sl in Data.SLOTS:
				var kind: String = Data.SLOT_KIND[sl]
				var id := Data.gear_id("any" if Data.COMMON_KINDS.has(kind) else cd["id"], kind, 0, int(lo[2]))
				Save.gear_u[sl] = id
				Save.gear[sl] = int(lo[2])
	Save.use_class(keep if keep != "" else Save.sel_char)
	for id in Data.UPGRADE_IDS:
		Save.ups[id] = mini(int(lo[3]), int(Data.UPGRADES[id]["max"]))
var dbg_ult := false
var dbg_no_class := false
var dbg_no_ult := false
## 끌 직업 기술 ID (--no-skill은 전부, --skill-off=taunt,nova 는 일부). 밸런스 비교용
var dbg_skill_off: Array[String] = []
## --skills: 직업 기술을 레벨과 상관없이 처음부터 연다 (확인용)
var dbg_skills_open := false
## 확인용: --sk=hook,slam,execute (그 기술로 칸을 바로 고름), --skevo (모든 기술·궁극기 진화)
var dbg_sk: Array[String] = []
var dbg_skevo := false
## 확인용: --lv=N (1초 뒤 판 레벨을 N으로, 기술 카드 확인)
var dbg_lv := 0
## --relic: 시작할 때 직업 유물을 모두 Lv1로 준다 (확인용)
var dbg_relic := false
## 지금 능력치 6개 (일시정지 화면 표시용, _recalc가 채운다)
var stats_now := {}
## 항마력: 보스 탄환·바닥 공격 피해 배율
var res_mult := 1.0
## 측정(--log): 판 중 가장 낮았던 체력 비율
var hp_low := 1.0
## 유니크 획득 연출 동안 게임을 느리게 (초)
var slowmo_t := 0.0
var time := 0.0
var kills := 0
var run_gold := 0
var run_elites := 0
## 이미 저장소에 반영한 값 (앱이 백그라운드로 가거나 런이 끝날 때 차이만 더한다)
var banked_gold := 0
var banked_kills := 0
var banked_elites := 0
var ach_t := 0.0
var autosave_t := 0.0
var run_new_ach: Array[String] = []

# 능력치 (패시브 + 장비 + 영구 강화에서 _recalc()로 계산)
var might := 1.0
var haste := 1.0
var cdr := 1.0
## 기술 가속: 직업 기술과 궁극기 쿨타임 배율 (모래시계 패시브, 투구, 명상 강화)
var scdr := 1.0
var area := 1.0
var magnet := 56.0   # 지금 끌어오는 반경(자석이 꺼져 있으면 MAG_BASE = 발밑)
## 자석은 특수 능력(사용자 요청 2026-12-09): 기본은 발밑에서만 줍는다.
## 장비·무기·자석 반지(mag_power > 0)가 있으면 쿨타임마다 mag_t초 동안 넓게 끌어온다. 자석 아이템은 3초 동안 화면 전체.
const MAG_BASE := 56.0
const MAG_ITEM_SEC := 3.0
var mag_power := 0.0   # 자석 능력 합(0이면 자석 없음)
var mag_range := 1.0   # 범위 배율(탐욕 강화, 직업)
var mag_cd := 0.0      # 다음 발동까지
var mag_t := 0.0       # 남은 발동 시간
var mag_full := false  # 아이템 자석(화면 전체)
var mag_fx_t := 0.0
var crit_chance := 0.08
## 직업 치명타 색 (Data.CLASS_CRIT)
var crit_col := Color(1.0, 0.78, 0.2)
## 치명타 큰 연출(고리) 간격
var crit_fx_cd := 0.0
var max_hp := 0.0
var xp_mult := 1.0
var passives := {}
var equip := {}  # slot -> tier(1~4)
## 판 중 낀 희귀 장비 (칸 -> id), 이번 판에 얻은 희귀 장비
var equip_u := {}
var run_uloot: Array[String] = []
var banked_uloot := 0
var run_overflow := 0
var run_overflow_g := 0

# 플레이어
var ppos := Vector2.ZERO
var php := 0.0
var pface := 1.0
## 공격한 쪽을 잠깐 바라본다(이 시간 동안은 움직여도 몸이 돌지 않는다)
var face_lock := 0.0
var iframes := 0.0
var plevel := 1
## 레벨업 강화 카드(2026-12-10): 남은 장수와 카드가 열려 있는지. 직업 무기 레벨, 기술 레벨(진화·각성)을 골라 올린다
## 아직 안 쓴 강화 점수
var sp_pts := 0
## 강화 점수를 쓰지 않고 둔 시간(안내 말풍선)
var sp_idle := 0.0
var sp_hint_t := 0.0
var sp_last := 0
const SP_HINT_SHOW := 4.0
const SP_HINT_GAP := 60.0
var dbg_no_grow := false
var pxp := 0.0
var panim := 0.0
var pflash := 0.0
var hurt_fx := 0.0   # 피격 붉은 가장자리 세기(피해 비율에 비례, 점점 사라짐)
var beat_t := 0.0    # 체력이 낮을 때 심장 박동 진동 간격
var pmoving := false
var revive_left := 0

var atlas: AtlasData
var monsters: Monsters
var weapons: Weapons
var fx: Fx
var sfx: Sfx
var bgm: Bgm
var ui: Ui
var eshots: EnemyShots
var boss: Boss
var cam: Camera2D
var floor_spr: Sprite2D
var shadow_mm: MM
var hero_mm: MM
## 장비 빛 테두리(주인공 그림 모양을 한 색으로 칠해 조금 크게 뒤에 그린다)
var hero_glow_mm: MM
## 장착한 장비로 바뀌는 모습: 몸 색(갑옷·투구), 테두리 색(무기 변종·높은 등급, a=0이면 없음)
var hero_gear_tint := Color.WHITE
var hero_glow := Color(0, 0, 0, 0)
var gem_mm: MM
var chest_mm: MM
var bar_node: Node2D

# 경험치 보석
var gn := 0
var gpos := PackedVector2Array()
var gv := PackedFloat32Array()
var gp := PackedByteArray()
var gs := PackedFloat32Array()

# 장비 상자
var cn := 0
var cpos := PackedVector2Array()
var ctier := PackedByteArray()

var cam_pos := Vector2.ZERO
var zoom := 1.0
var wave_timer := 30.0
var elite_timer := 60.0
var boss_done := false
## 현재 스테이지(1부터)
var stage := 1
## 판 종류: "" 보통, "daily" 오늘의 던전, "tower" 끝없는 탑 (meta.gd). next_mode는 start()가 한 번 쓰고 비운다
var run_mode := ""
var next_mode := ""
var mode_k := {}
var mode_stage := 0
var mode_floor := 0
## 이번 실행에서 도감에 이미 적은 몬스터 종류 (처치마다 딕셔너리를 뒤지지 않게)
var codex_m := PackedByteArray()
## 보스 기술에 맞아 느려진 남은 시간
var pslow_t := 0.0
var xp_step := 0
var xp_step_t := 0.0
var purge_pending := false
var purging := false
var purge_fx := 0
var victory_t := -1.0
var loadout_dirty := true
var fps := 60.0

# 조이스틱
var joy_active := false
var joy_base := Vector2.ZERO
var joy_vec := Vector2.ZERO

# 디버그 인자
var stress := 0
var god := false
var autopick := false
var dbg_boss := -1
var dbg_stage := 0
var dbg_evo := false
var dbg_time := 0.0
var die_at := 0.0
var dbg_hp := -1.0  # --hp=퍼센트: 체력을 그 비율로 고정(저체력 화면 확인)
var open_shop_at_start := false
## 시작할 때 열 상점 탭 (--shop-tab=N)
var shop_tab_start := 0
## 골드 인앱 결제
var iap: Iap
## 광고 보고 골드 받기 (하루 1번)
var ads: Ads
## 지금 열린 상점 탭 (-1 = 상점이 닫힘). 결제 결과가 오면 이 탭을 다시 그린다
var shop_tab := -1
var open_ach_at_start := false
var bot := false
var log_on := false
var log_next := 60.0
var boss_log := {}
var frames := 0
var perf_sim := 0.0
var perf_render := 0.0
var perf_frames := 0
var pb := {}
var r_cpu := 0.0
var r_gpu := 0.0
var r_n := 0
var proc_ms := 0.0
var pt := 0
var shot_path := ""
## --ui-audit: 스크린샷 순간에 화면 밖으로 나간 UI를 찾아 출력한다(스크롤 안의 내용은 제외)
var ui_audit := false
## --log용: 지난 1분 동안 일반 몬스터에 들어간 피해(넘친 피해 제외)
var dmg_log := 0.0
var hit_log := 0.0
var frac_log := 0.0
var kill_log := 0.0
var shot_dir := ""
var walk_dir := Vector2.ZERO
var shot_every := 3.0
var shot_n := 0
var shot_at := 0.0
var quit_at := 0.0
var elapsed := 0.0

var uv_gem: Vector4
var sz_gem: Vector2
var uv_shadow: Vector4
var sz_shadow: Vector2
var uv_star: Vector4
var sz_star: Vector2
## 이펙트 층: 바닥(시체, 소환진, 예고선, 먼지)과 위(타격, 폭발, 빛기둥)
var fx_under: Effects
var fx_over: Effects
# 주인공 애니메이션 (docs/atlas/01_hero.md)
const HERO_MS := {
	"idle": [220.0, 180.0, 220.0, 180.0], "walk": [90.0],
	"atk": [70.0, 80.0, 40.0, 90.0, 120.0], "shoot": [60.0, 60.0, 100.0], "hurt": [80.0, 120.0],
	"levelup": [100.0, 90.0, 140.0, 120.0], "die": [90.0, 90.0, 110.0, 70.0, 70.0, 100.0, 100.0],
	# 기술 자세 (docs/atlas/58)
	"cast": [80.0, 100.0, 140.0, 220.0], "dash": [60.0, 90.0, 220.0], "power": [100.0, 110.0, 140.0, 260.0], "guard": [140.0, 420.0],
	# 기술 고유 동작 (docs/atlas/65, 직업 시트마다 6개, 4칸): 준비 → 동작 → 정점 → 마무리(길게)
	"lunge": [70.0, 70.0, 140.0, 220.0], "throw": [90.0, 70.0, 120.0, 200.0], "chop": [110.0, 60.0, 120.0, 220.0],
	"parry": [80.0, 120.0, 180.0, 200.0], "combo": [70.0, 70.0, 70.0, 220.0], "roar": [90.0, 120.0, 200.0, 220.0],
	"blink": [70.0, 90.0, 90.0, 180.0], "slam": [110.0, 70.0, 140.0, 220.0], "barrier": [90.0, 120.0, 200.0, 200.0],
	"point": [80.0, 70.0, 140.0, 200.0], "zap": [80.0, 110.0, 110.0, 220.0], "sky": [100.0, 110.0, 200.0, 220.0],
	"flip": [60.0, 80.0, 80.0, 180.0], "wind": [90.0, 100.0, 140.0, 200.0], "plant": [90.0, 100.0, 160.0, 200.0],
	"aim": [110.0, 140.0, 80.0, 220.0], "volley": [100.0, 110.0, 90.0, 220.0], "call": [90.0, 140.0, 200.0, 200.0],
	"taunt": [80.0, 110.0, 160.0, 220.0], "pray": [120.0, 160.0, 200.0, 220.0], "raise": [100.0, 120.0, 200.0, 220.0],
	"sweep": [90.0, 60.0, 120.0, 220.0], "drain": [90.0, 160.0, 200.0, 200.0], "hurl": [90.0, 70.0, 130.0, 200.0],
	"curse": [90.0, 120.0, 180.0, 200.0],
}
## 기술 동작 동안 자동 공격·피격 자세가 덮어쓰지 못한다(예전엔 0.1초 만에 공격 자세로 바뀌어 기술 자세가 안 보였다)
var pose_lock := 0.0
## 코드 몸짓: 그림이 없어도 기술마다 몸이 다르게 움직인다(앞으로 찌르기, 뛰어 내려찍기, 커지며 포효 ...)
var kick := ""
var kick_t := 0.0
var kick_dur := 0.0
const KICK_DUR := {"lunge": 0.32, "throw": 0.34, "chop": 0.42, "parry": 0.4, "combo": 0.42, "roar": 0.55, "blink": 0.3,
	"slam": 0.42, "barrier": 0.45, "point": 0.32, "zap": 0.42, "sky": 0.5, "flip": 0.36, "wind": 0.42, "plant": 0.4,
	"aim": 0.45, "volley": 0.42, "call": 0.5, "taunt": 0.45, "pray": 0.6, "raise": 0.5, "sweep": 0.36, "drain": 0.5,
	"hurl": 0.34, "curse": 0.42, "cast": 0.34, "dash": 0.3, "power": 0.5, "guard": 0.4}
const HERO_FEET := 12.0
var hero_anim := "idle"
var hero_t := 0.0
var dust_t := 0.0
var gem_uv: Array = []
var gem_sz: Array = []
var uv_chest: Vector4
var sz_chest: Vector2
var uv_guard: Array[Vector4] = []
## 직업 전용 아틀라스(B안: 선택한 직업 그림만 불러온다). 없으면 null이고 공용 아틀라스의 임시 그림을 쓴다.
var catlas: AtlasData
var catlas_cache := {}
## 주인공을 그리는 아틀라스(직업 아틀라스에 주인공 그림이 있으면 그것, 아니면 공용)
var hatlas: AtlasData
var guard_mm: MM
var sprite_mat: ShaderMaterial
## 직업 아틀라스용 이펙트(아래/위). 직업 아틀라스가 없으면 null
var fx_cls_under: Effects
var fx_cls_over: Effects
var sz_guard: Array[Vector2] = []


func _ready() -> void:
	randomize()
	# 모든 버튼에 누름 소리 (판 중 HUD 버튼은 조용히)
	get_tree().node_added.connect(_on_node_added)
	Save.load_data()
	apply_lang()
	Ach.on_unlock = _on_ach_unlock
	Ach.on_tier = _on_ach_tier
	atlas = AtlasData.new()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/sprite.gdshader")
	sprite_mat = mat
	hatlas = atlas

	# 바닥
	floor_spr = Sprite2D.new()
	floor_spr.texture = atlas.floor_texture
	floor_spr.centered = false
	floor_spr.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	floor_spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var fmat := ShaderMaterial.new()
	fmat.shader = load("res://shaders/pixel.gdshader")
	floor_spr.material = fmat
	floor_spr.region_enabled = true
	floor_spr.region_rect = Rect2(0, 0, 1400, 900)
	floor_spr.scale = Vector2(2, 2)
	add_child(floor_spr)

	gem_mm = MM.new(atlas.texture, mat, Cfg.MAX_GEMS)
	chest_mm = MM.new(atlas.texture, mat, CHEST_CAP * 2)
	shadow_mm = MM.new(atlas.texture, mat, 1)
	monsters = Monsters.new(atlas, mat)
	hero_mm = MM.new(atlas.texture, mat, 1)
	var smat := ShaderMaterial.new()
	smat.shader = load("res://shaders/silhouette.gdshader")
	hero_glow_mm = MM.new(atlas.texture, smat, 1)
	guard_mm = MM.new(atlas.texture, mat, 1)
	weapons = Weapons.new(self, atlas, mat)
	spirit = Spirit.new(self, atlas, mat)
	skills = Skills.new(self, atlas, mat)
	cls = ClassSys.new(self)
	actives = Actives.new(self)
	relics = Relics.new(self)
	wtech = WTech.new(self)
	loot = Loot.new(self)
	mobai = MobAI.new(self)
	midboss = MidBoss.new(self)
	events = Events.new(self)
	fun = Fun.new(self)
	eshots = EnemyShots.new(atlas, mat)
	boss = Boss.new(self, eshots)
	fx = Fx.new(atlas, mat)
	# 대규모 학살: 처치가 많을수록 길고 센 진동
	fx.on_mass = func(k: float): vibrate(int(60.0 + 260.0 * k), clampf(0.4 + 0.75 * k, 0.4, 1.0))
	fx_under = Effects.new(atlas, mat, 700)
	fx_under.per_frame = 40
	fx_over = Effects.new(atlas, mat, 500)
	fx_over.per_frame = 30
	bar_node = Node2D.new()
	bar_node.draw.connect(_draw_bars)
	for n in [fx_under.mm.node, gem_mm.node, chest_mm.node, shadow_mm.node, skills.ground.node, skills.ground_c.node, monsters.mm.node, monsters.smm.node, hero_glow_mm.node, hero_mm.node, guard_mm.node, spirit.mm.node, skills.air.node, skills.air_c.node, skills.rings, weapons.bolt_node, weapons.mm.node, eshots.mm.node, fx_over.mm.node, fx.debris.node, fx.digits.node, bar_node]:
		add_child(n)

	gpos.resize(Cfg.MAX_GEMS)
	gv.resize(Cfg.MAX_GEMS)
	gp.resize(Cfg.MAX_GEMS)
	gs.resize(Cfg.MAX_GEMS)
	cpos.resize(CHEST_CAP)
	ctier.resize(CHEST_CAP)
	uv_gem = atlas.uv("pick_xp")
	sz_gem = atlas.size("pick_xp")
	uv_shadow = atlas.uv("fx_shadow")
	sz_shadow = atlas.size("fx_shadow")
	uv_star = atlas.uv("fx_spark")
	sz_star = atlas.size("fx_spark")
	for k in ["s", "m", "l"]:
		gem_uv.append(atlas.uvs("pick_xp_" + k))
		gem_sz.append(atlas.world_sizes("pick_xp_" + k))
	if atlas.has_frame("pick_chest_0"):
		uv_chest = atlas.uv("pick_chest_0")
		sz_chest = atlas.world_size("pick_chest_0")
	uv_guard = atlas.uvs("fx_guard")
	sz_guard = atlas.world_sizes("fx_guard")

	cam = Camera2D.new()
	add_child(cam)
	cam.make_current()

	sfx = Sfx.new()
	add_child(sfx)
	bgm = Bgm.new()
	add_child(bgm)
	ui = Ui.new()
	add_child(ui)
	ui.setup(atlas)
	# 왼쪽 아래 성능 글자(fps, 몬스터 수)는 개발 빌드에서만. --clean이면 개발 빌드에서도 숨긴다(스토어 스크린샷)
	ui.dbg_label.visible = OS.is_debug_build()
	ui.on_pause = _pause
	ui.on_bag = _open_loadout
	ui.on_stat = _open_stat
	ui.on_special = func(): cls.cast_special()
	ui.on_guard = func(): cast_guard()
	ui.on_ult = func(): skills.try_cast()
	ui.on_skill = func(k: int):
		# 방향 지정으로 이미 쓴 직후의 버튼 신호는 무시한다
		if Time.get_ticks_msec() - aim_done_ms < 250 or aim_k >= 0:
			return
		actives.try_cast(k)
	_apply_settings()
	get_viewport().size_changed.connect(_layout)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	_layout()

	# 디버그 인자: -- --auto --stress=3000 --weapon=slash --boss=0 --evo --god --autopick --time=170
	#              --shot=/tmp/a.png --shot-after=6 --quit-after=10
	var weapon := ""
	var auto := false
	var iap_mock := false
	var ads_mock := false
	# 디버그 인자를 주고 실행하면 저장을 디스크에 쓰지 않는다. 저장 동작을 시험하려면 --persist를 함께 준다.
	# 출시 빌드는 디버그 인자를 모두 무시한다 (치트 방지)
	var uargs := OS.get_cmdline_user_args() if OS.is_debug_build() else PackedStringArray()
	# 화면 없는 실행(문법 점검, 측정)도 저장하지 않는다. 출석 같은 메인 화면 보상이 실제 저장에 쓰이지 않게 한다
	Save.readonly = (not uargs.is_empty() or DisplayServer.get_name() == "headless") and not uargs.has("--persist")
	for a in uargs:
		if a == "--auto":
			auto = true
		elif a == "--bot":
			bot = true
			autopick = true
		elif a == "--log":
			log_on = true
		elif a == "--shop":
			open_shop_at_start = true
		elif a.begins_with("--shop-tab="):
			open_shop_at_start = true
			shop_tab_start = int(a.substr(11))
		elif a == "--iap-mock":
			iap_mock = true
		elif a == "--ads-mock":
			ads_mock = true
		elif a == "--clean":
			ui.dbg_label.visible = false
		elif a == "--ach":
			open_ach_at_start = true
		elif a == "--god":
			god = true
		elif a == "--no-class":
			dbg_no_class = true
		elif a == "--no-ult":
			dbg_no_ult = true
		elif a == "--no-grow":  # 비교: 레벨업 강화 카드 끔
			dbg_no_grow = true
		elif a == "--no-skill":
			dbg_skill_off.append("*")
		elif a.begins_with("--skill-off="):
			for sid in a.substr(12).split(","):
				dbg_skill_off.append(sid)
		elif a == "--ult":
			dbg_ult = true
		elif a == "--free-skill":
			dbg_free_skill = true
		elif a.begins_with("--luck="):
			dbg_luck = float(a.substr(7))
		elif a == "--skills":
			dbg_skills_open = true
		elif a.begins_with("--sk="):
			for sid in a.substr(5).split(","):
				dbg_sk.append(sid)
		elif a.begins_with("--lv="):
			dbg_lv = int(a.substr(5))
		elif a == "--skevo":
			dbg_skevo = true
			dbg_skills_open = true
		elif a == "--relic":
			dbg_relic = true
		elif a.begins_with("--lang="):  # 확인용 언어: ko, en, ja, zh_CN
			Save.settings["lang"] = a.substr(7)
			apply_lang()
		elif a == "--spirit-tired":  # 확인용: 정령 하루 횟수를 다 쓴 상태로 시작, 옆에 정령의 부름
			dbg_tired = true
		elif a == "--meet":  # 확인용: 3초 뒤 정령을 반드시 만난다
			dbg_meet = true
		elif a == "--bagview":
			dbg_bag = true
		elif a == "--statview":
			dbg_stat = true
		elif a.begins_with("--castview="):
			dbg_cast_k = int(a.substr(11))
		elif a.begins_with("--aimview"):
			dbg_aim = true
			dbg_aim_k = int(a.substr(10)) if a.begins_with("--aimview=") else 0
		elif a == "--epic":  # 확인용: 3초 뒤 이 장소의 유니크 장비를 얻는다 (획득 연출)
			dbg_epic = true
		elif a == "--mid":
			dbg_mid = true
		elif a == "--evo":
			dbg_evo = true
			dbg_skills_open = true
		elif a == "--autopick":
			autopick = true
		elif a.begins_with("--stress="):
			stress = int(a.substr(9))
		elif a.begins_with("--char="):
			dbg_char = a.substr(7)
		elif a.begins_with("--spirit="):
			dbg_spirit = a.substr(9)
		elif a.begins_with("--spirit-lv="):
			dbg_spirit_lv = int(a.substr(12))
		elif a.begins_with("--menu="):
			dbg_menu = a.substr(7)
		elif a.begins_with("--mode="):
			dbg_mode = a.substr(7)
		elif a == "--uniques":  # 확인용: 가방에 희귀 장비 전부 (메모리에만)
			# 무기(변종 포함), 이름 장비, 융합 재료도 조금씩
			for w in Data.witems("warrior"):
				Save.add_weapon(Data.vary(w["id"], 0.5))
			for cd in Data.CHARACTERS:
				for u in Data.UNIQUE_GEAR:
					Save.add_unique(u["id"] + "@" + cd["id"])
			for i in 12:
				Save.add_unique(Data.roll_gear(Save.sel_char, 1 + i % 4, 200.0))
			for m in ["fuse_stone", "fuse_star", "fuse_fate", "fuse_ward"]:
				Save.add_consumable(m, 3)
		elif a.begins_with("--attend="):  # 확인용: 연속 출석 N일 상태 (메모리에만)
			var n := int(a.get_slice("=", 1))
			Save.attend = {"last": Save.today(), "days": n + 3, "streak": n, "best": n, "guard": mini(3, n / 7),
				"play_last": Save.today(), "play_streak": maxi(1, n / 3), "play_best": maxi(1, n / 3)}
		elif a == "--mythic":  # 확인용: 가방에 부위마다 신화 1개 (메모리에만)
			for cd in Data.CHARACTERS:
				for k in Data.CLASS_KINDS:
					Save.add_unique(Data.gear_id(cd["id"], k, 0, Data.MAX_TIER))
			for k in Data.COMMON_KINDS:
				Save.add_unique(Data.gear_id("any", k, 0, Data.MAX_TIER))
		elif a.begins_with("--weapon="):
			weapon = a.substr(9)
		elif a.begins_with("--witem="):
			dbg_witem = a.substr(8)
		elif a.begins_with("--boss="):
			dbg_boss = int(a.substr(7))
		elif a.begins_with("--stage="):
			dbg_stage = int(a.substr(8))
		elif a.begins_with("--loadout="):  # 밸런스 측정: 그 진행 단계에 있을 법한 장비·강화 (메모리에만)
			dbg_loadout = int(a.substr(10))
		elif a == "--goblin":  # 보물 고블린 3초 뒤
			dbg_goblin = true
		elif a == "--altar":  # 저주 제단 2초 뒤
			dbg_altar = true
		elif a.begins_with("--hp="):
			dbg_hp = float(a.substr(5)) / 100.0
		elif a.begins_with("--die-at="):
			die_at = float(a.substr(9))
		elif a.begins_with("--time="):
			dbg_time = float(a.substr(7))
		elif a == "--walk":
			walk_dir = Vector2.RIGHT
		elif a.begins_with("--shot-dir="):
			shot_dir = a.substr(11)
		elif a.begins_with("--shot-every="):
			shot_every = float(a.substr(13))
		elif a.begins_with("--shot="):
			shot_path = a.substr(7)
		elif a == "--ui-audit":
			ui_audit = true
		elif a.begins_with("--shot-after="):
			shot_at = float(a.substr(13))
		elif a.begins_with("--quit-after="):
			quit_at = float(a.substr(13))
	if dbg_char != "" and Data.char_def(dbg_char).has("id"):  # 확인용: 메인 화면도 그 직업으로 (메모리에만)
		Save.sel_char = dbg_char
		Save.use_class(dbg_char)
	if dbg_spirit != "" and dbg_spirit_lv > 0:  # 확인용: 그 정령을 이 레벨로 (메모리에만)
		Save.spirits[dbg_spirit] = clampi(dbg_spirit_lv, 1, Data.SPIRIT_MAX)
		Save.spirit_xp[dbg_spirit] = 2500
		Save.sel_spirit = dbg_spirit
	if dbg_loadout >= 0:
		_apply_loadout(dbg_loadout)
	iap = Iap.new()
	add_child(iap)
	iap.changed.connect(_on_iap)
	iap.start(iap_mock)
	ads = Ads.new()
	add_child(ads)
	ads.changed.connect(_on_iap)
	ads.start(ads_mock)
	if auto or bot or stress > 0 or dbg_boss >= 0 or dbg_evo:
		start(weapon)
	else:
		_show_title()
		if open_shop_at_start:
			_open_shop(shop_tab_start)
		if open_ach_at_start:
			_open_achievements()
		match dbg_menu:
			"chars": _open_chars(true)
			"stages":  # --stage=N이면 그 스테이지까지 열어서 본다 (메모리에만)
				if dbg_stage > 0:
					Save.stage_clear = maxi(Save.stage_clear, dbg_stage - 1)
					Save.sel_stage = dbg_stage
				_open_stages()
			"weapons": _open_weapons(Save.sel_char)
			"spirits": _open_spirits(false)
			"settings": _open_settings(_show_title)
			"gear":  # 무기고에서 첫 장비를 고른 채로
				Save.use_class(Save.sel_char)
				if Save.ubag.is_empty():  # 확인용 장비 몇 개 (메모리에만)
					for i in 6:
						Save.add_unique(Data.roll_gear(Save.sel_char, 1 + i % 5, 200.0))
				for uid in Save.ubag:
					wsel = "u:" + str(uid)
					break
				_open_weapons(Save.sel_char)
			"forge": _open_forge()
			"daily": _open_daily()
			"codex": _open_codex(0)
			"challenge":
				Save.stage_clear = maxi(Save.stage_clear, 5)
				_open_challenge()
			"cards":  # 확인용: 판 끝 보상 카드
				var dc := Meta.roll_cards(6, true, 0.0)
				var dv: Array = []
				for c in dc:
					dv.append({"grade": tr(Meta.CARD_GRADES[int(c["grade"])]), "color": Meta.CARD_COLORS[int(c["grade"])], "text": Data.reward_text(c["r"]), "icon": _card_icon(c["r"])})
				ui.reward_cards(dv, 2 if autopick else 1, func(_i: int) -> String: return "", _show_title, autopick)
			"items": _open_shop(1)
			"gshop": _open_shop(2)
			"wshop": _open_shop(3)
			"sell": _open_shop(4)
			"fuse": _open_fuse("w")
			"fuseg": _open_fuse("g")
			"fusefull":  # 확인용: 융합 칸 5개 + 메시지 (버튼이 잘리지 않는지)
				fuse_mode = "w"
				for w in Data.witems("warrior").slice(0, Data.FUSE_MAX):
					fuse_pick.append(w["id"])
					Save.wbag[w["id"]] = maxi(1, int(Save.wbag.get(w["id"], 0)))
				_open_fuse("", tr("융합할 수 없다"))
			"fuseanim", "fuseanim_up", "fuseanim_similar", "fuseanim_nerf", "fuseanimg":  # 확인용: 융합 연출 (결과 종류, g = 장비, --mythic과 함께)
				var gm := dbg_menu == "fuseanimg" and Save.ubag.size() >= 3
				fuse_mode = "g" if gm else "w"
				_open_fuse(fuse_mode)
				var ids: Array = Save.ubag.keys().slice(0, 4) if gm else Data.witems("warrior").slice(0, 3).map(func(w): return w["id"])
				var pk: Array = ids.map(func(id): return _fuse_info(id))
				var fk := "unique" if dbg_menu == "fuseanim" or gm else dbg_menu.substr(9)
				ui.fuse_anim(pk, pk[0], fk, tr(FUSE_MSG[fk][0]) % pk[0]["name"], _fuse_snd, Callable())


## 스테이지 배경음악: bgm_stage_<1~24> → 없으면 장소 공용 bgm_place_<1~6> → 없으면 bgm_dungeon
func stage_bgm() -> String:
	var place: int = int(Data.STAGES[clampi(stage, 1, Data.STAGES.size()) - 1].get("place", 1))
	for n in ["stage_%d" % stage, "place_%d" % place]:
		if bgm._track(n) != null:
			return n
	return "dungeon"


## 화면 당김 배율 (캐릭터, 몬스터, 보스가 이만큼 크게 보인다)
const VIEW_ZOOM := 1.25


func _layout() -> void:
	var s := get_viewport_rect().size
	# 화면을 1.25배 가깝게 본다(캐릭터, 몬스터, 보스가 크게 보인다)
	zoom = clampf(minf(s.x, s.y) / 760.0 * VIEW_ZOOM, 0.75, 1.75)
	cam.zoom = Vector2(zoom, zoom)


## 몬스터 생성·정리 거리. 화면을 1.25배 당긴 뒤에도 생성 거리는 예전(당기기 전 화면 가장자리) 그대로 둔다.
## 가깝게 생기면 원거리 직업(엘프)이 피할 틈이 없어 3분대에 모두 죽었다.
func view_radius() -> float:
	return get_viewport_rect().size.length() / 2.0 / zoom * VIEW_ZOOM + 50.0


func toast(text: String, color: Color = Color.WHITE) -> void:
	ui.toast(text, color)


# ---------- 타이틀, 상점 ----------
func _show_title() -> void:
	state = State.TITLE
	at_main = true
	ui.show_hud(false)
	ui.hide_boss()
	bgm.set_low_hp(false)
	bgm.play("title")
	# 처음 실행: 이름 짓기 + 시작 직업 고르기 (디버그·헤드리스 실행은 건너뛴다)
	if Save.hero_name == "" and (not Save.readonly or dbg_menu == "create"):
		_open_create()
		return
	var cd := Data.char_def(Save.sel_char)
	var sd := Data.spirit_def(Save.sel_spirit)
	# 출석: 오늘 처음이면 보상을 주고 메인 화면에 알린다
	var at := Save.attend_check(Save.sel_char)
	if not at.is_empty():
		title_notice = tr("출석 %d일차 (연속 %d일) 보상: %s") % [int(at["day"]), int(at["streak"]), at["text"]]
		if at["milestone"] != "":
			title_notice += "\n" + tr("연속 %d일 달성 보상: %s") % [int(at["streak"]), at["milestone"]]
		elif int(at["guard_used"]) > 0:
			title_notice += "\n" + tr("출석 보호권 %d장으로 연속 기록을 지켰다") % int(at["guard_used"])
		Ach.check({})
	var notice := title_notice
	ui.main_menu({
		"hero": Save.hero_name, "daily_ready": Save.daily_ready(), "mastery": Save.mastery_level(Save.sel_char), "notice": notice,
		"char_name": TranslationServer.translate(cd["name"]), "char_icon": _char_icon(cd), "char_color": _char_tint(cd) * _look(Save.gear, Save.gear_u, Data.witem(Save.weapon_of(Save.sel_char)))[0],
		"spirit_name": ("%s Lv%d  %s" % [tr(sd["name"]), Save.spirit_level(sd["id"]), _spirit_uses_text()]) if Save.sel_spirit != "" else tr("없음"),
		"spirit_color": sd["color"] if Save.sel_spirit != "" else Color(0.7, 0.7, 0.75), "no_spirit": Save.sel_spirit == "",
		"spirit_icon": ("icon_spirit_" + sd["id"]) if atlas.has_frame("icon_spirit_" + sd["id"]) else "",
		"spirit_unknown": Save.spirits.is_empty(),
		"gold": Save.gold, "ach": str(Ach.unlocked_count()),
		"codex": "%d%%" % (Meta.codex_count() * 100 / maxi(1, Meta.codex_total())), "challenge_ready": Meta.dd_open() and not Meta.dd_done(),
		"title": Rewards.title(int(Save.attend.get("best", 0))), "streak": int(Save.attend.get("streak", 0)),
		"hero_atlas": _menu_hero(cd)[0], "hero_frames": _menu_hero(cd)[1], "hero_ms": HERO_MS["idle"], "hero_art": _menu_art(cd["id"]), "n_heroes": _unlocked_heroes().size(),
	}, {
		"start": func(): _open_chars(true), "chars": func(): _open_chars(false),
		"prev": func(): _cycle_hero(-1), "next": func(): _cycle_hero(1),
		"spirits": func(): _open_spirits(false), "shop": _open_shop, "ach": _open_achievements,
		"gear": func():
			forge_back = func(): _show_title()
			_open_forge(),
		"weapons": func(): _open_weapons(Save.sel_char),
		"settings": func(): _open_settings(_show_title),
		"daily": func(): _open_daily(),
		"codex": func(): _open_codex(0), "challenge": _open_challenge,
	})


# ---------- 캐릭터, 정령 선택 ----------
## 판 중과 같은 주인공 그림: [AtlasData, 숨 쉬기 프레임 이름들]. 직업 아틀라스에 있으면 그것, 없으면 공용 아틀라스
func _menu_hero(cd: Dictionary) -> Array:
	var spr: String = cd["sprite"]
	if not catlas_cache.has(cd["id"]):
		catlas_cache[cd["id"]] = AtlasData.load_class(cd["id"])
	var ha: AtlasData = catlas_cache[cd["id"]]
	if ha == null or not ha.has_anim(spr + "_idle"):
		ha = atlas
	if not ha.has_anim(spr + "_idle"):
		spr = "hero"
	var fr: Array = []
	for k in ha.count(spr + "_idle"):
		fr.append("%s_idle_%d" % [spr, k])
	return [ha, fr]


## 무기고 장착 인형에 쓰는 내 모습: 메인 화면 전신 그림, 없으면 게임 대기 그림 첫 칸
func _doll_tex(cid: String) -> Texture2D:
	var art := _menu_art(cid)
	if art != null:
		return art
	var mh := _menu_hero(Data.char_def(cid))
	var ha: AtlasData = mh[0]
	if (mh[1] as Array).is_empty():
		return null
	var at := AtlasTexture.new()
	at.atlas = ha.texture
	at.region = ha.region(String(mh[1][0]))
	return at


## 메인 화면 전신 그림(docs/atlas/62). 없으면 null → 게임 스프라이트를 키워 쓴다.
func _menu_art(id: String) -> Texture2D:
	var p := "res://assets/ui/hero_%s.png" % id
	return load(p) if ResourceLoader.exists(p) else null


func _unlocked_heroes() -> Array:
	var out: Array = []
	for cd in Data.CHARACTERS:
		if Save.char_unlocked(cd["id"]):
			out.append(cd["id"])
	return out


## 메인 화면 화살표: 해금한 영웅 사이를 돈다
func _cycle_hero(d: int) -> void:
	var hs := _unlocked_heroes()
	if hs.size() < 2:
		return
	var i := (maxi(0, hs.find(Save.sel_char)) + d + hs.size()) % hs.size()
	Save.sel_char = hs[i]
	Save.use_class(hs[i])
	Save.save_data()
	_show_title()


func _char_icon(cd: Dictionary) -> String:
	if atlas.has_frame("portrait_" + cd["id"]):
		return "portrait_" + cd["id"]
	var own := "%s_idle_0" % cd["sprite"]
	return own if atlas.has_frame(own) else "hero_idle_0"


## 레벨업 카드 아이콘: 정식 아이콘(icon_<무기>)이 있으면 그것, 없으면 data.gd의 임시 아이콘
func _weapon_icon(id: String) -> String:
	return ("icon_" + id) if atlas.has_frame("icon_" + id) else Data.WEAPONS[id]["icon"]


## 선택한 직업의 전용 아틀라스를 준비한다(직업 그림이 없으면 null). 직업이 바뀔 때만 이펙트 묶음을 다시 만든다.
func _use_class_atlas(id: String) -> void:
	if not catlas_cache.has(id):
		catlas_cache[id] = AtlasData.load_class(id)
	var ca: AtlasData = catlas_cache[id]
	if ca != catlas:
		for e in [fx_cls_under, fx_cls_over]:
			if e != null:
				e.mm.node.queue_free()
		fx_cls_under = null
		fx_cls_over = null
		if ca != null:
			fx_cls_under = Effects.new(ca, sprite_mat, 200)
			fx_cls_over = Effects.new(ca, sprite_mat, 200)
			add_child(fx_cls_under.mm.node)
			move_child(fx_cls_under.mm.node, fx_under.mm.node.get_index() + 1)
			add_child(fx_cls_over.mm.node)
			move_child(fx_cls_over.mm.node, fx_over.mm.node.get_index() + 1)
		catlas = ca
	skills.set_class_atlas(catlas)


## 이펙트 재생: 후보를 순서대로 보고 직업 아틀라스 → 공용 아틀라스 순으로 처음 있는 것을 재생한다.
## cands: [[ID, 배율, 색, 회전 적용], ...] (정식 그림 → 임시 그림 순). 정식 그림은 보통 배율 1, 색 흰색.
func fx_play(over: bool, cands: Array, p: Vector2, ms: float = 60.0, r: float = 0.0, fl: float = 1.0,
		hold_s: float = 0.0, delay_s: float = 0.0, loops: int = 1, force: bool = false) -> bool:
	var cls: Effects = fx_cls_over if over else fx_cls_under
	var base: Effects = fx_over if over else fx_under
	for c in cands:
		var id: String = c[0]
		var sc: float = c[1] if c.size() > 1 else 1.0
		var col: Color = c[2] if c.size() > 2 else Color.WHITE
		var rr: float = r if c.size() < 4 or c[3] else 0.0
		if cls != null and cls.has(id):
			return cls.play(id, p, ms, sc, rr, fl, col, hold_s, delay_s, loops, 1.0, force)
		if base.has(id):
			return base.play(id, p, ms, sc, rr, fl, col, hold_s, delay_s, loops, 1.0, force)
	return false
## 정식 스프라이트가 없으면 전사 그림에 색을 입혀 구분한다
func _char_tint(cd: Dictionary) -> Color:
	if atlas.has_frame("portrait_" + cd["id"]) or atlas.has_anim("%s_idle" % cd["sprite"]):
		return Color.WHITE
	return cd["tint"]


func _open_chars(start_mode: bool, msg: String = "", view: int = -1) -> void:
	state = State.TITLE
	at_main = false
	bgm.play("title")
	if view < 0:
		view = 0
		for k in Data.CHARACTERS.size():
			if Data.CHARACTERS[k]["id"] == Save.sel_char:
				view = k
	var rows: Array = []
	for cd in Data.CHARACTERS:
		var cid: String = cd["id"]
		var ok := Save.char_unlocked(cid)
		var sys: Dictionary = Data.CLASS_SYSTEM.get(cid, {})
		var ult: Dictionary = Data.ULTS[Data.CHAR_ULT[cid]]
		var detail := TranslationServer.translate("고유 시스템 [%s]: %s\n플레이: %s\n약점: %s\n무기: %s, %s\n%s") % [
			TranslationServer.translate(sys.get("name", "-")), TranslationServer.translate(sys.get("desc", "")), TranslationServer.translate(sys.get("play", "")), TranslationServer.translate(sys.get("weak", "")),
			tr(Data.WEAPONS[cd["weapon"]]["name"]), _class_weapon_names(cid), TranslationServer.translate(cd["trait"])]
		# 오른쪽 칸: 직업 기술 3개 + 궁극기 (BBCode)
		var gold_hex := Color(0.97, 0.82, 0.25).to_html(false)
		var sk := ""
		var rk: String = Data.CLASS_RES.get(cid, "")
		var rd: Dictionary = Data.RESOURCES.get(rk, {})
		if not rd.is_empty():
			sk += "[color=#%s]%s[/color]: %s\n%s: %s\n" % [(rd["color"] as Color).to_html(false), tr(rd["name"]), tr(rd["desc"]), tr("가득 차면"), tr(rd["full"]) + ", " + tr("다음 기술 무료·위력 +30%")]
		# 칸마다 후보 4개: 열리는 레벨에 3장 중 하나를 고른다 (판마다 다르다)
		var slv := Data.skill_lv(cid)
		var slots: Array = Data.SKILL_SLOTS.get(cid, [])
		for k in slots.size():
			var cost_t := ("  %s %d" % [tr(rd["name"]), int(Data.SKILL_COST[k])]) if not rd.is_empty() else ""
			var names: Array[String] = []
			for sid in slots[k]:
				names.append(tr(Data.skill_def(sid)["name"]))
			sk += TranslationServer.translate("[color=#%s]기술 %d · Lv%d 고르기[/color]  기술 Lv4 진화, Lv7 각성") % [gold_hex, k + 1, int(slv["open"][k])] + cost_t + "\n%s\n" % " / ".join(names)
		sk += TranslationServer.translate("[color=#ff9a50]궁극기 %s[/color]  %d초") % [tr(ult["name"]), int(ult["cd"])] + "  " + tr("판마다 %d회") % (Data.ULT_BASE_CHARGES + Save.level("ult_cap")) + "\n%s" % tr(ult["desc"])
		var uev: Dictionary = Data.ULT_EVO.get(Data.CHAR_ULT[cid], {})
		if not uev.is_empty():
			sk += "\n" + tr("궁극기 Lv%d 진화: %s") % [Skills.ULT_LV_MAX, tr(uev["name"])]
		detail = _affinity_line(cid) + "\n" + _crit_line(cid) + "\n" + detail
		detail += "\n" + tr("숙련도 Lv%d") % Save.mastery_level(cid) + "\n" + _stats_line(Data.class_stats(cid, 1, Save.mastery_level(cid)), cid)
		rows.append({
			"name": TranslationServer.translate(cd["name"]), "locked": not ok, "sel": cid == Save.sel_char, "cost": int(cd["cost"]),
			"icon": _char_icon(cd), "color": _char_tint(cd), "sub": TranslationServer.translate(cd["desc"]), "detail": detail, "skills": sk,
			"hero_atlas": _menu_hero(cd)[0], "hero_frames": _menu_hero(cd)[1], "hero_ms": HERO_MS["idle"], "hero_art": _menu_art(cd["id"]),
		})
	ui.char_select(rows, view, Save.gold, start_mode, msg,
		func(k: int): _open_chars(start_mode, "", k),
		func(k: int): _confirm_char(k, start_mode), _show_title)


func _confirm_char(k: int, start_mode: bool) -> void:
	var cd: Dictionary = Data.CHARACTERS[k]
	var cid: String = cd["id"]
	if not Save.char_unlocked(cid):
		if Save.unlock_char(cid):
			sfx.chest()
			Save.sel_char = cid
			Save.use_class(cid)
			Save.save_data()
			_open_chars(start_mode, TranslationServer.translate("%s 해금!") % cd["name"], k)
		else:
			_open_chars(start_mode, TranslationServer.translate("골드가 부족합니다 (%dG 필요)") % int(cd["cost"]), k)
		return
	Save.sel_char = cid
	Save.use_class(cid)
	Save.save_data()
	if start_mode:
		_open_stages()
	else:
		_open_chars(false, "", k)


# ---------- 스테이지 선택 ----------
const STAGE_ICONS := ["boss_skeleton_king_idle_0", "boss_butcher_idle_0", "boss_spider_queen_idle_0", "boss_frost_lich_idle_0", "boss_flame_golem_idle_0", "boss_demon_lord_idle_0"]


func _open_stages(view: int = -1) -> void:
	state = State.TITLE
	at_main = false
	var n := Data.STAGES.size()
	var open_n := mini(Save.stage_clear + 1, n)
	if view < 0:
		view = clampi(Save.sel_stage, 1, open_n) - 1
	var rows: Array = []
	for k in n:
		var st: Dictionary = Data.STAGES[k]
		var b: int = st["boss"]
		var t := Data.BOSS_FIRST + b
		var icon: String = STAGE_ICONS[b]
		var col := Color.WHITE
		if not atlas.has_frame(icon):
			icon = Data.MON_SPRITE[t] + "_idle_0"
			col = Data.MON_TINT[t]
			if not atlas.has_frame(icon):
				icon = "boss_butcher_idle_0"
		var mons: Array[String] = []
		for m in st["mons"]:
			mons.append(tr(Data.mon_name(m)))
		var cleared := k < Save.stage_clear
		var detail := tr(Data.CHAPTER_NAMES[int(st["chapter"])])
		detail += "\n" + tr("목표: 몬스터 %d마리 처치 → 보스 %s") % [int(st["kills"]), tr(Data.BOSS_NAMES[b])]
		detail += "\n" + tr("몬스터 체력 ×%.1f, 공격력 ×%.1f") % [float(st["hp"]), float(st["dmg"])]
		detail += "\n" + tr("등장: %s") % ", ".join(mons)
		var chn := int(st["chapter"])
		var sn := Meta.star_next(chn)
		detail += "\n" + tr("이 장의 별 %d / 18") % Meta.chapter_stars(chn) + ("   " + tr("%d개 보상: %s") % [int(sn["need"]), sn["text"]] if not sn.is_empty() else "")
		var mt := Data.mods_text(k + 1)
		if mt != "":
			detail += "\n" + tr("변이: %s") % mt
		var sk := "[color=#ffcf50]%s[/color]\n%s" % [tr("보스 기술"), Data.boss_skill_text(k + 1)]
		# 이 장소에서만 나오는 희귀 장비(세트)
		var uhex := Data.UNIQUE_COLOR.to_html(false)
		var unames: Array[String] = []
		for u in Data.uniques_of(int(st["place"]), Save.sel_char):
			unames.append(Data.uname(u["id"]) + (" ✓" if Save.ucount(u["id"]) > 0 or Save.gear_u.values().has(u["id"]) else ""))
		var nm := 1 if int(st["chapter"]) >= 2 else 0
		sk += "\n[color=#%s]%s[/color]  %s\n%s" % [uhex, tr("희귀 장비 (보스 %d%%)") % roundi(Data.UNIQUE_BOSS[nm] * 100.0),
			tr(Data.GEAR_SETS[Data.uniques_of(int(st["place"]))[0]["set"]]["name"]), ", ".join(unames)]
		if not Save.first_clear.has(k + 1):
			sk += "\n[color=#ffcf50]%s[/color] %s" % [tr("첫 클리어 보상"), Data.reward_text(Data.first_clear_reward(k + 1))]
		rows.append({
			"name": "%d. %s%s" % [k + 1, tr(st["name"]), "  ★%d" % Meta.star_count(k + 1) if cleared else ""], "locked": k >= open_n, "sel": k + 1 == Save.sel_stage,
			"cost": 0, "icon": icon, "color": col, "sub": tr(st["desc"]), "detail": detail, "skills": sk,
		})
	ui.char_select(rows, view, Save.gold, true, "",
		func(k: int): _open_stages(k),
		func(k: int): _confirm_stage(k),
		func(): _open_chars(true),
		{"title": "출정 - 스테이지 선택", "confirm": "이 스테이지로 출정 →", "lock_text": "이전 스테이지를 깨야 열린다"})


func _confirm_stage(k: int) -> void:
	if k > Save.stage_clear:
		return
	Save.sel_stage = k + 1
	Save.save_data()
	start("")


func _class_weapon_names(cid: String) -> String:
	var names: Array[String] = []
	for w in Data.CLASS_WEAPONS.get(cid, []):
		if w != Data.char_def(cid)["weapon"]:
			names.append(TranslationServer.translate(Data.WEAPONS[w]["name"]))
	return ", ".join(names)


## 정령 메뉴: 왼쪽 목록 + 오른쪽 상세(유대, 소환/대기, 기술). 계약한 정령 중 데려갈 하나를 고른다.
func _open_spirits(_start_mode: bool, msg: String = "", view: int = -1) -> void:
	state = State.TITLE
	at_main = false
	bgm.play("title")  # 메뉴는 메인 곡을 끊지 않고 이어서 (상점만 상점 곡)
	if view < 0:
		view = 0
		for k in Data.SPIRITS.size():
			if Data.SPIRITS[k]["id"] == Save.sel_spirit:
				view = k
	var rows: Array = []
	for sd in Data.SPIRITS:
		var id: String = sd["id"]
		var lv := Save.spirit_level(id)
		var has_ic: bool = atlas.has_frame("icon_spirit_" + id)
		var sk := ""
		if lv > 0:
			for s_ in Data.SPIRIT_SKILLS[id]:
				var on: bool = int(s_[0]) <= lv
				sk += "[color=#%s]%s Lv%d %s[/color]\n%s\n" % ["ffcf50" if on else "8a8496", "●" if on else "○", int(s_[0]), tr(s_[1]), tr(s_[2])]
		rows.append({
			"name": (Data.spirit_form_name(id, lv) + "  Lv%d" % lv) if lv > 0 else "???", "locked": lv == 0, "sel": id == Save.sel_spirit,
			# 못 만난 정령은 검은 그림자로만 보인다
			"cost": 0, "icon": ("icon_spirit_" + id) if has_ic else "fx_puff", "color": (Color.WHITE if has_ic else sd["color"]) if lv > 0 else Color(0.06, 0.05, 0.1),
			"sub": tr(sd["name"]) if lv > 0 else tr("아직 만나지 못했다"), "detail": _spirit_info(id, lv) if lv > 0 else "", "skills": sk,
		})
	ui.char_select(rows, view, Save.gold, false, msg,
		func(k: int): _open_spirits(false, "", k),
		func(k: int): _pick_spirit(k),
		_show_title,
		{"title": "정령", "note": "행운이 높을 때 던전에서 정령이 말을 걸어온다. 함께 싸우며 유대를 쌓으면 성장한다.",
			"confirm": "이 정령을 데려간다", "lock_text": "던전에서 만나야 한다",
			"extra": ["데려가지 않기", func(): _pick_spirit(-1), Save.sel_spirit == ""]})


## 정령 하루 횟수 글자: "무료 2/3 + 부름 1"
func _spirit_uses_text() -> String:
	var s := tr("무료 %d/%d") % [Save.spirit_free_left(), Data.SPIRIT_DAILY]
	var c := Save.item_count("spirit_call")
	if c > 0:
		s += " + " + tr("부름 %d") % c
	return s


## 정령 카드 설명: 유대 진행(또는 시련), 기술 목록(● 열림 ○ 잠김), 다음 기술
func _spirit_info(id: String, lv: int) -> String:
	var out := tr("오늘 함께할 수 있는 판: %s") % _spirit_uses_text() + "\n"
	out += tr("마법: %s") % tr(Data.SPIRIT_MAGIC[id][Data.spirit_form(lv)]) + "\n"
	out += tr("소환 %d초 / 대기 %d초") % [int(Data.SPIRIT_ACTIVE[lv - 1]), int(Data.SPIRIT_REST[lv - 1])] + "\n"
	if lv >= Data.SPIRIT_MAX:
		out += tr("각성 완료") + "\n"
	else:
		var x := int(Save.spirit_xp.get(id, 0))
		var need := Save.spirit_need(id)
		out += tr("유대 %d/%d") % [x, need]
		if Save.spirit_gate(id) > Save.stage_clear:
			out += "  " + tr("(시련: %d스테이지 클리어)") % Save.spirit_gate(id)
		out += "\n"
	out += "\n" + tr("모습: %s → %s → %s") % [tr(Data.SPIRIT_FORMS[id][0]), tr(Data.SPIRIT_FORMS[id][1]), tr(Data.SPIRIT_FORMS[id][2])]
	out += "\n" + tr("마법 진화: %s → %s → %s") % [tr(Data.SPIRIT_MAGIC[id][0]), tr(Data.SPIRIT_MAGIC[id][1]), tr(Data.SPIRIT_MAGIC[id][2])]
	out += "\n" + tr("유대: 함께 싸우며 처치 1, 정예 20, 보스 300×스테이지. 다시 만나면 크게 오른다.")
	return out


func _pick_spirit(i: int) -> void:
	if i < 0:
		Save.sel_spirit = ""
		Save.save_data()
		_open_spirits(false)
		return
	var sd: Dictionary = Data.SPIRITS[i]
	if Save.spirit_level(sd["id"]) == 0:
		_open_spirits(false, tr("던전 어딘가에서 이 정령을 만날 수 있다"))
		return
	Save.sel_spirit = sd["id"]
	Save.save_data()
	_open_spirits(false)


# ---------- 무기고 (직업 무기 아이템) ----------
## 무기 아이콘: 정식(witem_<id>) → 등급 아이콘(wicon_<직업>_<등급>) → 직업 기본 무기 아이콘에 등급 색
func _witem_icon(w: Dictionary) -> Array:
	var id: String = String(w["id"]).split("~")[0]
	if atlas.has_frame("witem_" + id):
		# 변종은 같은 그림에 색만 입힌다
		return ["witem_" + id, Color.WHITE.lerp(Data.wcolor(w), 0.65) if w.has("var") else Color.WHITE]
	# 추가 종류: 비슷한 종류 그림을 빌려 종류 색을 입힌다 (변종이면 변종 색을 섞는다)
	var bi := Data.wicon_base(w)
	if not bi.is_empty() and atlas.has_frame("witem_" + String(bi[0])):
		var c: Color = bi[1]
		return ["witem_" + String(bi[0]), c.lerp(Data.wcolor(w), 0.5) if w.has("var") else c]
	var cd := Data.char_def(w["cls"])
	return [_weapon_icon(cd["weapon"]), Color.WHITE.lerp(Data.WGRADE_COLORS[int(w["g"]) - 1], 0.6)]


## 무기고에서 고른 무기 id ("" = 장착 중인 무기)
var wsel := ""


## 무기고: 무기 + 장비(투구·갑옷·장갑·장화·보조·반지·목걸이)를 한 화면에서 장착한다.
## 고른 칸 키: "we:id"(장착 무기), "w:id"(가방 무기), "e:칸"(장착 장비), "u:id"(가방 장비). wsel = "" 이면 장착 무기
func _open_weapons(cid: String, msg: String = "") -> void:
	state = State.TITLE
	at_main = false
	bgm.play("title")  # 메뉴는 메인 곡을 끊지 않고 이어서 (상점만 상점 곡)
	Save.use_class(cid)
	var tinfo := func(w: Dictionary, id: String, eq: bool) -> Dictionary:
		var ic := _witem_icon(w)
		return {"key": ("we:" if eq else "w:") + id, "id": id, "kind": "w", "name": Data.wname(w), "g": w["g"], "n": 1 if eq else Save.wcount(id),
			"stats": Data.weapon_stat_text(w), "size": Data.item_size("w", id), "icon": ic[0], "icon_color": ic[1], "color": Data.wcolor(w),
			"bcol": Data.WGRADE_COLORS[int(w["g"]) - 1], "equipped": eq, "sub": "[%s] %s" % [tr(Data.WGRADE_NAMES[int(w["g"]) - 1]), tr(Data.wtype_name(w))],
			"sell": Save.sell_value("w", id)}
	var short := {"helm": "투구", "armor": "갑옷", "gloves": "장갑", "boots": "장화", "offhand": "보조", "ring": "반지", "neck": "목걸이"}
	var ginfo := func(uid: String, key: String, eq: bool) -> Dictionary:
		var u := Data.unique(uid)
		var am := Data.affinity_mult(cid, uid)
		var hit: bool = am.x > 1.0 or (am.y > 1.0 and u.get("affix", "") != "")
		var grade := tr("세트") if Data.is_set_item(uid) else tr(Data.TIER_NAMES[clampi(Data.utier(uid), 1, Data.MAX_TIER) - 1])
		return {"key": key, "id": uid, "kind": "u", "name": ("▲ " if hit else "") + Data.uname(uid), "g": 1, "n": 1 if eq else Save.ucount(uid),
			"stats": Data.stats_text(u["st"]), "size": Data.item_size("u", uid), "icon": ui.gicon(uid), "icon_color": ui.gicon_color(uid),
			"color": _gear_color(uid), "bcol": _gear_color(uid), "equipped": eq, "sub": "[%s] %s" % [grade, tr(short.get(u.get("kind", ""), ""))],
			"sell": Save.sell_value("u", uid)}
	# 장착 칸: 무기 + 장비 8칸
	var eid := Save.weapon_of(cid)
	var slots: Array = [tinfo.call(Data.witem(eid), eid, true)]
	for sl in Data.SLOTS:
		var uid := str(Save.gear_u.get(sl, ""))
		if uid == "":
			slots.append({"key": "e:" + sl, "slot": sl, "kind": "u", "empty": true, "label": tr(short[Data.SLOT_KIND[sl]]), "g": 1, "bcol": Color(0.4, 0.33, 0.25)})
		else:
			var gi: Dictionary = ginfo.call(uid, "e:" + sl, true)
			gi["slot"] = sl
			slots.append(gi)
	# 가방: 무기(종류 순서 → 높은 등급) → 장비(세트 → 높은 등급)
	var order: Array = Data.CLASS_WTYPES.get(cid, [])
	var bag: Array = Save.bag_weapons(cid).duplicate()
	bag.sort_custom(func(a, b):
		var wa := Data.witem(a)
		var wb := Data.witem(b)
		var ta := order.find(wa["type"])
		var tb := order.find(wb["type"])
		return ta < tb if ta != tb else int(wa["g"]) > int(wb["g"]))
	var items: Array = []
	var cells: Array = []
	for bid in bag:
		var w := Data.witem(bid)
		items.append(tinfo.call(w, bid, false))
		for k in Save.wcount(bid):
			cells.append([Data.wcolor(w), Data.item_size("w", bid)])
	var uids: Array = []
	for uid in Save.ubag:
		uids.append(uid)
	uids.sort_custom(func(x, y):
		var kx := (10 if Data.is_set_item(x) else 0) + Data.utier(x)
		var ky := (10 if Data.is_set_item(y) else 0) + Data.utier(y)
		return kx > ky if kx != ky else String(x) < String(y))
	for uid in uids:
		if Data.unique(uid).is_empty():
			continue
		items.append(ginfo.call(uid, "u:" + uid, false))
		for k in Save.ucount(uid):
			cells.append([_gear_color(uid), Data.item_size("u", uid)])
	var keys := {}
	for it in slots + items:
		keys[it["key"]] = true
	if wsel != "" and not keys.has(wsel):
		wsel = ""
	# 능력치 (기본 + 장비)
	var gs := Data.gear_stats(Save.gear, Save.gear_u, cid)
	var base := Data.class_stats(cid, 1, Save.mastery_level(cid))
	var stats: Array = []
	for k in Data.CORE_STATS:
		var gv: float = float(gs["luck"]) if k == "luck" else float(gs["core"].get(k, 0.0))
		stats.append({"name": Data.STAT_NAMES[k], "total": float(base[k]) + gv, "gear": gv, "color": Data.STAT_COLORS[k]})
	var forge: Array = []
	for g in range(1, Data.WGRADE_MAX):
		forge.append({"g": g, "n": Save.wgrade_count(cid, g)})
	var ids: Array[String] = []
	for cd in Data.CHARACTERS:
		ids.append(cd["id"])
	var k := ids.find(cid)
	var go := func(id: String, m: String = ""):
		wsel = ""
		sell_sel = ""
		_open_weapons(id, m)
	var stay := func(m: String = ""): _open_weapons(cid, m)
	ui.weapon_screen({"cls_name": tr(Data.char_def(cid)["name"]), "gold": Save.gold, "msg": msg, "bag_load": Save.bag_load(cid), "bag_cap": Save.bag_cap(cid),
		"cells": cells, "sel": wsel if wsel != "" else "we:" + eid, "slots": slots, "stats": stats, "doll_tex": _doll_tex(cid),
		"summary": _affinity_line(cid) + "\n" + _crit_line(cid) + _set_status(),
		"items": items, "forge": forge, "sell_hot": sell_sel}, {
		"prev_cls": func(): go.call(ids[(k + ids.size() - 1) % ids.size()]),
		"next_cls": func(): go.call(ids[(k + 1) % ids.size()]),
		"select": func(key: String):
			wsel = key
			sell_sel = ""
			stay.call(),
		"equip": func(key: String):
			sell_sel = ""
			var id := key.substr(key.find(":") + 1)
			if key.begins_with("w:"):
				if Save.equip_weapon(id):
					sfx.skill("ui_equip", "chest", -4.0, 60)
					wsel = ""
					stay.call(tr("장착: %s") % Data.wname(Data.witem(id)))
					return
			elif key.begins_with("u:"):
				var sl := Save.equip_unique(id)
				if sl != "":
					sfx.skill("ui_equip", "chest", -4.0, 60)
					wsel = "e:" + sl
					stay.call(tr("장착: %s") % Data.uname(id))
					return
			stay.call(),
		"unequip": func(key: String):
			sell_sel = ""
			var sl := key.trim_prefix("e:")
			if Save.gear_u.has(sl):
				var uid: String = Save.gear_u[sl]
				if not Save.bag_room(cid, "u", uid):
					stay.call(tr("가방이 가득 찼습니다"))
					return
				Save.unequip(sl)
				wsel = "u:" + uid
				stay.call(tr("해제: %s") % Data.uname(uid))
				return
			stay.call(),
		"sell": func(key: String):
			if sell_sel != key:
				sell_sel = key
				stay.call(tr("한 번 더 누르면 판매합니다"))
				return
			sell_sel = ""
			var id := key.substr(key.find(":") + 1)
			var kind := "w" if key.begins_with("w:") else "u"
			var v := Save.sell(kind, id)
			if v > 0:
				if (Save.wcount(id) if kind == "w" else Save.ucount(id)) <= 0:
					wsel = ""
				stay.call(tr("판매: +%dG") % v)
			else:
				stay.call(),
		"combine": func(g: int):
			var made := Save.combine_weapons(cid, g)
			if made != "":
				sfx.evolve()
				var mw := Data.witem(made)
				if int(mw["g"]) >= 5:
					Ach.unlock("unique_w")
				wsel = "w:" + made
				stay.call(tr("합성 성공! [%s] %s") % [tr(Data.WGRADE_NAMES[int(mw["g"]) - 1]), Data.wname(mw)]),
		"forge": func():
			forge_back = func(): _open_weapons(cid)
			_open_forge(),
		"fuse": func():
			fuse_cls = cid
			_open_fuse("w", "", func(): _open_weapons(cid)),
		"shop": func():
			shop_wcls = cid
			shop_back = func(): _open_weapons(cid)
			_open_shop(3),
		"back": func():
			wsel = ""
			sell_sel = ""
			Save.use_class(Save.sel_char)
			_show_title(),
	})


# ---------- 장비, 대장간 ----------
func _item_label(kind: String, tier: int) -> String:
	return "%s [%s]" % [TranslationServer.translate(Data.item_name(kind, tier)), TranslationServer.translate(Data.TIER_NAMES[tier - 1])]


func _open_gear(msg: String = "", view_cls: String = "") -> void:
	state = State.TITLE
	at_main = false
	bgm.play("title")  # 메뉴는 메인 곡을 끊지 않고 이어서 (상점만 상점 곡)
	var cls := view_cls if view_cls != "" else Save.sel_char
	Save.use_class(cls)
	var cd := Data.char_def(cls)
	var slots: Array = []
	var short := {"helm": "투구", "armor": "갑옷", "gloves": "장갑", "boots": "장화", "offhand": "보조", "ring": "반지", "neck": "목걸이"}
	for sl in Data.SLOTS:
		var uid := str(Save.gear_u.get(sl, ""))
		var kind: String = Data.SLOT_KIND[sl]
		if uid == "":
			slots.append({"slot": sl, "label": tr(short[kind]), "icon": "", "name": ""})
		else:
			slots.append({"slot": sl, "label": _gear_short(uid), "uid": uid, "icon": ui.gicon(uid), "icon_color": ui.gicon_color(uid),
				"name": Data.uname(uid) + "\n" + Data.stats_text(Data.unique(uid)["st"]), "color": _gear_color(uid)})
	var gs := Data.gear_stats(Save.gear, Save.gear_u, cls)
	var base := Data.class_stats(cls, 1, Save.mastery_level(cls))
	var stats: Array = []
	for k in Data.CORE_STATS:
		var gv: float = float(gs["luck"]) if k == "luck" else float(gs["core"].get(k, 0.0))
		stats.append({"name": Data.STAT_NAMES[k], "total": float(base[k]) + gv, "gear": gv, "color": Data.STAT_COLORS[k]})
	var bag: Array = []
	var uids: Array = []
	for uid in Save.ubag:
		if Data.can_wear(uid, cls):
			uids.append(uid)
	uids.sort_custom(func(x, y):
		var kx := (10 if Data.is_set_item(x) else 0) + Data.utier(x)
		var ky := (10 if Data.is_set_item(y) else 0) + Data.utier(y)
		return kx > ky if kx != ky else String(x) < String(y))
	for uid in uids:
		var am := Data.affinity_mult(cls, uid)
		var hit: bool = am.x > 1.0 or (am.y > 1.0 and Data.unique(uid).get("affix", "") != "")
		bag.append({"id": uid, "name": ("▲ " if hit else "") + Data.uname(uid), "n": Save.ucount(uid), "size": Data.item_size("u", uid), "stats": Data.stats_text(Data.unique(uid)["st"]),
			"icon": ui.gicon(uid), "icon_color": ui.gicon_color(uid), "color": _gear_color(uid)})
	var idx := 0
	for i in Data.CHARACTERS.size():
		if Data.CHARACTERS[i]["id"] == cls:
			idx = i
	var n := Data.CHARACTERS.size()
	ui.gear_screen2({
		"cls_name": tr(cd["name"]), "msg": msg, "slots": slots, "stats": stats, "bag": bag, "bag_load": Save.bag_load(cls), "bag_cap": Save.bag_cap(cls),
		"summary": _affinity_line(cls) + "\n" + Data.gear_summary(Save.gear, Save.gear_u, cls) + _set_status(),
	}, {
		"prev_cls": func(): _open_gear("", Data.CHARACTERS[(idx - 1 + n) % n]["id"]),
		"next_cls": func(): _open_gear("", Data.CHARACTERS[(idx + 1) % n]["id"]),
		"slot": func(sl: String):
			if Save.gear_u.has(sl):
				var uid: String = Save.gear_u[sl]
				Save.unequip(sl)
				_open_gear(tr("해제: %s") % Data.uname(uid), cls)
			else:
				_open_gear("", cls),
		"equip": func(uid: String):
			if Save.equip_unique(uid) != "":
				sfx.skill("ui_equip", "chest", -4.0, 60)
				_open_gear(tr("장착: %s") % Data.uname(uid), cls)
			else:
				_open_gear("", cls),
		"forge": func():
			Save.use_class(Save.sel_char)
			_open_forge(),
		"back": func():
			Save.use_class(Save.sel_char)
			_show_title(),
	})


## 장비 이름 색: 세트 분홍, 그 밖에는 등급 색
func _gear_color(uid: String) -> Color:
	if Data.is_set_item(uid):
		return Data.UNIQUE_COLOR
	return Data.TIER_COLORS[clampi(Data.utier(uid), 1, Data.MAX_TIER) - 1]


## 칸 버튼에 쓸 짧은 이름
func _gear_short(uid: String) -> String:
	var u := Data.unique(uid)
	var nm: String = tr(u.get("noun", u.get("name", "")))
	return nm if nm.length() <= 7 else nm.substr(0, 6) + "…"


## 장착한 세트 개수 표시
func _set_status() -> String:
	var cnt := {}
	for sl in Save.gear_u:
		var u := Data.unique(str(Save.gear_u[sl]))
		if not u.is_empty() and u.has("set"):
			cnt[u["set"]] = int(cnt.get(u["set"], 0)) + 1
	var parts: Array[String] = []
	for k in cnt:
		parts.append("%s %d/3" % [tr(Data.GEAR_SETS[k]["name"]), int(cnt[k])])
	return ("\n" + tr("세트: ") + ", ".join(parts)) if not parts.is_empty() else ""


## 대장간: 같은 장비(생성 장비) 3개 → 한 등급 위 (접두어 유지). 모든 직업 장비가 보인다.
func _open_forge(msg: String = "") -> void:
	state = State.TITLE
	at_main = false
	bgm.play("title")  # 메뉴는 메인 곡을 끊지 않고 이어서 (상점만 상점 곡)
	var rows: Array = []
	var ids: Array = Save.ubag.keys()
	ids.sort()
	for id in ids:
		var u := Data.gitem(id)
		if u.is_empty() or int(u["tier"]) >= Data.MAX_TIER:
			continue
		rows.append({"kind": u["kind"], "tier": int(u["tier"]), "count": Save.ucount(id), "id": id, "name": Data.uname(id), "color": _gear_color(id)})
	rows.sort_custom(func(x, y): return int(x["count"] >= Data.FORGE_N) > int(y["count"] >= Data.FORGE_N))
	ui.forge_screen(rows, msg,
		func(id: String, _t: int):
			var made := Save.combine_gear(id)
			if made != "":
				_on_forged(Data.utier(made))
				_open_forge(tr("합성 성공: %s") % Data.uname(made))
			else:
				_open_forge(),
		func():
			var n := 0
			var best := 0
			# 낮은 등급부터 합쳐야 연쇄로 위 등급까지 올라간다
			for t in range(1, Data.MAX_TIER):
				for id in Save.ubag.keys():
					var u := Data.gitem(id)
					if u.is_empty() or int(u["tier"]) != t:
						continue
					while Save.combine_gear(id) != "":
						n += 1
						best = maxi(best, t + 1)
			if n > 0:
				_on_forged(best)
			_open_forge(TranslationServer.translate("%d번 합성했습니다") % n if n > 0 else ""),
		func():
			if forge_back.is_valid():
				forge_back.call()
			else:
				_show_title(),
		func(): _open_fuse("g", "", func(): _open_forge()))


# ---------- 융합 ----------
## 대장간에서 돌아갈 곳(메인 또는 무기고)
var forge_back := Callable()
var fuse_mode := "w"
var fuse_cls := "warrior"
var fuse_pick: Array[String] = []
var fuse_mats: Array = []
var fuse_back: Callable


## 대장간 융합 화면. mode "w" 무기(직업별), "g" 이름·세트 장비
func _open_fuse(mode: String = "", msg: String = "", back: Callable = Callable()) -> void:
	state = State.TITLE
	at_main = false
	bgm.play("title")  # 메뉴는 메인 곡을 끊지 않고 이어서 (상점만 상점 곡)
	if mode != "" and mode != fuse_mode:
		fuse_pick.clear()
	if mode != "":
		fuse_mode = mode
	if back.is_valid():
		fuse_back = back
	if not fuse_back.is_valid():
		fuse_back = _show_title
	# 가방에서 사라진 것은 칸에서 뺀다
	var left := {}
	var keep: Array[String] = []
	for id in fuse_pick:
		var have := Save.wcount(id) if fuse_mode == "w" else Save.ucount(id)
		if int(left.get(id, 0)) < have:
			left[id] = int(left.get(id, 0)) + 1
			keep.append(id)
	fuse_pick = keep
	var items: Array = []
	var ids: Array = []
	if fuse_mode == "w":
		ids = Save.bag_weapons(fuse_cls)
	else:
		# 지금 직업 장비 + 공용만 (다른 직업 장비와는 섞이지 않는다)
		ids = Save.ubag.keys().filter(func(x): return Data.can_wear(x, Save.sel_char))
		ids.sort_custom(func(a, b): return Data.utier(a) > Data.utier(b) if Data.utier(a) != Data.utier(b) else String(a) < String(b))
	for id in ids:
		var info := _fuse_info(id)
		var have := Save.wcount(id) if fuse_mode == "w" else Save.ucount(id)
		var used := fuse_pick.count(id)
		info["key"] = id
		info["btn"] = tr("넣기 %d/%d") % [used, have]
		info["disabled"] = used >= have or fuse_pick.size() >= Data.FUSE_MAX
		items.append(info)
	var picked: Array = fuse_pick.map(func(id): return _fuse_info(id))
	var mats: Array = []
	for m in Data.FUSE_MATS:
		var ic: Array = ITEM_ICONS[m]
		mats.append({"id": m, "name": tr(Data.CONSUMABLES[m]["name"]), "have": Save.item_count(m), "on": fuse_mats.has(m)})
	var od := Data.fuse_odds(maxi(fuse_pick.size(), Data.FUSE_MIN), fuse_mats)
	var odds := tr("결과 확률  유니크 %d%%  등급 상승 %d%%  비슷한 것 %d%%  너프 %d%%") % [roundi(od["unique"] * 100), roundi(od["up"] * 100), roundi(od["similar"] * 100), roundi(od["nerf"] * 100)]
	if Save.item_count("fuse_stone") < 1:
		odds += "\n" + tr("융합석이 없다 (보스 처치, 상점)")
	var ids_cls: Array[String] = []
	for cd in Data.CHARACTERS:
		ids_cls.append(cd["id"])
	var k := ids_cls.find(fuse_cls)
	ui.fuse_screen({"mode": fuse_mode, "title": tr(Data.char_def(fuse_cls)["name"]), "msg": msg, "stones": Save.item_count("fuse_stone"),
		"items": items, "picked": picked, "mats": mats, "odds": odds,
		"can_fuse": fuse_pick.size() >= Data.FUSE_MIN and Save.item_count("fuse_stone") >= 1}, {
		"mode": func(m: String): _open_fuse(m),
		"prev": func():
			fuse_cls = ids_cls[(k + ids_cls.size() - 1) % ids_cls.size()]
			fuse_pick.clear()
			_open_fuse(),
		"next": func():
			fuse_cls = ids_cls[(k + 1) % ids_cls.size()]
			fuse_pick.clear()
			_open_fuse(),
		"add": func(id: String):
			if fuse_pick.size() < Data.FUSE_MAX:
				fuse_pick.append(id)
			_open_fuse(),
		"remove": func(i: int):
			if i < fuse_pick.size():
				fuse_pick.remove_at(i)
			_open_fuse(),
		"mat": func(id: String):
			if fuse_mats.has(id):
				fuse_mats.erase(id)
			elif Save.item_count(id) > 0:
				fuse_mats.append(id)
			_open_fuse(),
		"fuse": func(): _do_fuse(),
		"back": func():
			fuse_pick.clear()
			fuse_back.call(),
	})


## 융합 칸·목록에 쓰는 표시 정보
func _fuse_info(id: String) -> Dictionary:
	if fuse_mode == "w":
		var w := Data.witem(id)
		var ic := _witem_icon(w)
		return {"icon": ic[0], "icon_color": ic[1], "name": "[%s] %s" % [tr(Data.WGRADE_NAMES[int(w["g"]) - 1]), Data.wname(w)], "color": Data.wcolor(w),
			"desc": Data.weapon_stat_text(w)}
	var u := Data.unique(id)
	return {"icon": ui.gicon(id), "icon_color": ui.gicon_color(id), "name": Data.uname(id),
		"color": Data.TIER_COLORS[Data.utier(id) - 1].lightened(0.2), "desc": "★ " + Data.stats_text(u["st"])}


const FUSE_MSG := {"unique": ["대성공! 유니크: %s", Color(1.0, 0.45, 0.85)], "up": ["성공! 등급 상승: %s", Color(0.5, 1.0, 0.5)],
	"similar": ["비슷한 아이템이 나왔다: %s", Color(0.85, 0.9, 1.0)], "nerf": ["실패... 너프: %s", Color(1.0, 0.45, 0.4)]}


func _do_fuse() -> void:
	var mats := fuse_mats.filter(func(m): return Save.item_count(m) > 0)
	var anim_picks: Array = fuse_pick.map(func(id): return _fuse_info(id))
	var r: Dictionary = Save.fuse_weapons(fuse_pick, mats) if fuse_mode == "w" else Save.fuse_gear(fuse_pick, mats)
	if r.is_empty():
		_open_fuse("", tr("융합할 수 없다"))
		return
	fuse_pick.clear()
	fuse_mats = fuse_mats.filter(func(m): return Save.item_count(m) > 0)
	var kind: String = r["kind"]
	var nm := ""
	if r.get("id", "") == "":
		var gp := String(r["gear"]).split(":")
		nm = _item_label(gp[0], int(gp[1]))
	elif fuse_mode == "w":
		var w := Data.witem(r["id"])
		nm = "[%s] %s" % [tr(Data.WGRADE_NAMES[int(w["g"]) - 1]), Data.wname(w)]
		if int(w["g"]) >= 5:
			Ach.unlock("unique_w")
	else:
		nm = Data.uname(r["id"])
	Ach.unlock("forge_1")
	Save.stats["fuses"] = int(Save.stats.get("fuses", 0)) + 1
	Ach.check({})
	var msg: String = tr(FUSE_MSG[kind][0]) % nm
	var res_info: Dictionary = _fuse_info(r["id"]) if r.get("id", "") != "" else {"icon": "icon_chest", "icon_color": Color.WHITE, "color": Color.WHITE}
	_open_fuse("", msg)
	ui.fuse_anim(anim_picks, res_info, kind, msg, _fuse_snd, Callable())
	if kind == "unique" or kind == "up":
		get_tree().create_timer(FuseAnimDelay).timeout.connect(func(): vibrate(80 if kind == "up" else 150))


const FuseAnimDelay := 2.3


## 융합 연출 소리: 음 높이를 바꿀 수 있게 sfx 내부를 직접 부른다(파일이 없으면 alt).
func _fuse_snd(key: String, alt: String, vol_db: float, pitch: float) -> void:
	if sfx == null:
		return
	var k := key if sfx._ensure(key, alt) else alt
	sfx._play(k, vol_db, pitch)


func _on_forged(new_tier: int) -> void:
	sfx.evolve()
	vibrate(80)
	Ach.unlock("forge_1")
	if new_tier >= Data.MAX_TIER:
		Ach.unlock("mythic")


# ---------- 설정, 일시정지 ----------
func _apply_settings() -> void:
	for pair in [["SFX", "sfx"], ["BGM", "bgm"]]:
		var bus := AudioServer.get_bus_index(pair[0])
		if bus < 0:
			continue
		var v := float(Save.settings[pair[1]])
		AudioServer.set_bus_mute(bus, v <= 0.001)
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(v, 0.001)))


# ---------- 언어 ----------
## 지원 언어. "auto"는 기기 언어(한국어/일본어/중국어가 아니면 영어)
const LANGS := ["auto", "ko", "en", "ja", "zh_CN"]
const LANG_NAMES := ["Auto", "한국어", "English", "日本語", "简体中文"]
const FONT_MAIN := "res://assets/fonts/Galmuri11.ttf"
const FONT_ZH := "res://assets/fonts/FusionPixel12-zh_hans.otf.woff2"


static func lang_code(setting: String) -> String:
	if setting != "auto" and setting in LANGS:
		return setting
	match OS.get_locale_language():
		"ko": return "ko"
		"ja": return "ja"
		"zh": return "zh_CN"
	return "en"


## 언어와 글꼴을 적용한다. 중국어는 간체 픽셀 글꼴(Fusion Pixel)을 주 글꼴로 쓰고, 다른 언어는 갈무리에 없는 글자만 그 글꼴로 채운다.
func apply_lang() -> void:
	var code := lang_code(str(Save.settings.get("lang", "auto")))
	TranslationServer.set_locale(code)
	var main_f: FontFile = load(FONT_MAIN)
	var zh_f: FontFile = load(FONT_ZH)
	if zh_f == null:
		return
	if main_f.fallbacks.is_empty():
		main_f.fallbacks = [zh_f]
	var th := Theme.new()
	if code == "zh_CN":
		var fv := FontVariation.new()
		fv.base_font = zh_f
		fv.fallbacks = [main_f]
		th.default_font = fv
	else:
		th.default_font = main_f
	Ui.apply_button_theme(th)
	get_window().theme = th


func _open_settings(back: Callable) -> void:
	at_main = false
	var vals := Save.settings.duplicate()
	if Save.hero_name != "":
		vals["hero"] = Save.hero_name
		vals["rename"] = func(): _open_create(true, "", func(): _open_settings(back))
	if ads.privacy_needed:
		vals["privacy"] = func(): ads.show_privacy()
	ui.settings(vals, _change_setting, func():
		Save.save_data()
		back.call())


# ---------- 캐릭터 만들기 ----------
var create_name := ""
var create_cls := ""


## 처음 시작할 때(이름 + 시작 직업) 또는 이름만 바꿀 때(rename)
func _open_create(rename: bool = false, msg: String = "", back: Callable = Callable()) -> void:
	state = State.TITLE
	at_main = false
	bgm.play("title")
	if create_name == "":
		create_name = Save.hero_name
	if create_cls == "":
		create_cls = Save.sel_char
	var classes: Array = []
	for cd in Data.CHARACTERS:
		var sys: Dictionary = Data.CLASS_SYSTEM.get(cd["id"], {})
		classes.append({"id": cd["id"], "name": tr(cd["name"]), "desc": tr(cd["desc"]),
			"sys": "%s · %s" % [tr(sys.get("name", "")), tr(Data.RESOURCES[Data.CLASS_RES[cd["id"]]]["name"])],
			"icon": _char_icon(cd), "color": _char_tint(cd)})
	ui.create_hero({"name": create_name, "sel": create_cls, "rename": rename, "msg": msg, "classes": classes}, {
		"name": func(t: String): create_name = t,
		"pick": func(id: String):
			create_cls = id
			_open_create(rename, "", back),
		"back": func():
			create_name = ""
			back.call(),
		"done": func():
			if Save.clean_name(create_name) == "":
				_open_create(rename, tr("이름을 입력하세요"), back)
				return
			Save.create_hero(create_name, "" if rename else create_cls)
			create_name = ""
			create_cls = ""
			sfx.level_up()
			if back.is_valid():
				back.call()
			else:
				_show_title(),
	})


func _change_setting(key: String, v: Variant) -> void:
	Save.settings[key] = v
	_apply_settings()
	if key == "lang":
		apply_lang()
		Save.save_data()
		_open_settings(_show_title if state == State.TITLE else _reopen_pause)
		return
	if key == "vibrate" and v:
		vibrate(60)


func vibrate(ms: int, amp: float = -1.0) -> void:
	if bool(Save.settings.get("vibrate", true)) and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms, amp)


## 돈 소리: 골드가 줄면(살 때, 강화, 해금, 진열 바꾸기 등) 동전을 내는 소리, 늘면(팔 때, 보상, 판 끝 정산) 밝은 짤랑.
## 판 중에는 골드를 주울 때 작은 짤랑. 골드를 바꾸는 곳마다 소리를 붙이지 않아도 빠지지 않는다.
func _gold_sound() -> void:
	if sfx == null:
		return
	if state == State.PLAYING:
		if run_gold > last_run_gold:
			sfx.skill("coin_pick", "xp", -14.0, 140)
		last_run_gold = run_gold
		last_gold = Save.gold
		return
	if last_gold >= 0 and Save.gold != last_gold:
		if Save.gold < last_gold:
			sfx.skill("coin_spend", "chest", -3.0, 80)
		else:
			sfx.skill("coin_gain", "chest", -3.0, 80)
	last_gold = Save.gold
	last_run_gold = run_gold


## 맞힐 때 진동: 무기가 셀수록(등급·공격력) 무거울수록(대검·망치 > 단검·완드) 길고 세다.
## 치명타, 정예·보스 타격은 더 세게. 너무 잦으면 손이 저리니 간격을 둔다(무거운 무기는 일반 타격도 살짝).
func _hit_buzz(crit: bool, big: bool) -> void:
	var now := Time.get_ticks_msec()
	var p := w_power
	var gap := 90 if big else (140 if crit else 260)
	if now - buzz_ms < gap:
		return
	if not crit and not big and p < 0.55:
		return
	buzz_ms = now
	var k := (1.6 if big and crit else (1.25 if big else (1.0 if crit else 0.45)))
	var ms := int(clampf(8.0 + 32.0 * p * k, 6.0, 70.0))
	vibrate(ms, clampf(0.15 + 0.6 * p * k, 0.1, 1.0))


func _pause() -> void:
	if state != State.PLAYING:
		return
	state = State.PAUSED
	joy_active = false
	joy_vec = Vector2.ZERO
	_bank_run()
	_reopen_pause()


## 판 중 장비·아이템 보기: 누르면 일시정지, 계속하기로 돌아간다
func _open_loadout() -> void:
	if state != State.PLAYING:
		return
	state = State.PAUSED
	joy_active = false
	joy_vec = Vector2.ZERO
	var wic := _witem_icon(wpn)
	var weapon := {"name": "[%s] %s" % [tr(Data.WGRADE_NAMES[int(wpn.get("g", 1)) - 1]), Data.wname(wpn)], "icon": wic[0], "icon_color": wic[1],
		"color": Data.wcolor(wpn), "stats": Data.weapon_stat_text(wpn)}
	var short := {"helm": "투구", "armor": "갑옷", "gloves": "장갑", "boots": "장화", "offhand": "보조", "ring": "반지", "neck": "목걸이"}
	var slots: Array = []
	for sl in Data.SLOTS:
		var kind: String = Data.SLOT_KIND[sl]
		var tier := int(equip.get(sl, 0))
		var uid := str(equip_u.get(sl, ""))
		var e := {"label": tr(short[kind]), "name": "", "icon": "", "icon_color": Color(1, 1, 1, 0.3), "color": Color(1, 1, 1, 0.45)}
		e["slot"] = sl
		if uid != "":
			e["name"] = Data.uname(uid)
			e["desc"] = Data.unique_text(uid)
			e["icon"] = ui.gicon(uid)
			e["icon_color"] = ui.gicon_color(uid)
			e["color"] = ui.gicon_color(uid).lerp(Color.WHITE, 0.3)
		elif tier > 0:
			e["name"] = _item_label(kind, tier)
			e["icon"] = ui.item_icon(kind, tier)
			e["icon_color"] = Color.WHITE
			e["color"] = Data.TIER_COLORS[tier - 1]
		slots.append(e)
	var items: Array = []
	if actives.potions > 0:
		var pic: Array = ITEM_ICONS["potion"]
		items.append({"name": tr("물약 주머니"), "n": actives.potions, "icon": pic[0], "icon_color": pic[1]})
	for id in Data.CONSUMABLE_IDS:
		var c := Save.item_count(id)
		if c > 0:
			var ic: Array = ITEM_ICONS.get(id, ["icon_chest", Color.WHITE])
			items.append({"name": tr(Data.CONSUMABLES[id]["name"]), "n": c, "icon": ic[0], "icon_color": ic[1]})
	var cd := Data.char_def(char_id)
	var body := "%s_idle_0" % cd["sprite"]
	if not atlas.has_frame(body):
		body = _char_icon(cd)
	ui.loadout_view({"weapon": weapon, "slots": slots, "items": items, "stats": _stats_line(stats_now, char_id),
		"body": body, "cls_name": tr(cd["name"]), "level": plevel}, _resume)


func _reopen_pause() -> void:
	ui.pause_menu(_resume, func(): _open_settings(_reopen_pause), _quit_run, _stats_line(stats_now, char_id))


## 능력치 6개 한 줄 + 주 능력치 표시 (★). 예: ★힘 24  민첩 7 ...
## 직업 아이템 빨 한 줄: "장비 특성 [중무장] ..."
## 몬스터 종류마다 다른 죽는 소리 (Data.MON_DIE)
func _mon_die_sfx(t: int, vol_db: float, gap_ms: int) -> void:
	if t < 0 or t >= Data.MON_DIE.size():
		return
	var d: Array = Data.MON_DIE[t]
	sfx.mdie(d[0], float(d[1]), vol_db, gap_ms)


## 직업 치명타 한 줄: 기본 확률 · 피해 배율 · 특징 (Data.CLASS_CRIT)
func _crit_line(cls: String) -> String:
	var c: Dictionary = Data.CLASS_CRIT.get(cls, {})
	if c.is_empty():
		return ""
	return tr("치명타 %d%% · 피해 ×%.1f: %s") % [roundi((0.08 + float(c["p"])) * 100.0), float(c["x"]), tr(c["desc"])]


func _affinity_line(cls: String) -> String:
	var af: Dictionary = Data.CLASS_AFFINITY.get(cls, {})
	if af.is_empty():
		return ""
	return tr("장비 특성 [%s]: %s") % [tr(af["name"]), tr(af["desc"])]


func _stats_line(st: Dictionary, cls: String) -> String:
	var prim: Dictionary = Data.CLASS_STATS.get(cls, {}).get("primary", {})
	var parts: Array[String] = []
	for k in Data.CORE_STATS:
		parts.append("%s%s %d" % ["★" if prim.has(k) else "", tr(Data.STAT_NAMES[k]), int(st.get(k, 0.0))])
	var rg := float(Data.CLASS_REGEN.get(cls, REGEN)) + float(Data.stat_effects(st, cls)["regen"])
	parts.append(tr("회복 %.1f/초") % rg)
	return "  ".join(parts)


func _resume() -> void:
	ui.hide_overlay()
	state = State.PLAYING
	iframes = maxf(iframes, 0.5)


func _quit_run() -> void:
	ui.hide_overlay()
	state = State.PLAYING
	_end_run(false)


## 상점 탭: 0 영구 강화, 1 소모품·재료, 2 장비, 3 무기, 4 판매, 5 골드 충전(인앱 결제)
const SHOP_TABS := ["영구 강화", "소모품·재료", "장비", "무기", "판매", "골드 충전"]
const SHOP_GOLD := 5
const UP_ICONS := {"hp": "icon_vitality", "might": "icon_might", "speed": "icon_swift", "magnet": "icon_magnet", "xp": "icon_kills",
	"cooldown": "icon_haste", "revive": "icon_heal", "ult_cap": "icon_lightning", "luck": "icon_crit", "res": "icon_aura"}
const ITEM_ICONS := {"ult_scroll": ["icon_lightning", Color(1.0, 0.85, 0.4)], "potion": ["icon_heal", Color(0.45, 0.65, 1.0)],
	"luck_charm": ["icon_crit", Color(0.4, 1.0, 0.55)], "fuse_stone": ["icon_orb", Color(0.6, 0.9, 1.0)],
	"fuse_star": ["icon_orb_evo", Color(1.0, 0.95, 0.5)], "fuse_fate": ["icon_fireball_evo", Color(0.8, 0.5, 1.0)],
	"fuse_ward": ["icon_shield", Color(0.8, 1.0, 0.85)], "spirit_call": ["icon_aura", Color(0.55, 1.0, 0.9)]}
## 판매 탭에서 한 번 누른 칸(한 번 더 누르면 판다)
var sell_sel := ""
## 무기 탭에서 보는 직업 ("" = 고른 직업), 상점을 닫을 때 돌아갈 곳(무기고에서 왔으면 무기고)
var shop_wcls := ""
var shop_back := Callable()
const SHOP_TAB_ICONS := ["icon_might", "icon_heal", "icon_shield", "icon_slash", "icon_gold", "icon_gold"]


func _open_shop(tab: int = 0, msg: String = "") -> void:
	at_main = false
	shop_tab = tab
	bgm.play("shop")
	var rows: Array = []
	var foot: Array = []
	var greet := ""
	var head := ""
	var head_btns: Array = []
	var who := Save.hero_name if Save.hero_name != "" else tr("모험가")
	match tab:
		0:
			greet = tr("어서 오게, %s! 몸을 단련하는 데 쓰는 돈은 아깝지 않지.") % who
			for id in Data.UPGRADE_IDS:
				var d: Dictionary = Data.UPGRADES[id]
				var lv := Save.level(id)
				var maxed: bool = lv >= int(d["max"])
				var cost := Data.upgrade_cost(id, lv)
				rows.append({"key": "up:" + id, "icon": UP_ICONS.get(id, "icon_chest"), "name": tr(d["name"]), "tag": "Lv %d/%d" % [lv, int(d["max"])],
					"color": Color(0.95, 0.9, 0.75), "desc": tr(d["desc"]), "btn": "MAX" if maxed else "%dG" % cost, "disabled": maxed or Save.gold < cost})
		1:
			greet = tr("물약, 부적, 융합 재료까지. 대장간에 가기 전에 챙겨 가게.")
			for id in Data.CONSUMABLE_IDS:
				var d: Dictionary = Data.CONSUMABLES[id]
				var ic: Array = ITEM_ICONS.get(id, ["icon_chest", Color.WHITE])
				rows.append({"key": "item:" + id, "icon": ic[0], "icon_color": ic[1], "name": tr(d["name"]), "tag": tr("보유 %d") % Save.item_count(id),
					"color": ic[1].lerp(Color.WHITE, 0.4), "desc": tr(d["desc"]), "btn": "%dG" % int(d["cost"]), "disabled": Save.gold < int(d["cost"])})
		2:
			greet = tr("%s에게 맞는 장비와 누구나 끼는 반지·목걸이야. 이름마다 힘이 다르지.") % tr(Data.char_def(Save.sel_char)["name"])
			Save.use_class(Save.sel_char)
			var offers := Save.gshop_offers()
			for gi in offers.size():
				var gid: String = offers[gi]
				if gid == "":
					rows.append({"name": tr("팔림"), "color": Color(1, 1, 1, 0.4), "btn": "-", "disabled": true})
					continue
				var u := Data.unique(gid)
				var price := Save.gprice(gid)
				rows.append({"key": "gear:%d" % gi, "icon": ui.gicon(gid), "icon_color": ui.gicon_color(gid),
					"name": Data.uname(gid), "color": _gear_color(gid).lightened(0.2),
					"desc": "%s\n★ %s" % [Data.equip_effect(u["kind"], Data.utier(gid)), Data.stats_text(u["st"])], "btn": "%dG" % price, "disabled": Save.gold < price})
			foot.append({"key": "gear_reroll", "text": tr("진열 바꾸기 %dG") % Save.GSHOP_REROLL, "disabled": Save.gold < Save.GSHOP_REROLL})
		3:
			greet = tr("직업마다 다른 무기라네. 색이 다른 것은 특별한 힘이 깃든 변종이지. 진열은 날마다 바뀐다네.")
			var wcls := _shop_wcls()
			var offers := Save.shop_offers(wcls)
			for k in offers.size():
				var wid: String = offers[k]
				if wid == "":
					rows.append({"name": tr("팔림"), "color": Color(1, 1, 1, 0.35), "btn": "-", "disabled": true})
					continue
				var w := Data.witem(wid)
				var ic := _witem_icon(w)
				var price := Data.wprice(w)
				var full := not Save.bag_room(wcls, "w", wid)
				rows.append({"key": "w:%s:%d" % [wcls, k], "icon": ic[0], "icon_color": ic[1], "name": Data.wname(w), "color": Data.wcolor(w),
					"tag": "[%s] %s · %s" % [tr(Data.WGRADE_NAMES[int(w["g"]) - 1]), tr(Data.wtype_name(w)), tr("%d칸") % Data.item_size("w", wid)],
					"tag_color": Data.WGRADE_COLORS[int(w["g"]) - 1],
					"desc": Data.weapon_stat_text(w), "btn": tr("가방 가득") if full else "%dG" % price, "disabled": full or Save.gold < price})
			var now := Time.get_datetime_dict_from_system()
			var left := 86400 - (int(now["hour"]) * 3600 + int(now["minute"]) * 60 + int(now["second"]))
			head = tr("%s 무기 · 새 진열까지 %d시간 %d분") % [tr(Data.char_def(wcls)["name"]), left / 3600, (left % 3600) / 60]
			head_btns = [{"key": "wcls_prev", "text": "◀", "left": true}, {"key": "wcls_next", "text": "▶"}]
		4:
			greet = tr("뭘 팔 텐가? 쓰던 물건이라 산 값의 15%밖에 못 쳐주네.")
			rows = _sell_rows()
		SHOP_GOLD:
			greet = tr("골드가 모자라면 여기서 사 가게. 산 골드는 인터넷 없이도 쓸 수 있지.")
			if not iap.available() and not ads.available():
				greet += "\n" + tr("인터넷 연결이 필요합니다")
			var ad_ok := Save.ad_ready()
			for ti in Ads.TIERS.size():
				var td: Dictionary = Ads.TIERS[ti]
				var prog := ads.progress_text(ti)
				rows.append({"key": "ad:%d" % ti, "icon": "icon_gold", "icon_color": Color(0.75, 0.95, 1.0),
					"name": tr("골드 %s") % Rewards._num(int(td["gold"])), "color": Color(0.7, 0.92, 1.0),
					"tag": tr("광고 %d편 · 하루 1번") % int(td["n"]) + ("  ·  " + prog if prog != "" else ""), "tag_color": Color(0.6, 0.85, 1.0),
					"desc": tr("광고를 끝까지 다 봐야 받습니다. 오늘은 이미 받았습니다") if not ad_ok else tr("광고를 끝까지 다 봐야 받습니다"),
					"btn": (tr("이어 보기") if prog != "" else tr("보기")) if ad_ok else tr("내일"),
					"disabled": not ad_ok or not ads.available() or ads.busy()})
			for id in Iap.PRODUCT_IDS:
				var pr := iap.price(id)
				rows.append({"key": "iap:" + id, "icon": "icon_gold", "icon_color": Color(1.0, 0.85, 0.3),
					"name": tr("골드 %s") % Rewards._num(int(Iap.PRODUCTS[id])), "color": Color(1.0, 0.9, 0.55),
					"desc": tr("앱을 지우면 기기에 저장된 골드도 사라집니다"), "btn": pr if pr != "" else "-", "disabled": not iap.available() or pr == ""})
	if tab >= 2 and tab != SHOP_GOLD:
		var bc := _shop_wcls() if tab == 3 else Save.sel_char
		var bag_t := tr("가방 %d/%d칸") % [Save.bag_load(bc), Save.bag_cap(bc)]
		if head != "":
			head += "  ·  " + bag_t
		else:
			greet += "\n" + bag_t
	ui.store({"gold": Save.gold, "tab": tab, "tabs": SHOP_TABS.map(func(t): return tr(t)), "tab_icons": SHOP_TAB_ICONS, "greet": greet,
		"head": head, "head_btns": head_btns, "rows": rows, "foot": foot, "msg": msg,
		"empty": tr("팔 물건이 없다") if tab == 4 else tr("진열된 물건이 없다")}, {
		"tab": func(t: int):
			sell_sel = ""
			_open_shop(t),
		"back": func():
			sell_sel = ""
			shop_tab = -1
			shop_wcls = ""
			if shop_back.is_valid():
				var bk := shop_back
				shop_back = Callable()
				bk.call()
			else:
				_show_title(),
		"foot": func(key: String):
			if key == "gear_reroll" and Save.pay_gshop_reroll():
				pass  # 돈 소리는 _gold_sound가 골드 변화를 보고 낸다
			if key == "wcls_prev" or key == "wcls_next":
				var cl: Array = []
				for cd in Data.CHARACTERS:
					if Save.char_unlocked(cd["id"]):
						cl.append(cd["id"])
				var i := cl.find(_shop_wcls())
				shop_wcls = cl[(i + (1 if key == "wcls_next" else cl.size() - 1)) % cl.size()]
			_open_shop(tab),
		"row": func(key: String): _shop_row(tab, key),
	})


## 무기 탭에서 보는 직업
func _shop_wcls() -> String:
	return shop_wcls if shop_wcls != "" and Save.char_unlocked(shop_wcls) else Save.sel_char


func _shop_row(tab: int, key: String) -> void:
	var p := key.split(":")
	match p[0]:
		"ad":
			ads.watch(int(p[1]))
			return
		"iap":
			iap.buy(p[1])
			_open_shop(tab, tr("결제 창을 여는 중..."))
			return
		"up":
			if Save.buy(p[1]):
				pass  # 돈 소리는 _gold_sound가 골드 변화를 보고 낸다
		"item":
			if Save.buy_consumable(p[1]):
				pass  # 돈 소리는 _gold_sound가 골드 변화를 보고 낸다
		"gear":
			var gid: String = Save.gshop_offers()[int(p[1])] if int(p[1]) < Save.gshop_offers().size() else ""
			var got := Save.buy_gshop(int(p[1]))
			if got != "":
				pass  # 돈 소리는 _gold_sound가 골드 변화를 보고 낸다
				_open_shop(tab, tr("구매: %s") % Data.uname(got))
				return
			if gid != "" and not Save.bag_room(Save.item_owner("u", gid), "u", gid):
				sfx.skill("ui_deny", "hurt", -10.0)
				_open_shop(tab, _bag_full_msg(Save.item_owner("u", gid)))
				return
		"w":
			var woff: Array = Save.shop_offers(p[1])
			var wid_: String = woff[int(p[2])] if int(p[2]) < woff.size() else ""
			var got := Save.buy_offer(p[1], int(p[2]))
			if got != "":
				pass  # 돈 소리는 _gold_sound가 골드 변화를 보고 낸다
				_open_shop(tab, tr("구매: %s") % Data.wname(Data.witem(got)))
				return
			if wid_ != "" and not Save.bag_room(p[1], "w", wid_):
				sfx.skill("ui_deny", "hurt", -10.0)
				_open_shop(tab, _bag_full_msg(p[1]))
				return
		"sell":
			if sell_sel != key:
				sell_sel = key
				_open_shop(tab, tr("한 번 더 누르면 판매합니다"))
				return
			sell_sel = ""
			var v := Save.sell(p[1], key.substr(7))
			if v > 0:
				pass  # 돈 소리는 _gold_sound가 골드 변화를 보고 낸다
				_open_shop(tab, tr("판매: +%dG") % v)
				return
	_open_shop(tab)


## 결제 결과(또는 연결 상태 변화). 상점이 열려 있으면 다시 그린다
func _on_iap(msg: String) -> void:
	if shop_tab >= 0:
		_open_shop(shop_tab, msg)


## 판매 목록: 가방의 무기(모든 직업), 희귀·이름 장비, 일반 장비, 소모품. 장착 중인 것은 가방에 없어 나오지 않는다.
func _sell_rows() -> Array:
	var rows: Array = []
	var add := func(kind: String, id: String, icon: String, icon_color: Color, name: String, color: Color, desc: String, n: int, tag: String = ""):
		var key := "sell:%s:%s" % [kind, id]
		var hot := key == sell_sel
		var v := Save.sell_value(kind, id)
		rows.append({"key": key, "icon": icon, "icon_color": icon_color, "name": name, "tag": ("%s · x%d" % [tag, n]) if tag != "" else "x%d" % n, "color": color, "desc": desc,
			"btn": (tr("확인 %dG") if hot else tr("판매 %dG")) % v, "hot": hot})
	for cd in Data.CHARACTERS:
		for wid in Save.bag_weapons(cd["id"]):
			var w := Data.witem(wid)
			var ic := _witem_icon(w)
			add.call("w", wid, ic[0], ic[1], Data.wname(w), Data.wcolor(w), Data.weapon_stat_text(w), Save.wcount(wid),
				"[%s] %s · %s" % [tr(Data.WGRADE_NAMES[int(w["g"]) - 1]), tr(cd["name"]), tr(Data.wtype_name(w))])
	for uid in Save.ubag:
		var u := Data.unique(uid)
		var who: String = tr("공용") if str(u.get("cls", "any")) == "any" else tr(Data.char_def(u["cls"])["name"])
		add.call("u", uid, ui.gicon(uid), ui.gicon_color(uid), Data.uname(uid),
			_gear_color(uid).lightened(0.2), who + " · " + Data.stats_text(u["st"]), Save.ucount(uid))
	for id in Data.CONSUMABLE_IDS:
		var c := Save.item_count(id)
		if c > 0:
			var ic: Array = ITEM_ICONS.get(id, ["icon_chest", Color.WHITE])
			add.call("c", id, ic[0], ic[1], tr(Data.CONSUMABLES[id]["name"]), ic[1].lerp(Color.WHITE, 0.4), tr(Data.CONSUMABLES[id]["desc"]), c)
	return rows


## 출석 창에 보일 것: 이번 주 7칸, 다음 이정표, 큰 목표, 연속 플레이. 1000일이 넘어도 화면 크기는 그대로다.
func _attend_view() -> Dictionary:
	var a := Save.attend
	var total := int(a.get("days", 0))
	var streak := int(a.get("streak", 0))
	var wk := maxi(0, total - 1) / Data.ATTEND.size()
	var cells: Array = []
	for i in Data.ATTEND.size():
		var day := wk * Data.ATTEND.size() + i + 1
		var r: Dictionary = Rewards.attend_reward(day)[0]
		cells.append({"icon": _reward_icon(r), "short": _reward_short(r), "text": Data.reward_text(r),
			"done": day <= total, "today": day == total and a.get("last", "") == Save.today()})
	var nx := Rewards.next_streak_milestones(streak, 3)
	var prev := 0
	for d in range(streak, 0, -1):
		if Rewards.is_streak_milestone(d):
			prev = d
			break
	var big := Rewards.next_big_goal(streak)
	var ps := int(a.get("play_streak", 0))
	if a.get("play_last", "") != "" and Save.days_between(String(a["play_last"]), Save.today()) > 1:
		ps = 0   # 어제 안 했으면 끊긴 것으로 보인다
	var pn := Rewards.next_play_milestone(ps)
	return {"total": total, "streak": streak, "best": int(a.get("best", 0)), "guard": int(a.get("guard", 0)),
		"week": wk + 1, "cells": cells, "title": Rewards.title(int(a.get("best", 0))),
		"next": nx[0], "prev": prev, "next_text": Rewards.text(Rewards.streak_reward(nx[0])),
		"after": nx.slice(1), "big": big, "big_title": Rewards.title(big),
		"big_text": Rewards.text(Rewards.streak_reward(big)),
		"play": ps, "play_best": int(a.get("play_best", 0)), "play_next": pn, "play_text": Rewards.text(Rewards.play_reward(pn))}


func _reward_icon(r: Dictionary) -> Array:
	if r.has("weapon"):
		return ["icon_slash", Data.WGRADE_COLORS[int(r["weapon"]) - 1]]
	if r.has("item"):
		return ITEM_ICONS.get(r["item"], ["icon_chest", Color.WHITE])
	return ["icon_gold", Color.WHITE]


func _reward_short(r: Dictionary) -> String:
	if r.has("weapon"):
		return tr(Data.WGRADE_NAMES[int(r["weapon"]) - 1])
	var s := ""
	if r.has("gold"):
		var g := int(r["gold"])
		s = ("%.1fk" % (g / 1000.0)).replace(".0k", "k") if g >= 1000 else "%dG" % g
	if r.has("item"):
		s += ("+" if s != "" else "") + "×%d" % int(r.get("n", 1))
	return s


## 임무 · 출석 화면
func _open_daily() -> void:
	at_main = false
	Save.daily_refresh()
	var missions: Array = []
	var all_got := true
	for i in Data.DAILY_N:
		var e: Dictionary = Save.daily["list"][i]
		var pd: Dictionary = {}
		for q in Data.DAILY_POOL:
			if q["key"] == e["key"]:
				pd = q
		var got := bool(Save.daily["got"][i])
		all_got = all_got and got
		missions.append({"text": tr(pd.get("name", "%d")) % int(e["n"]), "prog": minf(Save.daily_prog(i), float(e["n"])), "n": e["n"],
			"done": Save.daily_done(i), "got": got, "reward": "%dG" % int(e["gold"])})
	var bonus := {"ready": all_got, "got": bool(Save.daily.get("bonus", false)), "reward": Data.reward_text(Data.DAILY_BONUS)}
	var att := _attend_view()
	var cls := Save.sel_char
	var lv := Save.mastery_level(cls)
	var mtxt := tr("%s 숙련도 Lv%d") % [tr(Data.char_def(cls)["name"]), lv]
	if lv < Data.MASTERY_MAX:
		mtxt += "  (%d/%d)" % [Save.mastery_xp(cls), Data.mastery_need(lv)]
		for k in range(lv + 1, Data.MASTERY_MAX + 1):
			if Data.MASTERY_REWARD.has(k):
				mtxt += "   " + tr("다음 보상 Lv%d: %s") % [k, Data.reward_text(Data.MASTERY_REWARD[k])]
				break
	mtxt += "   " + tr("공격력 +%d%%") % roundi(Data.MASTERY_MIGHT * 100.0 * (lv - 1))
	var bag: Array[String] = []
	for id in Data.CONSUMABLE_IDS:
		bag.append("%s %d" % [tr(Data.CONSUMABLES[id]["name"]), Save.item_count(id)])
	ui.daily_screen(missions, bonus, att, mtxt, tr("가진 소모품: ") + ", ".join(bag), func(i: int):
		var got := Save.daily_claim(i, cls)
		if got != "":
			sfx.chest()
		_open_daily(), _show_title)


# ---------- 시작/종료 ----------
func start(weapon: String) -> void:
	at_main = false
	ui.set_fade(0.0)
	ui.set_hurt(0.0)
	ui.set_low(-1.0, 0.0)
	ui.hide_banner()
	dying_t = 0.0
	cele_t = 0.0
	if next_mode == "" and dbg_mode != "":  # --mode=daily|tower (확인용)
		_set_mode(dbg_mode)
		dbg_mode = ""
	run_mode = next_mode
	next_mode = ""
	if run_mode == "":
		mode_k = {}
	if codex_m.size() != Data.MON_SPRITE.size():
		codex_m.resize(Data.MON_SPRITE.size())
		for t in codex_m.size():
			codex_m[t] = 1 if Meta.has_seen("m", str(t)) else 0
	char_id = dbg_char if dbg_char != "" else Save.sel_char
	spirit_id = dbg_spirit if dbg_spirit != "" else Save.sel_spirit
	var cdef := Data.char_def(char_id)
	if weapon == "":
		weapon = cdef["weapon"]
	_use_class_atlas(char_id)
	var spr: String = cdef["sprite"]
	if catlas != null and catlas.has_anim(spr + "_idle"):
		hatlas = catlas
		hero_base = spr
		hero_tint = Color.WHITE
	elif atlas.has_anim(spr + "_idle"):
		hatlas = atlas
		hero_base = spr
		hero_tint = Color.WHITE
	else:
		hatlas = atlas
		hero_base = "hero"
		hero_tint = cdef["tint"]
	hero_mm.node.texture = hatlas.texture
	hero_glow_mm.node.texture = hatlas.texture
	if spirit_id != "" and Save.spirit_level(spirit_id) == 0 and dbg_spirit == "":
		spirit_id = ""
	spirit.setup(spirit_id, maxi(1, Save.spirit_level(spirit_id)), atlas)
	spirit.set_meet("", atlas)
	spirit_gate_told = false
	skills.reset(char_id)
	cls.reset(char_id)
	actives.reset(char_id)
	relics.reset()
	loot.reset()
	run_bosses = 0
	run_won = false
	bank_p = {}
	run_notes.clear()
	# 상점 소모품: 궁극 두루마리(+1회), 행운의 부적(+25), 마나 물약(주머니에 3개까지)
	run_luck = 0.0
	if not dbg_no_ult and skills.ult != "" and Save.use_consumable("ult_scroll") > 0:
		skills.ult_charges += 1
		run_notes.append(tr("궁극 두루마리 사용: 궁극기 +1회"))
	if not dbg_no_ult and skills.ult != "" and int(mode_k.get("ult", 0)) > 0:
		skills.ult_charges += int(mode_k["ult"])
	if Save.use_consumable("luck_charm") > 0:
		run_luck = 25.0
		run_notes.append(tr("행운의 부적 사용: 행운 +25"))
	# 정령 하루 사용: 무료 Data.SPIRIT_DAILY판, 넘으면 정령의 부름 1개, 없으면 정령 없이
	spirit_tired = ""
	if dbg_tired:
		Save.spirit_day = {"date": Save.today(), "used": Data.SPIRIT_DAILY}
		Save.items.erase("spirit_call")
	if spirit_id != "" and (dbg_spirit == "" or dbg_tired):
		match Save.spirit_use():
			"free":
				run_notes.append(tr("정령과 함께: 오늘 무료 %d회 남음") % Save.spirit_free_left())
			"call":
				run_notes.append(tr("정령의 부름 사용: 정령과 함께 (남은 부름 %d)") % Save.item_count("spirit_call"))
			_:
				spirit_tired = spirit_id
				spirit_id = ""
				spirit.setup("", 1, atlas)
				run_notes.append(tr("정령이 지쳐 쉬고 있다 (오늘 %d회 다 씀). 정령의 부름을 주우면 돌아온다") % Data.SPIRIT_DAILY)
				if dbg_tired:
					loot.drop("call", Vector2(40, 0))
		Save.save_data()
	if actives.res_kind != "":
		actives.potions = Save.use_consumable("potion", Data.POTION_BELT)
	if dbg_relic:
		for rk in Data.relics_for(char_id):
			relics.give(rk)
	if dbg_ult:
		skills.ult_cd = 0.0
		skills.ult_charges = 99
	if dbg_no_ult:
		skills.ult = ""
	time = dbg_time
	kills = 0
	run_gold = 0
	run_elites = 0
	banked_gold = 0
	banked_kills = 0
	banked_elites = 0
	ach_t = 0.0
	run_new_ach.clear()
	Save.stats["runs"] = int(Save.stats["runs"]) + 1
	passives = {}
	Save.use_class(char_id)
	equip = Save.gear.duplicate()
	equip_u = Save.gear_u.duplicate()
	run_uloot.clear()
	banked_uloot = 0
	run_overflow = 0
	run_overflow_g = 0
	run_loot.clear()
	banked_loot = 0
	run_wloot.clear()
	banked_wloot = 0
	wpn = Data.witem(Save.weapon_of(char_id))
	if dbg_witem != "" and not Data.witem(dbg_witem).is_empty():
		wpn = Data.witem(dbg_witem)
	wtech.reset(wpn)
	wtech.uses = 0
	w_shield_t = 0.0
	w_thorn_t = 0.0
	meet_id = ""
	meet_done = false
	luck_hint = false
	meet_roll_t = 3.0 if dbg_meet else Data.SPIRIT_MEET_T
	max_hp = 0.0
	php = 0.0
	_recalc()
	php = max_hp
	revive_left = Save.level("revive")
	ppos = Vector2.ZERO
	spirit.pos = Vector2(-30, -40)
	pface = 1.0
	face_lock = 0.0
	iframes = 0.0
	plevel = 1
	sp_pts = 0
	sp_last = 0
	guard_pick_due = false
	guard_lvl = 0
	guard_t = 0.0
	guard_cd = 0.0
	sp_hint_t = 0.0
	sp_idle = 0.0
	pxp = 0.0
	panim = 0.0
	pflash = 0.0
	hurt_fx = 0.0
	ui.set_hurt(0.0)
	ui.set_low(-1.0, 0.0)
	mag_cd = 4.0
	mag_t = 0.0
	mag_full = false
	magnet = MAG_BASE
	monsters.clear()
	weapons.reset()
	fx.reset()
	fx_under.clear()
	fx_over.clear()
	hero_anim = "idle"
	hero_t = 0.0
	eshots.clear()
	boss.reset()
	gn = 0
	cn = 0
	wave_timer = 60.0
	elite_timer = 60.0
	purge_pending = false
	purging = false
	victory_t = -1.0
	cam_pos = Vector2.ZERO
	weapons.add(weapon)
	boss_done = false
	pslow_t = 0.0
	stage = clampi(dbg_stage if dbg_stage > 0 else Save.sel_stage, 1, Data.STAGES.size())
	if dbg_boss >= 0 and dbg_stage <= 0:
		stage = clampi(dbg_boss + 1, 1, Data.STAGES.size())
	if run_mode != "":
		stage = clampi(mode_stage, 1, Data.STAGES.size())
	# 스테이지 바닥: 전용 타일(assets/floors/stage_N.png, docs/atlas/42)이 있으면 그것, 없으면 공용 바닥에 스테이지 색
	var fpath := "res://assets/floors/stage_%d.png" % int(Data.STAGES[stage - 1]["place"])
	if ResourceLoader.exists(fpath):
		floor_spr.texture = load(fpath)
		floor_spr.modulate = Color.WHITE
	else:
		floor_spr.texture = atlas.floor_texture
		floor_spr.modulate = Data.STAGES[stage - 1]["floor"]
	# 2장부터는 같은 바닥 그림에 장의 색을 입힌다
	if int(Data.STAGES[stage - 1]["chapter"]) >= 2:
		floor_spr.modulate = Data.STAGES[stage - 1]["floor"]
	monsters.set_stage(Data.stage_mod(stage, "spd"), Data.CHAPTER_TINT[int(Data.STAGES[stage - 1]["chapter"])])
	mobai.setup(stage)
	midboss.reset()
	events.reset()
	fun.reset()
	if dbg_goblin:
		events.gob_times = [3.0, 40.0]
	if dbg_altar:
		events.altar_at = 2.0
	if stress > 0:
		for w in Data.WEAPON_IDS:
			for i in 5:
				weapons.add(w)
		time = 600.0
		boss_done = true
	if dbg_evo:
		for w in Data.CLASS_WEAPONS.get(char_id, []):
			for i in 8:
				weapons.add(w)
		for pid in ["might", "area", "crit", "swift", "vitality"]:
			passives[pid] = 1
		for sl in Data.SLOTS:
			var kind: String = Data.SLOT_KIND[sl]
			equip_u[sl] = Data.gear_id("any" if Data.COMMON_KINDS.has(kind) else char_id, kind, 0, 3)
			equip[sl] = 3
		_recalc()
	state = State.PLAYING
	bgm.play(stage_bgm())
	# 출정: 칼을 뽑는 소리 + 쇳소리 울림 + 붐 (누른 버튼의 클릭 소리는 PLAYING이라 나지 않는다)
	sfx.skill("ui_start", "levelup", -2.0, 500)
	loadout_dirty = true
	ui.show_hud(true)
	ui.hide_overlay()
	if dbg_boss >= 0:
		boss.announce(dbg_boss)
		boss_done = true
	else:
		toast("STAGE %d  %s" % [stage, TranslationServer.translate(Data.STAGES[stage - 1]["name"])], Color(1.0, 0.85, 0.5))


func _end_run(victory: bool) -> void:
	if log_on:
		print("END victory=%s t=%ds lv=%d kills=%d gold=%d" % [victory, int(time), plevel, kills, run_gold])
		var gsum := 0
		for sl in Data.SLOTS:
			gsum += int(equip.get(sl, 0))
		print("GAUGE starve=%d%% casts=%d wg=%d gear=%.1f hplow=%d%%" % [roundi(100.0 * actives.starve_t / maxf(1.0, actives.open_t)), actives.casts, int(wpn.get("g", 0)), float(gsum) / Data.SLOTS.size(), roundi(hp_low * 100.0)])
		if bot:
			get_tree().quit()
	state = State.DEAD
	title_notice = ""
	vibrate(300 if not victory else 120)
	if not victory:
		hero_play("die")
	bgm.set_low_hp(false)
	ui.set_hurt(0.0)
	ui.set_low(-1.0, 0.0)
	bgm.play("")
	if victory:
		# 승리하면 열지 못한 상자(보스 상자)를 열고 바닥 동전을 모두 줍는다
		for k in cn:
			_give_equipment(ctier[k])
			run_gold += loot.chest_gold_value(ctier[k])
		cn = 0
		loot.flush_coins()
	# 승리 보너스: 뒤 스테이지일수록 크다 (스테이지 × 30G)
	if victory:
		run_gold += 30 * stage
	run_gold = int(run_gold * mk("gold"))
	if w_gold > 0.0:
		run_gold += int(run_gold * w_gold)
	if luck > 0.0:
		run_gold += int(run_gold * luck * 0.005)
	# 쓰지 않은 물약은 주머니에서 돌려받는다
	if actives.potions > 0:
		Save.add_consumable("potion", actives.potions)
		actives.potions = 0
	if victory and run_mode == "" and not Save.first_clear.has(stage):
		Save.first_clear.append(stage)
		run_notes.append(tr("첫 클리어 보상: %s") % Save.grant(Data.first_clear_reward(stage), char_id))
	if victory:
		Save.stats["victories"] = int(Save.stats["victories"]) + 1
	else:
		Save.stats["deaths"] = int(Save.stats["deaths"]) + 1
	if not Save.readonly:
		var pm := Save.play_mark(char_id, victory or time >= Rewards.PLAY_MIN_TIME)
		if pm != "":
			run_notes.append(pm)
	# 별, 오늘의 던전, 탑, 도감 보상 (meta.gd)
	var star_mask := -1
	if victory:
		match run_mode:
			"":
				star_mask = Meta.star_bits(true, php / maxf(1.0, max_hp), time, float(Data.STAGES[stage - 1]["boss_t"]))
				var ns := Meta.add_stars(stage, star_mask)
				if ns > 0:
					run_notes.append(tr("새 별 %d개 획득") % ns)
				for s in Meta.star_claims(char_id):
					run_notes.append(s)
			"daily":
				var dr := Meta.dd_clear(stage, char_id)
				if dr != "":
					run_notes.append(tr("오늘의 던전 보상: %s") % dr)
			"tower":
				var tw := Meta.tower_clear(mode_floor, char_id)
				if tw != "":
					run_notes.append(tr("탑 %d층 돌파 보상: %s") % [mode_floor, tw])
	for s in Meta.codex_claims(char_id):
		run_notes.append(s)
	Ach.check(_ach_ctx())
	Save.reroll_gshop(luck)
	_bank_run()
	if victory:
		sfx.level_up()
	elif dying_t <= 0.0:
		sfx.dead()  # 죽음 연출(_start_dying)을 거쳤으면 이미 났다
	ui.hide_boss()
	var extra := _new_ach_text()
	if not run_notes.is_empty():
		extra = "\n".join(run_notes) + ("\n" + extra if extra != "" else "")
	if not run_loot.is_empty():
		extra = (TranslationServer.translate("장비 %d개를 가방에 보관했습니다") % run_loot.size()) + ("\n" + extra if extra != "" else "")
	if not run_wloot.is_empty():
		var names: Array[String] = []
		for wid in run_wloot:
			var w := Data.witem(wid)
			names.append("[%s] %s" % [tr(Data.WGRADE_NAMES[int(w["g"]) - 1]), Data.wname(w)])
		extra = tr("무기 획득: %s") % ", ".join(names) + ("\n" + extra if extra != "" else "")
	if not run_uloot.is_empty():
		var un: Array[String] = []
		for uid in run_uloot:
			un.append(Data.uname(uid))
		extra = tr("장비 획득: %s") % ", ".join(un) + ("\n" + extra if extra != "" else "")
	if run_overflow > 0:
		extra = tr("가방이 가득 차 %d개를 팔았다 (+%dG)") % [run_overflow, run_overflow_g] + ("\n" + extra if extra != "" else "")
	if victory and run_mode == "" and stage < Data.STAGES.size():
		extra = tr("다음 스테이지가 열렸다: %s") % tr(Data.STAGES[stage]["name"]) + ("\n" + extra if extra != "" else "")
	var stg: Dictionary = Data.STAGES[stage - 1]
	var need := kill_goal()
	var prog := tr("보스 %s 처치!") % tr(Data.BOSS_NAMES[int(stg["boss"])]) if victory else (tr("보스 %s에게 쓰러짐") % tr(Data.BOSS_NAMES[int(stg["boss"])]) if boss_done else tr("목표 처치 %d / %d") % [mini(kills, need), need])
	var head := "STAGE %d" % stage
	if run_mode == "daily":
		head = tr("오늘의 던전")
	elif run_mode == "tower":
		head = tr("끝없는 탑 %d층") % mode_floor
	var summary := "%s  %s\n%s\n%s" % [head, tr(stg["name"]), prog, tr("처치 %d   레벨 %d   골드 %dG") % [kills, plevel, run_gold]]
	var cleared := stage
	var mode := run_mode
	var result := func():
		if victory:
			var fast_t := float(stg["boss_t"])
			ui.stage_clear({
				"stage": stage, "name": stg["name"], "mask": star_mask, "head": head if mode != "" else "", "time": time, "kills": kills, "level": plevel, "gold": run_gold,
				"star_notes": [tr("보스 처치"), tr("체력 절반 이상"), tr("%d분 안에 클리어") % int(fast_t / 60.0)],
				"extra": prog + ("\n" + extra if extra != "" else ""),
				"has_next": mode == "tower" or (mode == "" and stage < Data.STAGES.size()),
				"next_text": tr("다음 층 ▶") if mode == "tower" else "",
			}, func():
				if mode == "tower":
					_start_tower()
					return
				if dbg_stage > 0:
					dbg_stage = cleared + 1
				_confirm_stage(cleared), _show_title)
		else:
			ui.game_over(victory, time, kills, plevel, run_gold, _show_title, extra, summary)
	# 보상 카드: 뒤집힌 3장 중에서 고른다(승리 1장, 별 3개 2장, 오래 버틴 패배 1장)
	var picks := Meta.card_picks(victory, Meta.bit_count(maxi(star_mask, 0)), time)
	if picks <= 0:
		result.call()
		return
	var cards := Meta.roll_cards(stage, victory, luck)
	var view: Array = []
	for c in cards:
		var r: Dictionary = c["r"]
		view.append({"grade": tr(Meta.CARD_GRADES[int(c["grade"])]), "color": Meta.CARD_COLORS[int(c["grade"])], "text": Data.reward_text(r),
			"icon": _card_icon(r)})
	ui.reward_cards(view, picks, func(i: int) -> String:
		var got := Save.grant(cards[i]["r"], char_id)
		Save.save_data()
		if int(cards[i]["grade"]) >= 2:
			sfx.level_up()
		else:
			sfx.chest()
		return got, result, autopick)


func _card_icon(r: Dictionary) -> String:
	if r.has("weapon"):
		return "icon_slash"
	if r.has("item"):
		var ic := {"potion": "icon_mana_potion_0", "luck_charm": "icon_luck_charm_0", "ult_scroll": "icon_ult_scroll_0"}
		return ic.get(r["item"], "icon_chest")
	return "icon_gold"


## 다음 판의 종류를 정한다: "daily" 오늘의 던전, "tower" 끝없는 탑 다음 층
func _set_mode(m: String) -> void:
	next_mode = m
	if m == "daily":
		var dd := Meta.dd_today()
		mode_stage = int(dd["stage"])
		mode_floor = 0
		mode_k = Meta.mode_k(dd["rules"])
	elif m == "tower":
		mode_floor = Meta.tower_floor()
		mode_stage = Meta.tower_stage(mode_floor)
		mode_k = Meta.tower_k(mode_floor)


func _start_daily() -> void:
	_set_mode("daily")
	start("")


func _start_tower() -> void:
	_set_mode("tower")
	start("")


## 도전 화면: 오늘의 던전 + 끝없는 탑
func _open_challenge() -> void:
	state = State.TITLE
	at_main = false
	bgm.play("title")
	var dd := Meta.dd_today()
	var ds: Dictionary = Data.STAGES[int(dd["stage"]) - 1]
	var rules: Array = []
	for id in dd["rules"]:
		rules.append({"name": tr(Meta.DD_RULES[id]["name"]), "desc": tr(Meta.DD_RULES[id]["desc"])})
	var fl := Meta.tower_floor()
	var tk := Meta.tower_k(fl)
	var ts: Dictionary = Data.STAGES[Meta.tower_stage(fl) - 1]
	ui.challenge_screen({
		"dd": {"open": Meta.dd_open(), "lock": tr("1스테이지를 깨면 열린다"), "stage": "STAGE %d  %s" % [int(dd["stage"]), tr(ds["name"])],
			"rules": rules, "reward": Data.reward_text(Meta.dd_reward(int(dd["stage"]))), "done": Meta.dd_done()},
		"tower": {"open": Meta.tower_open(), "lock": tr("3스테이지를 깨면 열린다"), "floor": fl, "best": Meta.tower_best(),
			"stage": tr(ts["name"]), "info": tr("몬스터 체력 ×%.2f, 공격력 ×%.2f, 처치 목표 절반") % [float(tk["hp"]), float(tk["dmg"])],
			"reward": Data.reward_text(Meta.tower_reward(fl))},
	}, {"dd": _start_daily, "tower": _start_tower, "back": _show_title})


## 도감: 몬스터, 무기, 세트 장비, 유물. 무기·유물은 지금 직업 것을 보여 준다(개수는 전체)
var codex_tab := 0
func _open_codex(tab: int = -1, sel: String = "") -> void:
	state = State.TITLE
	at_main = false
	bgm.play("title")
	if tab >= 0:
		codex_tab = tab
	var note := Meta.codex_claims(Save.sel_char)
	if not note.is_empty():
		Save.save_data()
	var kind: String = Meta.CODEX_KINDS[codex_tab]
	var cells: Array = []
	var sel_text := ""
	for id in Meta.codex_all(kind, Save.sel_char if kind == "w" or kind == "r" else ""):
		var known := Meta.has_seen(kind, id)
		var icon := "icon_chest"
		var col := Color.WHITE
		var nm := ""
		var desc := ""
		var bcol := Color(0.6, 0.5, 0.35)
		match kind:
			"m":
				var t := int(id)
				icon = Data.MON_SPRITE[t] + "_idle_0"
				col = Data.MON_TINT[t]
				if t >= Data.BOSS_FIRST and t < Data.BOSS_FIRST + STAGE_ICONS.size() and atlas.has_frame(STAGE_ICONS[t - Data.BOSS_FIRST]):
					icon = STAGE_ICONS[t - Data.BOSS_FIRST]
					col = Color.WHITE
					bcol = Color(1.0, 0.45, 0.35)
				elif Data.is_mid(t):
					bcol = Color(0.8, 0.45, 1.0)
					desc = tr(Data.MIDBOSSES[t - Data.MID_FIRST]["desc"])
				nm = tr(Data.mon_name(t))
			"w":
				var w := Data.witem(id)
				var wi := _witem_icon(w)
				icon = wi[0]
				col = wi[1]
				bcol = Data.WGRADE_COLORS[int(w["g"]) - 1]
				nm = "[%s] %s" % [tr(Data.WGRADE_NAMES[int(w["g"]) - 1]), Data.wname(w)]
			"u":
				icon = ui.gicon(id)
				col = ui.gicon_color(id)
				bcol = Data.UNIQUE_COLOR
				nm = Data.uname(id)
				desc = tr(Data.GEAR_SETS[Data.unique(id)["set"]]["name"])
			"r":
				var rd: Dictionary = Data.RELICS[id]
				icon = "relic_" + id if atlas.has_frame("relic_" + id) else "icon_chest"
				col = Color.WHITE if atlas.has_frame("relic_" + id) else rd["color"]
				bcol = rd["color"]
				nm = tr(rd["name"])
				desc = tr(rd["desc"])
		if not atlas.has_frame(icon):
			icon = "icon_chest"
		cells.append({"key": id, "icon": icon, "icon_color": col if known else Color(0.02, 0.02, 0.03, 0.85), "bcol": bcol if known else Color(0.3, 0.28, 0.26)})
		if id == sel:
			sel_text = (nm + ("\n" + desc if desc != "" else "")) if known else tr("??? 아직 만나지 못했다")
	var tabs: Array = []
	for i in Meta.CODEX_KINDS.size():
		tabs.append("%s %d/%d" % [tr(Meta.CODEX_NAMES[i]), Meta.codex_count(Meta.CODEX_KINDS[i]), Meta.codex_total(Meta.CODEX_KINDS[i])])
	var tier := Meta.codex_tier()
	var bonus := tr("도감 보너스: 공격력 +%d%%, 체력 +%d%%") % [roundi(Meta.CODEX_MIGHT * 100.0 * tier), roundi(Meta.CODEX_HP * 100.0 * tier)]
	if tier < Meta.CODEX_TIERS:
		bonus += "   " + tr("다음 %d%% 보상: %s") % [(tier + 1) * 10, Data.reward_text(Meta.codex_reward(tier + 1))]
	ui.codex_screen({"tabs": tabs, "tab": codex_tab, "cells": cells, "sel": sel, "sel_text": sel_text,
		"count": Meta.codex_count(), "total": Meta.codex_total(), "bonus": bonus, "msg": "\n".join(note),
		"class_only": kind == "w" or kind == "r"},
		{"tab": func(i: int): _open_codex(i), "pick": func(k: String): _open_codex(-1, k), "back": _show_title})


# ---------- 저장, 업적 (모두 오프라인) ----------
## 진행 중인 런의 골드/처치/통계를 저장소에 반영하고 디스크에 쓴다.
## 앱이 백그라운드로 가거나 종료될 때, 런이 끝날 때 호출한다. 이미 반영한 양은 다시 더하지 않는다.
func _bank_run() -> void:
	if state != State.TITLE:
		var st := Save.stats
		var dg := run_gold - banked_gold
		Save.gold += dg
		st["gold_total"] = int(st["gold_total"]) + dg
		banked_gold = run_gold
		st["kills_total"] = int(st["kills_total"]) + (kills - banked_kills)
		banked_kills = kills
		st["elites_total"] = int(st["elites_total"]) + (run_elites - banked_elites)
		banked_elites = run_elites
		_bank_progress()
		st["best_time"] = maxi(int(st["best_time"]), int(time))
		st["best_kills"] = maxi(int(st["best_kills"]), kills)
		st["best_level"] = maxi(int(st["best_level"]), plevel)
		# 가방이 가득 차면 남는 것은 그 자리에서 판다(판매가)
		for i in range(banked_loot, run_loot.size()):
			_bank_item("u", run_loot[i])
		banked_loot = run_loot.size()
		for i in range(banked_wloot, run_wloot.size()):
			_bank_item("w", run_wloot[i])
		banked_wloot = run_wloot.size()
		for i in range(banked_uloot, run_uloot.size()):
			_bank_item("u", run_uloot[i])
		banked_uloot = run_uloot.size()
		# 판 중에 더 좋은 무기로 바꿔 꼈으면 저장에도 낀다
		var wid: String = wpn.get("id", "")
		if wid != "" and wid != Save.weapon_of(char_id) and Save.wcount(wid) > 0:
			Save.equip_weapon(wid)
	Save.save_data()


func _on_node_added(n: Node) -> void:
	if n is BaseButton:
		var b := n as BaseButton
		b.pressed.connect(_ui_press.bind(b))
		b.gui_input.connect(_ui_disabled_press.bind(b))


func _ui_press(b: BaseButton) -> void:
	if state == State.PLAYING or sfx == null:
		return
	var txt := (b as Button).text if b is Button else ""
	if txt == tr("돌아가기") or txt == tr("닫기"):
		sfx.skill("ui_back", "xp", -6.0, 30)
	elif b.toggle_mode:
		sfx.skill("ui_tab", "xp", -6.0, 30)
	elif b.has_meta("ui_snd"):
		# 중요한 결정(출정 →, 융합하기, 합성 등): 짧고 단단한 칼 부딪힘
		sfx.skill(String(b.get_meta("ui_snd")), "chest", -4.0, 80)
	else:
		sfx.skill("ui_click", "xp", -6.0, 30)


## 회색(누를 수 없는) 버튼을 누르면 "안 됨" 소리
func _ui_disabled_press(ev: InputEvent, b: BaseButton) -> void:
	if not b.disabled or state == State.PLAYING or sfx == null:
		return
	if (ev is InputEventMouseButton and ev.pressed) or (ev is InputEventScreenTouch and ev.pressed):
		sfx.skill("ui_deny", "hurt", -10.0, 120)


## 판에서 얻은 무기·장비를 가방에 넣는다. 자리가 없으면 판매가로 팔고 골드를 더한다
func _bank_item(kind: String, id: String) -> void:
	if Save.bag_room(Save.item_owner(kind, id), kind, id):
		if kind == "w":
			Save.add_weapon(id)
		else:
			Save.add_unique(id)
		return
	var v := Save.sell_value(kind, id)
	Save.gold += v
	run_overflow += 1
	run_overflow_g += v


func _bag_full_msg(cls: String) -> String:
	return tr("가방이 가득 찼다 (%d/%d칸). 팔거나 합성해서 비우자") % [Save.bag_load(cls), Save.bag_cap(cls)]


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if state == State.PLAYING:
			_pause()
		elif state == State.PAUSED:
			_resume()
		elif state == State.TITLE:
			if at_main:
				_bank_run()
				get_tree().quit()
			else:
				_show_title()
		return
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if ui != null:
			_bank_run()


func _ach_ctx() -> Dictionary:
	return {
		"run_kills": kills, "pend_kills": kills - banked_kills, "pend_elites": run_elites - banked_elites,
		"pend_gold": run_gold - banked_gold, "run_time": time, "run_level": plevel,
	}


func _on_ach_unlock(id: String) -> void:
	for a in Data.ACHIEVEMENTS:
		if a["id"] == id:
			run_new_ach.append(tr(a["name"]))
			toast(TranslationServer.translate("업적 달성: %s") % a["name"], Color(1.0, 0.86, 0.3))
			sfx.chest()
			return


func _on_ach_tier(nm: String, reward: String) -> void:
	run_new_ach.append(nm)
	toast(TranslationServer.translate("업적 달성: %s") % nm + "  (" + reward + ")", Color(1.0, 0.86, 0.3))
	sfx.chest()


func _new_ach_text() -> String:
	if run_new_ach.is_empty():
		return ""
	return "새 업적: " + ", ".join(run_new_ach)


var ach_tab := 0


func _open_achievements(tab: int = -1) -> void:
	at_main = false
	bgm.play("title")  # 메뉴는 메인 곡을 끊지 않고 이어서 (상점만 상점 곡)
	if tab >= 0:
		ach_tab = tab
	var rows: Array = []
	if ach_tab < Rewards.ACH_TAB_NAMES.size():
		for gr in Rewards.ACH_GROUPS:
			if int(gr["tab"]) != ach_tab:
				continue
			var t := Rewards.tier_done(gr)
			var goal := Rewards.tier_goal(gr, t)
			var v := Rewards.value(gr["kind"])
			var prev := Rewards.tier_goal(gr, t - 1) if t > 0 else 0
			rows.append({"name": Rewards.tier_name(gr, t) if goal >= 0 else Rewards.tier_name(gr, t - 1),
				"desc": Rewards.tier_desc(gr, t) if goal >= 0 else tr("모든 단계 달성"),
				"v": v, "goal": goal, "prev": prev, "tiers": t, "max": goal < 0,
				"reward": Rewards.text(Rewards.tier_reward(t)) if goal >= 0 else ""})
	else:
		for a in Data.ACHIEVEMENTS:
			var done := Save.ach.has(a["id"])
			var row := {"name": tr(a["name"]), "desc": tr(a["desc"]), "special": true, "done": done, "v": 0, "goal": 0}
			if done:
				row["date"] = Time.get_datetime_string_from_unix_time(int(Save.ach[a["id"]]), true).substr(0, 10)
			elif a.has("kind"):
				row["v"] = mini(Ach.value(a, {}), int(a["goal"]))
				row["goal"] = int(a["goal"])
			rows.append(row)
	var st := Save.stats
	var summary := tr("달성 %d개   누적 처치 %d   클리어 %d회   최고 연속 출석 %d일") % [
		Ach.unlocked_count(), int(st["kills_total"]), int(st["victories"]), int(Save.attend.get("best", 0))]
	var tabs: Array = []
	for n in Rewards.ACH_TAB_NAMES:
		tabs.append(tr(n))
	tabs.append(tr("특별"))
	ui.achievements(tabs, ach_tab, rows, summary, func(i: int): _open_achievements(i), _show_title)


# ---------- 능력치 ----------
## 직업마다 공격 속도 최대 배율(기본 1.0 대비). 엘프가 가장 빠르고 성전사가 가장 느리다
const ASPD_CAP := {"warrior": 1.6, "mage": 1.5, "elf": 1.7, "paladin": 1.4, "necromancer": 1.45}


## 직업 시스템 배율을 적용한다 (분노: 공격력·공격 속도, 엘프 달리기: 이동속도)
func _apply_cls_mods() -> void:
	if cls == null:
		return
	might = base_might * cls.might_mult()
	cdr = base_cdr * cls.cdr_mult() * (actives.cdr_mult() if actives != null else 1.0)
	# 직업마다 공격 속도 한도(2026-12-18 "아이템만 있으면 너무 쉽다"): 무기 쿨타임 배율이 1/한도 아래로 내려가지 않는다
	cdr = maxf(cdr, 1.0 / float(ASPD_CAP.get(char_id, 1.6)))
	haste = base_haste * cls.speed_mult() * (actives.speed_mult() if actives != null else 1.0)


## 장착한 장비로 주인공 모습을 정한다: 갑옷(없으면 투구) 색을 몸에 섞고, 무기 변종·높은 등급이면 그 색 테두리
func _hero_look() -> void:
	var lk := _look(equip, equip_u, wpn)
	hero_gear_tint = lk[0]
	hero_glow = lk[1]


## [몸 색, 테두리 색] (메인 화면 미리보기도 같은 규칙)
static func _look(eq: Dictionary, eq_u: Dictionary, w: Dictionary) -> Array:
	var body := Color.WHITE
	for sl in ["armor", "helm"]:
		var c := Color.WHITE
		if eq_u.has(sl):
			var gid := str(eq_u[sl])
			c = Data.ucolor(gid)
			if gid.begins_with("g_") and str(Data.unique(gid).get("affix", "")) == "":
				c = Data.TIER_COLORS[clampi(Data.utier(gid), 1, Data.MAX_TIER) - 1] if Data.utier(gid) >= 2 else Color.WHITE
		elif int(eq.get(sl, 0)) >= 2:
			c = Data.TIER_COLORS[int(eq[sl]) - 1]
		if c != Color.WHITE:
			body = Color.WHITE.lerp(c, 0.35)
			break
	var glow := Color(0, 0, 0, 0)
	if w.has("var") or int(w.get("g", 1)) >= 4:
		glow = Data.wcolor(w)
		if body == Color.WHITE:
			body = Color.WHITE.lerp(glow, 0.15)
	return [body, glow]


func _recalc() -> void:
	_hero_look()
	var pm := int(passives.get("might", 0))
	var ph := int(passives.get("haste", 0))
	var pv := int(passives.get("vitality", 0))
	var pg := int(passives.get("magnet", 0))
	var ps := int(passives.get("swift", 0))
	var pa := int(passives.get("area", 0))
	var pc := int(passives.get("crit", 0))
	var pt_ := int(passives.get("time", 0))
	var gs := Data.gear_stats(equip, equip_u, char_id)
	var e_area: float = gs["area"]
	var e_crit: float = gs["crit"]
	var e_hp: float = gs["hp"]
	var e_might: float = gs["might"]
	var e_cdr: float = gs["cdr"]
	var e_speed: float = gs["speed"]
	var e_magnet: float = gs["magnet"]
	might = (1.0 + 0.12 * pm + e_might) * (1.0 + 0.05 * Save.level("might"))
	haste = (1.0 + 0.08 * ph + e_speed) * (1.0 + 0.03 * Save.level("speed"))
	cdr = pow(0.92, ps) * e_cdr
	scdr = pow(Data.SCDR_PASSIVE, pt_) * float(gs["scdr"]) * (1.0 - Data.SCDR_SHOP * Save.level("cooldown"))
	area = 1.0 + 0.1 * pa + e_area
	mag_power = 0.35 * pg + e_magnet
	mag_range = 1.0 + 0.1 * Save.level("magnet")
	crit_chance = 0.08 + 0.06 * pc + e_crit
	luck = 12.0 * int(passives.get("luck", 0)) + 5.0 * Save.level("luck") + float(gs["luck"]) + run_luck + dbg_luck
	# 자석이 기본이 아니게 되면서(2026-12-09) 못 줍는 보석이 많아 보석 경험치를 1.5배로 보충
	xp_mult = 1.5 * (1.0 + 0.08 * Save.level("xp"))
	var cd := Data.char_def(char_id)
	# 직업 무기 아이템: 공격력, 공격 속도(무기 쿨다운), 추가 능력치
	var wb := Data.wbuff(wpn)
	# 희귀 장비·세트의 특수 효과도 무기 효과와 같이 쓴다
	var gsp: Dictionary = gs["sp"]
	for k in gsp:
		if k == "shield" and wb.has(k):
			wb[k] = minf(float(wb[k]), float(gsp[k]))
		else:
			wb[k] = float(wb.get(k, 0.0)) + float(gsp[k])
	might *= 1.0 + float(wpn.get("atk", 0)) / 100.0
	cdr /= 1.0 + float(wpn.get("spd", 0)) / 100.0
	crit_chance += float(wb.get("crit", 0.0))
	area += float(wb.get("area", 0.0))
	haste *= 1.0 + float(wb.get("speed", 0.0))
	mag_power += float(wb.get("magnet", 0.0))
	scdr *= 1.0 - float(wb.get("scdr", 0.0))
	wregen = float(wb.get("regen", 0.0))
	var ccrit: Dictionary = Data.CLASS_CRIT.get(char_id, {})
	crit_chance += float(ccrit.get("p", 0.0))
	w_crit_dmg = float(ccrit.get("x", 2.0)) + float(wb.get("crit_dmg", 0.0))
	crit_col = ccrit.get("col", Color(1.0, 0.78, 0.2))
	w_elite = 1.0 + float(wb.get("elite", 0.0))
	w_kb = 1.0 + float(wb.get("kb", 0.0))
	w_execute = float(wb.get("execute", 0.0))
	w_burn = float(wb.get("burn", 0.0))
	w_chain = float(wb.get("chain", 0.0))
	w_stun = float(wb.get("stun", 0.0))
	w_frost = float(wb.get("frost", 0.0))
	w_crit_heal = float(wb.get("crit_heal", 0.0))
	w_rage = float(wb.get("rage", 0.0))
	w_kill_heal = float(wb.get("kill_heal", 0.0))
	w_kill_burst = float(wb.get("kill_burst", 0.0))
	w_kill_scd = float(wb.get("kill_scd", 0.0))
	w_gold = float(wb.get("gold", 0.0))
	w_dodge = float(wb.get("dodge", 0.0))
	w_thorns = float(wb.get("thorns", 0.0))
	w_shield = float(wb.get("shield", 0.0))
	w_pierce = int(wb.get("pierce", 0.0))
	w_no_pierce = float(wb.get("no_pierce", 0.0))
	var wg := clampf((float(wpn.get("g", 1)) - 1.0) / 5.0, 0.0, 1.0)
	var watk := clampf(float(wpn.get("atk", 0)) / 60.0, 0.0, 1.0)
	w_power = (0.25 + 0.5 * wg + 0.25 * watk) * float(Data.WTYPE_WEIGHT.get(String(wpn.get("type", "")), 1.0))
	w_proc = w_execute > 0.0 or w_burn > 0.0 or w_chain > 0.0 or w_stun > 0.0 or w_frost > 0.0
	xp_mult *= 1.0 + float(wb.get("xp", 0.0))
	# 능력치 6개: 직업 기본치 + 판 중 레벨 + 숙련 레벨 + 장비. 효과는 기본치보다 늘어난 만큼 (Data.stat_effects)
	# 숙련도의 공격력 +1%/레벨은 주 능력치 +1/레벨로 바뀌었다(같은 크기).
	stats_now = Data.class_stats(char_id, plevel, Save.mastery_level(char_id), gs["core"])
	var se := Data.stat_effects(stats_now, char_id)
	stats_now["luck"] = float(stats_now["luck"]) + float(gs["luck"]) + float(wb.get("luck", 0.0))
	luck += float(wb.get("luck", 0.0)) + float(se["luck"])
	crit_chance += luck * 0.0005
	actives.res_gain = (1.0 + float(wb.get("res_gain", 0.0))) * (1.0 + float(se["res_gain"])) * (1.0 + 0.1 * Save.level("res"))
	actives.set_max(float(wb.get("res_max", 0.0)))
	might *= float(se["might"])
	haste *= 1.0 + float(se["speed"])
	crit_chance += float(se["crit"])
	cdr *= float(se["cdr"])
	scdr *= float(se["scdr"])
	area += float(se["area"])
	wregen += float(se["regen"])
	res_mult = float(se["res_taken"])
	might *= 1.0 + float(cd["might"])
	haste *= (1.0 + float(cd["speed"])) * (1.0 + spirit.speed_bonus())
	area += float(cd["area"])
	cdr *= float(cd["cdr"])
	crit_chance += float(cd["crit"])
	mag_range *= 1.0 + float(cd["magnet"])
	dmg_taken = float(cd["taken"]) * spirit.damage_taken_mult()
	var new_max := Cfg.PLAYER_MAX_HP + 10.0 * Save.level("hp") + 25.0 * pv + e_hp + float(cd["hp"]) + float(wb.get("hp", 0.0)) + float(se["hp"])
	if fun != null:  # 운명의 갈림길(판 끝까지)
		might *= fun.f_might
		haste *= fun.f_speed
		crit_chance += fun.f_crit
		dmg_taken *= fun.f_taken
		xp_mult *= fun.f_xp
		luck += fun.f_luck
		new_max *= fun.f_hp
	# 도감 완성도 보너스(영구), 판 종류 규칙
	might *= Meta.codex_might() * mk("might")
	new_max *= Meta.codex_hp()
	dmg_taken *= mk("taken")
	xp_mult *= mk("xp")
	if new_max > max_hp:
		php += new_max - max_hp
	max_hp = new_max
	php = minf(php, max_hp)
	base_might = might
	base_cdr = cdr
	base_haste = haste
	_apply_cls_mods()


# ---------- 입력 ----------
const SKILL_KEYS: Array[Key] = [KEY_Q, KEY_E, KEY_R]
const SKILL_KEYS_ALT: Array[Key] = [KEY_1, KEY_2, KEY_3]


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_ESCAPE or event.keycode == KEY_P):
		if state == State.PLAYING:
			_pause()
			return
		elif state == State.PAUSED:
			_resume()
			return
	if event is InputEventKey and event.pressed and not event.echo:
		if state == State.TITLE or state == State.LEVELUP:
			var i: int = event.keycode - KEY_1
			if i >= 0 and i < 9:
				ui.pick(i)
		elif state == State.DEAD and (event.keycode == KEY_ENTER or event.keycode == KEY_SPACE):
			ui.pick(0)
	# 기술 키: Q, E, R (또는 1, 2, 3), 궁극기: Space (또는 F)
	if state == State.PLAYING and event is InputEventKey and event.pressed and not event.echo:
		var kc: Key = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
		if kc == KEY_SPACE or kc == KEY_F:
			skills.try_cast()
			return
		if kc == KEY_G:
			cast_guard()
			return
		var sk: int = SKILL_KEYS.find(kc)
		if sk < 0:
			sk = SKILL_KEYS_ALT.find(kc)
		if sk >= 0:
			actives.try_cast(sk)
			return
	# 방향 기술: 버튼을 누른 채 끌면 방향과 범위가 보이고 놓으면 쓴다(첫 손가락 = 마우스, 다른 손가락 = 터치)
	if state == State.PLAYING and aim_k >= 0:
		if aim_finger < 0 and event is InputEventMouseMotion:
			aim_vec = event.position - aim_center
			return
		if aim_finger >= 0 and event is InputEventScreenDrag and event.index == aim_finger:
			aim_vec = event.position - aim_center
			return
		if (aim_finger < 0 and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed) \
				or (aim_finger >= 0 and event is InputEventScreenTouch and not event.pressed and event.index == aim_finger):
			_aim_release()
			return
	if state == State.PLAYING and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var ak := ui.skill_hit(event.position)
		if ak >= 0 and _aim_start(ak, -1):
			return
	# 첫 번째 손가락은 마우스로 에뮬레이션된다(조이스틱, 버튼). 이동 중 다른 손가락으로 누른 기술 버튼은 여기서 받는다.
	if state == State.PLAYING and event is InputEventScreenTouch and event.pressed and event.index > 0:
		if ui.ult_hit(event.position):
			skills.try_cast()
			return
		if ui.special_hit(event.position):
			cls.cast_special()
			return
		if ui.guard_hit(event.position):
			cast_guard()
			return
		var sk := ui.skill_hit(event.position)
		if sk >= 0:
			if not _aim_start(sk, event.index):
				actives.try_cast(sk)
			return
	if state == State.PLAYING:
		# 터치는 마우스로 에뮬레이션되므로 마우스 이벤트만 처리한다
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and ui.hud_blocks(event.position):
			pass
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			joy_active = event.pressed
			joy_base = event.position
			joy_vec = Vector2.ZERO
		elif event is InputEventMouseMotion and joy_active:
			joy_vec = ((event.position - joy_base) / 55.0).limit_length(1.0)
	if state != State.PLAYING and joy_active:
		joy_active = false
		joy_vec = Vector2.ZERO


## 방향 지정 중인 기술 칸(-1 = 아님), 손가락(-1 = 마우스/첫 손가락), 버튼 가운데, 끈 벡터(화면 픽셀)
var aim_k := -1
var aim_finger := -1
var aim_center := Vector2.ZERO
var aim_vec := Vector2.ZERO
var aim_done_ms := -10000
## 이만큼 끌어야 방향으로 친다(덜 끌면 자동 조준)
const AIM_DEAD := 22.0


func _aim_start(k: int, finger: int) -> bool:
	if actives.aim_shape(k).is_empty() or not actives.is_ready(k):
		return false
	aim_k = k
	aim_finger = finger
	aim_center = ui.skill_center(k)
	aim_vec = Vector2.ZERO
	return true


func _aim_release() -> void:
	var k := aim_k
	var dir := aim_vec.normalized() if aim_vec.length() >= AIM_DEAD else Vector2.ZERO
	var pt := Vector2.INF
	if _aim_mode(k) == "point":
		pt = aim_point(k)
	aim_k = -1
	aim_done_ms = Time.get_ticks_msec()
	actives.try_cast(k, true, dir, pt)


## 조준 모양: "" = 띠(기본), "wall" = 직선 벽, "ring" = 둘레 원, "point" = 고른 자리
func _aim_mode(k: int) -> String:
	var sh: Array = actives.aim_shape(k)
	return String(sh[2]) if sh.size() > 2 else ""


## 이만큼(화면 픽셀) 끌면 사거리 끝
const AIM_DRAG := 120.0


## "point" 기술의 지금 자리: 끈 방향·거리(AIM_DRAG에서 사거리 끝), 덜 끌면 적이 가장 많은 곳
func aim_point(k: int) -> Vector2:
	var sh: Array = actives.aim_shape(k)
	var rng: float = float(sh[0]) * area
	if aim_vec.length() < AIM_DEAD:
		var c := actives.auto_point(k)
		return ppos + (c - ppos).limit_length(rng)
	return ppos + aim_vec.normalized() * rng * clampf(aim_vec.length() / AIM_DRAG, 0.15, 1.0)


## 지금 조준 방향(끌지 않았으면 자동 조준: 가까운 적 쪽)
func aim_now() -> Vector2:
	if aim_vec.length() >= AIM_DEAD:
		return aim_vec.normalized()
	return actives._aim(460.0)


## 방향 지정 표시: 주인공에서 나가는 사각형(폭·길이) + 화살촉 + 사거리 원
func _draw_aim(rr: Skills.RingNode) -> void:
	if aim_k < 0 or state != State.PLAYING:
		skills.aim_node.hide_aim()
		return
	var sh: Array = actives.aim_shape(aim_k)
	if sh.is_empty():
		aim_k = -1
		skills.aim_node.hide_aim()
		return
	var dir := aim_now()
	var ln: float = float(sh[0]) * area * Actives.SKILL_SCALE
	var w: float = float(sh[1]) * area * Actives.SKILL_SCALE * 0.5
	var col: Color = actives.defs[aim_k].get("color", Color(1.0, 0.85, 0.4))
	var a := ppos
	var mode := _aim_mode(aim_k)
	if mode != "":
		skills.aim_node.hide_aim()
		_draw_aim_shape(rr, mode, sh, dir, col)
		return
	if Skills.AimNode.ok():
		# 정식 가이드 그림(docs/atlas/63)
		skills.aim_node.show_aim(a, dir, ln, w, col.lerp(Color.WHITE, 0.35))
		return
	var side := Vector2(-dir.y, dir.x) * w
	var b := a + dir * ln
	var c1 := Color(col, 0.9)
	rr.seg(a + side, b + side, c1, 3.0)
	rr.seg(a - side, b - side, c1, 3.0)
	rr.seg(b + side, b - side, c1, 3.0)
	rr.seg(a + side, a - side, Color(col, 0.5), 2.0)
	# 안쪽 채움 느낌: 가운데 굵은 반투명 선 + 화살촉
	rr.seg(a, b, Color(col, 0.28), w * 1.6)
	var hd := dir * minf(40.0, ln * 0.2)
	rr.seg(b, b - hd + side * 0.9, Color(1, 1, 1, 0.9), 3.0)
	rr.seg(b, b - hd - side * 0.9, Color(1, 1, 1, 0.9), 3.0)
	rr.circle(a, ln, Color(col, 0.25), 2.0)


## 띠가 아닌 조준 표시(2026-12-18 "화염 장벽은 직선인데 원으로 보인다", "불기둥·천벌은 어디로 나갈지 가이드"):
## 벽 = 주인공 앞 화살표 + 불길이 일렁이는 굵은 직선, 원 = 주인공 둘레 불꽃 고리, 자리 = 사거리 원 + 점선 + 고른 자리 원(조여 드는 고리, 십자)
func _draw_aim_shape(rr: Skills.RingNode, mode: String, sh: Array, dir: Vector2, col: Color) -> void:
	var tt := float(Time.get_ticks_msec()) / 1000.0
	var pulse := 0.5 + 0.5 * sin(tt * TAU * 2.0)
	var hot := col.lerp(Color.WHITE, 0.35)
	match mode:
		"wall":
			var dist: float = float(sh[0]) * area
			var half: float = float(sh[1]) * area * 0.5
			var c := ppos + dir * dist
			var side := Vector2(-dir.y, dir.x)
			# 주인공 → 벽: 화살표
			rr.seg(ppos + dir * 18.0, c - dir * 12.0, Color(hot, 0.7), 4.0)
			rr.seg(c - dir * 12.0, c - dir * 30.0 + side * 12.0, Color(hot, 0.9), 4.0)
			rr.seg(c - dir * 12.0, c - dir * 30.0 - side * 12.0, Color(hot, 0.9), 4.0)
			# 벽: 넓은 반투명 띠 + 밝은 앞뒤 선 + 양 끝 막대
			rr.seg(c - side * half, c + side * half, Color(col, 0.28 + 0.12 * pulse), 26.0)
			rr.seg(c - side * half - dir * 12.0, c + side * half - dir * 12.0, Color(hot, 0.85), 3.0)
			rr.seg(c - side * half + dir * 12.0, c + side * half + dir * 12.0, Color(hot, 0.85), 3.0)
			for e_ in [-1.0, 1.0]:
				rr.seg(c + side * half * e_ - dir * 16.0, c + side * half * e_ + dir * 16.0, Color.WHITE, 4.0)
			# 불길 혀: 벽을 따라 11개가 일렁인다(실제 불꽃 자리)
			for k in 11:
				var q := c + side * (k - 5) * (half / 5.0)
				var hgt := 16.0 + 10.0 * (0.5 + 0.5 * sin(tt * 9.0 + k * 1.7))
				rr.seg(q + Vector2(0, 6), q - Vector2(0, hgt), Color(1.0, 0.6 + 0.3 * pulse, 0.25, 0.85), 5.0)
		"ring":
			var r: float = float(sh[0]) * area
			rr.circle(ppos, r, Color(col, 0.35 + 0.2 * pulse), 18.0)
			rr.circle(ppos, r - 10.0, Color(hot, 0.85), 3.0)
			rr.circle(ppos, r + 10.0, Color(hot, 0.85), 3.0)
			for k in 18:
				var q := ppos + Vector2.from_angle(TAU * k / 18.0 + tt * 0.6) * r
				rr.seg(q + Vector2(0, 6), q - Vector2(0, 14.0 + 8.0 * (0.5 + 0.5 * sin(tt * 9.0 + k))), Color(1.0, 0.65, 0.25, 0.85), 5.0)
		"point":
			var rng: float = float(sh[0]) * area
			var r: float = float(sh[1]) * area * (Actives.SKILL_SCALE if String(actives.defs[aim_k]["id"]) == "judgment" else 1.0)
			var p := aim_point(aim_k)
			rr.circle(ppos, rng, Color(col, 0.3), 2.0)
			# 주인공 → 자리 점선
			var dv := p - ppos
			var dl := dv.length()
			if dl > 30.0:
				var u := dv / dl
				var s := 20.0 + fmod(tt * 60.0, 24.0)
				while s < dl - r * 0.5:
					rr.seg(ppos + u * s, ppos + u * minf(s + 12.0, dl), Color(hot, 0.75), 3.0)
					s += 24.0
			# 고른 자리: 채운 원 + 바깥 고리 + 조여 드는 고리 + 십자
			rr.circle(p, r * 0.5, Color(col, 0.18 + 0.1 * pulse), r)
			rr.circle(p, r, Color(hot, 0.95), 4.0)
			rr.circle(p, r * (1.35 - 0.35 * fmod(tt * 1.2, 1.0)), Color(hot, 0.5 * (1.0 - fmod(tt * 1.2, 1.0))), 3.0)
			rr.seg(p - Vector2(r * 0.3, 0), p + Vector2(r * 0.3, 0), Color.WHITE, 3.0)
			rr.seg(p - Vector2(0, r * 0.3), p + Vector2(0, r * 0.3), Color.WHITE, 3.0)


## 밸런스 측정용 간단한 봇: 몬스터와 탄환에서 멀어지고, 위협이 적으면 보석/상자를 줍는다.
func _bot_input() -> Vector2:
	var v := Vector2.ZERO
	# 가까운 적/탄환에서 벗어난다
	var cnt := monsters.query(ppos.x, ppos.y, 150.0)
	for k in mini(cnt, 120):
		var d := ppos - monsters.pos[monsters.qbuf[k]]
		v += d / maxf(d.length_squared(), 100.0) * 55.0
	for i in eshots.n:
		var d2 := ppos - eshots.pos[i]
		if d2.length_squared() < 220.0 * 220.0:
			v += d2 / maxf(d2.length_squared(), 100.0) * 110.0
	# 보석/상자를 항상 줍는다
	var best := INF
	var tgt := Vector2.ZERO
	for i in gn:
		var dd := (gpos[i] - ppos).length_squared()
		if dd < best:
			best = dd
			tgt = gpos[i]
	for i in cn:
		var dd := (cpos[i] - ppos).length_squared() * 0.3
		if dd < best:
			best = dd
			tgt = cpos[i]
	if best < INF:
		v += (tgt - ppos).normalized() * 0.7
	v += Vector2.from_angle(elapsed * 0.9) * 0.2
	return v.limit_length(1.0)


func _move_input() -> Vector2:
	if walk_dir != Vector2.ZERO:
		return walk_dir
	if bot:
		return _bot_input()
	var v := Vector2(
		(1.0 if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT) else 0.0)
		- (1.0 if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT) else 0.0),
		(1.0 if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN) else 0.0)
		- (1.0 if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP) else 0.0))
	if v != Vector2.ZERO:
		return v.normalized()
	return joy_vec


# ---------- 전투 ----------
## 몬스터 i에게 피해. 치명타, 넉백, 파편, 숫자, 소리를 한 곳에서 처리한다.
func _boss_taken() -> float:
	return boss.taken_mult()


## 몬스터 상태 이상 소리: 새로 걸린 상태마다 1초에 한 번만 (수백 마리가 한꺼번에 얼어도 소리는 하나)
var st_sfx_t := PackedFloat32Array([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
const ST_SFX := ["", "st_stun", "st_freeze", "st_burn", "st_poison", "st_root", "st_slow", "st_root", "st_curse", "st_curse", "hit_knock"]
func _status_sfx() -> void:
	var bits := monsters.st_new
	if bits == 0:
		return
	monsters.st_new = 0
	for k in range(1, ST_SFX.size()):
		if bits & (1 << k) and time - st_sfx_t[k] > 1.0:
			st_sfx_t[k] = time
			sfx.skill(ST_SFX[k], "", -6.0)


func hit(i: int, dmg: float, dx: float, dy: float, kb: float) -> void:
	var m := monsters
	if m.hp[i] <= 0.0:
		return
	var t := m.type[i]
	var boss := Data.is_boss(t)
	var cc: float = crit_chance + actives.crit_full()
	if char_id == "warrior":
		cc += 0.12 * cls.rage / 100.0
	var crit := randf() < cc
	if crit:
		dmg *= w_crit_dmg
		if w_crit_heal > 0.0:
			php = minf(max_hp, php + w_crit_heal)
		match char_id:
			"elf":  # 멀리 있는 적일수록 치명타 피해 +최대 40%
				dmg *= 1.0 + 0.4 * clampf(((m.pos[i] - ppos).length() - 120.0) / 360.0, 0.0, 1.0)
			"paladin":
				php = minf(max_hp, php + max_hp * 0.004)
			"necromancer":
				m.status(i, Monsters.ST_CURSE, 3.0)
	if w_elite > 1.0 and (boss or m.elite[i] == 1):
		dmg *= w_elite
	if w_rage > 0.0 and php < max_hp * 0.5:
		dmg *= 1.0 + w_rage
	dmg *= fun.dmg_k()  # 콤보 단계, 시너지
	if boss:
		# 보스 단계 전환 무적, 수호병·하수인 결계, 불 보호막 (boss.gd taken_mult)
		var bt := _boss_taken()
		if bt <= 0.0:
			m.flash[i] = 0.05
			if randf() < 0.2:
				fx_over.play("fx_hit_ring", m.pos[i] - Vector2(0, 30), 40.0, 1.4, 0.0, 1.0, Color(0.8, 0.7, 1.0))
			return
		dmg *= bt
	dmg *= m.vuln(i) * actives.dmg_mult()
	m.hp[i] -= dmg
	if log_on and not boss and m.elite[i] == 0 and not Data.is_mid(t):
		dmg_log += minf(dmg, maxf(m.hp[i] + dmg, 0.0))
		hit_log += 1.0
		frac_log += minf(dmg / maxf(1.0, Data.MON_HP[t] * hp_mult()), 4.0)
		if m.hp[i] <= 0.0:
			kill_log += 1.0
	actives.on_hit(i, dmg)
	m.flash[i] = 0.09
	var heavy := 0.05 if boss else (0.1 if Data.is_mid(t) else (0.25 if m.elite[i] == 1 else 1.0))
	m.kn[i] += Vector2(dx, dy) * kb * heavy * w_kb
	if w_proc and not _w_lock:
		_weapon_on_hit(i, t, boss, dmg)
	var bone: bool = Data.MON_BONE[t]
	var p := m.pos[i]
	fx.hit_burst(p.x, p.y, dx, dy, crit, BONE_COL if bone else BLOOD)
	var hp2 := p + Vector2(randf() - 0.5, randf() - 0.5) * 10.0 - Vector2(0, 8)
	if crit:
		# 치명타: 직업 색 섬광 + 흰 섬광, 가끔(0.12초에 한 번) 직업 색 고리가 퍼진다
		fx_over.play("fx_hit_crit", hp2, 45.0, 1.5, randf() * TAU, 1.0, crit_col, 0.0, 0.0, 1, 1.0, true)
		fx_over.play("fx_hit_crit", hp2, 45.0, 0.9, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 1, 1.0, true)
		if crit_fx_cd <= 0.0:
			crit_fx_cd = 0.12
			skills.rings.add(hp2, 8.0, 46.0, 0.22, crit_col, 4.0)
	else:
		fx_over.play("fx_hit_spark", hp2, 40.0, 0.9, randf() * TAU)
		if not bone and randf() < 0.3:
			fx_under.play("fx_blood_splat", p, 45.0, 0.7, atan2(dy, dx))
	if Save.settings.get("numbers", true):
		fx.number(p.x, p.y, dmg, crit, crit_col)
	sfx.hit(crit, bone)
	if state == State.PLAYING:
		_hit_buzz(crit, boss or m.elite[i] == 1)
	if crit:
		# 화면 흔들림은 정예·보스에게 들어간 치명타만 (일반 몬스터 치명타는 너무 잦다)
		if boss or m.elite[i] == 1:
			fx.crit_shake()
		fx.add_hitstop(0.04)


func _damage_player(dmg: float) -> void:
	if spirit.absorb():
		iframes = 0.6
		return
	# 무기: 보호막, 회피, 반격
	if w_shield > 0.0 and w_shield_t <= 0.0:
		w_shield_t = w_shield
		iframes = 0.6
		fx_play(true, [["fx_guard", 1.0], ["fx_hit_ring", 1.6, Color(1.0, 0.95, 0.6)]], ppos - Vector2(0, 16), 50.0)
		sfx.play("holy", -6.0)
		return
	if w_dodge > 0.0 and randf() < w_dodge:
		iframes = 0.4
		fx_play(true, [["fx_run_dust", 1.2], ["fx_hit_ring", 1.2, Color(0.7, 1.0, 0.8)]], ppos, 30.0)
		sfx.play("wind", -8.0)
		return
	if w_thorns > 0.0 and w_thorn_t <= 0.0:
		w_thorn_t = 0.5
		skills._aoe(ppos, 90.0 * area, 14.0 * might * w_thorns, 260.0)
		skills.rings.add(ppos, 20.0, 90.0 * area, 0.25, Color(1.0, 0.9, 0.5, 0.8), 3.0)
	dmg = cls.on_damage(dmg)
	if dmg <= 0.0:
		iframes = 0.6
		return
	dmg *= dmg_taken * actives.taken_mult() * relics.taken_mult() * spirit.hit_mult()
	# 직업 기술: 철벽 반격, 마나 방패, 반사, 수호 천사, 불멸의 광전사
	dmg = actives.on_player_hit(dmg)
	if dmg <= 0.0:
		iframes = maxf(iframes, 0.4)
		return
	if php - dmg <= 0.0 and not god and spirit.save_life():
		return
	php -= dmg
	actives.on_hurt(dmg)
	fun.on_hurt()
	# 피해가 클수록(최대 체력 대비) 진동이 길고 세고, 화면 가장자리가 더 붉다. 흔들림은 쓰지 않는다.
	var hr := dmg / maxf(max_hp, 1.0)
	vibrate(int(clampf(25.0 + 900.0 * hr, 25.0, 240.0)), clampf(0.3 + 3.0 * hr, 0.3, 1.0))
	hurt_fx = maxf(hurt_fx, clampf(0.25 + 4.0 * hr, 0.25, 0.95))
	if hr >= 0.12:
		fx.add_hitstop(clampf(0.03 + 0.2 * hr, 0.03, 0.09))
	iframes = 0.55
	pflash = 0.15 + clampf(hr, 0.0, 0.25)
	sfx.hurt()
	hero_play("hurt")
	fx.number(ppos.x, ppos.y - 20.0, dmg, false)
	if php > 0.0:
		return
	if god:
		php = 1.0
	elif revive_left > 0:
		revive_left -= 1
		Ach.unlock("revive")
		php = max_hp * 0.5
		iframes = 2.5
		var cnt := monsters.query(ppos.x, ppos.y, 380.0)
		for k in cnt:
			var i := monsters.qbuf[k]
			if not Data.is_boss(monsters.type[i]):
				monsters.hp[i] = 0.0
		eshots.clear()
		toast("불사의 서약 발동! 부활", Color(1.0, 0.86, 0.3))
		sfx.level_up()
	else:
		_start_dying()


## 주인공이 쓰러지면 바로 게임 오버가 아니라: 쓰러지는 동작 + 세상이 느려지고 화면이 서서히 어두워진 뒤 게임 오버 화면
func _start_dying() -> void:
	if state != State.PLAYING:
		return
	state = State.DYING
	dying_t = 0.0
	php = 0.0
	hero_play("die")
	vibrate(300)
	sfx.dead()
	bgm.set_low_hp(false)
	if not bgm.jingle("gameover"):
		bgm.play("")
	fx.add_hitstop(0.2)
	eshots.clear()
	ui.hide_boss()


func _update_dying(delta: float) -> void:
	dying_t += delta
	var k := clampf(dying_t / DYING_SEC, 0.0, 1.0)
	# 세상은 점점 느려지며 몬스터가 쓰러진 자리로 모여든다
	var dt := minf(delta, 1.0 / 20.0) * lerpf(0.4, 0.05, k)
	monsters.move(dt, ppos, view_radius())
	monsters.rebuild_grid()
	fx.update(dt, delta)
	ui.set_fade(0.88 * k * k * (3.0 - 2.0 * k))
	if dying_t >= DYING_SEC:
		_end_run(false)


## 스테이지 클리어 세리머니: 느린 화면 + 금빛 번쩍 + 폭죽 + "STAGE CLEAR" 글자 (CELE_SEC초 뒤 클리어 화면)
func _start_celebration(p: Vector2) -> void:
	cele_t = CELE_SEC
	cele_fx_t = 0.4
	slowmo_t = 0.9
	iframes = CELE_SEC + 2.0
	eshots.clear()
	boss.zones.clear()
	ui.lvl_flash.color = Color(1.0, 0.9, 0.55, 0.75)
	ui.lvl_flash.create_tween().tween_property(ui.lvl_flash, "color:a", 0.0, 1.2)
	skills.rings.add(p, 30.0, 600.0, 1.2, Color(1.0, 0.85, 0.35), 10.0)
	ui.show_banner("STAGE CLEAR!", tr("%s 처치!") % tr(Data.BOSS_NAMES[int(Data.STAGES[stage - 1]["boss"])]), Color(1.0, 0.86, 0.3))
	bgm.set_low_hp(false)
	if not bgm.jingle("clear"):
		bgm.play("")
	sfx.level_up()


func _update_celebration(dt: float) -> void:
	if cele_t <= 0.0:
		return
	cele_t -= dt
	cele_fx_t -= dt
	if cele_fx_t <= 0.0 and cele_t > 0.6:
		cele_fx_t = randf_range(0.18, 0.32)
		var fp := ppos + Vector2(randf_range(-380.0, 380.0), randf_range(-240.0, 120.0))
		var cols := [Color(1.0, 0.85, 0.3), Color(0.5, 0.85, 1.0), Color(1.0, 0.45, 0.6), Color(0.6, 1.0, 0.5), Color(0.85, 0.6, 1.0)]
		var c: Color = cols[randi() % cols.size()]
		skills.rings.add(fp, 6.0, randf_range(70.0, 130.0), 0.7, c, 5.0)
		skills.rings.add(fp, 4.0, randf_range(30.0, 60.0), 0.5, Color.WHITE, 3.0, 0.08)
		fx_over.play("fx_hit_crit", fp, 40.0, 2.2, randf() * TAU, 1.0, c, 0.0, 0.0, 1, 1.0, true)
		sfx.play("boom", -14.0, 60)
	if cele_t <= 1.2 and cele_t + dt > 1.2:
		hero_play("levelup")


func _contact() -> void:
	if iframes > 0.0:
		return
	var cnt := monsters.query(ppos.x, ppos.y, Cfg.PLAYER_RADIUS)
	if cnt == 0:
		return
	var dmg := 0.0
	var boss_i := -1
	var touching := 0
	for k in cnt:
		var i := monsters.qbuf[k]
		# 기절·얼음 상태 몬스터는 닿아도 피해를 주지 않는다
		if monsters.held(i):
			continue
		touching += 1
		dmg = maxf(dmg, Data.MON_DMG[monsters.type[i]])
		if Data.is_boss(monsters.type[i]):
			boss_i = i
	if touching == 0:
		return
	dmg += minf(touching - 1, 6) * 1.5
	_damage_player(dmg * dmg_mult())
	# 보스에게 닿으면 밀려나고 1초 무적 (돌진에 연달아 맞지 않게)
	if boss_i >= 0 and state == State.PLAYING:
		boss.on_touch(boss_i)
		var away := ppos - monsters.pos[boss_i]
		ppos += (away.normalized() if away.length() > 1.0 else Vector2(-pface, 0.0)) * 90.0
		iframes = maxf(iframes, 1.0)


func _on_death(i: int) -> void:
	var m := monsters
	if events.on_death(i):
		return
	var t := m.type[i]
	var p := m.pos[i]
	if codex_m[t] == 0:
		codex_m[t] = 1
		if Meta.seen("m", str(t)):
			toast(tr("도감 등록: %s") % tr(Data.mon_name(t)), Color(0.7, 0.95, 1.0))
	fx.on_kill()
	if purging:
		kills += 1
		if purge_fx < 40:
			purge_fx += 1
			fx.death_burst(p.x, p.y, BONE_COL if Data.MON_BONE[t] else BLOOD, false)
			_death_visual(i, false)
		_drop_gem(p, float(Data.MON_XP[t]))
		return
	if Data.is_boss(t):
		_death_visual(i, false)
		cls.on_kill(p, false, true)
		_mon_die_sfx(t, 5.0, 0)
		_on_boss_death(t, p)
		return
	if Data.is_mid(t):
		kills += 1
		_death_visual(i, true)
		fx.death_burst(p.x, p.y, BONE_COL if Data.MON_BONE[t] else BLOOD, true)
		cls.on_kill(p, true, false)
		fun.on_kill(p, true)
		_drop_gem(p, float(Data.MON_XP[t]))
		_drop_chest(p + Vector2(0, -30), _roll_tier(2))
		spirit_xp(Data.SPIRIT_XP_ELITE * 3)
		midboss.on_death(p)
		_mon_die_sfx(t, 4.0, 0)
		return
	kills += 1
	var el := m.elite[i] == 1
	cls.on_kill(p, el, false)
	skills.on_kill(el)
	fun.on_kill(p, el)
	fx.death_burst(p.x, p.y, BONE_COL if Data.MON_BONE[t] else BLOOD, el)
	_death_visual(i, el)
	_drop_gem(p, 30.0 if el else float(Data.MON_XP[t]))
	sfx.kill(el)
	_mon_die_sfx(t, 3.0 if el else 0.0, 0 if el else 45)  # 2026-12-14 죽는 소리가 안 들린다: -6 → 0 dB, 간격 70 → 45ms
	_weapon_on_kill(p)
	mobai.on_death(t, p, el)
	relics.on_kill(p)
	actives.on_kill(p, el, i)
	loot.on_kill(p, el)
	spirit_xp(Data.SPIRIT_XP_ELITE if el else 1)
	if el:
		pass  # 정예 골드는 동전으로 떨어진다(loot.on_kill)
		run_elites += 1
		var lm := Data.luck_mult(luck)
		_drop_chest(p, _roll_tier(2))
		if randf() < WDROP_ELITE * lm:
			_drop_weapon(false)
		_roll_unique(false)
		if randf() < Data.NAMED_ELITE * lm:
			_give_unique(Data.roll_gear(char_id, Data.roll_shop_tier(stage, luck), luck))
		if randf() < 0.03 * lm:
			_give_fuse(1)
		if randf() < Data.RELIC_ELITE * lm:
			relics.drop(p + Vector2(0, 30))
		fx.add_hitstop(0.08)
	else:
		# 일반 처치 골드는 동전으로 떨어진다(loot.on_kill, 2%). 12%였을 때 승리 한 판에 1~2만 골드가 쌓여 상점이 금방 끝났다.
		var lm := Data.luck_mult(luck)
		if randf() < 0.003 * lm:
			_drop_chest(p, _roll_tier(1))
		elif randf() < WDROP_NORMAL * lm:
			_drop_weapon(false)
## 시체 애니메이션(바닥층)과 종류별 처치 이펙트(위층)
func _death_visual(i: int, el: bool) -> void:
	var m := monsters
	var t := m.type[i]
	var id: String = Data.MON_IDS[t]
	var tint := Color.WHITE
	if not atlas.has_anim(Data.move_anim(id)) and not Data.is_boss(t):
		# 정식 그림이 아직 없는 새 몬스터·중간 보스: 빌려 쓰는 그림의 사망 동작에 같은 색
		id = Data.MON_SPRITE[t]
		tint = Data.MON_TINT[t]
	var p := m.pos[i]
	var flip := 1.0 if p.x < ppos.x else -1.0
	var feet := p + Vector2(0, m.rad[i] * 0.55)
	if Data.is_boss(t):
		var die := id + "_die"
		fx_under.play(die, feet, 110.0, 1.0, 0.0, flip, Color.WHITE, 2.0, 0.0, 1, 1.0, true)
		fx_over.play("fx_death_boss", p - Vector2(0, 40), 90.0, 1.6, 0.0, 1.0, Color.WHITE, 0.0, 0.55, 1, 1.0, true)
		fx_over.play("fx_death_boss", p + Vector2(-50, -10), 90.0, 1.0, 0.0, -1.0, Color.WHITE, 0.0, 0.8, 1, 1.0, true)
		fx_under.play("fx_ground_crack", feet, 90.0, 1.6, 0.0, 1.0, Color.WHITE, 0.6, 0.5, 1, 1.0, true)
		return
	fx_under.play(Data.die_anim(id, el and not id.ends_with("_elite")), feet, 80.0, (Data.MON_SCALE[t] if tint != Color.WHITE else 1.0) * Cfg.BODY_K, 0.0, flip, tint, 0.35)
	var dfx: String = Data.DEATH_FX.get(id, "fx_death_flesh")
	fx_over.play(dfx, p - Vector2(0, 6), 50.0, 0.8 if not el else 1.3)
	if el:
		fx_over.play("fx_death_elite", p - Vector2(0, 10), 55.0, 1.4, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 1, 1.0, true)
func _on_boss_death(t: int, p: Vector2) -> void:
	var k := t - Data.BOSS_FIRST
	kills += 1
	# 보스를 잡으면 궁극기 쿨타임이 40% 줄어든다
	skills.ult_cd = maxf(0.0, skills.ult_cd - skills.ult_max() * 0.4)
	run_bosses += 1
	loot.on_boss(p)
	var bk: Dictionary = Save.stats["bosses"]
	bk[str(k)] = int(bk.get(str(k), 0)) + 1
	Ach.unlock("boss_%d" % k)
	for n in 3:
		fx.death_burst(p.x + (randf() - 0.5) * 80.0, p.y + (randf() - 0.5) * 80.0, BONE_COL if Data.MON_BONE[t] else BLOOD, true)
	fx.add_hitstop(0.12)
	sfx.play("boom", -2.0)
	sfx.layer("boss_down", -1.0)
	ui.screen_flash(Color(1.0, 0.95, 0.85), 0.5, 0.5)
	_drop_gem(p, float(Data.MON_XP[t]))
	_drop_chest(p + Vector2(-34, 0), _roll_tier(3))
	_drop_chest(p + Vector2(34, 0), mini(4, Data.gear_cap(stage)) if k >= 1 else _roll_tier(3))
	relics.drop(p + Vector2(0, 40))
	_drop_weapon(true)
	if k == int(Data.STAGES[stage - 1]["boss"]):
		_roll_unique(true)
		_give_unique(Data.roll_gear(char_id, mini(Data.gear_cap(stage), maxi(2, Data.roll_shop_tier(stage, luck))), luck))
		_give_fuse(1 + (1 if randf() < 0.3 * Data.luck_mult(luck) else 0) + (int(Data.STAGES[stage - 1]["chapter"]) - 1))
	spirit_xp(Data.SPIRIT_XP_BOSS * stage)
	boss.active = false
	bgm.play(stage_bgm())
	if log_on:
		print("  BOSS %s defeated at t=%ds hp=%d/%d" % [Data.BOSS_NAMES[k], int(time), int(php), int(max_hp)])
	ui.hide_boss()
	toast(TranslationServer.translate("%s 처치!") % TranslationServer.translate(Data.BOSS_NAMES[k]), Color(1.0, 0.86, 0.3))
	purge_pending = true
	# 스테이지 보스를 잡으면 클리어
	if k == int(Data.STAGES[stage - 1]["boss"]) and victory_t < 0.0:
		victory_t = CELE_SEC
		run_won = true
		_start_celebration(p)
		if run_mode == "" and stage > Save.stage_clear:
			Save.stage_clear = stage
			Save.sel_stage = mini(stage + 1, Data.STAGES.size())
		Ach.unlock("stage_1")
		if int(Data.STAGES[stage - 1]["place"]) == 6:
			Ach.unlock("clear")


# ---------- 정령 성장 ----------
## 정령이 나타나거나 사라질 때(spirit.gd): 이동속도, 받는 피해 같은 정령 효과를 다시 계산
func on_spirit_change() -> void:
	_recalc()
	loadout_dirty = true

## 데려간 정령에게 유대 경험치. 가득 차면(시련을 통과했으면) 그 자리에서 성장한다.
func spirit_xp(n: int) -> void:
	if spirit_id == "" or state != State.PLAYING:
		return
	if Save.add_spirit_xp(spirit_id, n):
		_spirit_grow()
	elif not spirit_gate_told and Save.spirit_need(spirit_id) > 0 and int(Save.spirit_xp.get(spirit_id, 0)) >= Save.spirit_need(spirit_id):
		spirit_gate_told = true
		toast(tr("정령이 시련을 기다린다: %d스테이지를 깨야 성장한다") % Save.spirit_gate(spirit_id), Data.spirit_def(spirit_id)["color"])


func _spirit_grow() -> void:
	var id := spirit_id
	var lv := Save.spirit_level(id)
	var old_form := Data.spirit_form(lv - 1)
	var keep := spirit.pos
	spirit.setup(id, lv, atlas)
	spirit.pos = keep
	_recalc()
	loadout_dirty = true
	var col: Color = Data.spirit_def(id)["color"]
	var sk: Array = Data.SPIRIT_SKILLS[id][lv - 1]
	var msg := ""
	if Data.spirit_form(lv) != old_form:
		msg = tr("%s이(가) %s(으)로 성장했다!") % [tr(Data.SPIRIT_FORMS[id][old_form]), Data.spirit_form_name(id, lv)]
		msg += "\n" + tr("마법 진화: %s → %s") % [tr(Data.SPIRIT_MAGIC[id][old_form]), tr(Data.SPIRIT_MAGIC[id][Data.spirit_form(lv)])]
	else:
		msg = tr("정령 Lv%d!") % lv
	msg += "\n" + tr("새 기술: %s") % tr(sk[1])
	toast(msg, col)
	sfx.evolve()
	vibrate(120)
	fx_play(true, [["fx_evolve", 1.6], ["fx_levelup_pillar", 1.2], ["fx_hit_ring", 3.0, col]], spirit.pos, 60.0)
	skills.rings.add(spirit.pos, 10.0, 120.0, 0.6, col, 8.0)
	skills.rings.add(ppos, 20.0, 220.0, 0.8, col, 5.0, 0.15)
	if lv >= Data.SPIRIT_MAX:
		Ach.unlock("spirit_max")
	if log_on:
		print("  SPIRIT GROW %s Lv%d t=%ds" % [id, lv, int(time)])
	Save.save_data()


# ---------- 정령 만남 ----------
func _update_meet(dt: float) -> void:
	if meet_id == "":
		if meet_done:
			return
		if not luck_hint and luck >= Data.SPIRIT_LUCK_GATE and not bot:
			luck_hint = true
			toast(tr("행운이 높아졌다... 어디선가 정령이 지켜보고 있다"), Color(0.75, 1.0, 0.85))
		if time >= meet_roll_t:
			meet_roll_t += 30.0
			if dbg_meet or randf() < Data.spirit_meet_p(luck):
				_spawn_meet()
		return
	if meet_auto_t > 0.0 and state == State.PLAYING:
		meet_auto_t -= dt
		if meet_auto_t <= 0.0:
			_open_meet()
			return
	meet_life -= dt
	if meet_life <= 0.0:
		toast(tr("정령의 기운이 사라졌다..."), Color(0.7, 0.7, 0.8))
		meet_id = ""
		meet_done = true
		return
	var col: Color = Data.spirit_def(meet_id)["color"]
	var d := meet_pos - ppos
	var pulse := 0.5 + 0.5 * sin(elapsed * 5.0)
	skills.rings.circle(meet_pos + Vector2(0, 10), 34.0 + 6.0 * pulse, Color(col.r, col.g, col.b, 0.5 + 0.3 * pulse), 3.0)
	# 화면 밖이면 주인공 둘레에 방향 표시
	if d.length() > 260.0:
		var dir := d.normalized()
		for k in 3:
			skills.rings.circle(ppos + dir * (70.0 + 16.0 * k), 4.0 + k, Color(col.r, col.g, col.b, 0.5 + 0.15 * k), 2.0)
	if d.length() < 70.0 and state == State.PLAYING:
		_open_meet()


func _spawn_meet() -> void:
	var pool: Array[String] = []
	for sd in Data.SPIRITS:
		var lv := Save.spirit_level(sd["id"])
		if lv < Data.SPIRIT_MAX:
			for k in (3 if lv == 0 else 1):
				pool.append(sd["id"])
	if pool.is_empty():
		meet_done = true
		return
	meet_id = pool[randi() % pool.size()]
	meet_life = Data.SPIRIT_MEET_LIFE
	meet_pos = ppos + Vector2.from_angle(randf() * TAU) * 110.0
	meet_auto_t = 1.6
	spirit.set_meet(meet_id, atlas)
	var col: Color = Data.spirit_def(meet_id)["color"]
	toast(tr("행운이 정령을 불렀다!"), col)
	# 빛 기둥이 내려오고 고리가 퍼진다. 잠시 뒤 대화창이 열린다.
	fx_play(true, [["fx_evolve", 2.0], ["fx_hit_ring", 3.0, col]], meet_pos - Vector2(0, 40), 60.0)
	for k in 3:
		skills.rings.add(meet_pos, 10.0 + 20.0 * k, 160.0 + 60.0 * k, 0.7 + 0.2 * k, col, 6.0)
	slowmo_t = 1.2
	sfx.play("magic", -2.0)
	sfx.play("holy", -4.0)
	vibrate(120)


func _open_meet() -> void:
	meet_auto_t = 0.0
	if bot:  # 봇은 바로 계약한다
		_accept_meet()
		if log_on:
			print("  SPIRIT %s Lv%d t=%ds" % [spirit_id, spirit.lv, int(time)])
		return
	state = State.PAUSED
	joy_active = false
	joy_vec = Vector2.ZERO
	var sd := Data.spirit_def(meet_id)
	var lv := Save.spirit_level(meet_id)
	var talk: Array = Data.SPIRIT_TALK[meet_id][1 if lv > 0 else 0]
	var cd := Data.char_def(char_id)
	var sicon := "fx_puff"
	for c in ["portrait_spirit_" + meet_id, "icon_spirit_" + meet_id]:
		if atlas.has_frame(c):
			sicon = c
			break
	var lines: Array = []
	for l in talk:
		var s_side: bool = l[0] == "s"
		lines.append({"name": tr(sd["name"]) if s_side else tr(cd["name"]), "text": tr(l[1]),
			"icon": sicon if s_side else _char_icon(cd),
			"color": (Color.WHITE if sicon != "fx_puff" else sd["color"]) if s_side else _char_tint(cd),
			"name_color": sd["color"] if s_side else Color(0.97, 0.82, 0.25), "left": not s_side})
	var accept := tr("계약한다") if lv == 0 else tr("유대를 깊게 한다")
	var info := tr("계약하면: %s") % tr(sd["desc"])
	if lv > 0 and lv < Data.SPIRIT_MAX:
		info = tr("유대 +%d (지금 %d/%d)") % [int(Data.SPIRIT_XP[lv - 1] * Data.SPIRIT_MEET_BONUS), int(Save.spirit_xp.get(meet_id, 0)), Save.spirit_need(meet_id)]
	ui.spirit_talk(lines, info, accept, tr("거절한다"), _accept_meet, _refuse_meet)


func _accept_meet() -> void:
	var id := meet_id
	var was := Save.spirit_level(id)
	var lv := Save.contract_spirit(id)
	spirit_id = id
	spirit.setup(id, lv, atlas)
	spirit.pos = meet_pos
	_recalc()
	loadout_dirty = true
	Ach.unlock("spirit_1")
	var sd := Data.spirit_def(id)
	if was == 0:
		toast(tr("%s와 계약했다! Lv%d") % [Data.spirit_form_name(id, lv), lv], sd["color"])
	elif lv > was:
		toast(tr("다시 만난 정령과 유대가 깊어져 성장했다! Lv%d") % lv, sd["color"])
	else:
		toast(tr("다시 만난 정령과 유대가 깊어졌다 (유대 %d/%d)") % [int(Save.spirit_xp.get(id, 0)), Save.spirit_need(id)], sd["color"])
	sfx.evolve()
	fx_play(true, [["fx_evolve", 1.2], ["fx_hit_ring", 2.5, sd["color"]]], ppos - Vector2(0, 30), 60.0)
	skills.rings.add(ppos, 20.0, 160.0, 0.6, sd["color"], 6.0)
	meet_id = ""
	meet_done = true
	_resume()


func _refuse_meet() -> void:
	toast(tr("정령이 아쉬운 듯 사라졌다"), Color(0.7, 0.7, 0.8))
	meet_id = ""
	meet_done = true
	_resume()


# ---------- 직업 무기 아이템 ----------
## 무기 드롭 확률: 정예 6%, 일반 처치 0.03%(한 판 수천 마리라 1~2개), 보스는 반드시(좋은 쪽으로)
const WDROP_ELITE := 0.06
const WDROP_NORMAL := 0.0003


## 정령의 부름을 주웠다: 지쳐 쉬던 정령이면 바로 돌아오고, 아니면 가방(소모품)에 넣는다
func take_spirit_call() -> void:
	if spirit_tired != "" and spirit_id == "":
		spirit_id = spirit_tired
		spirit_tired = ""
		spirit.setup(spirit_id, maxi(1, Save.spirit_level(spirit_id)), atlas)
		spirit.rest_t = 0.0  # 바로 나타난다(나타나는 연출은 spirit._manifest)
		var col: Color = Data.spirit_def(spirit_id)["color"]
		toast(tr("정령이 부름에 답했다!"), col)
		sfx.play("magic", -4.0)
		return
	Save.add_consumable("spirit_call", 1)
	toast(tr("정령의 부름 +1"), Color(0.55, 1.0, 0.9))


## 융합석: 대장간 융합 재료. 바로 영구 소모품으로 넣는다(저장은 자동 저장·판 끝)
func _give_fuse(n: int) -> void:
	Save.add_consumable("fuse_stone", n)
	toast(tr("융합석 +%d") % n, Color(0.7, 0.9, 1.0))


func _drop_weapon(from_boss: bool) -> void:
	if run_wloot.size() >= 12:
		return
	var g := mini(Data.roll_wgrade(stage, from_boss, false, luck), Data.WGRADE_MAX - 1)
	var pool := Data.witems(char_id, g)
	if pool.is_empty():
		return
	# 30%는 색 변종(효과 하나 더)
	var w := Data.witem(Data.vary(pool[randi() % pool.size()]["id"], 0.3))
	run_wloot.append(w["id"])
	var col: Color = Data.wcolor(w)
	var msg := tr("무기 획득: [%s] %s") % [tr(Data.WGRADE_NAMES[g - 1]), Data.wname(w)]
	# 지금 무기보다 등급이 높으면 바로 바꿔 낀다
	if g > int(wpn.get("g", 0)):
		wpn = w
		_recalc()
		wtech.reset(wpn)
		loadout_dirty = true
		msg += "\n" + tr("장착! %s") % Data.weapon_stat_text(w)
	if g >= 5 and not bot:
		var cdw := Data.char_def(char_id)
		_epic_loot(tr("유니크 획득!") if g == 5 else tr("전설 획득!"), "[%s] %s" % [tr(Data.WGRADE_NAMES[g - 1]), Data.wname(w)], Data.weapon_stat_text(w), _weapon_icon(cdw["weapon"]), col, Color.WHITE.lerp(col, 0.6))
	else:
		toast(msg, col)
	if log_on:
		print("  WEAPON %s g=%d boss=%s" % [w["id"], g, from_boss])
	if g == 4:
		sfx.evolve()
		fx_play(true, [["fx_evolve", 1.0], ["fx_hit_ring", 2.0, col]], ppos - Vector2(0, 40), 60.0)
	else:
		sfx.chest()
	if g >= 5:
		Ach.unlock("unique_w")


## 희귀 장비 드롭: 이 스테이지 장소의 3개 중 하나. 보스 25%(악몽 50%), 정예 0.3%(악몽 0.8%), 행운 적용
func _roll_unique(from_boss: bool) -> void:
	var st: Dictionary = Data.STAGES[stage - 1]
	var nm := 1 if int(st["chapter"]) >= 2 else 0
	var ch: float = (Data.UNIQUE_BOSS[nm] if from_boss else Data.UNIQUE_ELITE[nm]) * Data.luck_mult(luck) * Data.unique_k(stage)
	if randf() >= ch:
		return
	_give_unique(Data.uniques_of(int(st["place"]), char_id).pick_random()["id"])


func _give_unique(id: String) -> void:
	var u := Data.unique(id)
	if u.is_empty():
		return
	run_uloot.append(id)
	var msg := (tr("희귀 장비! %s") if Data.is_set_item(id) else tr("장비 획득! %s")) % Data.uname(id)
	# 빈 칸이거나 희귀가 아닌 낮은 장비 칸이면 이번 판에 바로 낀다
	var slots: Array = ["ring1", "ring2"] if u["kind"] == "ring" else [String(u["kind"])]
	for sl in slots:
		if not equip_u.has(sl) and int(equip.get(sl, 0)) <= Data.utier(id):
			equip[sl] = Data.utier(id)
			equip_u[sl] = id
			_recalc()
			loadout_dirty = true
			msg += "\n" + tr("장착! %s") % Data.stats_text(u["st"])
			break
	var col: Color = Data.UNIQUE_COLOR if Data.is_set_item(id) else Data.TIER_COLORS[Data.utier(id) - 1]
	if Data.is_set_item(id) and not bot:
		_epic_loot(tr("유니크 획득!"), Data.uname(id), Data.stats_text(u["st"]), ui.item_icon(u["kind"], Data.utier(id)), col, Color.WHITE.lerp(Data.ucolor(id), 0.6))
	else:
		toast(msg, col)
	if Data.utier(id) >= 4:
		if not Data.is_set_item(id):
			sfx.evolve()
			fx_play(true, [["fx_evolve", 1.2], ["fx_hit_ring", 2.4, col]], ppos - Vector2(0, 40), 60.0)
		Ach.unlock("legend_item")
	else:
		sfx.chest()
	if log_on:
		print("  UNIQUE %s" % id)


## 유니크 획득 이벤트: 섬광 + 빛줄기 + 큰 그림/이름(ui.epic_loot), 1.6초 느린 화면, 빛 기둥, 진동
func _epic_loot(title: String, name: String, sub: String, icon: String, col: Color, icon_col: Color = Color.WHITE) -> void:
	slowmo_t = 1.6
	ui.epic_loot(title, name, sub, icon, col, icon_col)
	sfx.evolve()
	sfx.play("ult", -2.0)
	vibrate(450)
	fx_play(true, [["fx_evolve", 2.0], ["fx_hit_ring", 4.0, col]], ppos - Vector2(0, 40), 60.0)
	for k in 3:
		skills.rings.add(ppos, 20.0 + 30.0 * k, 260.0 + 90.0 * k, 0.6 + 0.2 * k, col, 8.0 - 2.0 * k)


func _weapon_on_kill(p: Vector2) -> void:
	if w_kill_heal > 0.0:
		php = minf(max_hp, php + w_kill_heal)
	if w_kill_burst > 0.0 and randf() < w_kill_burst:
		skills._aoe(p, 70.0 * area, 12.0 * might, 200.0)
		fx_play(true, [["fx_death_fire", 1.4]], p, 40.0)
	if w_kill_scd > 0.0:
		for k in actives.cd.size():
			actives.cd[k] = maxf(0.0, actives.cd[k] - w_kill_scd)


## 무기: 맞힐 때 확률 효과 (빙결, 기절, 처형, 작은 폭발, 연쇄 번개)
func _weapon_on_hit(i: int, t: int, boss: bool, dmg: float) -> void:
	var m := monsters
	_w_lock = true
	var p := m.pos[i]
	if not boss:
		if w_frost > 0.0 and randf() < w_frost:
			m.slow(i, 0.0, 0.6)
		elif w_stun > 0.0 and randf() < w_stun:
			m.slow(i, 0.0, 0.5)
			fx_over.play("fx_hit_ring", p - Vector2(0, 10), 30.0, 0.5, 0.0, 1.0, Color(1.0, 0.95, 0.5))
		if w_execute > 0.0 and m.elite[i] == 0 and not Data.is_mid(t) and m.hp[i] > 0.0 and m.hp[i] < Data.MON_HP[t] * hp_mult() * w_execute:
			m.hp[i] = 0.0
	if w_burn > 0.0 and randf() < w_burn:
		skills._aoe(p, 45.0 * area, dmg * 0.5, 80.0)
		fx_play(true, [["fx_death_fire", 0.9], ["fx_hit_ring", 1.0, Color(1.0, 0.55, 0.2)]], p, 30.0)
	if w_chain > 0.0 and randf() < w_chain:
		var cnt := m.query(p.x, p.y, 120.0)
		for k in cnt:
			var j := m.qbuf[k]
			if j != i and m.hp[j] > 0.0:
				var d := (m.pos[j] - p).normalized()
				skills.rings.add_line(p, m.pos[j], 0.15, Color(0.65, 0.85, 1.0), 2.0)
				hit(j, dmg * 0.6, d.x, d.y, 40.0)
				break
	_w_lock = false


# ---------- 경험치 보석 ----------
func _drop_gem(p: Vector2, v: float) -> void:
	if gn >= Cfg.MAX_GEMS:
		gv[randi() % Cfg.MAX_GEMS] += v
		return
	var i := gn
	gn += 1
	gpos[i] = p + Vector2(randf() - 0.5, randf() - 0.5) * 10.0
	gv[i] = v
	gp[i] = 0
	gs[i] = 0.0


## 자석 쿨타임(능력이 클수록 짧다), 지속 시간, 반경
func mag_cool() -> float:
	return clampf(20.0 / (1.0 + 2.0 * mag_power), 6.0, 20.0)


func mag_dur() -> float:
	return clampf(2.0 + 2.0 * mag_power, 2.0, 5.0)


func mag_radius() -> float:
	return 260.0 * (1.0 + mag_power) * mag_range


## 자석 장비가 있으면 발밑에 파란 고리: 충전될수록 밝아지고, 켜지면 굵게 빛난다(skills.draw가 부른다)
func draw_magnet(sk) -> void:
	if mag_power <= 0.0 and mag_t <= 0.0:
		return
	var r: Skills.RingNode = sk.rings
	var feet := ppos + Vector2(0, HERO_FEET - 2.0)
	if mag_t > 0.0:
		var pl := 0.8 + 0.2 * sin(time * 14.0)
		r.circle(feet, 20.0 * pl, Color(0.5, 0.82, 1.0, 0.9), 3.0)
		r.circle(feet, 30.0 * pl, Color(0.5, 0.82, 1.0, 0.45), 2.0)
	else:
		var ch := 1.0 - clampf(mag_cd / mag_cool(), 0.0, 1.0)
		r.circle(feet, 16.0, Color(0.45, 0.75, 1.0, 0.15 + 0.45 * ch), 2.0)


## 자석 아이템을 주웠을 때(Loot._take): 3초 동안 화면 전체를 끌어온다
func take_magnet() -> void:
	mag_full = true
	mag_t = maxf(mag_t, MAG_ITEM_SEC)
	mag_fx_t = 0.0
	sfx.play("magic", -4.0)
	vibrate(60, 0.6)
	toast(tr("자석! 모든 보석을 끌어온다"), Color(0.55, 0.8, 1.0))


func _update_magnet(dt: float) -> void:
	if mag_t > 0.0:
		mag_t -= dt
		mag_fx_t -= dt
		if mag_fx_t <= 0.0:
			# 안쪽으로 조여 드는 파란 자기장 고리
			mag_fx_t = 0.3
			var r := minf(magnet, 420.0)
			skills.rings.add(ppos, r, 26.0, 0.45, Color(0.45, 0.78, 1.0, 0.75 if mag_full else 0.55), 3.0)
		if mag_t <= 0.0:
			mag_full = false
	elif mag_power > 0.0:
		mag_cd -= dt
		if mag_cd <= 0.0 and gn > 0:
			mag_t = mag_dur()
			mag_cd = mag_cool()
			mag_fx_t = 0.0
			sfx.play("magic", -10.0)
			vibrate(25, 0.3)
	magnet = MAG_BASE if mag_t <= 0.0 else (2400.0 if mag_full else mag_radius())


func _update_gems(dt: float) -> void:
	_update_magnet(dt)
	var mr2 := magnet * magnet
	var i := 0
	while i < gn:
		var d := ppos - gpos[i]
		var d2 := d.length_squared()
		if gp[i] == 0 and d2 < mr2:
			gp[i] = 1
		if gp[i] == 1:
			gs[i] = minf(900.0, gs[i] + 2200.0 * dt)
			var dl := maxf(sqrt(d2), 0.001)
			gpos[i] += d / dl * gs[i] * dt
		if d2 < 22.0 * 22.0:
			pxp += gv[i] * xp_mult * fun.xp_k()
			xp_step += 1
			xp_step_t = 0.25
			sfx.xp(xp_step)
			if xp_step % 4 == 1:
				fx_over.play("fx_pick_flash", ppos - Vector2(0, 10), 45.0, 1.0)
			gn -= 1
			gpos[i] = gpos[gn]
			gv[i] = gv[gn]
			gp[i] = gp[gn]
			gs[i] = gs[gn]
			continue
		i += 1
	if xp_step_t > 0.0:
		xp_step_t -= dt
		if xp_step_t <= 0.0:
			xp_step = 0
	while pxp >= Data.xp_needed(plevel):
		pxp -= Data.xp_needed(plevel)
		plevel += 1
		_on_level()


func _render_gems() -> void:
	var b := gem_mm.buf
	var fr := int(elapsed * 7.0)
	for i in gn:
		var v := gv[i]
		var k := 2 if v >= 20.0 else (1 if v >= 5.0 else 0)
		var uvl: Array = gem_uv[k]
		var szl: Array = gem_sz[k]
		var f := (fr + i) % uvl.size()
		var sz: Vector2 = szl[f]
		var u: Vector4 = uvl[f]
		var o := i * 16
		b[o] = sz.x
		b[o + 5] = sz.y
		b[o + 3] = gpos[i].x
		b[o + 7] = gpos[i].y
		# 자석으로 끌려오는 보석은 파란 빛을 띤다
		var mg := gp[i] == 1 and mag_t > 0.0
		b[o + 8] = 0.65 if mg else 1.0
		b[o + 9] = 0.85 if mg else 1.0
		b[o + 10] = 1.0
		b[o + 11] = 1.0
		b[o + 12] = u.x
		b[o + 13] = u.y
		b[o + 14] = u.z
		b[o + 15] = u.w
	gem_mm.set_count(gn)
	gem_mm.upload()
# ---------- 장비 ----------
func _roll_tier(min_tier: int) -> int:
	var m := time / 60.0
	var w: Array[float] = [maxf(60.0 - 4.0 * m, 10.0), 30.0, 9.0 + 1.2 * m, 1.0 + 0.6 * m]
	for i in min_tier - 1:
		w[i] = 0.0
	var total := w[0] + w[1] + w[2] + w[3]
	var r := randf() * total
	for i in 4:
		r -= w[i]
		if r <= 0.0:
			return mini(i + 1, Data.gear_cap(stage))
	return Data.gear_cap(stage)


func _drop_chest(p: Vector2, tier: int) -> void:
	if cn >= CHEST_CAP:
		_give_equipment(tier)
		run_gold += loot.chest_gold_value(tier)
		return
	cpos[cn] = p
	ctier[cn] = tier
	cn += 1


func _update_chests() -> void:
	var i := 0
	while i < cn:
		if (ppos - cpos[i]).length_squared() < 42.0 * 42.0:
			var tier := ctier[i]
			var cp := cpos[i]
			cn -= 1
			cpos[i] = cpos[cn]
			ctier[i] = ctier[cn]
			_give_equipment(tier)
			loot.chest_gold(cp, tier)
			if randf() < Loot.MAG_CHEST * Data.luck_mult(luck):
				loot.drop("magnet", cp + Vector2(0, 24))
			continue
		i += 1


## 상자에서 장비: 이 직업 장비 또는 공용(반지·목걸이). 지금 칸보다 등급이 높으면 이번 판에 바로 낀다. 판이 끝나면 가방으로.
func _give_equipment(tier: int) -> void:
	var id := Data.roll_gear(char_id, tier, luck)
	var u := Data.unique(id)
	var kind: String = u["kind"]
	var slot := kind
	if kind == "ring":
		if not equip_u.has("ring1"):
			slot = "ring1"
		elif not equip_u.has("ring2"):
			slot = "ring2"
		else:
			slot = "ring1" if int(equip.get("ring1", 0)) <= int(equip.get("ring2", 0)) else "ring2"
	var cur := int(equip.get(slot, 0))
	run_loot.append(id)
	var nm := Data.uname(id)
	var col: Color = Data.TIER_COLORS[tier - 1]
	sfx.chest()
	if tier > cur:
		equip[slot] = tier
		equip_u[slot] = id
		_recalc()
		loadout_dirty = true
		toast(TranslationServer.translate("장비 장착: %s\n%s") % [nm, Data.stats_text(u["st"])], col)
		if tier >= 4:
			Ach.unlock("legend_item")
		var filled := 0
		for sl in Data.SLOTS:
			if int(equip.get(sl, 0)) > 0:
				filled += 1
		if filled == Data.SLOTS.size():
			Ach.unlock("full_gear")
	else:
		php = minf(max_hp, php + max_hp * 0.25)
		toast(TranslationServer.translate("획득: %s → 판이 끝나면 가방으로 (체력 회복)") % nm, col)


func _has_kind(kind: String) -> bool:
	for slot in Data.SLOTS:
		if Data.SLOT_KIND[slot] == kind and int(equip.get(slot, 0)) > 0:
			return true
	return false


## 진화 조건(무기 Lv8 + 해당 장비 착용)을 만족한 무기 목록
func _evo_list() -> Array:
	var out: Array = []
	for w in weapons.owned:
		if w["lvl"] < Data.WEAPON_MAX or w["evo"] or not Data.EVO.has(w["id"]):
			continue
		var e: Dictionary = Data.EVO[w["id"]]
		var ok: bool = _has_kind(e["kind"]) if e.has("kind") else int(passives.get(e.get("passive", ""), 0)) > 0
		if ok:
			out.append(w["id"])
	return out


func _open_evolve(list: Array) -> void:
	state = State.LEVELUP
	var cards: Array = []
	for id in list:
		var e: Dictionary = Data.EVO[id]
		var icon: String = Data.WEAPONS[id]["icon"] + "_evo_0"
		if atlas.has_frame("icon_%s_evo" % id):
			icon = "icon_%s_evo" % id
		elif not atlas.has_frame(icon):
			icon = _weapon_icon(id)
		var need: String = (TranslationServer.translate("%s 장착") % Data.KIND_LABEL[e["kind"]]) if e.has("kind") else (TranslationServer.translate("%s 보유") % Data.PASSIVES[e["passive"]]["name"])
		cards.append({
			"kind": "evolve", "id": id, "icon": icon, "color": Data.WEAPONS[id].get("color", Color.WHITE), "tag": "evo",
			"title": TranslationServer.translate("★ 진화: %s") % e["name"],
			"desc": "%s Lv8 + %s\n%s" % [TranslationServer.translate(Data.WEAPONS[id]["name"]), need, TranslationServer.translate(e["desc"])],
		})
	sfx.evolve()
	ui.level_up(cards, func(c: Dictionary):
		weapons.evolve(c["id"])
		(Save.stats["evolved"] as Dictionary)[c["id"]] = true
		Ach.unlock("evolve_1")
		Ach.check({})
		loadout_dirty = true
		toast(TranslationServer.translate("무기 진화! %s") % Data.EVO[c["id"]]["name"], Color(1.0, 0.86, 0.3))
		fx_over.play("fx_evolve", ppos - Vector2(0, 14), 90.0, 2.4, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 1, 1.0, true)
		hero_play("levelup")
		sfx.evolve()
		state = State.PLAYING
		iframes = maxf(iframes, 1.0), "무기 진화!")


## 기술 카드: 칸 열림(후보 3장 중 고르기), 기술 진화, 궁극기 진화. 게임을 멈추고 고른다.
## 카드: 장면 그림(res://assets/skillart/<id>.png) + 아이콘 + 이름 + 설명 + 쿨타임 + 진화 미리보기
func _open_skill_card(card: Dictionary) -> void:
	state = State.LEVELUP
	actives.asking = true
	var cards: Array = []
	var title := ""
	var kind: String = card["kind"]
	if kind == "pick":
		var k: int = card["k"]
		title = tr("새 기술 고르기")
		for sid in card["ids"]:
			var d: Dictionary = Data.skill_def(sid)
			cards.append({"kind": "skill", "id": sid, "k": k, "icon": _skill_icon(d), "color": _skill_icon_color(d), "tag": "new",
				"art": "res://assets/skillart/%s.png" % sid, "title": tr(d["name"]),
				"desc": tr(d["desc"]), "foot": tr("쿨타임 %d초") % int(d["cd"]),
				"evo_line": tr("강화로 기술 Lv%d이 되면 진화: %s") % [Actives.SLV_EVO, tr(d["evo"])] + " - " + tr(d["evo_desc"])})
	elif kind == "evo":
		var k: int = card["k"]
		var d: Dictionary = actives.defs[k]
		title = tr("기술 진화!")
		cards.append({"kind": "skill_evo", "id": d["id"], "k": k, "icon": _skill_icon(d), "color": _skill_icon_color(d), "tag": "evo",
			"art": "res://assets/skillart/%s.png" % d["id"], "title": "%s → ★ %s" % [tr(d["name"]), tr(d["evo"])],
			"desc": tr(d["desc"]) + "\n↓\n" + tr(d["evo_desc"]), "foot": tr("쿨타임 %d초") % int(d["cd"])})
	elif kind == "awk":
		var k: int = card["k"]
		var d: Dictionary = actives.defs[k]
		title = tr("기술 각성!")
		cards.append({"kind": "skill_awk", "id": d["id"], "k": k, "icon": _skill_icon(d), "color": _skill_icon_color(d), "tag": "evo",
			"art": "res://assets/skillart/%s.png" % d["id"], "title": "★ %s → ★★ %s" % [tr(d["evo"]), actives.awk_name(k)],
			"desc": tr(d["evo_desc"]) + "\n↓\n" + tr("위력 +35%, 쿨타임 -25%, 쓸 때마다 각성 여진(주변 충격파 2번)")})
	else:
		var u: String = skills.ult
		var ud: Dictionary = Data.ULTS[u]
		var ue: Dictionary = Data.ULT_EVO[u]
		var ic := "ult_icon_" + String(ue["icon"])
		title = tr("궁극기 진화!")
		cards.append({"kind": "ult_evo", "id": u, "icon": ic if atlas.has_frame(ic) else "icon_might", "color": Color.WHITE, "tag": "evo",
			"title": "%s → ★ %s" % [tr(ud["name"]), tr(ue["name"])], "desc": tr(ud["desc"]) + "\n↓\n" + tr(ue["desc"])})
	sfx.skill("card_open", "levelup", -3.0)
	if kind != "pick":
		sfx.skill("evo", "levelup", -2.0)
	ui.level_up(cards, func(c: Dictionary):
		actives.asking = false
		match String(c["kind"]):
			"skill":
				actives.choose(int(c["k"]), String(c["id"]))
			"skill_evo":
				actives.evolve(int(c["k"]))
			"skill_awk":
				actives.awaken(int(c["k"]))
			"ult_evo":
				actives.evolve_ult()
		fx_over.play("fx_evolve", ppos - Vector2(0, 14), 90.0, 1.8, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 1, 1.0, true)
		hero_play("levelup")
		state = State.PLAYING
		iframes = maxf(iframes, 1.0), title)


func _skill_icon(d: Dictionary) -> String:
	var formal := "skill_icon_" + String(d["id"])
	if atlas.has_frame(formal):
		return formal
	var tmp: String = d.get("tmp", "icon_might")
	return tmp if atlas.has_frame(tmp) else "icon_might"


func _skill_icon_color(d: Dictionary) -> Color:
	return Color.WHITE if atlas.has_frame("skill_icon_" + String(d["id"])) else d.get("color", Color.WHITE)


func _loadout_text() -> String:
	var gold := Color(0.97, 0.82, 0.25).to_html(false)
	var s := TranslationServer.translate("[color=#%s]무기[/color]\n") % gold
	if not wpn.is_empty():
		var wg := int(wpn["g"])
		s += " [color=#%s]⚔ %s [%s][/color]\n" % [(Data.WGRADE_COLORS[wg - 1] as Color).to_html(false), tr(wpn["name"]), tr(Data.WGRADE_NAMES[wg - 1])]
	for w in weapons.owned:
		var d: Dictionary = Data.WEAPONS[w["id"]]
		if w["evo"]:
			s += " [color=#ffd870]★ %s[/color]\n" % tr(Data.EVO[w["id"]]["name"])
		else:
			s += " %s Lv%d\n" % [TranslationServer.translate(d["name"]), w["lvl"]]
	for ln in fun.lines():
		s += " [color=#ffd870]%s[/color]\n" % ln
	for rk in relics.order:
		s += " [color=#%s]◎ %s Lv%d[/color]\n" % [(Data.RELICS[rk]["color"] as Color).to_html(false), tr(Data.RELICS[rk]["name"]), relics.level(rk)]
	if spirit_id != "":
		var sd := Data.spirit_def(spirit_id)
		s += "[color=#%s]%s · %s Lv%d[/color]\n" % [gold, tr(Data.char_def(char_id)["name"]), Data.spirit_form_name(spirit_id, spirit.lv), spirit.lv]
		s += " [color=#%s]%s[/color]\n" % [(sd["color"] as Color).to_html(false), spirit.status_text()]
	else:
		s += "[color=#%s]%s[/color]\n" % [gold, tr(Data.char_def(char_id)["name"])]
	return s


# ---------- 레벨업 ----------
## 레벨 업 연출: 빛기둥 + 바닥 고리(그림), 금빛 충격파 두 겹, 위로 솟는 빛줄기, 발밑 반짝임. 흔들림은 없다(규칙).
## 연달아 오를 때는 0.5초에 한 번만 크게 한다
var lvfx_ms := -10000
func _levelup_fx() -> void:
	hero_play("levelup")
	var feet := ppos + Vector2(0, HERO_FEET)
	fx_over.play("fx_levelup_pillar", feet, 70.0, 1.3, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 1, 1.0, true)
	fx_under.play("fx_levelup_ring", feet, 80.0, 1.3, 0.0, 1.0, Color.WHITE, 0.0, 0.05, 1, 1.0, true)
	var now := Time.get_ticks_msec()
	if now - lvfx_ms < 500:
		return
	lvfx_ms = now
	var gold := Color(1.0, 0.85, 0.35)
	var rr = skills.rings
	rr.add(feet, 16.0, 170.0, 0.45, gold, 7.0)
	rr.add(feet, 10.0, 120.0, 0.5, Color(1.0, 1.0, 0.85), 3.0, 0.12)
	rr.add(feet, 60.0, 8.0, 0.35, Color(1.0, 0.95, 0.6, 0.8), 4.0)  # 먼저 안으로 조였다가
	for k in 9:
		var x := randf_range(-46.0, 46.0)
		var h := randf_range(90.0, 190.0)
		var base := feet + Vector2(x, randf_range(-6.0, 6.0))
		rr.add_line(base, base - Vector2(0.0, h), randf_range(0.35, 0.6), Color(1.0, randf_range(0.8, 0.95), 0.45, 0.85), randf_range(2.0, 4.0))
	fx_play(true, [["fx_pick_flash", 2.2, gold]], ppos - Vector2(0, 20), 40.0)
func _heal_fx() -> void:
	fx_over.play("fx_heal", ppos - Vector2(0, 30), 80.0, 1.4, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 1, 1.0, true)
## 한 번만 재생하는 주인공 동작(atk, shoot, hurt, levelup, die). 사망 중에는 바꾸지 않는다.
## 플레이어 레벨이 기본 공격에 주는 덤(2026-12-12 "마법사가 너무 어렵다, 레벨이 오르면 기본 공격이 늘어나게"):
## 10레벨마다 +1(최대 3, 처음엔 5레벨마다 최대 6). 직업마다 쓰는 곳: 전사 검기, 마법사 원소 구, 엘프 화살, 성전사 망치, 네크로맨서 해골·뼈창
## 2026-12-14 후반에 내 캐릭터(해골·투사체)가 너무 많아 쉽다: 5레벨마다 최대 +6 → 10레벨마다 최대 +3
func lv_extra() -> int:
	return mini(3, plevel / 10)


## 레벨에 따른 기본 공격 범위 배율: 레벨마다 +1%(최대 +30%)
func lv_area() -> float:
	return 1.0 + 0.01 * clampf(float(plevel - 1), 0.0, 30.0)


## 공격 방향(x 부호)으로 몸을 돌리고 잠깐 그대로 둔다. 칼질이 뒤로 나가는데 앞을 보는 일을 막는다
func face_to(dx: float, t: float = 0.35) -> void:
	if absf(dx) < 0.05:
		return
	pface = 1.0 if dx > 0.0 else -1.0
	face_lock = t


func hero_play(name: String, lock: bool = false) -> void:
	if hero_anim == "die":
		return
	if pose_lock > 0.0 and not lock and name in ["atk", "shoot", "hurt"]:
		return
	if lock:
		var tot := 0.0
		var n := maxi(1, hatlas.count(hero_base + "_" + name))
		var ms: Array = HERO_MS.get(name, [100.0])
		for f in n:
			tot += float(ms[f % ms.size()])
		pose_lock = tot / 1000.0
	if name == "shoot" and hero_anim == "atk":
		return
	if name == "hurt" and hero_anim == "levelup":
		return
	hero_anim = name
	hero_t = 0.0
func hero_kick(kind: String) -> void:
	if not KICK_DUR.has(kind):
		return
	kick = kind
	kick_t = 0.0
	kick_dur = KICK_DUR[kind]


## 코드 몸짓 변환 [dx, dy, 폭 배율, 높이 배율, 기울기, 투명도]. t는 0→1, f는 바라보는 쪽
func _kick_xf(dt: float) -> Array:
	if kick == "":
		return [0.0, 0.0, 1.0, 1.0, 0.0, 1.0]
	kick_t += dt
	var t := kick_t / maxf(kick_dur, 0.01)
	if t >= 1.0:
		kick = ""
		return [0.0, 0.0, 1.0, 1.0, 0.0, 1.0]
	var f := pface
	var b := sin(PI * t)
	var dx := 0.0; var dy := 0.0; var kx := 1.0; var ky := 1.0; var rot := 0.0; var a := 1.0
	match kick:
		"lunge", "dash", "point":
			# 뒤로 살짝 당겼다가 앞으로 쭉
			var w := -0.35 * sin(PI * minf(t * 3.0, 1.0)) if t < 0.33 else sin(PI * (t - 0.33) / 0.67)
			dx = f * (12.0 if kick != "point" else 6.0) * w
			kx = 1.0 + 0.12 * maxf(w, 0.0); ky = 1.0 - 0.08 * maxf(w, 0.0)
			rot = f * 0.12 * maxf(w, 0.0)
		"throw", "hurl":
			# 뒤로 젖혔다가 앞으로 던짐
			rot = f * (-0.4 * sin(PI * minf(t * 2.5, 1.0)) if t < 0.4 else 0.35 * sin(PI * (t - 0.4) / 0.6))
			dx = f * 4.0 * (sin(PI * (t - 0.4) / 0.6) if t >= 0.4 else 0.0)
		"chop", "slam":
			# 뛰어올라 내려찍고 착지에 눌림
			if t < 0.55:
				dy = -14.0 * sin(PI * t / 0.55 * 0.5) * (1.0 if kick == "chop" else 0.7)
				ky = 1.0 + 0.1 * sin(PI * t / 0.55); kx = 1.0 - 0.06 * sin(PI * t / 0.55)
				rot = -f * 0.25 * sin(PI * t / 0.55)
			else:
				var u := (t - 0.55) / 0.45
				var land := 1.0 - u
				dy = -14.0 * maxf(0.0, 1.0 - u * 4.0) * (1.0 if kick == "chop" else 0.7)
				kx = 1.0 + 0.22 * land; ky = 1.0 - 0.2 * land
				rot = f * 0.2 * land
		"parry", "guard", "barrier":
			dx = -f * 5.0 * b; kx = 1.0 - 0.06 * b; ky = 1.0 + 0.04 * b; rot = -f * 0.1 * b
		"combo":
			dx = f * 6.0 * absf(sin(PI * 3.0 * t)) * (1.0 - t * 0.5)
			rot = f * 0.18 * sin(PI * 6.0 * t) * (1.0 - t)
		"roar", "power", "call", "taunt":
			var sh := sin(t * 70.0) * 1.2 * b
			dx = sh; kx = 1.0 + 0.2 * b; ky = 1.0 + 0.2 * b; dy = -3.0 * b
		"blink":
			kx = 1.0 - 0.75 * b; ky = 1.0 + 0.25 * b; a = 1.0 - 0.7 * b
		"flip":
			dy = -16.0 * b; dx = -f * 10.0 * t; rot = -f * TAU * t
		"zap", "cast":
			dx = f * 3.0 * b + sin(t * 90.0) * 0.8 * b; kx = 1.0 + 0.08 * b
		"sky", "pray", "raise", "wind":
			# 몸을 펴고 위로 솟음(기도는 낮게 웅크렸다 일어남)
			if kick == "pray":
				ky = 1.0 - 0.18 * (1.0 - t) * b * 2.0; dy = 4.0 * b
			else:
				ky = 1.0 + 0.16 * b; kx = 1.0 - 0.06 * b; dy = -5.0 * b
			if kick == "wind":
				rot = f * 0.15 * sin(PI * 4.0 * t) * b
		"plant", "aim":
			# 낮게 웅크림
			ky = 1.0 - 0.16 * b; kx = 1.0 + 0.08 * b; dy = 4.0 * b
			if kick == "aim":
				dx = -f * 3.0 * b
		"volley":
			rot = -f * 0.35 * b; ky = 1.0 + 0.06 * b
		"sweep":
			rot = f * (0.5 * sin(TAU * t)) * (1.0 - t * 0.4); dx = f * 5.0 * b
		"drain", "curse":
			dx = -f * 4.0 * b; ky = 1.0 + 0.1 * b; rot = -f * 0.08 * b
	return [dx, dy, kx, ky, rot, a]


## (프레임 이름 접두어, 프레임 번호)
func _hero_frame(dt: float) -> int:
	hero_t += dt
	pose_lock = maxf(0.0, pose_lock - dt)
	var ms: Array = HERO_MS.get(hero_anim, [100.0])
	var cnt := hatlas.count(hero_base + "_" + hero_anim)
	if hero_anim == "idle" or hero_anim == "walk":
		var want := "walk" if pmoving else "idle"
		if want != hero_anim:
			hero_anim = want
			hero_t = 0.0
			cnt = hatlas.count(hero_base + "_" + hero_anim)
			ms = HERO_MS[hero_anim]
		var cyc := 0.0
		for f in cnt:
			cyc += float(ms[f % ms.size()])
		var tt := fmod(hero_t * 1000.0, cyc)
		for f in cnt:
			tt -= float(ms[f % ms.size()])
			if tt < 0.0:
				return f
		return 0
	var acc := 0.0
	for f in cnt:
		acc += float(ms[f % ms.size()])
		if hero_t * 1000.0 < acc:
			return f
	if hero_anim == "die":
		return cnt - 1
	hero_anim = "walk" if pmoving else "idle"
	hero_t = 0.0
	return 0
## 레벨업: 카드 창 없이 능력치가 직업 성향대로 오른다(Data.LEVEL_POINTS). 게임은 멈추지 않는다.
## 무기·패시브는 판 중에 떨어지는 기술서·부적(Loot)으로만 얻는다 (2026-12-09 난이도 개편)
func _on_level() -> void:
	var before: Dictionary = stats_now.duplicate()
	_recalc()  # 늘어난 최대 체력만큼은 _recalc가 채운다
	php = minf(max_hp, php + max_hp * 0.05)
	var parts: Array[String] = []
	for k in Data.CORE_STATS:
		var d := int(floor(float(stats_now.get(k, 0.0)))) - int(floor(float(before.get(k, 0.0))))
		if d > 0:
			parts.append("%s +%d" % [tr(Data.STAT_NAMES[k]), d])
	sfx.skill("lvup", "levelup", -3.0, 700)  # 레벨 업 징글(Ovani), 연달아 오르면 0.7초에 한 번
	_levelup_fx()
	iframes = maxf(iframes, 0.3)
	ui.level_banner(plevel, "  ".join(parts))
	_guard_up(true)
	if grow_due(char_id, plevel) and not dbg_no_grow:
		sp_pts += 1
		if int(Save.settings.get("stat_opened", 0)) == 0 and sp_pts == 1 and not bot:
			toast(tr("강화 점수를 얻었다! 오른쪽 위 [강화]를 눌러 보세요"), Color(1.0, 0.9, 0.4))


## 수호 칼날(2026-12-13 너무 어렵다, 레벨이 오르면 회전 검 같은 근접 기본 기술): GUARD_LV부터 몸 둘레를 도는 칼날.
## 6레벨마다 칼날 Lv +1(최대 8), GUARD_EVO 레벨에 진화(칼날 8개, 넓고 세게). 직업마다 칼날에 직업 색이 섞인다
const GUARD_LV := 4
const GUARD_STEP := 6
const GUARD_EVO := 40
func guard_level(l: int) -> int:
	return 0 if l < GUARD_LV else mini(Data.WEAPON_MAX, 1 + (l - GUARD_LV) / GUARD_STEP)


## 수호 칼날 시전(2026-12-16 "왜 도는지 모르게 갑자기 돈다, 별도 버튼으로 시전하고 시간이 있게"):
## 레벨로 얻은 칼날 Lv(guard_lvl)은 그대로, 버튼(ui.set_guard, 키 G)을 누르면 GUARD_DUR초 동안만 돈다. 쿨타임은 시전부터 GUARD_CD초
const GUARD_DUR := 8.0
const GUARD_DUR_LV := 0.5
const GUARD_CD := 20.0
var guard_lvl := 0
var guard_t := 0.0
var guard_cd := 0.0
var guard_dur := GUARD_DUR


func _guard_apply() -> void:
	var on := guard_t > 0.0
	weapons.guard_lv = guard_lvl if on else 0
	weapons.guard_evo = on and plevel >= GUARD_EVO


func guard_ready() -> bool:
	return guard_lvl > 0 and guard_t <= 0.0 and guard_cd <= 0.0 and not guard_pick_due


func cast_guard() -> bool:
	if not guard_ready() or state != State.PLAYING or actives.spinning():
		return false
	guard_dur = GUARD_DUR + GUARD_DUR_LV * float(guard_lvl - 1)
	guard_t = guard_dur
	guard_cd = GUARD_CD
	_guard_apply()
	var col: Color = weapons.guard_col
	hero_play("cast", true)
	hero_kick("raise")
	fx_play(true, [["fx_guard_summon", 1.5], ["fx_evolve", 1.3], ["fx_hit_ring", 2.0, col]], ppos - Vector2(0, 14), 45.0, 0.0, 1.0, 0.0, 0.0, 1, true)
	skills.rings.add(ppos, 70.0, 16.0, 0.35, Color(col, 0.9), 6.0)
	skills.rings.add(ppos, 16.0, 90.0, 0.45, Color(col, 0.7), 4.0, 0.12)
	sfx.skill("evo", "levelup", -6.0)
	return true


## 수호 칼날 버튼 아이콘: 정식 그림(docs/atlas/66 guard_ui)이 있으면 그것, 없으면 예전 유물 그림
func _guard_icon() -> String:
	var ic := "icon_guard_orb" if char_id == "mage" else "icon_guard_blade"
	if atlas.has_frame(ic):
		return ic
	return "icon_orb" if char_id == "mage" else "icon_orbit_blade"


func _guard_tick(dt: float) -> void:
	guard_cd = maxf(0.0, guard_cd - dt)
	if guard_t > 0.0:
		guard_t -= dt
		if guard_t <= 0.0:
			guard_t = 0.0
			_guard_apply()
			fx_play(true, [["fx_guard_end", 1.4], ["fx_hit_ring", 1.4, Color(weapons.guard_col, 0.7)]], ppos - Vector2(0, 14), 50.0)
	if guard_lvl > 0 and (bot or autopick) and guard_ready() and monsters.nearest(ppos.x, ppos.y, 160.0) >= 0:
		cast_guard()


func _guard_up(say: bool) -> void:
	var gl := guard_level(plevel)
	var was: int = guard_lvl
	guard_lvl = gl
	weapons.guard_col = Color.WHITE.lerp(crit_col, 0.35)
	_guard_apply()
	if gl > 0 and was == 0 and char_id == "mage" and weapons.guard_elem == 0:
		guard_pick_due = true  # 마법사는 칼 대신 원소 구슬: 고르기 창(_guard_pick)
	elif say and gl > 0 and was == 0 and not bot:
		toast(tr("수호 칼날 버튼이 생겼다! 누르면 잠시 칼날이 몸을 지킨다"), Color(0.6, 0.95, 1.0))
	elif say and plevel == GUARD_EVO and not bot:
		toast(tr("수호 칼날 진화!"), Color(1.0, 0.85, 0.4))


## 마법사 수호 원소 고르기(2026-12-13 마법사는 도는 게 왜 칼이냐, 원소 중 하나를 고르게): 불·얼음·번개 구슬
var guard_pick_due := false
func _guard_pick() -> void:
	guard_pick_due = false
	state = State.LEVELUP
	actives.asking = true
	var defs := [
		[1, "화염 구슬", "맞은 적에게 불 원소. 다른 원소와 만나면 원소 반응", "icon_fireball", Color(1.0, 0.55, 0.25)],
		[2, "서리 구슬", "맞은 적에게 얼음 원소. 느려지고 얼어붙는다", "icon_frost", Color(0.5, 0.85, 1.0)],
		[3, "번개 구슬", "맞은 적에게 번개 원소. 감전되어 주변으로 튄다", "icon_lightning", Color(1.0, 0.92, 0.35)],
	]
	var cards: Array = []
	for d in defs:
		cards.append({"kind": "guard", "id": d[0], "icon": d[3] if atlas.has_frame(d[3]) else "icon_orb", "color": Color.WHITE,
			"title": tr(d[1]), "desc": tr(d[2]) + "\n" + tr("몸 둘레를 돈다. 레벨이 오를수록 늘어난다"), "foot": ""})
	sfx.skill("card_open", "levelup", -3.0)
	ui.level_up(cards, func(c: Dictionary):
		actives.asking = false
		weapons.guard_elem = int(c["id"])
		toast(tr("수호 원소: %s") % c["title"], Color(0.75, 0.6, 1.0))
		fx_over.play("fx_evolve", ppos - Vector2(0, 14), 90.0, 1.6, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 1, 1.0, true)
		state = State.PLAYING
		iframes = maxf(iframes, 1.0), tr("수호 원소 고르기"))


## 강화 점수를 받는 레벨(2026-12-13, 레벨마다 주니 너무 쉽다): 직업마다 정해진 레벨에서만(Data.CLASS_GROW_LV).
## 표의 마지막 레벨 뒤로는 GROW_LATE_STEP 레벨마다 하나
const GROW_LATE_STEP := 8
static func grow_due(cls: String, l: int) -> bool:
	var t: Array = Data.CLASS_GROW_LV.get(cls, Data.CLASS_GROW_LV["warrior"])
	if t.has(l):
		return true
	var last: int = t[t.size() - 1]
	return l > last and (l - last) % GROW_LATE_STEP == 0


## 다음에 강화 점수를 받는 레벨
static func grow_next(cls: String, l: int) -> int:
	for k in range(l + 1, l + 200):
		if grow_due(cls, k):
			return k
	return 0


## 강화 점수 (2026-12-10, 레벨업 카드 대신). 레벨이 오르면 점수를 받고, 판 중 '강화' 버튼으로 기본 공격·기술·궁극기에 쓴다.
## 지금 레벨에 따라 올릴 수 있는 한도가 있다: 기본 공격 Lv = 1 + 레벨/3, 새 기본 공격은 5레벨마다 1개, 기술 Lv = 1 + 레벨/4, 궁극기 Lv = 레벨/6
const SP_W_STEP := 3
const SP_NEW_STEP := 5
const SP_S_STEP := 4
const SP_U_STEP := 6


func _class_owned() -> int:
	var n := 0
	for id in Data.weapon_pool(char_id):
		if weapons.level(id) > 0:
			n += 1
	return n


## 강화 창 줄: {key, icon, icon_color, name, lv, max, desc, ok, why, group}
func sp_rows() -> Array:
	var out: Array = []
	for id in (Data.WEAPON_IDS if dbg_no_class else Data.weapon_pool(char_id)):
		var lv := weapons.level(id)
		var nm := tr(Data.WEAPONS[id]["name"])
		var r := {"key": "w:" + id, "group": tr("기본 공격"), "icon": _weapon_icon(id), "icon_color": Data.WEAPONS[id].get("color", Color.WHITE),
			"name": nm, "lv": lv, "max": Data.WEAPON_MAX}
		if lv == 0:
			var need := SP_NEW_STEP * _class_owned()
			r["desc"] = tr("새로 배우기") + ": " + tr(Data.WEAPONS[id]["desc"])
			r["ok"] = plevel >= need and weapons.owned.size() < 6
			r["why"] = tr("레벨 %d에 배울 수 있음") % need
		elif lv >= Data.WEAPON_MAX:
			r["desc"] = tr("최고 레벨")
			r["ok"] = false
			r["why"] = ""
		else:
			var d := tr(Data.weapon_level_desc(id, lv + 1))
			if lv + 1 == Data.WEAPON_MAX and Data.EVO.has(id):
				d += "  " + tr("다음: ★ 진화 %s") % tr(Data.EVO[id]["name"])
			r["desc"] = "Lv%d: %s" % [lv + 1, d]
			var need := SP_W_STEP * lv
			r["ok"] = plevel >= need
			r["why"] = tr("레벨 %d에 올릴 수 있음") % need
		out.append(r)
	for k in actives.defs.size():
		var d: Dictionary = actives.defs[k]
		if d["id"] == "":
			out.append({"key": "s:%d" % k, "group": tr("기술"), "icon": "icon_lock" if atlas.has_frame("icon_lock") else "icon_might", "icon_color": Color(1, 1, 1, 0.35),
				"name": tr("기술 %d") % (k + 1), "lv": 0, "max": Actives.SLV_MAX, "desc": "", "ok": false,
				"why": tr("레벨 %d에 열림") % int(actives.lv["open"][k])})
			continue
		var sl: int = int(actives.slv[k])
		var r := {"key": "s:%d" % k, "group": tr("기술"), "icon": _skill_icon(d), "icon_color": _skill_icon_color(d),
			"name": tr(actives.skill_name(k)), "lv": sl, "max": Actives.SLV_MAX}
		if sl >= Actives.SLV_MAX:
			r["desc"] = tr("최고 레벨")
			r["ok"] = false
			r["why"] = ""
		else:
			var tag := ""
			if sl + 1 == Actives.SLV_EVO:
				tag = "★ "
			elif sl + 1 == Actives.SLV_MAX:
				tag = "★★ "
			r["desc"] = "Lv%d: %s%s" % [sl + 1, tag, actives.level_desc(k, sl + 1)]
			var need := SP_S_STEP * sl
			r["ok"] = plevel >= need
			r["why"] = tr("레벨 %d에 올릴 수 있음") % need
		out.append(r)
	if skills.ult != "":
		var u: String = skills.ult
		var ul: int = skills.ult_lv
		var ic := "ult_icon_" + u
		var r := {"key": "u", "group": tr("궁극기"), "icon": ic if atlas.has_frame(ic) else "icon_might", "icon_color": Color.WHITE,
			"name": tr(Data.ULTS[u]["name"]), "lv": ul, "max": Skills.ULT_LV_MAX}
		if ul >= Skills.ULT_LV_MAX:
			r["desc"] = tr("최고 레벨")
			r["ok"] = false
			r["why"] = ""
		else:
			var d := tr("위력 +15%, 쿨타임 -6%")
			if ul + 1 == 3:
				d += ", " + tr("판마다 사용 +1회")
			if ul + 1 == Skills.ULT_LV_MAX and Data.ULT_EVO.has(u):
				d += ", ★ " + tr("진화: %s") % tr(Data.ULT_EVO[u]["name"])
			r["desc"] = "Lv%d: %s" % [ul + 1, d]
			var need := SP_U_STEP * (ul + 1)
			r["ok"] = plevel >= need
			r["why"] = tr("레벨 %d에 올릴 수 있음") % need
		out.append(r)
	return out


## 강화 점수 하나를 쓴다. 성공하면 true
func sp_apply(key: String, quiet: bool = false) -> bool:
	if sp_pts <= 0:
		return false
	var row: Dictionary = {}
	for r in sp_rows():
		if r["key"] == key:
			row = r
	if row.is_empty() or not bool(row["ok"]):
		return false
	sp_pts -= 1
	var msg := ""
	if key.begins_with("w:"):
		var id := key.substr(2)
		var lv0 := weapons.level(id)
		_apply_choice({"kind": "weapon", "id": id})
		var nm := tr(Data.WEAPONS[id]["name"])
		msg = (tr("새 무기: %s") % nm) if lv0 == 0 else "%s Lv%d" % [nm, lv0 + 1]
	elif key.begins_with("s:"):
		var k := int(key.substr(2))
		actives.level_up(k)
		msg = "%s Lv%d" % [tr(actives.skill_name(k)), int(actives.slv[k])]
	else:
		skills.ult_lv += 1
		if skills.ult_lv == 3:
			skills.ult_charges += 1
		if skills.ult_lv == Skills.ULT_LV_MAX and not actives.ult_evo:
			actives.evolve_ult()
		msg = "%s Lv%d" % [tr(Data.ULTS[skills.ult]["name"]), skills.ult_lv]
	if log_on:
		print("  GROW %s t=%ds" % [msg, int(time)])
	if not quiet:
		toast(msg, Color(1.0, 0.86, 0.3))
	fx_over.play("fx_evolve", ppos - Vector2(0, 14), 90.0, 1.4, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 1, 1.0, true)
	sfx.skill("card_pick", "levelup", -3.0)
	return true


## 봇·자동 고르기: 올릴 수 있는 것 중 무작위로 하나
func _sp_auto() -> void:
	var ok: Array = []
	for r in sp_rows():
		if bool(r["ok"]):
			ok.append(r["key"])
	if ok.is_empty():
		return
	sp_apply(ok[randi() % ok.size()], true)


## 강화 창 (게임이 멈춘다)
func _open_stat() -> void:
	if state != State.PLAYING:
		return
	state = State.PAUSED
	joy_active = false
	joy_vec = Vector2.ZERO
	if not bot:
		Save.settings["stat_opened"] = int(Save.settings.get("stat_opened", 0)) + 1
	_show_stat()


func _show_stat() -> void:
	ui.stat_panel(sp_pts, plevel, grow_next(char_id, plevel), sp_rows(), func(key: String):
		sp_apply(key)
		_show_stat(), _resume)


## 떨어질 강화 하나를 고른다: {"kind": "tome"(직업 무기)|"charm"(패시브), "id"}. 더 올릴 것이 없으면 빈 사전.
func _roll_upgrade() -> Dictionary:
	var ws: Array = []
	for id in (Data.WEAPON_IDS if dbg_no_class else Data.weapon_pool(char_id)):
		var lv := weapons.level(id)
		if lv >= Data.WEAPON_MAX or (lv == 0 and weapons.owned.size() >= 6):
			continue
		ws.append(id)
	var ps: Array = []
	for id in Data.PASSIVE_IDS:
		if int(passives.get(id, 0)) < int(Data.PASSIVES[id]["max"]):
			ps.append(id)
	if ws.is_empty() and ps.is_empty():
		return {}
	if not ws.is_empty() and (ps.is_empty() or randf() < Loot.TOME_SHARE):
		return {"kind": "tome", "id": ws[randi() % ws.size()]}
	return {"kind": "charm", "id": ps[randi() % ps.size()]}


## 기술서·부적을 주웠을 때 (Loot._take). 그사이 최대가 됐으면 다른 것으로 바꾼다. 아무것도 없으면 체력 회복 + 골드.
func _apply_upgrade(kind: String, id: String) -> void:
	var ok := false
	if kind == "tome":
		var lv := weapons.level(id)
		ok = lv < Data.WEAPON_MAX and not (lv == 0 and weapons.owned.size() >= 6)
	elif kind == "charm":
		ok = Data.PASSIVES.has(id) and int(passives.get(id, 0)) < int(Data.PASSIVES[id]["max"])
	if not ok:
		var r := _roll_upgrade()
		if r.is_empty():
			php = minf(max_hp, php + max_hp * 0.2)
			_heal_fx()
			return
		kind = r["kind"]
		id = r["id"]
	sfx.chest()
	fx_over.play("fx_levelup_ring", ppos + Vector2(0, HERO_FEET), 60.0, 0.9, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 1, 1.0, true)
	if kind == "tome":
		var lv0 := weapons.level(id)
		_apply_choice({"kind": "weapon", "id": id})
		var nm := TranslationServer.translate(Data.WEAPONS[id]["name"])
		toast((TranslationServer.translate("기술서: %s 습득!") % nm) if lv0 == 0 else (TranslationServer.translate("기술서: %s Lv%d") % [nm, lv0 + 1]), Color(0.75, 0.85, 1.0))
	else:
		var lvp := int(passives.get(id, 0)) + 1
		_apply_choice({"kind": "passive", "id": id})
		toast(TranslationServer.translate("부적: %s Lv%d") % [TranslationServer.translate(Data.PASSIVES[id]["name"]), lvp], Data.PASSIVES[id].get("color", Color.WHITE))


func _apply_choice(c: Dictionary) -> void:
	match c["kind"]:
		"weapon":
			weapons.add(c["id"])
			loadout_dirty = true
			if weapons.level(c["id"]) >= Data.WEAPON_MAX:
				Ach.unlock("max_weapon")
		_:
			var id: String = c["id"]
			passives[id] = int(passives.get(id, 0)) + 1
			_recalc()
			loadout_dirty = true
			if id == "vitality":
				php = minf(max_hp, php + 40.0)
				_heal_fx()


# ---------- 스폰 ----------
## 난이도 곡선 (값이 작을수록 어렵다). 봇 측정: tools/README 대신 README의 밸런스 측정 항목 참고
const DIFF_HP_T := 210.0
## 진화가 모이는 8분 이후에만 체력을 추가로 가파르게 올린다
const DIFF_LATE_START := 480.0
const DIFF_LATE_K := 3.0
const DIFF_DMG_T := 200.0
## 몬스터 공격력 전체 배율 (2026-12-09 난이도 개편)
const DIFF_DMG_K := 1.5


## 일반 몬스터 체력 배율. 후반 플레이어 성장이 직선보다 빨라서, 시간에 따라 가파르게 늘린다(5분 약 5배, 8분 약 15배, 10분 약 39배, 12분 약 95배).
func hp_mult() -> float:
	var late := maxf(0.0, time - DIFF_LATE_START) / 60.0
	return (1.0 + time / 200.0 + pow(time / DIFF_HP_T, 3.0) + DIFF_LATE_K * late * late) * float(Data.STAGES[stage - 1]["hp"]) * events.hp_k() * stage_ease(STAGE_EASE_HP) * mk("hp")


## 뒤 스테이지 완화(2026-12-14): 판 중 레벨 폭주(경험치 곡선, 레벨당 능력치 감소)를 막은 만큼 뒤 스테이지 몬스터를 덜어 준다.
## 6스테이지까지는 그대로, 24스테이지에서 체력 x0.75, 공격 x0.82. 공격은 5·6장에서 더 줄어 36스테이지 x0.70(STAGE_EASE_DMG2).
## 봇 측정: 이 완화가 없으면 24스테이지 7/10, 36스테이지 3/10. 5·6장 추가 완화 없이 36스테이지 4/10(5~8분 사망), 0.15일 때 5/10, 0.25일 때 3/10(2판씩이라 편차가 큼)
const STAGE_EASE_HP := 0.25
const STAGE_EASE_DMG := 0.18
const STAGE_EASE_DMG2 := 0.15
func stage_ease(k: float) -> float:
	return 1.0 - k * clampf(float(stage - 6) / 18.0, 0.0, 1.0)
func stage_ease_dmg() -> float:
	return stage_ease(STAGE_EASE_DMG) * (1.0 - STAGE_EASE_DMG2 * clampf(float(stage - 24) / 12.0, 0.0, 1.0))


## 보스 체력 추가 배율 (2026-12-09 난이도 개편: 보스가 너무 빨리 죽었다)
const BOSS_HP_K := 1.7
## 보스 체력 배율: 스테이지별 목표 체력(Data.BOSS_HP) ÷ 그 보스의 기본 체력
func boss_hp_mult() -> float:
	var b: int = Data.STAGES[stage - 1]["boss"]
	return Data.BOSS_HP[stage - 1] / Data.MON_HP[Data.BOSS_FIRST + b] * BOSS_HP_K * stage_ease(STAGE_EASE_HP) * mk("hp")


## 몬스터 공격력 배율 (접촉, 보스 탄환). 후반 체력과 회복이 늘어난 주인공에게도 위협이 되도록 시간에 비례해 늘린다.
func dmg_mult() -> float:
	return DIFF_DMG_K * (1.0 + time / DIFF_DMG_T) * float(Data.STAGES[stage - 1]["dmg"]) * stage_ease_dmg() * mk("dmg")


## 판 종류(오늘의 던전, 탑)가 곱하는 값. 보통 판은 모두 1
func mk(key: String) -> float:
	return float(mode_k.get(key, 1.0))


## 보스가 나오는 처치 목표 (탑은 절반)
func kill_goal() -> int:
	return maxi(10, int(int(Data.STAGES[stage - 1]["kills"]) * mk("kills")))


## 보스 기술(서리, 독)에 맞으면 잠시 느려진다
func slow_player(sec: float) -> void:
	pslow_t = maxf(pslow_t, sec)


func _spawn_ring(count: int, ring: bool) -> void:
	var r0 := view_radius()
	var hp_mult := hp_mult()
	var elig: Array[int] = []
	var total := 0.0
	_shooter_k = _shooter_scale()
	for t in _stage_mons():
		elig.append(t)
		total += _spawn_w(t)
	for k in count:
		var a := (float(k) / count) * TAU if ring else randf() * TAU
		var r := r0 + (0.0 if ring else randf() * 120.0)
		var roll := randf() * total
		var t := elig[0]
		for e in elig:
			roll -= _spawn_w(e)
			if roll <= 0.0:
				t = e
				break
		monsters.spawn(t, ppos + Vector2(cos(a), sin(a)) * r, hp_mult, false)


## 쏘는 몬스터는 덜 나온다(2026-12-11 사용자 요청: 근접이 더 많고 원거리는 줄이기).
## 2026-12-13 "아직 원거리가 많다": 스테이지마다 6~39%였다 → 어느 스테이지든 쏘는 몬스터가 SHOOTER_SHARE 이하가 되게 비중을 줄인다
const SHOOTER_SPAWN := 0.55
const SHOOTER_SHARE := 0.12
var _shooter_k := 1.0


## 이 스테이지 몬스터 목록에서 쏘는 몬스터 몫이 SHOOTER_SHARE를 넘으면 그만큼 줄이는 배율
func _shooter_scale() -> float:
	var mel := 0.0
	var sho := 0.0
	for t in _stage_mons():
		if MobAI.SHOOTERS.has(t):
			sho += Data.MON_WEIGHT[t] * SHOOTER_SPAWN
		else:
			mel += Data.MON_WEIGHT[t]
	if sho <= 0.0 or mel <= 0.0:
		return 1.0
	return minf(1.0, SHOOTER_SHARE * mel / ((1.0 - SHOOTER_SHARE) * sho))


func _spawn_w(t: int) -> float:
	return Data.MON_WEIGHT[t] * (SHOOTER_SPAWN * _shooter_k if MobAI.SHOOTERS.has(t) else 1.0)


## 보스가 나오면 궁극기를 바로 쓸 수 있게 한다 (궁극기 쿨타임이 길어서 보스마다 쓸 수단을 보장)
func _ult_ready_for_boss() -> void:
	if skills.ult == "":
		return
	skills.ult_cd = 0.0
	skills.add_charge(1, "보스 출현! 궁극기 +1회")


## 화면에 유지하는 몬스터 수 = (SPAWN_BASE + SPAWN_LIN × 초 + SPAWN_SQ × 초²) × 대군 변이.
## 예전 12 + 0.0028t²는 초반이 텅 비어 너무 쉬웠고(2026-12-09 오전), 30 + 0.22t는 처음부터 많아 어려웠다(같은 날 오후) → 8 + 0.15t
const SPAWN_BASE := 8.0
const SPAWN_LIN := 0.15
const SPAWN_SQ := 0.0024
## 일반 몬스터 속도: 처음 SPD_START배에서 SPD_RAMP초에 걸쳐 SPD_END배로(빨라서 어렵다는 피드백, 2026-12-09)
const SPD_START := 0.63  # 2026-12-09: 0.72 → 0.63 (×0.88)
const SPD_END := 0.79  # 0.9 → 0.79
const SPD_RAMP := 480.0


func _director(dt: float) -> void:
	monsters.set_speed_k(lerpf(SPD_START, SPD_END, clampf(time / SPD_RAMP, 0.0, 1.0)) * fun.speed_k() * mk("mspeed"))
	var rate := Data.stage_mod(stage, "rate") * events.spawn_k() * fun.spawn_k() * mk("spawn")
	var target := stress if stress > 0 else mini(Cfg.MAX_MONSTERS - 60, int((SPAWN_BASE + SPAWN_LIN * time + SPAWN_SQ * time * time) * rate))
	var need := target - monsters.n
	if need > 0:
		_spawn_ring(mini(need, 80 if stress > 0 else 14), false)
	wave_timer -= dt
	if wave_timer <= 0.0:
		wave_timer = 40.0
		_spawn_ring(mini(220, int((20 + int(time / 4.5)) * rate)), true)
	elite_timer -= dt
	if elite_timer <= 0.0:
		elite_timer = maxf(30.0, 75.0 - time / 20.0) / Data.stage_mod(stage, "elite")
		var elig := _stage_mons()
		# 정예는 근접 몬스터로 (쏘는 정예는 열에 하나)
		var mel: Array = elig.filter(func(e): return not MobAI.SHOOTERS.has(e))
		if not mel.is_empty() and randf() < 0.9:
			elig.assign(mel)
		var a := randf() * TAU
		monsters.spawn(elig[randi() % elig.size()], ppos + Vector2(cos(a), sin(a)) * (view_radius() + 10.0), hp_mult(), true)
	var stg: Dictionary = Data.STAGES[stage - 1]
	# 중간 보스: 처치 목표의 절반에서 한 번
	if not midboss.done and stress <= 0 and kills >= kill_goal() / 2:
		var mt := Data.stage_mid(stage)
		if mt >= 0:
			midboss.spawn(mt)
		else:
			midboss.done = true
	if not boss_done and not boss.active and (kills >= kill_goal() or time >= float(stg["boss_t"]) + Data.BOSS_LATE):
		boss_done = true
		boss.announce(int(Data.STAGES[stage - 1]["boss"]))
		_ult_ready_for_boss()


## 지금 나올 수 있는 일반 몬스터: 스테이지 목록 중 등장 시간이 된 것. 목록의 앞 두 종은 처음부터 나온다.
func _stage_mons() -> Array[int]:
	var out: Array[int] = []
	var mons: Array = Data.STAGES[stage - 1]["mons"]
	for j in mons.size():
		var t: int = mons[j]
		if j < 2 or Data.MON_MINT[t] * 0.6 <= time:
			out.append(t)
	return out


# ---------- 메인 루프 ----------
func _process(delta: float) -> void:
	elapsed += delta
	frames += 1
	fps += (1.0 / maxf(delta, 0.001) - fps) * 0.05
	var dt_c := minf(delta, 1.0 / 20.0)
	ach_t += delta
	# 안전망: 카드 화면(LEVELUP)인데 화면이 숨겨졌거나 고를 것이 없으면 영원히 멈춘다(드물게 겹칠 때). 1초 뒤 판을 이어 간다.
	if state == State.LEVELUP and (not ui.overlay.visible or (ui.choice_count <= 0 and not ui.pick_cb.is_valid())):
		stuck_t += delta
		if stuck_t > 1.0:
			if log_on:
				print("  UNSTUCK t=%ds overlay=%s choices=%d asking=%s" % [int(time), ui.overlay.visible, ui.choice_count, actives.asking])
			stuck_t = 0.0
			ui.hide_overlay()
			actives.asking = false
			state = State.PLAYING
			iframes = maxf(iframes, 1.0)
	else:
		stuck_t = 0.0
	if state == State.PLAYING:
		autosave_t += delta
		if autosave_t >= 30.0:
			autosave_t = 0.0
			_bank_run()
	if ach_t >= 1.0 and state == State.PLAYING:
		ach_t = 0.0
		Ach.check(_ach_ctx())
		if spirit_id != "":
			loadout_dirty = true  # 정령 소환/대기 초 표시

	_gold_sound()
	var t0 := Time.get_ticks_usec()
	if state == State.PLAYING:
		bgm.set_low_hp(php < max_hp * Bgm.LOW_HP_RATIO)
		var dt := dt_c
		if fx.hitstop > 0.0:
			fx.hitstop -= delta
			dt = 0.0
		if slowmo_t > 0.0:
			slowmo_t -= delta
			dt *= 0.2
		if dt > 0.0:
			_simulate(dt)
		fx.update(dt, delta)
		if state == State.PLAYING:
			var evo := _evo_list()
			if not evo.is_empty():
				_open_evolve(evo)
		if state == State.PLAYING:
			var card := actives.next_card()
			if not card.is_empty():
				_open_skill_card(card)
		if state == State.PLAYING and sp_pts > 0 and (autopick or bot):
			_sp_auto()
		if state == State.PLAYING and guard_pick_due:
			_guard_pick()
	elif state == State.DEAD:
		fx.update(dt_c * 0.3, delta)
	elif state == State.DYING:
		_update_dying(delta)
	elif state == State.LEVELUP and autopick:
		ui.pick(randi() % maxi(1, ui.choice_count) if actives.asking else 0)
	var t1 := Time.get_ticks_usec()

	_render(delta)
	var t2 := Time.get_ticks_usec()
	if state == State.PLAYING:
		var vp := get_viewport().get_viewport_rid()
		r_cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu()
		r_gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		r_n += 1
		proc_ms += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		perf_sim += (t1 - t0) / 1000.0
		perf_render += (t2 - t1) / 1000.0
		perf_frames += 1

	if loadout_dirty:
		loadout_dirty = false
		ui.set_loadout(_loadout_text())
		ui.set_equipment(equip, equip_u)
	ui.update_hud(php, max_hp, pxp, float(Data.xp_needed(plevel)), plevel, time, kills, run_gold)
	# 강화 안내(2026-12-13 계속 떠 있어 거슬린다): 새 점수를 받으면 잠깐(SP_HINT_SHOW초), 안 쓰고 두면 SP_HINT_GAP초마다 잠깐.
	# 강화 창을 처음 몇 번 열기 전에는 간격을 줄인다
	if sp_pts > sp_last:
		sp_hint_t = SP_HINT_SHOW
		sp_idle = 0.0
	sp_last = sp_pts
	if sp_pts > 0:
		sp_idle += delta
		var gap := SP_HINT_GAP * (0.5 if int(Save.settings.get("stat_opened", 0)) < 3 else 1.0)
		if sp_idle >= gap:
			sp_idle = 0.0
			sp_hint_t = SP_HINT_SHOW
	else:
		sp_idle = 0.0
		sp_hint_t = 0.0
	sp_hint_t = maxf(0.0, sp_hint_t - delta)
	ui.set_sp(sp_pts, not bot and state == State.PLAYING and sp_hint_t > 0.0)
	ui.set_joystick(joy_active, joy_base, joy_vec * 55.0)
	if state != State.TITLE:
		var gg := cls.gauge()
		ui.set_class_gauge(gg[0], gg[1], gg[2], gg[3], CLASS_GAUGE_ICON.get(cls.id, ""))
		ui.set_special(tr(ClassSys.SPECIAL.get(cls.id, "")) if ClassSys.SPECIAL.has(cls.id) and not dbg_no_class else "", cls.special_ratio(), cls.special_ready(), gg[2], cls.special_icon())
		ui.set_raise(cls.raise_info())
		var gname := (tr("원소 구슬") if char_id == "mage" else tr("수호 칼날")) if guard_lvl > 0 and state != State.TITLE else ""
		ui.set_guard(gname, guard_cd / GUARD_CD, guard_ready(), guard_t / maxf(guard_dur, 0.01), guard_cd, weapons.guard_col,
			_guard_icon())
		if state == State.PLAYING and (bot or autopick) and cls.special_ready():
			cls.cast_special()
		var stg: Dictionary = Data.STAGES[stage - 1]
		if boss.active or boss_done:
			ui.set_objective("", 0.0)
		else:
			var need := kill_goal()
			ui.set_objective(tr("목표: 처치 %d / %d → 보스") % [mini(kills, need), need], float(kills) / float(need))
		ui.set_ult(TranslationServer.translate(Data.ULTS[skills.ult]["name"]) if skills.ult != "" else "", skills.ratio(), skills.is_ready(), skills.ult_t > 0.0, elapsed, skills.ult, skills.ult_cd, skills.ult_charges)
		ui.set_skills(actives.defs, actives.cd, actives, elapsed)
		if actives.res_kind != "":
			var rd: Dictionary = Data.RESOURCES[actives.res_kind]
			var extra := ("  " + tr("물약 %d") % actives.potions) if actives.potions > 0 else ""
			ui.set_res(tr(rd["name"]), actives.res / actives.res_max, rd["color"], (tr("가득!") if actives.full else "%d/%d" % [int(actives.res), int(actives.res_max)]) + extra, actives.starving())
		else:
			ui.set_res("", 0.0, Color.WHITE, "")
	ui.set_debug("%d fps | monsters %d | fx %d" % [roundi(fps), monsters.n, fx.n])

	if log_on and state == State.PLAYING:
		hp_low = minf(hp_low, php / maxf(1.0, max_hp))
	if log_on and state == State.PLAYING and time >= log_next:
		log_next += 60.0
		var ws := ""
		for w in weapons.owned:
			ws += "%s%d%s " % [w["id"].substr(0, 2), w["lvl"], "*" if w["evo"] else ""]
		var bi := boss.find() if boss.active else -1
		if bi >= 0:
			ws += "boss=%d%% d=%d " % [int(100.0 * monsters.hp[bi] / boss.max_hp), int((monsters.pos[bi] - ppos).length())]
		print("t=%4ds lv=%2d hp=%3d/%3d kills=%5d mon=%4d gold=%4d eq=%d w=%s pot=%d/%d" % [int(time), plevel, int(php), int(max_hp), kills, monsters.n, run_gold, equip.size(), ws, loot.heals_got, loot.potions_got])
		# 힘 지표: 일반 몬스터에 실제로 들어간 피해(초당), 공격력 배율, 몬스터 체력 배율, 둘의 비(판 중 내 힘이 몬스터보다 얼마나 빨리 크는지)
		# frac = 한 대가 일반 몬스터 최대 체력의 몇 배인지(평균, 4에서 자름), kph = 한 대로 죽은 비율
		print("PWR t=%d lv=%d might=%.2f dps=%d hpm=%.2f ratio=%.1f frac=%.2f kph=%.2f sp=%d" % [int(time), plevel, might, int(dmg_log / 60.0), hp_mult(),
			dmg_log / 60.0 / maxf(hp_mult(), 0.01), frac_log / maxf(hit_log, 1.0), kill_log / maxf(hit_log, 1.0), sp_pts])
		dmg_log = 0.0
		hit_log = 0.0
		frac_log = 0.0
		kill_log = 0.0
	if dbg_hp > 0.0 and state == State.PLAYING:
		php = max_hp * dbg_hp
	if die_at > 0.0 and frames > 60 and state == State.PLAYING:
		die_at = 0.0
		_start_dying()
	if shot_dir != "" and frames > 60 and frames % int(shot_every * 60.0) == 0:
		shot_n += 1
		get_viewport().get_texture().get_image().save_png("%s/s%03d.png" % [shot_dir, shot_n])
	if shot_path != "" and frames > 60 + int(shot_at * 60.0):
		get_viewport().get_texture().get_image().save_png(shot_path)
		shot_path = ""
		if ui_audit:
			_ui_audit()
	if quit_at > 0.0 and elapsed >= quit_at:
		if perf_frames > 0:
			var parts := ""
			for k in pb:
				parts += " %s=%.2f" % [k, pb[k] / perf_frames]
			print("PARTS" + parts)
			print("RENDER cpu=%.2fms gpu=%.2fms process(all nodes)=%.2fms" % [r_cpu / maxf(r_n, 1), r_gpu / maxf(r_n, 1), proc_ms / maxf(r_n, 1)])
			print("ENGINE process=%.2fms drawcalls=%d prims=%d objects=%d" % [Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)])
			print("PERF frames=%d monsters=%d sim=%.2fms render=%.2fms fps=%.0f" % [perf_frames, monsters.n, perf_sim / perf_frames, perf_render / perf_frames, fps])
			print("WTECH %s uses=%d shakes=%d crit=%d" % [wtech.kind, wtech.uses, fx.shakes, fx.shakes_crit])
		get_tree().quit()


func _lap(key: String) -> void:
	var now := Time.get_ticks_usec()
	pb[key] = float(pb.get(key, 0.0)) + (now - pt) / 1000.0
	pt = now


func _simulate(dt: float) -> void:
	pt = Time.get_ticks_usec()
	time += dt
	_guard_tick(dt)
	var mv := _move_input()
	pmoving = mv != Vector2.ZERO
	if pmoving:
		ppos += mv * Cfg.PLAYER_SPEED * haste * (0.6 if pslow_t > 0.0 else 1.0) * dt
		if absf(mv.x) > 0.1 and face_lock <= 0.0:
			pface = 1.0 if mv.x > 0.0 else -1.0
		panim += dt * 9.0
		dust_t -= dt
		if dust_t <= 0.0:
			dust_t = 0.16
			fx_under.play("fx_run_dust", ppos + Vector2(-pface * 8.0, HERO_FEET), 75.0, 1.2)
	if pflash > 0.0:
		pflash -= dt
	# 피격 붉은 가장자리: 빠르게 사라진다. 체력 35% 아래면 심장처럼 고동치고(낮을수록 진하고 빠르게) 박동 진동
	hurt_fx = maxf(0.0, hurt_fx - dt * 1.6)
	var low := 0.0
	var low_lv := -1.0
	var low_beat := 0.0
	if php < max_hp * 0.35 and php > 0.0 and state == State.PLAYING:
		var d := 1.0 - php / (max_hp * 0.35)   # 0(35%) ~ 1(0%)
		var period := lerpf(1.0, 0.5, d)
		var ph := fmod(time, period) / period
		var pulse := exp(-ph * 9.0) + 0.6 * exp(-absf(ph - 0.22) * 30.0)   # 두 번 뛰는 심장
		low = 0.18 + 0.15 * d + (0.2 + 0.15 * d) * minf(pulse, 1.0)
		low_lv = d
		low_beat = minf(pulse, 1.0)
		beat_t -= dt
		if beat_t <= 0.0:
			beat_t = period
			vibrate(int(lerpf(25.0, 45.0, d)), lerpf(0.35, 0.7, d))
	else:
		beat_t = 0.0
	ui.set_hurt(maxf(hurt_fx, low))
	ui.set_low(low_lv, low_beat)
	if iframes > 0.0:
		iframes -= dt
	pslow_t -= dt
	crit_fx_cd -= dt
	face_lock -= dt
	w_shield_t -= dt
	w_thorn_t -= dt
	php = minf(max_hp, php + (float(Data.CLASS_REGEN.get(char_id, REGEN)) + wregen) * dt)

	_lap("input")
	monsters.move(dt, ppos, view_radius())
	mobai.update(dt)
	midboss.update(dt)
	events.update(dt)
	fun.update(dt)
	_lap("move")
	boss.update(dt)
	weapons.update(dt)
	spirit.update(dt)
	_update_meet(dt)
	if dbg_cast_k >= 0 and time >= 1.0 and state == State.PLAYING and dbg_cast_k < actives.cd.size() and actives.is_ready(dbg_cast_k):
		actives.try_cast(dbg_cast_k, false)
	if dbg_aim and time >= 2.0 and state == State.PLAYING and aim_k < 0:
		aim_k = dbg_aim_k
		aim_finger = 99
		aim_vec = Vector2(60, -40)
	if dbg_stat and time >= 2.0 and state == State.PLAYING:
		dbg_stat = false
		sp_pts += 6
		_open_stat()
	if dbg_bag and time >= 2.0:
		dbg_bag = false
		_open_loadout()
	if dbg_lv > 0 and time >= 1.0:
		plevel = maxi(plevel, dbg_lv)
		dbg_lv = 0
		_on_level()  # 레벨 업 연출도 확인
	if dbg_mid and time >= 3.0:
		dbg_mid = false
		var mt := Data.stage_mid(stage)
		midboss.spawn(mt if mt >= 0 else Data.MID_FIRST)
	if dbg_epic and time >= 3.0:
		dbg_epic = false
		_give_unique(Data.uniques_of(int(Data.STAGES[stage - 1]["place"]), char_id)[0]["id"])
	skills.update(dt)
	actives.update(dt)
	_status_sfx()
	relics.update(dt)
	wtech.update(dt)
	loot.update(dt)
	cls.update(dt)
	_apply_cls_mods()
	_lap("weapons")
	_contact()
	var shot_hits := eshots.update(dt, ppos, Cfg.PLAYER_RADIUS)
	if shot_hits > 0 and iframes <= 0.0 and state == State.PLAYING:
		_damage_player(EnemyShots.DAMAGE * shot_hits * dmg_mult() * res_mult)
		if eshots.slow_hits > 0:
			slow_player(0.8)
		fx_over.play("es_hit", ppos - Vector2(0, 10), 60.0, 1.6, 0.0, 1.0, Color.WHITE, 0.0, 0.0, 1, 1.0, true)
	_lap("contact")
	_update_gems(dt)
	_update_chests()
	_lap("gems")
	monsters.compact(_on_death)
	_lap("compact")
	if purge_pending:
		purge_pending = false
		purging = true
		purge_fx = 0
		var lim := 900.0 * 900.0
		for i in monsters.n:
			if not Data.is_boss(monsters.type[i]) and (monsters.pos[i] - ppos).length_squared() < lim:
				monsters.hp[i] = 0.0
		monsters.compact(_on_death)
		purging = false
	_director(dt)
	_lap("director")
	monsters.rebuild_grid()
	_lap("grid")
	if victory_t > 0.0:
		victory_t -= dt
		_update_celebration(dt)
		if victory_t <= 0.0:
			_end_run(true)


## 궁극기 카메라 당김: 0.1초에 확 당겼다 나머지 동안 풀린다
var cam_kick := 0.0
var cam_kick_amt := 0.0
const CAM_KICK_T := 0.6


func cam_punch(amt: float) -> void:
	cam_kick = CAM_KICK_T
	cam_kick_amt = amt


func _render(raw_dt: float) -> void:
	var s := get_viewport_rect().size
	if cam_kick > 0.0:
		cam_kick = maxf(0.0, cam_kick - raw_dt)
		var ck := 1.0 - cam_kick / CAM_KICK_T
		var amt := cam_kick_amt * (ck / 0.16 if ck < 0.16 else 1.0 - (ck - 0.16) / 0.84)
		cam.zoom = Vector2(zoom, zoom) * (1.0 + amt)
	elif cam.zoom.x != zoom:
		cam.zoom = Vector2(zoom, zoom)
	var k := 1.0 - exp(-14.0 * raw_dt)
	cam_pos += (ppos - cam_pos) * k
	var sh := fx.trauma * fx.trauma * 16.0 * (1.0 if Save.settings.get("shake", true) else 0.0)
	cam.position = cam_pos
	cam.offset = Vector2(randf() - 0.5, randf() - 0.5) * 2.0 * sh
	var half := s / zoom * 0.5
	floor_spr.position = ((cam_pos - Vector2(1400, 900)) / 256.0).floor() * 256.0
	if half.x > 1400 or half.y > 900:
		floor_spr.position = Vector2.ZERO

	# 플레이어
	fx_under.update(raw_dt)
	fx_over.update(raw_dt)
	if fx_cls_under != null:
		fx_cls_under.update(raw_dt)
		fx_cls_over.update(raw_dt)
	var hf := _hero_frame(raw_dt if state != State.DEAD else raw_dt * 0.8)
	var name := "%s_%s_%d%s" % [hero_base, hero_anim, hf, "#w" if pflash > 0.0 else ""]
	if not hatlas.has_frame(name):
		name = hero_base + "_idle_0" if hatlas.has_frame(hero_base + "_idle_0") else "hero_warrior_0"
	var uv := hatlas.uv(name)
	var sz := hatlas.world_size(name) * Cfg.BODY_K
	var sc := Cfg.SPRITE_SCALE
	var alpha := 0.55 if (iframes > 0.0 and int(iframes * 24.0) % 2 == 0) else 1.0
	var hy := ppos.y + HERO_FEET - hatlas.center_lift(name) - actives.hero_lift()
	var bt := hero_tint * hero_gear_tint
	var kx_: Array = _kick_xf(raw_dt if state == State.PLAYING else 0.0)
	var wx := sz.x * pface * float(kx_[2])
	var hh := sz.y * float(kx_[3])
	hy += float(kx_[1]) - (hh - sz.y) * 0.5
	var hx := ppos.x + float(kx_[0])
	var hrot := float(kx_[4])
	alpha *= float(kx_[5])
	if actives.spinning():
		# 회오리 베기: 몸 폭을 cos로 접었다 펴서 제자리에서 도는 것처럼 보인다(뒤집힐 때 좌우도 바뀐다)
		var cw := cos(actives.whirl_spin())
		wx = sz.x * signf(cw if absf(cw) > 0.001 else 1.0) * maxf(0.18, absf(cw))
	hero_mm.put(0, hx, hy, wx, hh, hrot, uv, Color(bt.r, bt.g, bt.b, alpha))
	if hero_glow.a > 0.0:
		var pulse := 0.7 + 0.2 * sin(time * 4.0)
		var gc := hero_glow.lightened(0.35)
		hero_glow_mm.put(0, hx, hy - hh * 0.02, wx * 1.28, hh * 1.18, hrot, uv, Color(gc.r, gc.g, gc.b, pulse * alpha))
		hero_glow_mm.set_count(1)
	else:
		hero_glow_mm.set_count(0)
	hero_glow_mm.upload()
	hero_mm.set_count(1)
	hero_mm.upload()
	# 무적 보호막은 공용 아틀라스 그림이라 주인공(직업 아틀라스일 수 있음)과 다른 MultiMesh에 그린다
	# 보호막 고리는 보호막 장비(w_shield)가 있을 때만 보인다(사용자 요청). 없으면 무적은 깜빡임으로만 알린다.
	var gn_ := 0
	if iframes > 0.0 and w_shield > 0.0 and state == State.PLAYING and not uv_guard.is_empty():
		var gf := int(elapsed * 12.0) % uv_guard.size()
		guard_mm.put(0, ppos.x, ppos.y - 6.0, sz_guard[gf].x * 1.5, sz_guard[gf].y * 1.5, 0.0, uv_guard[gf], Color(1, 1, 1, 0.85))
		gn_ = 1
	guard_mm.set_count(gn_)
	guard_mm.upload()
	spirit.render()
	skills.render()
	shadow_mm.put(0, ppos.x, ppos.y + HERO_FEET - 1.0, sz_shadow.x * sc * 1.2, sz_shadow.y * sc, 0.0, uv_shadow, Color.WHITE)
	shadow_mm.set_count(1)
	shadow_mm.upload()
	bar_node.position = ppos
	bar_node.queue_redraw()

	# 장비 상자 (등급 색으로 반짝이는 별)
	for i in cn:
		var pulse := 1.0 + 0.2 * sin(elapsed * 6.0 + i)
		chest_mm.put(i * 2, cpos[i].x, cpos[i].y, sz_star.x * 6.0 * pulse, sz_star.y * 6.0 * pulse, elapsed * 0.8, uv_star, Data.TIER_COLORS[ctier[i] - 1])
		if sz_chest != Vector2.ZERO:
			chest_mm.put(i * 2 + 1, cpos[i].x, cpos[i].y + sin(elapsed * 3.0 + i) * 3.0, sz_chest.x * 1.1, sz_chest.y * 1.1, 0.0, uv_chest, Color.WHITE)
		else:
			chest_mm.put(i * 2 + 1, cpos[i].x, cpos[i].y, 0.0, 0.0, 0.0, uv_star, Color.WHITE)
	chest_mm.set_count(cn * 2)
	chest_mm.upload()

	monsters.render(ppos.x, raw_dt if state == State.PLAYING and fx.hitstop <= 0.0 else 0.0)
	eshots.render(elapsed)
	_render_gems()


## 주인공 발밑 체력바: 넓고 두껍게, 체력에 따라 색(Ui.HpBar.hp_color), 방금 잃은 체력은 밝은 띠
var bar_trail := 1.0
var bar_hold := 0.0
func _draw_bars() -> void:
	var r := clampf(php / maxf(max_hp, 1.0), 0.0, 1.0)
	if r < bar_trail - 0.0001 and bar_hold <= 0.0:
		bar_hold = 0.45
	if bar_hold > 0.0:
		bar_hold -= get_process_delta_time()
	else:
		bar_trail = maxf(r, bar_trail - get_process_delta_time() * 0.6)
	bar_trail = maxf(bar_trail, r)
	var w := 52.0
	var x0 := -w / 2.0
	var col := Ui.HpBar.hp_color(r)
	if r < 0.35:
		col = col.lerp(Color(1.0, 0.85, 0.8), (0.5 + 0.5 * sin(time * 12.0)) * 0.5)
	bar_node.draw_rect(Rect2(x0 - 2, 25, w + 4, 9), Color(0.02, 0.01, 0.03, 0.9))
	bar_node.draw_rect(Rect2(x0, 27, w, 5), Color(0.2, 0.06, 0.08))
	if bar_trail > r:
		bar_node.draw_rect(Rect2(x0 + w * r, 27, w * (bar_trail - r), 5), Color(1.0, 0.95, 0.75, 0.9))
	bar_node.draw_rect(Rect2(x0, 27, w * r, 5), col)
	bar_node.draw_rect(Rect2(x0, 27, w * r, 1.5), Color(1, 1, 1, 0.35))


## 일일 임무와 직업 숙련도에 이번 판 진행을 반영한다 (이미 반영한 양은 빼고)
func _bank_progress() -> void:
	var cur := {
		"kills": kills, "elites": run_elites, "minutes": int(time / 60.0), "minutes_f": time / 60.0,
		"skills": actives.casts, "ults": skills.ult_used, "bosses": run_bosses,
		"clears": 1 if run_won else 0,
		"gold": run_gold, "runs": 1, "relics": relics.picks,
	}
	for k in cur:
		if k == "minutes_f":
			continue
		var dv := float(cur[k]) - float(bank_p.get(k, 0))
		if dv > 0.0:
			Save.daily_add(k, dv)
	var mx := Data.mastery_xp_of(cur)
	var dm := mx - int(bank_p.get("_mxp", 0))
	if dm > 0:
		for line in Save.add_mastery(char_id, dm):
			run_notes.append(line)
			toast(line, Color(1.0, 0.86, 0.3))
	cur["_mxp"] = mx
	bank_p = cur


## 화면 밖으로 나간 UI 찾기(--ui-audit). 보이는 Control 중 화면 사각형을 4px 넘게 벗어난 것을 출력한다.
## ScrollContainer 안의 내용, 화면 전체 배경(화면보다 크게 깐 것)은 제외한다.
func _ui_audit() -> void:
	var vr := get_viewport().get_visible_rect()
	var bad := 0
	var stack: Array = [[ui, false]]
	while not stack.is_empty():
		var it: Array = stack.pop_back()
		var n: Node = it[0]
		var parent_bad: bool = it[1]
		if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
			continue
		if n is ScrollContainer:
			continue
		var me_bad := parent_bad
		if n is Control and n != ui and not parent_bad:
			var c := n as Control
			var r := c.get_global_rect()
			var full := r.size.x >= vr.size.x - 2.0 and r.size.y >= vr.size.y - 2.0
			if not full and r.size.x > 1.0 and r.size.y > 1.0 and c.modulate.a > 0.05:
				var over := maxf(maxf(vr.position.x - r.position.x, r.end.x - vr.end.x), maxf(vr.position.y - r.position.y, r.end.y - vr.end.y))
				if over > 4.0:
					var txt := ""
					var q: Node = c
					var guard := 0
					while txt == "" and q != null and guard < 40:
						guard += 1
						if q is Label:
							txt = (q as Label).text
						elif q is Button:
							txt = (q as Button).text
						q = q.get_child(0) if q.get_child_count() > 0 else null
					var kids := []
					for kc in c.get_children():
						if kc is Control and (kc as Control).visible:
							kids.append("%s:%d" % [kc.get_class().left(6), int((kc as Control).get_combined_minimum_size().x)])
					print("UIOVER %s %s rect=%s over=%d \"%s\" kids=%s" % [c.get_class(), str(c.get_path()).replace(str(ui.get_path()), ""), str(r), int(over), txt.left(30).replace("\n", " "), str(kids)])
					bad += 1
					me_bad = true
		for ch in n.get_children():
			stack.push_back([ch, me_bad])
	print("UIAUDIT view=%s bad=%d" % [str(vr.size), bad])
	get_tree().quit()
