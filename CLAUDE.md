# CLAUDE.md

Claude Code가 이 저장소에서 작업할 때 읽는 안내서. 게임 규칙과 수치는 `README.md`, 그림 명세는 `docs/atlas/`에 있다. 여기에는 **작업 방법, 지켜야 할 규칙, 함정, 현재 상태**를 적는다.

## 1. 프로젝트 한 줄 요약
뱀파이어 서바이버스 풍 오프라인 모바일 아케이드 "던전 챔피언"(Dungeon Champion, 예전 이름 Monster Hunter는 상표 문제로 바꿈). 본 프로젝트는 `godot/`(Godot 4.7.2, GDScript, GL Compatibility, 960×540 기준 해상도). iOS/Android 스토어 출시가 목표다. `src/`, `index.html`은 초기 웹 프로토타입이라 수정하지 않는다.

## 2. 사용자와 일하는 방식
- 사용자는 한국어로 말한다. **답은 항상 한국어로**, 짧고 쉽게. 인사말, 장황한 요약은 빼고 결과와 남은 일만 쓴다.
- 결정이 필요한 선택지는 A/B로 제시한다. 사용자가 이미 고른 방향(아래 6장)은 다시 묻지 않는다.
- 사용자가 "이미지 생성할 것"을 물으면 `art/generate/`에 **이미지 한 장 = 작업 파일 하나**로 만든다(7장).
- 사용자가 생성한 이미지는 `img2/`에 넣어 준다. 원본은 지우지 말고 `img/`로 복사해서 쓴다(7.3).

## 3. 꼭 지킬 것
- **오프라인 우선**: 네트워크 API(HTTPRequest, WebSocket 등) 금지. 예외는 골드 인앱 결제(`iap.gd`, 플레이 스토어 앱이 통신)와 광고 보고 골드 받기(`ads.gd`, AdMob)뿐이다. 결제·광고 라이브러리가 BILLING, INTERNET, ACCESS_NETWORK_STATE, AD_ID 등 권한을 자동으로 넣는다. 그 밖에 직접 넣는 권한은 VIBRATE만. 모든 리소스는 `res://`에 포함.
- **저장은 로컬 + 원자적 + 서명**: `user://save.json` 하나. 임시 파일 → 검증 → 교체, `.bak` 보관, 손상 시 복구(`save.gd`). 업적도 여기에 저장. 본문 뒤에 HMAC 서명 줄(`\n#sig:`)이 붙는다. 서명이 맞는 파일이 없으면 진행은 살리고 골드·소모품을 0으로 한다. 서명 없는 옛 저장은 개발 빌드에서만 받는다.
- **골드 해킹 방지**: `Save.gold`는 게터/세터로 된 금고(난수 XOR + 검사값 + 장부 [번, 쓴, 산])다. 보통 변수처럼 쓰면 장부가 저절로 맞는다. 결제 골드는 `Save.credit_purchase(token, n)`만 쓴다(같은 토큰 두 번 지급 없음). 출시 빌드(`OS.is_debug_build()` false)는 디버그 인자를 모두 무시한다. 설계: `docs/plans/2026-12-08-play-release-iap-design.md`.
- **몬스터 수천 마리에서도 느려지면 안 된다**: 몬스터는 SoA(Packed 배열) + 공간 해시 + MultiMesh. 매 프레임 몬스터 전체를 도는 코드, 객체마다 노드를 만드는 코드를 넣지 않는다. 새 기능 뒤에는 `--stress=3000` 성능을 확인한다(현재 Mac M1 Pro에서 80fps 이상, sim 5ms 이하).
- **타격감 유지**: 히트스톱, 숫자, 파편(`fx.gd`). 화면 흔들림은 정예·보스 치명타(`fx.crit_shake`, 1초에 한 번), 대규모 학살(`fx.on_kill` 처치 열기 18 이상), 궁극기(`fx.ult_shake`, 시전 0.75 + 지속 중 0.35초마다 0.3), 큰 직업 기술(`fx.skill_shake`, `actives.SKILL_FEEL`)에서만 난다(사용자 요청, 2026-12). 다른 곳에서 흔들림을 넣지 않는다. 진동: 궁극기(시전 280ms + 지속 중 90ms), 대량 처치(`fx.on_mass`), 피격은 최대 체력 대비 피해에 비례(진동 25~240ms, 붉은 가장자리 `ui.set_hurt`, 피해 12% 이상이면 히트스톱), 체력 35% 아래면 붉은 가장자리가 심장처럼 고동치고(낮을수록 진하고 빠르게) 박동 진동, 체력바가 깜빡이고, 게임 화면 전체가 색이 빠지며 어둡고 붉어진다(`ui.set_low`, HUD 아래 층 `low_layer`, ui는 layer 2). 일반 몬스터 체력을 더 올려 "쓸어 버리는 맛"을 없애지 않는다.
- **폰**: 설치는 사용자가 요청할 때만 한다. 폰 화면에 탭/스와이프 입력(`adb shell input`)을 **절대 보내지 않는다**(예전에 홈 화면을 잘못 눌렀다). 스크린샷(`adb exec-out screencap`)과 로그만 본다.
- **남이 동시에 고치는 파일이 있다**: `art/atlas_src`, 오디오 파일, `bgm.gd`, `sfx.gd`, `docs/atlas/00~23`. 고치기 전에 다시 읽고, 덮어쓰지 않는다.
- git 저장소: https://github.com/chaels7/dungeonChampion (공개, main). 커밋, push, 브랜치, reset은 사용자에게 물어본 뒤에 한다. 작성자는 저장소 로컬 설정(chaels7 + noreply 주소). 설치 페이지는 `site/`(push하면 `.github/workflows/pages.yml`이 https://chaels7.github.io/dungeonChampion/ 에 올림), APK는 Release에 `DungeonChampion.apk` 이름으로 올린다(페이지 버튼이 latest를 가리킴).

## 4. 명령
```sh
cd godot && godot --headless --import            # 새 파일/아틀라스를 넣은 뒤 한 번
godot --path godot                                 # 실행
tools/verify.sh                                    # 전체 점검(5직업 실행 오류, 화면, 장비 테스트, 성능). 약 3분
tools/balance_sim.sh 4 /tmp/bal                    # 5직업 × 4판 봇 밸런스. 약 8분 → 백그라운드로
EXTRA="--lang=en" tools/ui_audit.sh build/tmp/ua 1280x720 1600x720 1024x768   # 화면 30개 × 해상도, 화면 밖 UI 찾기(UIAUDIT bad=0이면 정상). 약 1분
tools/balance_stages.sh "1 6 12" 1 /tmp/balst      # 스테이지 곡선: 스테이지마다 그때 장비(--loadout)로 5직업. 백그라운드로
godot --headless --path godot -s res://tests/test_gear.gd   # 장비/대장간 로직 테스트 (RESULT fails=0)
godot --headless --path godot -s res://tests/test_save_guard.gd   # 저장 서명, 골드 금고, 영수증 확인, 결제 처리 테스트
godot --headless --path godot -s res://tests/test_spirit_day.gd   # 정령 하루 사용 횟수(무료 3판 + 정령의 부름)
godot --headless --path godot -s res://tests/test_ads.gd   # 광고 골드(하루 1번, 편수 다 봐야 지급, 가짜 광고)
godot --headless --path godot -s res://tests/test_meta.gd   # 보상 카드, 별, 도감, 오늘의 던전, 탑
cd godot && godot --headless --export-debug "Android Debug" ../build/DungeonChampion-debug.apk
tools/android_install.sh --no-build                # 연결된 폰에 설치 + 실행 (입력은 안 보냄)
tools/android_release.sh                           # 플레이 업로드용 서명 AAB (키는 ~/keys, 저장소 밖). iap.gd LICENSE_KEY가 비면 멈춘다(첫 업로드만 --no-license)
```

