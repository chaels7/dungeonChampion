# 64. 기술·기본 공격 추가 그림 (빠진 이펙트, 특수기, 해골 등급)

상태: spec / 시트 6장 / 2026-12-11 검토

## 1. 왜 필요한가 (검토 결과)
코드가 그림 후보 목록에서 먼저 찾는 정식 그림이 아틀라스에 없어, 지금은 비슷한 다른 그림에 색을 입혀 대신 쓰는 것들이다. 받으면 코드 수정 없이 바로 바뀐다(1~3번). 4~6번은 이번에 생긴 기능(직업 특수기, 해골 등급 진화)에 맞는 그림이다.

이미 명세가 있어 여기서 뺀 것: 늑대·해골 기본 움직임(50번, 작업 32~33), 회복·마나 물약과 궁극의 결정(46번, 작업 25), 조준 가이드(63번).

| 그림 ID | 쓰는 곳 | 지금 대신 쓰는 것 |
|---|---|---|
| `fx_axe_hit` | 무기 기술(도끼 종류) 타격 `wtech.gd` | 빨간 고리 |
| `fx_slash_wave` | 무기 기술(검 종류) 검기 `wtech.gd` | 기본 베기 그림 |
| `fx_bite` | 엘프 늑대 물기 `actives.gd` | 베기 타격 |
| `fx_death_bug` | 거미 여왕 알·벌레가 터질 때 `boss.gd` | 독 고리 |
| `fx_fire_burst` | 마법사 불벽·불기둥 `actives.gd` | 적 화염구 |
| `fx_rage_burst` | 전사 특수기 분노 폭발 `classes.gd` | 빨간 고리 |
| `fx_spirit_appear` / `fx_spirit_vanish` | 정령이 나타남/사라짐 `spirit.gd` | 소환 문 / 연기 |
| `sx_vines` | 엘프 덩굴 기술 `actives.gd` | 덫 닫힘 |
| `proj_bonespear` | 네크로맨서 뼈 일제 발사 `actives.gd` | 뼈 파편 |
| `fx_special_mage/elf/paladin/necromancer` | 직업 특수기 발동(전사는 `fx_rage_burst`) | 공용 고리 |
| `icon_special_<직업>` | 특수기 버튼 아이콘 `ui.set_special` | 공용 아이콘(힘, 화염 정령, 화살, 하트, 처치) |
| `icon_lock` | 강화 창 잠긴 칸 `main.sp_rows` | 힘 아이콘 |
| `item_gold_pouch` | 판 중 금화 주머니 `skills.SPRITES.loot_pouch` | 금화 아이콘 |
| `ally_skeleton_t1_*`, `ally_skeleton_t2_*` | 해골 전사(Lv3)·해골 기사(Lv5) `classes.gd` | 기본 해골에 색·크기만 바꿈 |

## 2. 프레임 목록

### 시트 1. 타격 이펙트 (`img/추가 타격 이펙트.png`, 공용 아틀라스)
| ID | 셀 | 프레임 | 그림 |
|---|---|---|---|
| `fx_axe_hit_0..4` | 48×48 | 5 | 도끼가 찍힌 자리: 둔탁한 주황 섬광 + 사방으로 튀는 쇳조각 |
| `fx_slash_wave_0..4` | 64×32 | 5 | 앞으로 날아가는 초승달 검기(오른쪽 방향), 하늘색 흰빛, 뒤로 끌리는 잔상 |
| `fx_bite_0..3` | 32×32 | 4 | 위아래 이빨 자국이 콱 닫힘(연녹색 영혼 빛) |
| `fx_death_bug_0..4` | 32×32 | 5 | 초록 벌레가 터지며 독즙이 튐 |

### 시트 2. 폭발·등장 이펙트 (`img/추가 폭발 이펙트.png`, 공용 아틀라스)
| ID | 셀 | 프레임 | 그림 |
|---|---|---|---|
| `fx_fire_burst_0..5` | 64×64 | 6 | 땅에서 솟는 불꽃 폭발(주황 → 노랑 → 연기) |
| `fx_rage_burst_0..5` | 96×96 | 6 | 전사 분노 폭발: 붉은 기운이 몸에서 터져 나가는 방사형 충격, 불똥 |
| `fx_spirit_appear_0..5` | 64×64 | 6 | 빛 알갱이가 모여 원을 그리며 솟는 등장(흰빛, 게임에서 정령 색을 입힘) |
| `fx_spirit_vanish_0..4` | 48×48 | 5 | 빛이 흩어지며 위로 사라짐(흰빛) |

