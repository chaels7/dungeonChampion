# 이미지 생성 작업 폴더 (v2: 스테이지, 보스, 회전 유물, 무기 아이템, 정령 대화)

아직 게임에 없는 그림을 **이미지 한 장 = 작업 파일 한 개**로 정리했습니다. 위에서부터 순서대로 만듭니다.
각 작업 파일의 프롬프트에는 공통 블록(STYLE, MOTION, FX_STYLE, 캐릭터 설명)이 모두 풀려 있어 그대로 복사하면 됩니다.

- 이 폴더는 `python3 tools/make_gen_tasks.py`가 정의서(`docs/atlas/`)에서 만듭니다. 직접 고치지 말고 정의서를 고친 뒤 다시 실행합니다.
- **완료 표시**는 저장할 파일이 실제로 있는지로 정합니다. 파일을 넣고 다시 실행하면 갱신됩니다.
- 진행: **92 / 92**

## 공통 작업 방법
1. 작업 파일의 "첨부할 기준 이미지"를 함께 올리고 프롬프트를 붙여 넣습니다. 기준 이미지가 있어야 기존 그림과 크기, 외곽선, 색감이 맞습니다.
2. 마음에 드는 결과가 나오면 첫 장을 같은 묶음의 다음 작업에 기준 이미지로 계속 첨부합니다.
3. 칸 하나만 어긋나면 시트 전체를 다시 뽑지 말고 그 칸만 다시 요청합니다.
4. 시트(`img/`)는 저장 후 `python3 tools/extract.py <시트키>` → `python3 tools/pack_atlas.py` → `cd godot && godot --headless --import`.
5. 직업 그림(주인공, 직업 기술)은 패킹할 때 **직업별 아틀라스**(`godot/assets/atlas_<직업>.png`)로 따로 묶입니다. 선택한 직업 것만 불러와 메모리를 아낍니다.

## 작업 목록 (우선순위 순)