### 디버그 인자 (`godot --path godot -- <인자>`)
- 자원·궁극: `--free-skill`(기술 자원 안 씀), `--luck=N`, `--ult`는 궁극 횟수도 무제한
- 기술: `--skills`(칸마다 무작위로 바로 열기), `--sk=hook,slam,execute`(그 기술로), `--skevo`(모든 기술 진화·각성, 궁극기 진화), `--lv=N`(1초 뒤 판 레벨 N, 카드 확인)
- 진행: `--auto`(타이틀 건너뜀), `--bot`(자동 회피/줍기, 기술·궁극기 자동 사용), `--god`, `--evo`(무기 Lv8 + 진화 조건), `--ult`(궁극기 쿨타임 0), `--autopick`(진화 카드), `--time=초`, `--stage=1~36`, `--boss=0~5`(그 보스의 스테이지), `--die-at=프레임`, `--hp=퍼센트`(체력 고정, 저체력 화면 확인), `--goblin`(보물 고블린 3초), `--altar`(저주 제단 2초, 봇이면 바로 시험), `--walk`, `--meet`(정령 만남 3초), `--spirit-tired`(정령 하루 횟수 다 씀 + 옆에 정령의 부름), `--epic`(유니크 획득 연출 3초), `--statview`(2초 뒤 강화 창, 점수 +6), `--aimview[=N]`(2초 뒤 첫(N번째 칸) 방향 기술 조준 표시), `--castview=N`(N번째 칸 기술을 준비될 때마다 시전), `--mid`(중간 보스 3초), `--relic`(유물 지급), `--skills`(기술 잠금 해제), `--spirit-lv=N`(정령 레벨, 메모리에만)
- 선택: `--char=warrior|mage|elf|paladin|necromancer`(메인 화면도 그 직업, 메모리에만), `--spirit=fire|water|wind|earth`, `--weapon=id`, `--witem=w_war_6b`(무기 아이템)
- 메뉴: `--attend=N`(연속 출석 N일 상태, 메모리에만), `--bagview`(판 2초 뒤 장비·아이템 창), `--menu=chars|stages|weapons|spirits|settings|gear|forge|daily|items|gshop`, `--uniques`(희귀 장비 전부, 메모리에만), `--lang=ko|en|ja|zh_CN`, `--shop`, `--ach`, `--mythic`(가방에 신화 장비, 메모리에만), `--loadout=0~6`(그 스테이지쯤 있을 장비·무기 등급, 메모리에만. `main.LOADOUTS`)
- 한 판 더: `--mode=daily|tower`(오늘의 던전 / 탑 다음 층으로 판 시작), `--menu=codex|challenge|cards`(도감, 도전 화면, 보상 카드 화면)
- 결제: `--iap-mock`(가짜 결제, 개발 빌드만), `--ads-mock`(가짜 광고 3초, 개발 빌드만), `--shop-tab=N`(상점 탭, 5 = 골드 충전)
- 스토어: `--clean`(왼쪽 아래 성능 글자 숨김. 출시 빌드는 늘 숨김), 스토어 그림은 `python3 tools/make_store_assets.py` → `store/google_play/`(아이콘 512, 대표 이미지, 스크린샷 1920x1080에 설명 띠. 원본 `art/store_src/shots/`, 찍는 법은 스크립트 머리말). 등록 글은 `docs/store_listing.md`
- 점검: `--ui-audit`(`--shot` 순간에 화면 밖으로 나간 Control을 `UIOVER`로 출력하고 끝낸다, 스크롤 안은 제외)
- 측정: `--log`(1분마다 지표, 종료 때 PERF), `--stress=N`, `--quit-after=초`, `--shot=경로 --shot-after=초`, `--shot-dir=폴더 --shot-every=초`
- 비교: `--no-class`(직업 무기 끔), `--no-grow`(강화 점수 끔), `--no-ult`, `--no-skill`(직업 기술 끔), `--skill-off=id,id`
- 디버그 인자가 있거나 headless면 저장하지 않는다(`--persist`를 주면 저장).

### 셸 함정 (macOS zsh)
- `timeout` 명령이 없다. 오래 걸리는 것은 `--quit-after`로 끝내거나 `nohup ... &` 후 결과 파일을 확인한다. Claude Code Bash 타임아웃(기본 2분, 최대 10분)을 넘는 밸런스 측정은 `run_in_background`로 돌린다.
- `/tmp`에 쓴 스크린샷이 `/private/tmp`에서만 보일 때가 있다. 저장소 안 `build/tmp/`에 저장하면 확실하다(작업 뒤 지운다).
- 이미지를 확인할 때는 큰 시트를 그대로 보지 말고 PIL로 줄이거나 여러 장을 한 장에 붙여서 본다.