### 시트 3. 덩굴·뼈창 (`img/추가 덩굴 뼈창.png`, 공용 아틀라스)
| ID | 셀 | 프레임 | 그림 |
|---|---|---|---|
| `sx_vines_0..5` | 96×64 | 6 | 3/4 위에서 본 바닥에서 가시 덩굴이 솟아 휘감음 → 조임 → 시듦 (발 피벗) |
| `proj_bonespear_0..1` | 32×12 | 2 | 오른쪽으로 나는 뼈 창, 끝에 초록 영혼 불 |

### 시트 4. 직업 특수기 발동 (`img/특수기 이펙트.png`, 공용 아틀라스)
| ID | 셀 | 프레임 | 그림 |
|---|---|---|---|
| `fx_special_mage_0..5` | 96×96 | 6 | 원소 폭풍: 불·얼음·번개가 소용돌이치며 터짐 |
| `fx_special_elf_0..5` | 96×96 | 6 | 일제 사격: 활시위에서 빛 화살 다발이 부채꼴로 퍼져 나감 |
| `fx_special_paladin_0..5` | 96×96 | 6 | 신성 폭발: 금빛 십자 광채가 위로 솟고 둥근 빛이 퍼짐 |
| `fx_special_necromancer_0..5` | 96×96 | 6 | 시체 대군: 땅의 초록 마법진에서 해골 손들이 솟아오름 |

### 시트 5. 아이콘 (`img/특수기 아이콘.png`, 공용 아틀라스, 32×32)
`icon_special_warrior`(불타는 주먹), `icon_special_mage`(원소 셋이 도는 구슬), `icon_special_elf`(화살 세 개 다발), `icon_special_paladin`(빛나는 방패와 십자), `icon_special_necromancer`(해골 셋), `icon_lock`(자물쇠), `item_gold_pouch`(금화가 넘치는 가죽 주머니)

### 시트 6. 해골 전사·기사 (`img/해골 등급 시트.png`, 네크로맨서 아틀라스)
| ID | 셀 | 프레임 | 그림 |
|---|---|---|---|
| `ally_skeleton_t1_walk_0..5` | 16×16 | 6 | 해골 전사: 뼈 투구 + 둥근 방패 + 녹슨 칼, 비틀걸음 |
| `ally_skeleton_t1_idle_0..3` | 16×16 | 4 | 해골 전사 서서 흔들림 |
| `ally_skeleton_t1_atk_0..2` | 20×16 | 3 | 해골 전사 내려베기 |
| `ally_skeleton_t2_walk_0..5` | 20×20 | 6 | 해골 기사: 초록 불 흐르는 녹슨 판금 갑옷 + 큰 검, 무게 있는 걸음 |
| `ally_skeleton_t2_idle_0..3` | 20×20 | 4 | 해골 기사 서서 숨 쉬듯 흔들림, 눈의 초록 불 일렁임 |
| `ally_skeleton_t2_atk_0..2` | 28×20 | 3 | 해골 기사 크게 내려찍기(땅에 초록 충격) |

## 3. 생성 프롬프트

### 시트 1. 타격 이펙트
```
{STYLE}
{FX_STYLE}
hit effect animation sheet for a dark fantasy action game, 4 rows, image size 1536x1024, magenta background,
row 1: a heavy axe impact: a dull orange flash and iron shards flying outward, 5 cells 48x48,
row 2: a crescent sword wave flying to the right, pale cyan and white with a trailing afterimage, 5 cells 64x32,
row 3: a bite mark: upper and lower rows of ghostly fangs snapping shut, pale mint green glow, 4 cells 32x32,
row 4: a green bug bursting and spraying poison drops, 5 cells 32x32
```