| # | 작업 | 저장 파일 | 상태 | 메모 |
|---|---|---|---|---|
| 01 | [boss_spider_queen](01_boss_spider_queen.md) | `img/보스 거미 여왕.png` | ✅ | 3스테이지 보스. 넣으면 임시(색 입힌 도살자) 대신 바로 보인다 |
| 02 | [boss_frost_lich](02_boss_frost_lich.md) | `img/보스 서리 리치.png` | ✅ | 4스테이지 보스 |
| 03 | [boss_flame_golem](03_boss_flame_golem.md) | `img/보스 화염 골렘.png` | ✅ | 5스테이지 보스 |
| 04 | [relics](04_relics.md) | `img/회전 유물 시트.png` | ✅ | 직업마다 다른 회전 유물 15종 + 줍기 상자 |
| 05 | [skill_bash](05_skill_bash.md) | `img/방패 돌진 아이콘.png` | ✅ | 전사 Q 기술 아이콘 |
| 06 | [spirit_portraits](06_spirit_portraits.md) | `img/정령 초상화.png` | ✅ | 정령 만남 대화 창 |
| 07 | [witem_warrior](07_witem_warrior.md) | `img/무기 아이템 전사.png` | ✅ | 무기고, 무기 획득 |
| 08 | [witem_mage](08_witem_mage.md) | `img/무기 아이템 마법사.png` | ✅ |  |
| 09 | [witem_elf](09_witem_elf.md) | `img/무기 아이템 엘프.png` | ✅ |  |
| 10 | [witem_paladin](10_witem_paladin.md) | `img/무기 아이템 성전사.png` | ✅ |  |
| 11 | [witem_necromancer](11_witem_necromancer.md) | `img/무기 아이템 네크로맨서.png` | ✅ |  |
| 12 | [spirit_form2](12_spirit_form2.md) | `img/정령 성장 모습.png` | ✅ | 정령 Lv3~4 모습 |
| 13 | [spirit_form3](13_spirit_form3.md) | `img/정령 각성 모습.png` | ✅ | 정령 Lv5 각성 모습 |
| 14 | [floor_stage1](14_floor_stage1.md) | `godot/assets/floors/stage_1.png` | ✅ | 버려진 지하묘지 바닥 타일(128×128) |
| 15 | [floor_stage2](15_floor_stage2.md) | `godot/assets/floors/stage_2.png` | ✅ | 피의 도살장 바닥 타일(128×128) |
| 16 | [floor_stage3](16_floor_stage3.md) | `godot/assets/floors/stage_3.png` | ✅ | 독거미 늪 바닥 타일(128×128) |
| 17 | [floor_stage4](17_floor_stage4.md) | `godot/assets/floors/stage_4.png` | ✅ | 얼어붙은 성채 바닥 타일(128×128) |
| 18 | [floor_stage5](18_floor_stage5.md) | `godot/assets/floors/stage_5.png` | ✅ | 용암 협곡 바닥 타일(128×128) |
| 19 | [floor_stage6](19_floor_stage6.md) | `godot/assets/floors/stage_6.png` | ✅ | 마왕의 옥좌 바닥 타일(128×128) |
| 20 | [witem2_warrior](20_witem2_warrior.md) | `img/무기 아이템2 전사.png` | ✅ | 새 무기 종류 아이콘 11개 |
| 21 | [witem2_mage](21_witem2_mage.md) | `img/무기 아이템2 마법사.png` | ✅ | 새 무기 종류 아이콘 11개 |
| 22 | [witem2_elf](22_witem2_elf.md) | `img/무기 아이템2 엘프.png` | ✅ | 새 무기 종류 아이콘 11개 |
| 23 | [witem2_paladin](23_witem2_paladin.md) | `img/무기 아이템2 성전사.png` | ✅ | 새 무기 종류 아이콘 11개 |
| 24 | [witem2_necromancer](24_witem2_necromancer.md) | `img/무기 아이템2 네크로맨서.png` | ✅ | 새 무기 종류 아이콘 11개 |
| 25 | [loot_items](25_loot_items.md) | `img/소모 아이템 시트.png` | ✅ | 회복 물약, 마나 물약, 궁극의 결정, 행운 아이콘 |
| 26 | [class_gear_warrior](26_class_gear_warrior.md) | `img/직업 장비 전사.png` | ✅ | 전사 장비 29개(투구, 갑옷, 장갑, 장화, 보조 × 5종 + 직업 반지·목걸이 4) |
| 27 | [class_gear_mage](27_class_gear_mage.md) | `img/직업 장비 마법사.png` | ✅ | 마법사 장비 29개(투구, 갑옷, 장갑, 장화, 보조 × 5종 + 직업 반지·목걸이 4) |
| 28 | [class_gear_elf](28_class_gear_elf.md) | `img/직업 장비 엘프.png` | ✅ | 엘프 장비 29개(투구, 갑옷, 장갑, 장화, 보조 × 5종 + 직업 반지·목걸이 4) |
| 29 | [class_gear_paladin](29_class_gear_paladin.md) | `img/직업 장비 성전사.png` | ✅ | 성전사 장비 29개(투구, 갑옷, 장갑, 장화, 보조 × 5종 + 직업 반지·목걸이 4) |
| 30 | [class_gear_necromancer](30_class_gear_necromancer.md) | `img/직업 장비 네크로맨서.png` | ✅ | 네크로맨서 장비 29개(투구, 갑옷, 장갑, 장화, 보조 × 5종 + 직업 반지·목걸이 4) |
| 31 | [accessories](31_accessories.md) | `img/공용 장신구.png` | ✅ | 반지 4 + 목걸이 4 (모든 직업) |
| 32 | [ally_wolf_motion](32_ally_wolf_motion.md) | `img/늑대 움직임 시트.png` | ✅ | 엘프 늑대: 종종걸음, 질주, 앉기, 도약, 울기 |
| 33 | [ally_skel_motion](33_ally_skel_motion.md) | `img/해골 움직임 시트.png` | ✅ | 네크로맨서 해골: 비틀걸음, 서 있기, 무너짐 (군주 포함) |
| 34 | [xp_flask](34_xp_flask.md) | `img/경험치 물약병.png` | ✅ | 판 중 오른쪽 위 경험치 물약병: 채움 8단계 + 레벨 업 번쩍 4프레임 |
| 35 | [boss_hd_skeleton_king](35_boss_hd_skeleton_king.md) | `img/HD 보스 해골 왕.png` | ✅ | 1스테이지 보스 고해상도(셀 128 게임 픽셀). 넣으면 예전 그림 대신 자동으로 잘린다 |
| 36 | [boss_hd_butcher](36_boss_hd_butcher.md) | `img/HD 보스 도살자.png` | ✅ | 2스테이지 보스 고해상도(셀 128 게임 픽셀). 넣으면 예전 그림 대신 자동으로 잘린다 |
| 37 | [boss_hd_demon_lord](37_boss_hd_demon_lord.md) | `img/HD 보스 마왕.png` | ✅ | 6스테이지 보스 고해상도(셀 128 게임 픽셀). 넣으면 예전 그림 대신 자동으로 잘린다 |
| 38 | [boss_hd_spider_queen](38_boss_hd_spider_queen.md) | `img/HD 보스 거미 여왕.png` | ✅ | 3스테이지 보스 고해상도(셀 128 게임 픽셀). 넣으면 예전 그림 대신 자동으로 잘린다 |
| 39 | [boss_hd_frost_lich](39_boss_hd_frost_lich.md) | `img/HD 보스 서리 리치.png` | ✅ | 4스테이지 보스 고해상도(셀 128 게임 픽셀). 넣으면 예전 그림 대신 자동으로 잘린다 |
| 40 | [boss_hd_flame_golem](40_boss_hd_flame_golem.md) | `img/HD 보스 화염 골렘.png` | ✅ | 5스테이지 보스 고해상도(셀 128 게임 픽셀). 넣으면 예전 그림 대신 자동으로 잘린다 |
| 41 | [mon_v3a](41_mon_v3a.md) | `img/새 몬스터 시트 A.png` | ✅ | 장소 1~3 새 몬스터 6종: 망령, 해골 방패병, 구더기 떼, 돼지 도살꾼, 독두꺼비, 독거미 |
| 42 | [mon_v3b](42_mon_v3b.md) | `img/새 몬스터 시트 B.png` | ✅ | 장소 4~6 새 몬스터 6종: 얼음 정령, 설인, 불도마뱀, 마그마 슬라임, 지옥견, 악마 마법사 |
| 43 | [mid_1](43_mid_1.md) | `img/중간 보스 시트 1.png` | ✅ | 중간 보스 무덤지기, 고기 골렘 |
| 44 | [mid_2](44_mid_2.md) | `img/중간 보스 시트 2.png` | ✅ | 중간 보스 늪 마녀, 서리 기사 |
| 45 | [mid_3](45_mid_3.md) | `img/중간 보스 시트 3.png` | ✅ | 중간 보스 용암 드레이크, 지옥 기사 |
| 46 | [status_fx](46_status_fx.md) | `img/상태 이상 효과 시트.png` | ✅ | 몬스터 상태: 기절 별, 얼음, 화상, 독, 출혈, 둔화, 묶임, 공포, 저주, 방어 깨짐 |
| 47 | [move_fx](47_move_fx.md) | `img/이동 타격 효과 시트.png` | ✅ | 점멸, 속도선, 돌진, 구르기, 관통 궤적·출구, 밀쳐내기, 땅 가르기 |
| 48 | [auras](48_auras.md) | `img/주인공 오라 시트.png` | ✅ | 분노·광전사·회복·보호막·힘·마나·바람·리치·저주·반사 오라 (가운데 비움) |
| 49 | [sx_warrior](49_sx_warrior.md) | `img/전사 새 기술 효과.png` | ✅ | 전사 새 기술 9개 + 궁극기 진화 효과 |
| 50 | [sx_mage](50_sx_mage.md) | `img/마법사 새 기술 효과.png` | ✅ | 마법사 새 기술 9개 + 궁극기 진화 효과 |
| 51 | [sx_elf](51_sx_elf.md) | `img/엘프 새 기술 효과.png` | ✅ | 엘프 새 기술 9개 + 궁극기 진화 효과 |
| 52 | [sx_paladin](52_sx_paladin.md) | `img/성전사 새 기술 효과.png` | ✅ | 성전사 새 기술 9개 + 궁극기 진화 효과 |
| 53 | [sx_necromancer](53_sx_necromancer.md) | `img/네크로맨서 새 기술 효과.png` | ✅ | 네크로맨서 새 기술 9개 + 궁극기 진화 효과 |
| 54 | [pose_warrior](54_pose_warrior.md) | `img/전사 기술 자세.png` | ✅ | 전사 시전·돌진·힘 모으기·방어 자세. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결) |
| 55 | [pose_mage](55_pose_mage.md) | `img/마법사 기술 자세.png` | ✅ | 마법사 시전·돌진·힘 모으기·방어 자세. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결) |
| 56 | [pose_elf](56_pose_elf.md) | `img/엘프 기술 자세.png` | ✅ | 엘프 시전·돌진·힘 모으기·방어 자세. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결) |
| 57 | [pose_paladin](57_pose_paladin.md) | `img/성전사 기술 자세.png` | ✅ | 성전사 시전·돌진·힘 모으기·방어 자세. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결) |
| 58 | [pose_necromancer](58_pose_necromancer.md) | `img/네크로맨서 기술 자세.png` | ✅ | 네크로맨서 시전·돌진·힘 모으기·방어 자세. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결) |
| 59 | [skill_icons2](59_skill_icons2.md) | `img/새 기술 아이콘.png` | ✅ | 새 기술 45개 + 진화 궁극기 5개 |
| 60 | [card_warrior](60_card_warrior.md) | `img/전사 기술 카드.png` | ✅ | 전사 기술 12개 카드 장면 (아틀라스 아님, 검정 줄로 잘라 godot/assets/skillart/) |
| 61 | [card_mage](61_card_mage.md) | `img/마법사 기술 카드.png` | ✅ | 마법사 기술 12개 카드 장면 (아틀라스 아님, 검정 줄로 잘라 godot/assets/skillart/) |
| 62 | [card_elf](62_card_elf.md) | `img/엘프 기술 카드.png` | ✅ | 엘프 기술 12개 카드 장면 (아틀라스 아님, 검정 줄로 잘라 godot/assets/skillart/) |
| 63 | [card_paladin](63_card_paladin.md) | `img/성전사 기술 카드.png` | ✅ | 성전사 기술 12개 카드 장면 (아틀라스 아님, 검정 줄로 잘라 godot/assets/skillart/) |
| 64 | [card_necromancer](64_card_necromancer.md) | `img/네크로맨서 기술 카드.png` | ✅ | 네크로맨서 기술 12개 카드 장면 (아틀라스 아님, 검정 줄로 잘라 godot/assets/skillart/) |
| 65 | [witem3_warrior](65_witem3_warrior.md) | `img/무기 아이템3 전사.png` | ✅ | 전사 추가 무기 종류 4개 × 등급 5 = 20개 (없으면 비슷한 그림에 색을 입혀 쓴다) |
| 66 | [witem3_mage](66_witem3_mage.md) | `img/무기 아이템3 마법사.png` | ✅ | 마법사 추가 무기 종류 4개 × 등급 5 = 20개 (없으면 비슷한 그림에 색을 입혀 쓴다) |
| 67 | [witem3_elf](67_witem3_elf.md) | `img/무기 아이템3 엘프.png` | ✅ | 엘프 추가 무기 종류 4개 × 등급 5 = 20개 (없으면 비슷한 그림에 색을 입혀 쓴다) |
| 68 | [witem3_paladin](68_witem3_paladin.md) | `img/무기 아이템3 성전사.png` | ✅ | 성전사 추가 무기 종류 4개 × 등급 5 = 20개 (없으면 비슷한 그림에 색을 입혀 쓴다) |
| 69 | [witem3_necromancer](69_witem3_necromancer.md) | `img/무기 아이템3 네크로맨서.png` | ✅ | 네크로맨서 추가 무기 종류 4개 × 등급 5 = 20개 (없으면 비슷한 그림에 색을 입혀 쓴다) |
| 88 | [move_warrior](88_move_warrior.md) | `img/전사 기술 동작.png` | ✅ | 전사 기술 고유 동작 6개 × 4칸. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결) |
| 89 | [move_mage](89_move_mage.md) | `img/마법사 기술 동작.png` | ✅ | 마법사 기술 고유 동작 6개 × 4칸. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결) |
| 90 | [move_elf](90_move_elf.md) | `img/엘프 기술 동작.png` | ✅ | 엘프 기술 고유 동작 6개 × 4칸. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결) |
| 91 | [move_paladin](91_move_paladin.md) | `img/성전사 기술 동작.png` | ✅ | 성전사 기술 고유 동작 6개 × 4칸. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결) |
| 92 | [move_necromancer](92_move_necromancer.md) | `img/네크로맨서 기술 동작.png` | ✅ | 네크로맨서 기술 고유 동작 6개 × 4칸. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결) |
| 70 | [menu_hero_warrior](70_menu_hero_warrior.md) | `img/메인 영웅 전사.png` | ✅ | 전사 메인 화면 전신 그림 (아틀라스 아님, 배경 지워 godot/assets/ui/hero_warrior.png). 참고 시트를 꼭 붙인다 |
| 71 | [menu_hero_mage](71_menu_hero_mage.md) | `img/메인 영웅 마법사.png` | ✅ | 마법사 메인 화면 전신 그림 (아틀라스 아님, 배경 지워 godot/assets/ui/hero_mage.png). 참고 시트를 꼭 붙인다 |
| 72 | [menu_hero_elf](72_menu_hero_elf.md) | `img/메인 영웅 엘프.png` | ✅ | 엘프 메인 화면 전신 그림 (아틀라스 아님, 배경 지워 godot/assets/ui/hero_elf.png). 참고 시트를 꼭 붙인다 |
| 73 | [menu_hero_paladin](73_menu_hero_paladin.md) | `img/메인 영웅 성전사.png` | ✅ | 성전사 메인 화면 전신 그림 (아틀라스 아님, 배경 지워 godot/assets/ui/hero_paladin.png). 참고 시트를 꼭 붙인다 |
| 74 | [menu_hero_necromancer](74_menu_hero_necromancer.md) | `img/메인 영웅 네크로맨서.png` | ✅ | 네크로맨서 메인 화면 전신 그림 (아틀라스 아님, 배경 지워 godot/assets/ui/hero_necromancer.png). 참고 시트를 꼭 붙인다 |
| 75 | [aim_band](75_aim_band.md) | `img/조준 가이드 띠.png` | ✅ | 기술 조준 가이드: 띠 테두리(고정), 가로로 늘려 쓴다 (검정 배경, 아틀라스 아님, godot/assets/ui/aim_band.png) |
| 76 | [aim_flow](76_aim_flow.md) | `img/조준 가이드 흐름.png` | ✅ | 기술 조준 가이드: 띠 안을 흐르는 화살표 무늬, 이음매 없는 타일 (검정 배경, 아틀라스 아님, godot/assets/ui/aim_flow.png) |
| 77 | [aim_head](77_aim_head.md) | `img/조준 가이드 화살촉.png` | ✅ | 기술 조준 가이드: 띠 끝 화살촉, 고동친다 (검정 배경, 아틀라스 아님, godot/assets/ui/aim_head.png) |
| 78 | [aim_range](78_aim_range.md) | `img/조준 가이드 사거리.png` | ✅ | 기술 조준 가이드: 최대 사거리 원, 천천히 돈다 (검정 배경, 아틀라스 아님, godot/assets/ui/aim_range.png) |
| 79 | [aim_origin](79_aim_origin.md) | `img/조준 가이드 발밑.png` | ✅ | 기술 조준 가이드: 발밑 안쪽 고리, 시계 방향으로 돈다 (검정 배경, 아틀라스 아님, godot/assets/ui/aim_origin.png) |
| 80 | [aim_runes](80_aim_runes.md) | `img/조준 가이드 룬.png` | ✅ | 기술 조준 가이드: 발밑 룬 고리, 반대로 돈다 (검정 배경, 아틀라스 아님, godot/assets/ui/aim_runes.png) |
| 81 | [aim_spark](81_aim_spark.md) | `img/조준 가이드 불꽃.png` | ✅ | 기술 조준 가이드: 띠 끝 불꽃 8칸 시트 (검정 배경, 아틀라스 아님, godot/assets/ui/aim_spark.png) |
| 82 | [fx_extra_hit](82_fx_extra_hit.md) | `img/추가 타격 이펙트.png` | ✅ | 도끼 타격, 검기, 늑대 물기, 벌레 터짐 (지금은 다른 그림에 색을 입혀 대신 씀) |
| 83 | [fx_extra_burst](83_fx_extra_burst.md) | `img/추가 폭발 이펙트.png` | ✅ | 불꽃 폭발(불벽·불기둥), 전사 분노 폭발, 정령 등장·퇴장 |
| 84 | [fx_extra_vine](84_fx_extra_vine.md) | `img/추가 덩굴 뼈창.png` | ✅ | 엘프 덩굴 기술, 네크로맨서 뼈 일제 발사 창 |
| 85 | [fx_special](85_fx_special.md) | `img/특수기 이펙트.png` | ✅ | 직업 특수기 발동 이펙트 4종(마법사·엘프·성전사·네크로맨서, 전사는 83번 분노 폭발) |
| 86 | [icons_special](86_icons_special.md) | `img/특수기 아이콘.png` | ✅ | 특수기 버튼 아이콘 5 + 자물쇠 + 금화 주머니 |
| 87 | [ally_skel_tiers](87_ally_skel_tiers.md) | `img/해골 등급 시트.png` | ✅ | 네크로맨서 해골 전사(Lv3)·해골 기사(Lv5) 걷기·서기·공격 |

## 우선순위 이유
- 01~03: 새 스테이지 보스. 지금은 다른 보스에 색만 입혀서 가장 눈에 띈다.
- 04~06: 회전 유물, 방패 돌진, 정령 대화 초상화. 판마다 보인다.
- 07~11: 직업 무기 아이템 아이콘(무기고).
- 12~13: 정령 성장(Lv3~4), 각성(Lv5) 모습. 지금은 아기 그림을 키워 쓴다.
- 14~19: 스테이지 바닥. 지금은 공용 바닥에 색만 입힌다.
- 시트를 받은 뒤 `tools/extract.py`에 시트 키를 추가해야 한다(각 정의서 4~5장).