## 5. 코드 지도 (`godot/scripts`)
| 파일 | 역할 |
|---|---|
| `main.gd` | 게임 루프, 성장(레벨업 = 능력치 자동 `_on_level` + 강화 점수 `sp_pts`/`sp_rows`/`sp_apply`/`_open_stat`(판 중 강화 버튼 → `ui.stat_panel`, 직업 무기 레벨, 기술 레벨 `actives.slv` → Lv4 진화, Lv7 각성, 궁극기 레벨 `skills.ult_lv` → Lv5 진화, 레벨 한도 `SP_*_STEP`), 기술서·부적 `_roll_upgrade`/`_apply_upgrade`), 죽음 연출 `_start_dying`(State.DYING), 클리어 세리머니 `_start_celebration`, 피격, 난이도(`DIFF_*`, `hp_mult`, `dmg_mult`), 디버그 인자, 메뉴 흐름, 직업 아틀라스 선택(`_use_class_atlas`), `fx_play(over, cands, ...)` |
| `data.gd` | 모든 정의: 무기/패시브/진화(`EVO`), 장비(`MAX_TIER=5`, `FORGE_N=3`), 직업(`CHARACTERS`, `CLASS_WEAPONS`, `CLASS_SYSTEM`, `ULTS`, `CHAR_ULT`), 정령, 업적 23개, 보스 시각 |
| `classes.gd` (`ClassSys`) | 직업 고유 시스템(분노/원소/집중/신앙/시체)과 직업 무기(orb, hammer, aura, sanctuary, bonespear, skeleton, corpse), 궁극기 divine/legion. `main`이 부르는 훅: `might_mult`, `cdr_mult`, `speed_mult`, `gauge`, `on_kill`, `on_damage`, `elem_hit`, `cast_ult`, `update`, `draw(sk)` |
| `skills.gd` | 직업 무기(axe, shield, fireball, frost, trap, wolf: 늑대 무리 사냥·도약 물기·종종걸음/질주/쉬기), 궁극기 quake/meteor/storm와 궁극기 쿨타임(`ult_cd`), 그림 후보표 `SPRITES`, MultiMesh(`ground`, `ground_c`, `air`, `air_c`), `RingNode`(선 고리) |
| `actives.gd` (`Actives`) | 직업 기술 칸 3개(Q, E, R) × 후보 4 = 60종(`Data.SKILL_DEFS`, `SKILL_SLOTS`, 레벨 `SKILL_LV`). 판마다 칸이 열리면 카드로 고르고(`next_card` → `main._open_skill_card` → `choose/evolve/evolve_ult`), 칸마다 진화 한 번 + 각성(2단계, `awk`, `awaken`, `Data.SKILL_LV.awk`, 위력 ×1.35·쿨타임 ×0.75·여진 `_awk_shock`), 궁극기 진화(`skills.ult_evo`, `Data.ULT_EVO`). 공용 장치 `buffs`/`zones`/`shots`/`pets`/`later`. 기술 자원(`res`, `cost(k)`, `on_kill(p, el, i)`, `on_hurt`, `drink`, `potions`). `main`이 부르는 훅: `try_cast(k)`, `update`, `taken_mult`, `speed_mult`, `cdr_mult`, `dmg_mult`, `on_hit`, `on_player_hit`, `draw(sk)`. 기술 가속은 `main.scdr` |
| `wtech.gd` (`WTech`) | 무기 기술: 장착 무기 종류(`Data.WTYPES`)마다 자동 기술 40종(`Data.WTECH`, 소리 `wt_<종류>`, 추가 20종 소리는 `tools/make_sfx_ovani.py`). 그림 없이 `fx_play` 후보 + `skills.rings`. `main.wtech.reset(wpn)`(판 시작, 무기 교체), `update(dt)` |
| `loot.gd` (`Loot`) | 판 중 줍는 아이템: 기술서·부적(레벨업 카드 대신, 정예 1·보스 2·일반 처치 게이지 `up_need`), 회복 물약 `POTION_HEAL`, 기술 물약, 궁극의 결정. 드롭은 `on_kill`/`on_boss`, 행운 적용 |
| `mobai.gd` (`MobAI`) | 일반 몬스터 행동(사격은 전체 예산 `shot_budget`/`shot_rate`와 `SHOT_LIVE_CAP`으로 묶임, 달려들기, 소환, 죽을 때 독·폭발·분열). 프레임당 `SCAN`마리 라운드로빈, 몬스터별 다음 행동 시각 `Monsters.act_at`(시계 `Monsters.clock`). 장 특성 `Data.CHAPTER_TRAITS`. 바닥 공격은 `boss.zones`를 같이 쓴다. 새 몬스터 17~28 행동도 여기 |
| `midboss.gd` (`MidBoss`) | 중간 보스(몬스터 29~34, `Data.MIDBOSSES`, `stage_mid`). 몬스터 배열 안의 한 마리로 살고 `boss`의 `_radial/_aimed/_blast/_pool/_summon`을 빌려 쓴다. `main._director`가 처치 목표 절반에 `spawn`, 죽으면 `main._on_death` → `on_death` |
| `events.gd` (`Events`) | 판 중 재미 요소: 보물 고블린(몬스터 배열 안의 한 마리, `Monsters.gold_uid`면 흰 실루엣에 금색으로 그림, `spd` 0으로 추격 끄고 직접 도망), 저주 제단(시험 중 `hp_k`/`spawn_k`가 `main.hp_mult`/`_director`에 곱해짐). `main._on_death` 맨 앞에서 `on_death(i)`, 그리기는 `skills` 렌더에서 `draw(sk)` |
| `weapons.gd` | 공용 무기 4종(slash, orbit, arrow, lightning) |
| `monsters.gd` | 몬스터 SoA, 공간 해시(`query`, `nearest`), 감속 `slow()`, 원소 `elem`/`elem_t`, 상태 이상 `status(i, ST_*, 초, 값)`(기절·얼음·화상·독·출혈·둔화·묶임·공포·저주·방어 깨짐, `held`, `vuln`, `dot_add`, 겹쳐 그리기 `smm`) |
| `boss.gd`, `eshots.gd` | 스테이지 보스 6명. 등장은 `announce(k)`(경고 1.8초 → 그 자리에 `spawn(k, true)` → `_land` 충격파·이름 카드 `ui.boss_warning/boss_title/screen_flash`, 포효 1.6초 무적. 소리 `tools/make_sfx_boss.py`, 흔들림 없음). 단계 70%/40%(`_phase_up`), 보스마다 특수 능력(`_update_special`: 수호병, 갈고리·흡혈, 알, 순간이동·얼음 탑, 용암·불 보호막, 하수인 결계), 받는 피해 `taken_mult`(main.hit). 적 탄환 종류 4는 맞으면 느려짐(`eshots.slow_hits`). 기술은 스테이지마다 `Data.boss_kit`(풀 20종, 마지막 것은 분노 50%), 바닥 공격 예고 원(`zones`), 적 탄환 |
| `fun.gd` (`Fun`) | 판 재미 요소(2026-12-13): 연속 처치 콤보(2026-12-18 표기·덤 없앰, 다시 넣지 않는다), 깜짝 사건(`EVENTS`), 운명의 갈림길 카드(`FATES`, `f_*`를 `main._recalc`가 곱함), 직업 무기·기술 시너지(`SYNERGIES`). `main`이 부르는 훅: `update`, `on_kill`, `on_hurt`, `spawn_k`, `speed_k`, `lines`. 화면은 `ui.set_combo/combo_pop/combo_break/big_banner` |
| `relics.gd` (`Relics`) | 유물(판 중 줍는 특수 아이템, 직업마다 3종, Lv1~8). 정의 `Data.RELICS`. 종류마다 움직임(`mode`)이 다르다: 회전, 부메랑, 내려찍기, 포물선, 유도, 장판, 씨앗, 급강하, 낙하, 방패, 파동, 추적, 영혼, 가시 |
| `spirit.gd` | 정령 4종: 발현(소환/대기 주기), 레벨 기술 5단계, 모습 3단계(`body_scale`), 만남 정령 그림(`set_meet`). 만남(행운 20 이상, `Data.spirit_meet_p`)/대화/계약은 `main._update_meet`, `ui.spirit_talk`, 성장은 `main.spirit_xp`/`_spirit_grow`, `Save.add_spirit_xp` |
| `iap.gd` (`Iap`) | 골드 인앱 결제(`addons/GodotGooglePlayBilling` 3.3.0, 결제 라이브러리 9.1). 상품 `PRODUCTS`, 영수증 확인 `verify`(SHA1withRSA, `LICENSE_KEY`), `handle_purchase`(확인 → 지급 → 저장 → 소모). 상점 탭 `SHOP_GOLD`(5), 결과는 `changed` 신호 → `main._on_iap` |
| `ads.gd` (`Ads`) | 광고 보고 골드(AdMob 보상형, `addons/admob` Poing 5.1). 묶음 `TIERS`(편수·골드), 하루 1번 `Save.ad_ready/credit_ad`(`ad_day`), 이어 보기(`tier`, `seen`), 동의(UMP) → 초기화 → 미리 불러오기, 개발 빌드는 테스트 광고 `UNIT_TEST`, 진짜 단위 `UNIT_ANDROID`, 결과는 `changed` → `main._on_iap`. 설정 "광고 개인정보 옵션"(`privacy_needed`) |
| `ui.gd` | HUD(체력바 `HpBar`: 색 `hp_color`, 잃은 체력 띠), 카드, 모든 메뉴. 글자 크기는 `fs()`로 키운다. 메뉴는 다 만든 뒤 `_fit_screen`이 화면보다 넓으면 정해 둔 폭보다 넓어진 버튼 글자를 줄이고, 폭을 정하는 긴 글을 줄바꿈하거나 … 로 줄인다(다른 언어·긴 이름 대비, 한국어 화면은 그대로). 새 화면 뒤에는 `tools/ui_audit.sh`를 4개 언어로 돌린다. 메뉴 ScrollContainer는 모두 `_input`의 끌어서 스크롤이 처리한다(새 목록도 그냥 ScrollContainer를 쓰면 된다). 메뉴는 누를 때마다 다시 그리므로 튀지 않게: 배경 `MenuBg`는 시간·불씨를 이어 쓰고(static), 같은 화면(`menu_key`, 기본은 제목)이면 스크롤 위치를 지키고(`_keep_scroll`), 반복 트윈은 `_sync_loop`로 시계에 맞추고, 안내 문구 `_msg`는 레이아웃 밖 위쪽 띠(2.4초 뒤 사라짐)라 화면이 밀리지 않는다. 상점 카드 `_store_row`, 무기고(무기 + 장비 장착, `weapon_screen`, 고른 칸 키 `we:/w:/e:/u:`): 왼쪽 장착 인형(디아블로식, 내 전신 그림 `main._doll_tex` 둘레에 부위별 칸 `ARMORY_POS`) + 가운데 창고 + 오른쪽 자세히. 칸 `_wtile`·창고 띠 `CapStrip`. 예전 장비 화면 `gear_screen2`/`main._open_gear`는 메뉴에서 빠졌다 |
| `meta.gd` (`Meta`) | "한 판 더" 요소(2026-12-24), 상태는 `Save.meta` 하나. 판 끝 보상 카드(`roll_cards`, 3장 중 승리 1장·별 3개 2장·오래 버틴 패배 1장, 등급 4단계, `ui.reward_cards` → 그 뒤 클리어/게임 오버 화면), 스테이지 별(`star_bits` 비트 1 클리어·2 체력 절반·4 시간 안, 장마다 6/12/18개 보상 `star_claims`), 도감(`seen(kind, id)`: 몬스터 `main._on_death`, 무기 `Save.add_weapon`, 세트 `Save.add_unique`, 유물 `relics.give`. 10%마다 보상 + 영구 공격력 +1%·체력 +2% `codex_might/hp` → `main._recalc`), 오늘의 던전(`dd_today` 날짜로 정한 스테이지 + 규칙 2개 `DD_RULES`, 첫 클리어 보상 하루 한 번), 끝없는 탑(`tower_k` 층마다 체력 +12%·공격 +5%, 처치 목표 절반, 깬 스테이지를 차례로 돈다). 판 종류는 `main.run_mode`/`mode_k`(`mk(key)`가 체력·공격·생성·경험치·골드에 곱해짐, `kill_goal()`), 시작은 `_set_mode` → `start`. 판 종류가 있으면 스테이지 진행·첫 클리어·별은 건드리지 않는다. 광고·골드로 카드를 더 뒤집는 기능은 일부러 넣지 않았다(유료 재화로 뽑기 = 확률 표시 의무) |
| `rewards.gd` (`Rewards`) | 끝없는 보상 공식: 출석(`attend_reward`, 연속 이정표 `streak_reward`, 칭호 `title`), 연속 플레이(`play_reward`), 단계 업적 13그룹(`ACH_GROUPS`, `tier_goal`, `check_tiers`, id `g:<그룹>:<단계>`). 출석 계산은 `Save.attend_step`(보호권, 시계 되돌림), 판 끝 `Save.play_mark`. 설계 `docs/plans/2026-12-08-attendance-achievements-design.md` |
| `save.gd`, `achievements.gd` | 원자적 저장, 가방/대장간, 무기 아이템 가방·장착·합성·상점(`wbag`, `wequip`, `wshop`), 스테이지 진행(`stage_clear`, `sel_stage`), 정령 계약, 업적, 소모품(`items`), 일일 임무(`daily`), 출석(`attend`), 직업 숙련도(`mastery`), 첫 클리어(`first_clear`). 보상은 `Save.grant` |
| `fx.gd`, `effects.gd`, `mm.gd`, `atlas.gd` | 타격감, 프레임 이펙트, MultiMesh 래퍼(`custom_aabb` 필수), 아틀라스 |
| `sfx.gd`, `bgm.gd` | 효과음(Sonniss 실제 녹음, `tools/make_sfx_real.py`, 공용 이름은 `play(key)`. 기술마다 다른 소리 45개는 `tools/make_sfx_skills.py` + `skill(키, 대체 키)`/`ult_skill`. 처치·대량 처치(`kill(elite)`, `kill_big`)·기술 시전 타격(`cast`)·궁극기는 `tools/make_sfx_punch.py`가 여러 소리를 겹쳐 만들고, 기술 소리 `sfx_sk_*`도 이 스크립트가 세게 만든다(원본 `art/sfx_punch_src/`). 기술 소리를 다시 뽑으면 이 스크립트도 다시 돌린다. 기술마다 녹음 두 개를 섞은 층 `sfx_skr_<기술>` 60개는 `tools/make_sfx_skr.py`(`actives.try_cast`의 `sfx.layer("skr_" + id)`). 몬스터 죽는 소리 14묶음은 `tools/make_sfx_mdie.py`(Sonniss 묶음 2 zip과 Ovani zip에서 필요한 파일만 풀어 경로를 준다, 연결 `Data.MON_DIE`). 기술 27개 고유 소리는 `tools/make_sfx_ovani.py`(Ovani 스타터 팩, `~/Downloads/Sound_FX_Starter_Pack_Vol._1.zip`을 풀어서 경로를 준다)), 배경음악(메인 Lament, 전투 Steel_Against_The_Dark, 상점 Crown). 메뉴 화면은 모두 `title`(상점 화면만 `shop`), 두 곡은 멈춘 자리부터 이어 튼다(`Bgm.RESUME`, `pos_mem`). 클리어·게임 오버 짧은 곡 `Bgm.jingle(이름)`(`jingle_<이름>`, 지금 곡은 -18 dB로 낮춤, 없으면 음악만 끔). 스테이지 곡 `bgm_stage_N`/`bgm_place_N`은 `main.stage_bgm()`, 프롬프트 `docs/BGM_STAGE_PROMPTS.md`, 곡마다 작업 파일 `art/generate_bgm/`(`python3 tools/make_bgm_tasks.py`로 만들고 상태 갱신) |