### 시트 2. 폭발·등장 이펙트
```
{STYLE}
{FX_STYLE}
burst effect animation sheet for a dark fantasy action game, 4 rows, image size 1536x1024, magenta background,
row 1: a fire explosion bursting up from the ground, orange to yellow then dark smoke, 6 cells 64x64,
row 2: a warrior rage burst: red energy exploding outward from the center in a radial shockwave with sparks, 6 cells 96x96,
row 3: an appearing effect: white light particles gather into a circle and rise up in a column, 6 cells 64x64,
row 4: a vanishing effect: white light scatters into small particles drifting upward and fading, 5 cells 48x48
```

### 시트 3. 덩굴·뼈창
```
{STYLE}
{FX_STYLE}
elf and necromancer skill effect sheet, 2 rows, image size 1536x1024, magenta background,
row 1: thorny green vines bursting out of the ground seen from 3/4 top-down, twisting up, wrapping and squeezing, then withering, 6 cells 96x64, bottom-centered,
row 2: a flying bone spear pointing right with a small green soul flame at the tip, 2 cells 32x12
```

### 시트 4. 직업 특수기 발동
```
{STYLE}
{FX_STYLE}
class special move burst effects for a dark fantasy action game, 4 rows, image size 1536x1024, magenta background, each 6 cells 96x96, centered,
row 1: an elemental storm: fire, ice shards and lightning spiraling together and exploding,
row 2: a volley: a bundle of glowing arrows of light fanning out forward from a bowstring flash, pale green,
row 3: a holy burst: a golden radiant cross of light rising up with a round wave of light spreading out,
row 4: a corpse legion: a green magic circle on the ground with skeletal hands rising out of it
```

### 시트 5. 아이콘
```
{STYLE}
seven game UI icons, 32x32 game pixels each, one row with wide magenta gaps, image size 1536x512, magenta background, symbol only with no frame and no background plate:
1 a burning red fist, 2 an orb with fire ice and lightning swirling around it, 3 a bundle of three glowing arrows,
4 a shining silver shield with a gold cross, 5 three small skulls with green eye fire, 6 a closed iron padlock, 7 a leather pouch overflowing with gold coins
```

### 시트 6. 해골 전사·기사
```
{STYLE}
{MOTION}
friendly undead skeleton soldiers with green soul fire in the eyes and rib cage, same style and colors as the attached necromancer skeleton sheet, side view facing right, 2 rows, image size 1536x1024, magenta background,
row 1: a skeleton warrior with a bone helmet, a small round shield and a rusty sword: a shambling walk 6 cells 16x16, standing idle swaying 4 cells 16x16, an overhead slash 3 cells 20x16,
row 2: a bigger skeleton knight in rusty plate armor with green fire seeping from the joints and a large sword: a heavy walk 6 cells 20x20, standing idle with the eye fire flickering 4 cells 20x20, a big downward smash with a green ground shock 3 cells 28x20
```

## 4. 추출 (`tools/extract.py`)
```python
"fx_extra_hit": rows R(("fx_axe_hit", 5)), R(("fx_slash_wave", 5)), R(("fx_bite", 4)), R(("fx_death_bug", 5)), pv="c"
"fx_extra_burst": rows R(("fx_fire_burst", 6)), R(("fx_rage_burst", 6)), R(("fx_spirit_appear", 6)), R(("fx_spirit_vanish", 5)), pv="c"
"fx_extra_vine": rows R(("sx_vines", 6), pv="b"), R(("proj_bonespear", 2))
"fx_special": rows R(("fx_special_mage", 6)), R(("fx_special_elf", 6)), R(("fx_special_paladin", 6)), R(("fx_special_necromancer", 6))
"icons_special": 한 줄 7개
"ally_skel_tiers": 네크로맨서 아틀라스(CLASS_OF_SHEET), pv="b"
```

## 5. 확정 체크리스트
- [ ] 이펙트는 흰빛·하늘색·주황 등 게임 이펙트와 같은 톤, 외곽선 규칙이 같다
- [ ] 해골 전사·기사가 기존 아군 해골과 같은 그림체, 초록 영혼 불
- [ ] 걷기 6장이 마지막 장에서 첫 장으로 이어진다
- [ ] 아이콘 7개 순서가 프롬프트와 같다