### 스테이지, 무기 아이템, 언어
- 스테이지: `Data.STAGES`(장소, 몬스터 목록, 보스, 처치 목표 `kills`, 안전 시각 `boss_t`(+`BOSS_LATE`), 체력/공격 배율, 바닥 색, `place` 1~6, `chapter`, 보스 기술 `bkit`, 변이 `mods`). 1장 던전, 2장 악몽, 3장 지옥, 4장 심연, 5장 혼돈, 6장 종말 × 6 = 36개(장 특성 `CHAPTER_TRAITS`, 장 이름 `CHAPTER_NAMES`도 같이 늘린다). 새 그림 없이 장을 늘린다: 보스 기술은 풀 `Data.BOSS_SKILL_DEFS`(boss.gd `_cast`)에서 고르고, 변이 `Data.STAGE_MODS`(`stage_mod`), 몬스터 색 `CHAPTER_TINT`(`monsters.set_stage`). 스테이지를 늘리면 `BOSS_HP`도 같은 길이로 늘린다(테스트가 확인). 보스는 처치 목표를 채우면 나온다(`_director`).
- 능력치·장비(2026-12, 설계 `docs/plans/2026-12-08-stats-gear-design.md`): 능력치 6개 `Data.CLASS_STATS`, `class_stats(직업, 레벨, 숙련, 장비core)`, `stat_effects` → `main._recalc`(`stats_now`, `res_mult`). 칸 `Data.SLOTS` 8개(직업 5 + 반지 2 + 목걸이). 장비는 모두 id: 생성 `g_<직업|any>_<부위>_<종>_<등급>[~접두어]`(`gitem`, `roll_gear`, `can_wear`), 세트 `u_*@직업`(`_set_item`). 가방 `Save.ubag`, 장착은 직업마다 `Save.gearsets` + 지금 직업 `gear`/`gear_u`(`use_class`로 바꿈, `sel_char` 바꾸는 곳마다 부른다). 합성 `combine_gear`, 예전 저장 변환 `_load_gear`/`convert_gear_id`. 직업마다 아이템 빨 `Data.CLASS_AFFINITY`(`gear_stats`에 직업을 넘겨야 적용된다).
- 세트 장비: `Data.UNIQUE_GEAR`(18개 원본, 장소마다 3개), `GEAR_SETS`. 장착하면 `gear[칸] = UNIQUE_TIER(4)`. 판 중 `main.equip_u`, 능력치는 `Data.gear_stats(equip, equip_u)`의 `sp`가 무기 효과에 합쳐진다. 드롭 `_roll_unique`. `main.stage`, `hp_mult()`/`dmg_mult()`에 스테이지 배율이 곱해지고, 보스 체력은 스테이지별 표 `Data.BOSS_HP`(`boss_hp_mult()`)다. 보스를 잡으면 `victory_t`.
- 무기 변종: id `기본~변종`(`Data.WVARIANTS`), `Data.witem`이 만들어 캐시한다. 이름은 반드시 `Data.wname(w)`(tr(w["name"]) 쓰면 접두어가 빠짐), 색 `Data.wcolor`, 가격 `Data.wprice`, 가방 목록은 `Save.bag_weapons(cls)`(`Data.witems`는 기본 무기만).
- 가방: 직업마다 `Data.BAG_CAP` + `큰 가방` 강화, 크기 `Data.item_size(kind, id)`. `Save.ubags`(다른 직업), `ubag`(지금 직업), `bag_load/bag_cap/bag_room(cls, kind, id)`, 주인 `item_owner`. 판 끝 넘침은 `main._bank_item`이 판다. 메뉴 배경은 `ui._begin(title, size, menu_bg=true)`(판 중 화면은 false), 융합 연출 `ui.fuse_anim`, 버튼 소리 `main._on_node_added`(소리 파일 `tools/make_sfx_ui.py`, Sonniss 실제 녹음), 버튼 그림 `tools/make_ui_buttons.py` → `assets/ui/btn_*`(`Ui.apply_button_theme`/`style_btn`/`_tight`).
- 판매·융합: `Save.sell_value/sell(kind, id)`(kind w/u/g/c), `Save.fuse_weapons/fuse_gear(ids, mats)`, 확률 `Data.fuse_odds`. 상점 화면 `ui.store` + `main._open_shop(tab)`, 융합 `ui.fuse_screen` + `main._open_fuse`. 캐릭터 만들기 `ui.create_hero` + `main._open_create`, `Save.create_hero`.
- 예전 이름 장비 `Data.named_gear()`(`n_*`)는 저장 변환용으로만 남아 있다. 이름은 `Data.uname(id)`(접두어·이름을 따로 번역). 상점 `Save.gshop_offers/buy_gshop/pay_gshop_reroll`(지금 직업 장비).
- 무기 아이템: `Data.WEAPON_ITEMS`(210개, 직업마다 종류 8개 `Data.CLASS_WTYPES`/`WTYPES`. 추가 4종은 이름이 등급 말 `WGRADE_PRE` + 종류 이름(`gpre`), 그림이 없으면 `Data.wicon_base`가 비슷한 종류 그림 + 색. 무기 상점은 직업마다 하루 12칸 `Save.shop_offers`/`wshop_day`), 판 중 `main.wpn`이 `_recalc`에서 `Data.wbuff`(종류 특성 + 아이템)로 풀려 `w_*` 변수가 된다. 효과는 `hit`(치명타·정예·분노), `_weapon_on_hit`(확률 효과, `_w_lock`으로 재귀 방지), `_weapon_on_kill`, `_damage_player`(보호막·회피·반격). 드롭은 `_drop_weapon`.
- 언어: 코드의 한국어 문장이 그대로 번역 키다. 숫자를 끼우는 문장은 `tr("...") % 값`(정적 함수는 `TranslationServer.translate`), 데이터 이름은 `tr(d["name"])`. Label에 문장을 그대로 넣으면 자동 번역된다. 문장을 바꾸거나 넣으면 `python3 tools/i18n_build.py` 후 빈 번역(`godot/i18n/src/<언어>.json`)을 채우고 `godot --headless --import`.

### 그림 연결 규칙 (중요)
- 그림은 항상 **후보 목록**으로 쓴다: `[["정식ID", 배율], ["임시ID", 배율, 색, ...]]`. 정식 그림이 아틀라스에 있으면 그것을, 없으면 임시 그림을 쓴다(`skills.gd` `SPRITES`, `main.fx_play`, `spirit._fx`). 그림이 새로 들어와도 코드는 그대로 동작해야 한다.
- 크기는 아틀라스 픽셀 × `ws`(월드 배율)다. 정식 그림이 너무 크면 후보의 배율을 줄인다. 기준은 임시 그림이 화면에 보이던 크기(조정했던 값).
- 캐릭터·몬스터 그림은 `Cfg.BODY_K`(1.1)배로 그린다(충돌은 그대로). 새 그림 크기 코드도 이 값을 곱한다.
- 도트 샘플링: 모든 MultiMesh는 `shaders/sprite.gdshader`(빛 테두리 `silhouette`, 바닥 `pixel`)로 그리고 노드 필터는 LINEAR다. 화면 배율이 정수가 아니라(약 1.6배) nearest면 도트가 1칸/2칸으로 섞여 깨져 보여서, 셰이더가 UV를 텍셀 중심에 붙이고 경계만 섞는다(`SOFT`). 예전 셰이더가 색·알파를 제곱해 그렸고 지금 톤이 거기에 맞춰져 있어 `t * t * tint`를 유지한다. 새 MultiMesh는 같은 재질(`main.sprite_mat`)을 쓴다.
- 무적 보호막 고리(`fx_guard`)는 보호막 장비(`w_shield`)가 있을 때만 보인다. 없으면 무적은 깜빡임으로만.
- 자석은 특수 능력(사용자 요청): 기본 줍기 반경 `MAG_BASE` 56(36이면 봇 1스테이지 3/10, 레벨이 너무 낮아 경험치 ×1.5로 보충, 4/10). `mag_power`(장비·무기·자석 반지)가 있을 때만 쿨타임마다 넓게 끌어오고, 자석 아이템(`loot` kind "magnet")은 3초 화면 전체. `main.magnet`은 지금 끌어오는 반경이다. 장비 자석은 발밑 고리·조이는 고리·파란 보석으로 티가 나야 한다.
- 직업 그림은 `atlas_<직업>.png/json`에 따로 있고 고른 직업 것만 불러온다. 공용은 `atlas.png`.

## 6. 이미 정한 방향 (다시 묻지 않는다)
- 엔진: Godot. Unity, 웹+Capacitor는 버렸다.
- 장비: 영구 가방 + 대장간(같은 것 3개 → 한 등급 위, 신화는 합성으로만). 유료 상점은 나중. 능력치 6개(레벨 + 숙련 성장), 장비는 직업 전용(반지·목걸이만 공용), 세트도 직업 전용, 장착은 직업마다 따로.
- 난이도: 후반을 더 어렵게(A). 일반 몬스터 체력은 더 올리지 않는다.
- 아틀라스: 직업별 분리(B).
- 직업 5개는 성격이 서로 확실히 달라야 한다(분노/원소/집중/신앙/시체).
- 직업 선택 화면: 왼쪽 목록 + 오른쪽 상세.
- 글자가 작다는 지적이 있었다. 새 UI는 `fs()`로 충분히 크게.
- (2026-12 플레이 피드백) 한 판 = 한 스테이지(6개, 보스 1명씩). 직업 무기는 영구 가방 + 장착, 등급 하/중/상/레어/유니크/전설(전설은 합성·상점만), 하 등급으로 시작. 정령은 판 중 드물게 만나 대화 후 영구 계약(다시 만나면 레벨 업, 처음엔 없음, 골드 구매 없음). 전사 도약은 빼고 방패 돌진(방향 조작). 직업 기술은 레벨에 따라 하나씩 열린다(3, 8, 15). 회전 무기는 기술이 아니라 판 중 줍는 유물(직업마다 다름). 모든 직업이 회전하는 기술을 가질 필요는 없다: 유물·기술은 직업 성격마다 동작 자체가 달라야 한다(도는 유물은 전사 회전 검 하나뿐). 기술서로 얻는 무기도 직업 무기만(`Data.weapon_pool` = `CLASS_WEAPONS`, 공용 무기 없음). 언어: 한국어, 영어, 일본어, 중국어 간체(기기 언어 자동 + 설정). 정령은 늘 곁에 있지 않고 소환/대기를 반복, 레벨업은 어렵게(유대 경험치 + 스테이지 시련), 아기 → 성장 → 각성 모습과 레벨마다 기술, 마법 진화.

- (2026-12-09 "너무 쉽다") 판은 직업 기본 무기 하나로 시작. 레벨업은 능력치 자동 분배(사용자 선택: 자동). (2026-12-10 "기술과 기본 공격이 너무 너프") 레벨업 때 강화 카드로 직업 무기·기술 레벨을 골라 올리고 진화·각성도 골라서 한다. (2026-12-10) 카드 대신 강화 점수: 판 중 강화 버튼으로 기본 공격·기술·궁극기를 올리고 레벨마다 한도가 있다. (2026-12-13 레벨마다 주니 너무 쉽다) 강화 점수는 직업마다 정해진 레벨에서만 받는다(`Data.CLASS_GROW_LV`). 기술 표시에 키 이름(Q, E, R)을 쓰지 않는다(모바일). 기술서·부적 드롭은 그대로(기술서 비율 25%). 몬스터 종류마다 행동, 장마다 특성. 보스는 단계 + 고유 특수 능력. 죽으면 화면이 서서히 어두워진 뒤 게임 오버, 클리어는 세리머니 후 클리어 화면(다음 스테이지/메인).

## 7. 그림 작업 흐름
1. 명세: `docs/atlas/NN_*.md`(프레임 표, 프롬프트, 추출 규칙). 새 그림이 필요하면 여기에 먼저 추가한다.
2. 작업 파일: `python3 tools/make_gen_tasks.py` → `art/generate/NN_*.md`(30/30 완료) + `art/generate_v3/`(2026-12-16, 기술·궁극기 실감 연출 `docs/atlas/66`: 궁극기 5단계 `ufx_*`, 컷인 `cutin_<직업>`(단독 그림, `tools/make_cutins.py` → `godot/assets/ui/`), 직업 기술 공용 층 `skl_*`, 수호 칼날 `guard_ui`, 해골 기술 `skel_skill_fx`, 마법사 회오리 `move_mage_sky`. 작업 파일은 통째로 GPT에 넣는 영어 지시 + 프롬프트만, 첨부·저장 이름은 README 표. 같은 날 v2 남은 것(소모 아이템, 직업 장비, 장신구, 늑대·해골 움직임, 추가 무기)까지 받아 v2 92/92. 금빛 시트의 분홍 섞임은 `extract.py` `despill`, 큰 무기가 겹치는 줄은 `xcuts`) + `art/generate_v2/NN_*.md`(v2 31개, 남은 것: 25번 소모 아이템(`docs/atlas/46`), 26~30번 직업 장비 아이콘(`docs/atlas/48`, 직업마다 29개 = 부위 5 × 5종 + 직업 반지·목걸이 4, `gear_<직업>_<부위>_<종>`), 31번 공용 반지·목걸이(`docs/atlas/49`). 65~69번 추가 무기 종류 아이콘(`docs/atlas/61`, 직업마다 20개, 시트 키 `witem3_<직업>`). 32~33번 늑대·해골 움직임(`docs/atlas/50`, 없어도 지금 그림으로 동작). 34번 경험치 물약병(`docs/atlas/51`, `xp_flask_0..7` + `xp_flask_lvup_0..3`, 없으면 `ui.XpFlask`가 코드로 그린다). 35~40번 보스 6명 고해상도(`docs/atlas/52`, 파일 `img/HD 보스 <이름>.png`가 있으면 `extract.py` `HD_BOSS`가 같은 시트 키를 f=2로 자른다), 41~42번 새 몬스터 12종(`docs/atlas/53`, `mon_v3a/b`), 43~45번 중간 보스 6명(`docs/atlas/54`, `mid_1~3`, 흰 피격판 접두어 `mid_`). 70~74번 메인 화면 영웅 전신 그림(`docs/atlas/62`, 아틀라스 아님, 배경 지워 `godot/assets/ui/hero_<직업>.png`, 있으면 `ui.HeroStage`가 씀). 75~81번 기술 조준 가이드(`docs/atlas/63`, 층 7장: 띠·흐름 타일·화살촉·사거리·발밑·룬·불꽃 8칸 시트, 검정 배경 → `godot/assets/ui/aim_*.png`, 더하기 섞기. 있으면 `skills.AimNode`가 흐름·회전·고동으로 움직인다). 82~87번 기술·기본 공격 추가 그림(`docs/atlas/64`, 2026-12-11 검토: 코드가 찾지만 없던 이펙트 11개(도끼 타격, 검기, 늑대 물기, 벌레, 불꽃 폭발, 분노 폭발, 정령 등장·퇴장, 덩굴, 뼈창), 직업 특수기 발동 이펙트·아이콘 `icon_special_<직업>`, 자물쇠·금화 주머니, 해골 전사·기사 `ally_skeleton_t1/t2_*`(네크로맨서 아틀라스). 없으면 지금 대체 그림). 88~92번 기술 고유 동작(`docs/atlas/65`, 직업마다 6동작 × 4칸 `hero_<직업>_<동작>`, 시트 키 `move_<직업>`, 기술 → 동작 표 `actives.POSE_MAP`. 없으면 58번 기본 자세 + 코드 몸짓 `main.hero_kick`/`_kick_xf`. 기술 동작 중 `main.pose_lock` 동안 자동 공격·피격 자세가 덮어쓰지 못한다. 전사 자세·동작은 전사 주인공처럼 공용 아틀라스에 묶는다(`pack_atlas.py CLASS_OF_SHEET`). 2026-12-14 받아 연결, 같은 날 옷차림을 걷는 그림에 맞춰 다시 받음(원본 `img6/`, 첨부는 `img/기준 <직업> 대기.png` + 주인공 시트, 전사 시트만 검은 칸 선이 있어 `cells=True`, 크기 기준은 줄 첫 칸 서 있는 자세 한 장 = 50). 54~58번 기술 자세(`docs/atlas/58`)도 같은 날 같은 방식(HERO LOOK + 기준 대기 그림 첨부)으로 다시 받아 연결(4줄 같은 간격이라 `POSE` 줄 경계 None). 70~87번은 2026-12-11에 받아 연결 완료(원본 `img5/`, 모음 그림 `img/추가 그림 모음.png`·`조준 가이드 모음.png`에서 아이콘·화살촉을 잘라 씀). 영웅 그림은 마젠타를 막힌 곳까지 지우고 세로 512로 줄여 `godot/assets/ui/hero_*.png`(도트 한 칸이 약 6px이어야 다른 직업과 맞는다. 원본 도트가 잘면 6px 칸으로 다시 찍고 외곽선 한 칸), 조준 그림은 밝기만 남긴 흰빛으로 바꿔 넣는다(기술 색을 곱하므로). 47번 희귀 장비 아이콘은 세트가 직업 전용이 되어 보류. 완료: 새 보스 3, 회전 유물, 방패 돌진, 정령 초상화, 무기 아이템 5장 + 새 종류 5장(20~24), 정령 성장·각성 모습 2장, 스테이지 바닥 6장. 정의서 `docs/atlas/38~45`). 완료 표시는 저장 파일이 있는지로 판단. v2 시트 키는 `tools/extract.py`에 모두 있다(정령 모습 `spirit_forms2/3`은 받은 뒤 추가). 바닥은 아틀라스가 아니라 1254px 원본을 128px로 줄여(`Image.BOX`) `godot/assets/floors/stage_N.png`에 넣는다(테두리가 있으면 먼저 잘라 낸다). 로고(`art/store_src/title_logo.png`)가 없으면 타이틀은 글자, 스플래시는 `prepare_store.py`가 글꼴로 이름을 쓴다.
3. 받기: 사용자가 `img2/`에 넣는다. 내용을 보고 작업과 짝지은 뒤 작업 파일의 "저장할 파일" 이름으로 `img/`에 복사한다(파일 이름 앞부분으로 시트를 찾는다).
4. 자르기: `python3 tools/extract.py <시트키>` → `art/atlas_src/_contact/<시트키>.png` 미리보기를 **반드시 눈으로** 확인한다. 개수가 맞아도 순서가 밀리는 일이 잦다.
   - 줄 이름표 없는 주인공 시트: `ycuts=[...]`로 줄 경계를 준다(빈 가로줄 위치를 재서 정함).
   - 작은 점이 그림으로 잡히면 `min_area`를 올린다. 붙은 그림이 합쳐지면 `dil=0`.
   - `order=True` 시트(UI 키트)는 세로 중심 순서로 ID가 매겨진다. 키 큰 그림이 앞에 올 수 있으니 `ids` 순서를 실제 결과에 맞춘다.
   - 작은 색 조각이 뭉개지면 그 시트의 `colors`를 올리거나 0(팔레트 축소 안 함).
   - 원본 셀 크기 대비 너무 크게 나오면 `f`(축소 배율)를 키운다.
   - 큰 그림(보스·중간 보스) 안에 세로/가로 틈이 생기면 격자선 제거가 곧은 외곽선을 지운 것이다: `grid_len=2000`. 칸 간격이 고르지만 이펙트가 옆 칸과 붙는 시트는 `ycuts` + `even=True`(줄 폭을 칸 수로 나누고 가장 빈 세로줄에서 자름).
   - 한 줄 칸 수가 정의서와 다르게 그려지는 일이 있다(화염 골렘 죽음 5+4). 줄마다 칸을 세어 `ids` 줄로 맞춘다.
5. 묶기: `python3 tools/pack_atlas.py` → `cd godot && godot --headless --import`.
6. 확인: `tools/verify.sh` 스크린샷, 필요하면 해당 직업으로 `--evo --ult` 실행해 화면을 본다.
- 스토어/타이틀 그림: 원본은 `art/store_src/`, `python3 tools/prepare_store.py`가 규격(아이콘 1024, 적응형 432, 스플래시 1920×1080 + 로고 합성, 타이틀, 대표 이미지 1024×500)으로 만든다.
- 아틀라스를 다시 만들기 전에 `godot/assets/atlas*` 를 백업해 두면 되돌리기 쉽다.

## 8. 밸런스 작업 흐름
- `tools/balance_sim.sh 4 /tmp/bal`(백그라운드) → 요약 표(직업별 생존 중앙값, 클리어 수, 레벨, 보스 처치).
- 한 직업만 볼 때는 같은 인자로 그 직업만 6판 병렬 실행하고 `python3 tools/balance_summary.py <폴더>`.
- `--log`의 1분 기록: 레벨, 체력, 처치, 몬스터 수, 골드, 무기(`or8*` = Lv8 진화), 보스가 있으면 `boss=남은% d=거리`.
- 처치 수가 다른 직업의 2배 이상이면 너무 센 것. `--no-class`와 비교하면 직업 무기 탓인지 알 수 있다.
- 봇은 보스에게서 멀리 떨어져 싸워 원거리 직업이 유리하게 나온다. 수치는 상대 비교용이다.
- 궁극기를 쿨타임으로 바꿨을 때 처치 충전이 없으면 7분 도살자에서 모두 죽었다(후반 생존이 궁극기 빈도에 크게 기댄다). 그래서 처치가 쿨타임을 조금 줄이고(최대 1.5배), 시작과 보스 출현 때 궁극기가 준비된다. 사용자는 궁극기 쿨타임이 기술보다 훨씬 길기를 원한다. 한 직업만 4판으로 비교하면 편차가 커서 결론을 못 낸다(같은 설정에서 레벨 19~63).
- 처치 목표 → 보스로 바꾼 뒤(2026-12, 1스테이지 4판): 18/20. 원거리(마법사, 엘프, 네크로맨서)는 4~5분에 보스, 근접(전사, 성전사)은 7~11분. 처치 수가 직업마다 크게 달라(7분에 2천~4만) 근접 직업은 판이 길다.
- 궁극 횟수·기술 자원 도입 후(2026-12, 1스테이지 4판): 전사 4/4, 마법사 4/4, 엘프 2/4(5분대 사망), 성전사 4/4, 네크로맨서 4/4. 궁극 기본 2회일 때는 14/20이라 3회로 올렸다.
- 사격 몬스터: 장소마다 사격 배율 `mobai.PLACE_SHOOT`(3 늪 0.5, 5 0.75, 6 0.8. 늪은 7종 중 4종이 쏜다).
- 마지막 측정(v2, 1스테이지, 7분 해골왕): 전사 2~4/4, 마법사 4/4(레벨 48~138, 가장 셈), 엘프 0~2/6(4~5분 고리 웨이브에 둘러싸여 죽음, 체력 +10→+30으로 올림), 성전사 4/4, 네크로맨서 4/4. 화면을 당긴 뒤 몬스터 생성 거리가 가까워져 엘프가 3분대에 죽던 문제는 `view_radius`에 `VIEW_ZOOM`을 곱해 예전 거리로 되돌려 해결. 2~12스테이지는 아직 측정 안 함(`--stage=N`).
- 능력치·직업 장비 도입 후(2026-12, `balance_stages.sh`, 그때 장비): 1·6·13스테이지 5/5, 18스테이지 9/10, 24스테이지 7/10(엘프 2판 모두 사망). 3장 공격 ×1.485, 4장 공격 ×1.69(체력은 ×1.15만), 3~4장 보스 체력 ×1.3, 신화 장비 능력치 22→18. 성전사는 늘 가장 느리다(13~16분, 주 능력치 힘 1.7·체력 0.8로 올림). 다음 후보: 성전사 직업 무기 피해.

- 난이도 개편 후(2026-12-09, `balance_stages.sh`, 그때 장비): 1스테이지 8/10(엘프·성전사 1판씩 사망), 6스테이지 3/5, 12스테이지 3/5. 네크로맨서는 6·12스테이지에서 4~5분에 죽고, 성전사는 판이 13~17분으로 가장 길다(6스테이지 마왕을 17분 안에 못 잡음). 1~3스테이지 몬스터 공격력 1.15 / 1.3 / 1.5, 성전사 공격력 +25%, 엘프 체력 +60, 네크로맨서 체력 +15. 다음 후보: 네크로맨서 뒤 스테이지 생존, 성전사 보스전 시간.

- 네크로맨서 버프(2026-12-09, 1스테이지): 버프 전 20판 중 12판 클리어(네크로맨서 2/4, 3~4분 사망). 영혼 2.5·반경 340, 기술 위력 ×1.25(`actives.CLASS_POW`), 기술 쓰면 뼈 갑옷 4초(×0.65)를 넣고 네크로맨서 5/6, 가장 이른 사망 7분.
- 직업 기술 개편 후(2026-12-09, `balance_sim.sh 4`, 1스테이지, 봇이 카드를 무작위로 고름): 13/20 클리어(전사 2, 마법사 3, 엘프 3, 성전사 2, 네크로맨서 3), 생존 중앙값 6:18. 고르는 기술에 따라 편차가 커졌다. 성전사는 여전히 11~12분으로 가장 길다.
- 5·6장 추가(2026-12-10, `balance_stages.sh` 2판, 장비 단계 7): 24스테이지 7/10, 30스테이지 5/10, 36스테이지 1/10(생존 중앙 8:32). 처음 넣은 값(체력 ×145, 공격 ×9.9)은 2분대에 모두 죽었다. 장비가 7단계 위로 오르지 않으니 5·6장 수치는 4장 끝보다 조금씩만 올린다. 초반 사망 원인은 바닥 공격(죽을 때 폭발 등, 한 번에 체력 45%)이라 장 특성 `blast`를 0.05 넘게 올리지 않는다.

- 후반 내 공격력 폭주 조절(2026-12-14, `balance_stages.sh` 2판, 그때 장비): 전에는 판 레벨이 100~230, 공격 배율 10~30배까지 올랐다. 판 레벨 25부터 필요 경험치 +(레벨-25)²(`Data.XP_LATE_*`), 판 레벨 40부터 레벨당 능력치 절반(`STAT_FULL_LV`/`STAT_LATE_K`, `run_level_points`)으로 끝 레벨 70~120. 대신 뒤 스테이지 몬스터를 덜어 줌(`main.stage_ease`, `STAGE_EASE_*`). 결과: 1스테이지 10/10, 6스테이지 10/10, 12스테이지 10/10, 24스테이지 10/10, 30스테이지 8~9/10, 36스테이지 5/10(전: 7/10, 엘프·마법사가 4~9분에 죽고 성전사는 16분 안에 못 끝내는 판이 있음). 2판씩은 편차가 커서(같은 설정 3~5/10) 36스테이지를 더 맞추려면 직업마다 4판 이상 돌린다.

## 9. 검증 체크리스트 (작업을 끝내기 전에)
1. 문법: `godot --headless --path godot --quit-after 2 2>&1 | grep -iE 'script error|parse error'` 가 비어 있다.
2. `data.gd`에 `},,`가 없다(`grep -c '},,' godot/scripts/data.gd` = 0). 딕셔너리 끝에 항목을 덧붙일 때 자주 생긴다.
3. `tools/verify.sh` → `VERIFY OK`, 스크린샷을 직접 본다.
4. 밸런스에 영향이 있으면 `balance_sim.sh`.
5. 사용자 문서 갱신: `README.md`(규칙, 수치, 디버그 인자), 필요하면 `docs/atlas`.
6. APK를 다시 만들어 둔다(설치는 요청이 있을 때만).

## 10. 현재 상태와 남은 일
- 완료(2026-12): 궁극기 횟수 제한(기본 3 + 수련 + 두루마리 + 보스 출현 + 결정), 기술 자원(투기/마나+물약/영혼), 행운, 소모품 상점, 일일 임무, 출석 7일, 직업 숙련도 Lv20, 스테이지 첫 클리어 보상. 인자 없는 창 실행은 메인 화면에서 출석이 저장된다(headless 실행은 저장 안 함).
- 완료(v2, `docs/plan_v2.md`): 스테이지 6개 + 보스 6명 기술, 스테이지 선택, 직업 무기 아이템 + 무기고(장착/합성/상점), 유물(직업마다 다른 동작), 정령 만남·대화·계약, 기술 레벨 해금 + 전사 방패 돌진, 화면 1.25배 + 글자 확대, 4개 언어(자동 + 설정, 중국어 Fusion Pixel 글꼴).
- 완료: 5직업 + 고유 시스템, 직업 무기/진화/궁극기, 직업 기술 15종(Q, E, R) + 궁극기 쿨타임 + 기술 가속 3종(모래시계 패시브, 투구, 명상), 이름 변경(던전 챔피언), 장비 5등급 + 대장간, 정령 4종, 보스 3종, 업적 23개, 오프라인 원자적 저장, 모든 정식 그림(29개 작업) 연결, 앱 아이콘/스플래시/타이틀, Android 디버그 APK 설치 확인(SM-S916N).
- 완료(2026-12): 상점 5탭(판매 15%, 2026-12-09에 30%→15%), 무기 색 변종 1056종(꿰뚫는 변종 포함), 무기 관통 특성(`w_pierce`/`w_no_pierce`), 무기 세기별 타격 진동(`_hit_buzz`), 대장간 융합(융합석·촉매, 너프/비슷/상승/유니크), 캐릭터 이름·시작 직업, 장비에 따른 주인공 모습(몸 색 + 무기 빛 테두리).
- 완료(2026-12): 직업마다 기술 자원과 가득 찬 효과가 다름(투기/신성력/마나/기력/영혼), 전사 분노 가득 충격파, 무기 기술 20종(`wtech.gd`), 이름 장비 300개(`Data.named_gear()`, 효과 20종 × 칸 5 × 등급 3) + 상점 "장비" 탭(8칸, 진열 바꾸기 100G).
- 완료(2026-12-24 "너무 쉽다, 처음부터 아이템빨"): 스테이지별 등급 상한(`Data.gear_cap`/`wgrade_cap`/`unique_k`, `main.LOADOUTS`와 맞춤: 1~2스테이지는 장비 1등급·무기 중 등급까지, 세트 없음), 1장 몬스터 공격 1.85~2.3, 1~3스테이지 보스 체력 9천/3만/7만, 회복 물약 드롭 0.3%·정예 30%, 기술 게이지 수급 줄임(`actives.MANA_REGEN` 2.4, `KILL_RATE`, 기술 물약 드롭 줄임. 쿨타임이 끝나도 게이지가 모자라면 못 쓴다, HUD 게이지 붉게 고동 `actives.starving`), 장비·무기 옵션 "기술 게이지 최대"(`res_max`)·"회복"(`res_gain`), 기의 그릇 5단계(모든 직업 회복 +10%), 기술 물약 주머니는 모든 직업. `--log` 끝줄 `GAUGE starve=게이지가 모자랐던 시간% casts wg gear hplow=가장 낮았던 체력%`. 봇 측정(`balance_stages.sh "1 2 4 6 12" 2`, 고친 뒤): 50/50 클리어, 1스테이지 시간 중앙 4:30 → 6:36, 최저 체력 1스테이지 67~96%·2스테이지 26~82%·4스테이지 2~85%. 봇은 여전히 다 깬다. 직접 플레이로 더 올릴지 결정.
- 완료(2026-12-09): 직업 기술 개편(칸마다 후보 4 = 60종, 카드 고르기, 기술 진화, 궁극기 진화 5), 몬스터 상태 이상 10종, 오라·이동·관통 그림, 기술 자세, 기술 카드 장면 그림 60장, 효과음 38개, 4개 언어.
- 남은 일:
  - 마법사가 봇 기준 가장 쉽다. 직접 플레이 후 더 낮출지 결정.
  - 골드(2026-12-09): 판 중 골드는 상자에서만 나오고 튄 동전은 12초 안에 주워야 한다(사용자: "모으기가 생각보다 어려워야"). 처치·보스 동전, 생존 시간 골드는 없앴다. 봇 승리 한 판: 1스테이지 190~540G, 6스테이지 1,350~1,720G, 12스테이지 2,130~2,420G(예전 1스테이지 2~5천G). 가격은 1.5~2배로 올림. 설계 `docs/plans/2026-12-09-gold-economy.md`. 직접 플레이로 속도 확인 필요.
  - 패키지 ID `com.woonaji.dungeonchampion`(2026-12-21 확정, 두 프리셋 모두. 예전 `dev.monsterhunter.test`로 깐 폰에는 새 앱으로 설치되고 저장은 넘어오지 않는다). 플레이에 올린 뒤에는 바꿀 수 없다.
  - 출시 서명 키: `~/keys/dungeonchampion-release.keystore`(별칭 dungeonchampion), 비밀번호는 `~/keys/dungeonchampion-release.env`. 저장소에 넣지 않는다.
  - 구글 플레이 출시 진행 중(2026-12-08): gradle 빌드 + 안드로이드 빌드 템플릿(`godot/android/build`, 대상 API 36, 16KB 정렬 OK), 출시 프리셋은 AAB. 골드 인앱 결제 4종 + 저장 서명 완료. 남은 일은 `docs/release_play.md`(개발자 계정 인증 대기 중, 패키지 ID 미정, 라이선스 공개키 → `iap.gd LICENSE_KEY`, 비공개 테스트 12명 × 14일).
  - iOS: 기기 테스트 못 함(Xcode `devicectl` 없음). iOS 내보내기 설정 필요.
  - 유료 상점(나중), Game Center/Play Games 연동은 선택(로컬 기록이 기준).
  - 골드 충전(2026-12-18 사용자 결정): 인앱 결제와 **보상형 광고 보기**를 둘 다 둔다(2026-12-21 게임 쪽 완료, 테스트 광고. AdMob 앱 ID·광고 단위 ID 넣음. 개인정보처리방침 `site/privacy.html` → https://chaels7.github.io/dungeonChampion/privacy.html. AdMob 유럽 동의 메시지·지급 정보 완료(2026-12-21, 사용자). app-ads.txt는 별도 공개 저장소 `chaels7/chaels7.github.io`(https://chaels7.github.io/app-ads.txt, 맨 위 주소는 설치 페이지로 넘김). 남은 것: 플레이 콘솔 개발자 웹사이트에 `https://chaels7.github.io` 적기, 광고 포함 신고, 출시 후 AdMob에서 스토어 연결). 광고는 하루 1번만, 골드 묶음마다 보는 광고 **개수**가 다르다(광고 길이는 광고 회사가 정하므로 개수로 나눔. 예: 1편 100G, 2편 연속 250G, 3편 연속 450G, 다 봐야 지급). 하면 광고 SDK가 3장 오프라인 예외(통신은 결제·광고만)에 들어가고, 개인정보처리방침·광고 포함 표시·동의 화면(UMP)이 필요하다.
  - 지인 테스트 배포: 새 APK는 `gh release create vX.Y.Z build/DungeonChampion.apk`(파일 이름 유지).
