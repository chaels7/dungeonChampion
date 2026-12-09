# 그래픽/오디오 에셋 제작 명세서 (ASSETS.md)

이 문서는 현재 코드로 그린 임시 도트 그래픽을 나중에 정식 에셋으로 교체할 때 쓰는 명세서입니다.
사람 아티스트, 외주, 이미지 생성 AI 어디에 맡겨도 같은 결과가 나오도록 규격과 ID를 고정합니다.
**ID(파일명)는 코드와 1:1로 연결되므로 바꾸지 않습니다.**

> 현재 상태: 모든 스프라이트는 `src/game/atlas.ts`가 실행 시 코드로 생성합니다.
> 정식 에셋이 준비되면 같은 ID로 아틀라스 PNG + JSON을 만들어 교체합니다. (7장 참고)

이미지 생성 AI에 넣을 프롬프트는 [`ASSET_PROMPTS.md`](ASSET_PROMPTS.md)에 있습니다.

---

## 1. 공통 규격

| 항목 | 값 |
|---|---|
| 스타일 | 16-bit 풍 도트, 어두운 던전 판타지 (디아블로/워크래프트 계열 분위기, 독자 디자인) |
| 기본 셀 | 16×16 px (일반 몬스터, 주인공), 32×32 px (엘리트), 64×64 px (보스) |
| 외곽선 | 1px 어두운 외곽선(순수 검정 대신 `#14101c`), 안쪽 외곽선 없음 |
| 조명 | 왼쪽 위에서 빛이 오는 것으로 통일. 그림자는 오른쪽 아래 |
| 팔레트 | 에셋 전체 32색 이하. 2장의 팔레트 사용 |
| 안티앨리어싱 | **금지**. 반투명 픽셀 금지(이펙트 제외). 정수 좌표만 사용 |
| 배경 | 투명 PNG-32 |
| 방향 | 모든 캐릭터는 **오른쪽을 바라보는** 1방향만 제작. 왼쪽은 코드에서 좌우 반전 |
| 피벗 | 발 바로 아래 중앙(캐릭터), 중앙(투사체, 이펙트, 아이콘) |
| 가독성 | 몬스터 수천 마리가 겹쳐도 구분되도록 **실루엣과 대표색**을 몬스터마다 다르게 |
| 확대 | 화면에서 정수배(3x~4x)로 `nearest` 확대. 에셋 자체는 원본 크기로 저장 |
| 파일 형식 | PNG(투명), 시트는 가로로 프레임을 나열 |

### 성능 때문에 지켜야 할 것
- 몬스터 스프라이트는 **프레임당 한 장의 아틀라스**에 모두 들어가야 합니다. 개별 PNG를 런타임에 따로 로드하지 않습니다.
- 아틀라스 한 장은 2048×2048 이하(모바일 저사양 기준)입니다. 넘으면 `atlas_monsters`, `atlas_fx`, `atlas_ui`로 나눕니다.
- 몬스터 애니메이션은 **2~4프레임**이면 충분합니다. 프레임이 많아도 수천 마리 화면에서는 보이지 않습니다.

---

## 2. 팔레트 (초안)

| 이름 | HEX | 용도 |
|---|---|---|
| outline | `#14101c` | 모든 외곽선 |
| bone_light | `#e8e0c8` | 해골 밝은 면 |
| bone_dark | `#a89c80` | 해골 어두운 면 |
| rot_green | `#6a8a3a` | 좀비, 부패 |
| rot_dark | `#3e5424` | 좀비 어두운 면 |
| goblin_green | `#58a040` | 고블린 피부 |
| blood_red | `#c02828` | 피, 악마, 피격 |
| ember_orange | `#f08a28` | 불, 크리티컬 |
| gold | `#f8d040` | 골드, 전설 등급 |
| magic_blue | `#40a0f0` | 마법, 번개, 경험치 |
| magic_purple | `#9060d0` | 희귀 등급, 저주 |
| steel_light | `#c8d0d8` | 금속 밝은 면 |
| steel_dark | `#6a7280` | 금속 어두운 면 |
| floor_a / floor_b | `#2a2630` / `#322e3a` | 던전 바닥 |
| wall | `#463e52` | 던전 벽 |

등급 색: 일반 `#c8c8c8`, 마법 `#40a0f0`, 희귀 `#f8d040`, 전설 `#f08a28`

---

## 3. 에셋 목록

표의 **프레임** 열: `idle` 대기, `walk` 걷기, `atk` 공격, `die` 죽음.
**P**는 우선순위입니다. P0은 현재 마일스톤, P1은 다음, P2는 이후입니다.

### 3.1 주인공 (`hero_*`)

| ID | 크기 | 프레임 | 설명 | P |
|---|---|---|---|---|
| `hero_warrior` | 16×16 | idle 2, walk 4, hurt 1, die 4 | 갑옷 입은 전사. 파란 망토, 철 투구, 오른손에 검 | P0 |
| `hero_archer` | 16×16 | 동일 | 초록 후드, 활 | P2 |
| `hero_mage` | 16×16 | 동일 | 보라 로브, 지팡이 | P2 |

장비를 착용하면 겉모습이 바뀌게 하려면 `hero_*_layer_helm`, `_armor`, `_gloves`, `_boots`를 투명 레이어로 따로 받습니다. (P2)

### 3.2 몬스터 (`mon_*`)

몬스터 이름과 외형은 디아블로/워크래프트의 전래 몬스터 원형을 참고하되, **독자 디자인**으로 그립니다. 고유 캐릭터를 그대로 복제하지 않습니다.

| ID | 크기 | 프레임 | 설명 | 대표색 | P |
|---|---|---|---|---|---|
| `mon_skeleton` | 16×16 | walk 2 | 해골 병사. 낡은 방패와 녹슨 칼 | 뼈색 | P0 |
| `mon_zombie` | 16×16 | walk 2 | 느리고 두꺼운 좀비. 찢어진 옷 | 녹색 | P0 |
| `mon_goblin` | 16×16 | walk 2 | 작고 빠른 고블린. 뾰족한 귀 | 연두 | P0 |
| `mon_bat` | 16×16 | fly 2 | 날개를 펼친 박쥐. 날개가 넓어야 실루엣 구분 가능 | 보라 | P0 |
| `mon_imp` | 16×16 | walk 2 | 작은 붉은 악마. 뿔과 꼬리 | 빨강 | P0 |
| `mon_ghoul` | 16×16 | walk 2 | 구부정한 구울. 긴 팔 | 회청 | P1 |
| `mon_wolf` | 16×16 | run 2 | 가로로 긴 늑대. 달리는 자세 | 회갈색 | P1 |
| `mon_skeleton_archer` | 16×16 | walk 2 | 활 쏘는 해골 | 뼈색+갈색 | P1 |
| `mon_fishman` | 16×16 | walk 2 | 어인(물고기 인간). 지느러미 | 청록 | P1 |
| `mon_succubus` | 16×16 | fly 2 | 날개 달린 여악마 | 자주 | P2 |
| `mon_necromancer` | 16×16 | walk 2 | 해골 소환사, 지팡이 | 검보라 | P2 |
| `mon_*_elite` | 32×32 | walk 2 | 위 몬스터의 엘리트판. 크기, 장식, 눈 발광 | 원본+금색 테두리 | P1 |
| `boss_skeleton_king` | 64×64 | idle 2, walk 4, atk 3, die 4 | 왕관 쓴 거대한 해골왕 | | P1 |
| `boss_butcher` | 64×64 | 동일 | 도살자. 큰 칼과 피 묻은 앞치마 | | P2 |
| `boss_demon_lord` | 64×64 | 동일 | 최종 보스 마왕. 날개와 불꽃 | | P2 |

몬스터는 피격 시 흰색으로 번쩍입니다. 흰색 실루엣 프레임(`{ID}_{n}#w`)은 **아틀라스를 만들 때 코드가 알파값으로 자동 생성**하므로 따로 그리지 않습니다.

### 3.3 무기와 투사체 (`wpn_*`, `proj_*`)

아이콘은 레벨업 선택 화면에 쓰는 32×32 픽셀입니다.

| ID | 크기 | 프레임 | 설명 | P |
|---|---|---|---|---|
| `icon_orbit_blade` | 32×32 | 1 | 회전하는 검 | P0 |
| `icon_slash` | 32×32 | 1 | 휘두르는 검격 | P0 |
| `icon_arrow` | 32×32 | 1 | 화살 | P0 |
| `icon_lightning` | 32×32 | 1 | 번개 | P0 |
| `proj_orbit_blade` | 16×16 | 1 | 주인공 주변을 도는 검 | P0 |
| `proj_arrow` | 16×8 | 1 | 날아가는 화살, 오른쪽이 앞 | P0 |
| `fx_slash_arc` | 48×48 | 4 | 베기 궤적. 흰색→하늘색→투명 순으로 사라짐 | P0 |
| `fx_lightning_seg` | 16×4 | 2 | 번개 한 마디(코드가 이어 붙임) | P0 |
| `proj_axe` | 16×16 | 4 | 회전하는 투척 도끼 | P1 |
| `proj_orb` | 16×16 | 2 | 마법 구슬 | P1 |
| `fx_hammer_wave` | 64×64 | 5 | 해머 충격파 | P1 |
| `fx_fire_circle` | 64×64 | 4 | 불꽃 소환진 | P1 |

**진화 무기**는 원본과 같은 ID에 `_evo` 접미사를 붙입니다. 더 크고 밝고 입자가 많아야 합니다. (예: `proj_arrow_evo`는 불타는 화살, `icon_orbit_blade_evo`는 칼날 폭풍)

### 3.4 장비 아이콘 (`item_*`)

슬롯 6종 × 등급 4종. 아이콘 32×32, 등급은 코드에서 테두리 색으로 처리하므로 **형태만 슬롯별로** 그립니다.

| ID | 설명 | P |
|---|---|---|
| `item_helm_{1..4}` | 투구 4종 (가죽, 철, 뿔 달린, 왕관) | P1 |
| `item_armor_{1..4}` | 갑옷 4종 | P1 |
| `item_gloves_{1..4}` | 장갑 4종 | P1 |
| `item_boots_{1..4}` | 장화 4종 | P1 |
| `item_ring_{1..4}` | 반지 4종 (보석 색 다름) | P1 |

> 현재 `item_*` 아이콘과 `boss_*` 스프라이트는 코드로 만든 임시 그래픽입니다. 같은 ID(`item_helm_1` 등, `boss_skeleton_king_0`/`_1` 등)로 아틀라스에 넣으면 자동으로 교체됩니다.

### 3.5 획득물과 이펙트 (`pick_*`, `fx_*`)

| ID | 크기 | 프레임 | 설명 | P |
|---|---|---|---|---|
| `pick_xp_s / m / l` | 8×8, 10×10, 12×12 | 1 | 경험치 보석 (파랑, 초록, 빨강) | P0 |
| `pick_gold` | 8×8 | 4 | 회전하는 금화 | P1 |
| `pick_heart` | 10×10 | 1 | 회복 | P1 |
| `pick_chest` | 24×24 | 닫힘, 열림 | 보물상자 | P1 |
| `fx_spark` | 8×8 | 3 | 타격 불꽃. 노랑→주황→사라짐 | P0 |
| `fx_blood` | 2×2~4×4 | 3 | 핏방울 (코드에서 색 변경 가능) | P0 |
| `fx_dust` | 8×8 | 4 | 처치 시 연기 | P0 |
| `fx_shadow` | 16×6 | 1 | 캐릭터 발 밑 타원 그림자(반투명) | P0 |
| `fx_levelup` | 48×48 | 6 | 레벨업 빛기둥 | P1 |
| `fx_crit` | 32×32 | 4 | 크리티컬 별 모양 폭발 | P1 |
| `font_digits` | 5×7 (글리프당) | 0~9, 크리티컬용 별도 | 데미지 숫자 비트맵 폰트. **흰색**으로 제작(코드가 색을 입힘) | P0 |

### 3.6 던전 타일과 소품 (`tile_*`, `prop_*`)

| ID | 크기 | 설명 | P |
|---|---|---|---|
| `tile_floor_a` | 32×32 | 던전 돌바닥. **상하좌우 이음매 없이 반복되어야 함** | P0 |
| `tile_floor_b` | 32×32 | 변형 바닥(금간 돌, 이끼 등). a와 섞어 씀 | P1 |
| `tile_floor_c` | 32×32 | 변형 바닥(피 얼룩, 뼈 조각) | P1 |
| `prop_torch` | 16×32 | 횃불, 불꽃 4프레임 | P1 |
| `prop_pillar` | 32×48 | 기둥 | P1 |
| `prop_bones` | 16×16 | 뼈 더미(바닥 장식) | P1 |
| `prop_altar` | 32×32 | 제단(이벤트 방) | P2 |
| `prop_barrel` | 16×16 | 부술 수 있는 통, 파괴 2프레임 | P2 |

### 3.7 UI (`ui_*`)

| ID | 설명 | P |
|---|---|---|
| `ui_hp_bar`, `ui_xp_bar` | 9-slice 바 프레임과 채움 | P1 |
| `ui_card` | 레벨업 선택 카드 9-slice (등급별 4색) | P1 |
| `ui_slot` | 장비 슬롯 프레임 | P1 |
| `ui_joystick_base`, `ui_joystick_knob` | 모바일 가상 조이스틱 | P1 |
| `ui_button_*` | 일시정지, 설정, 확인 버튼 | P1 |
| `ui_icon_stat_*` | 공격력, 이동속도, 체력, 자석, 치명타 아이콘 16×16 | P1 |
| `ui_logo` | 게임 로고 (타이틀) | P2 |

---

## 4. 애니메이션 규칙

- 걷기 2프레임: 몸이 1px 위아래로 움직이고 발이 번갈아 나옵니다.
- 프레임 속도는 코드에서 정합니다(기본 0.15초). 시트에 속도를 넣지 않습니다.
- 사망 연출은 대부분 코드(파편, 연기, 스프라이트 축소)가 하고, **보스만** 전용 `die` 프레임을 씁니다.
- 공격 이펙트는 **프레임 수를 적게** 하고 첫 프레임을 가장 밝고 크게 그립니다. 타격감은 첫 3프레임에서 결정됩니다.

---

## 5. 오디오 목록 (`sfx_*`, `bgm_*`)

Godot 프로젝트는 `godot/assets/audio/`에 파일을 넣으면 자동으로 읽습니다(파일이 없으면 합성 임시음). 형식은 `.ogg`(**Vorbis 코덱**, Opus 불가), `.wav`, `.mp3`이고, 효과음은 0.5초 이하 모노 44.1kHz입니다. 변형은 `sfx_hit_flesh_1.ogg`, `sfx_hit_flesh_2.ogg`처럼 `_숫자`를 붙입니다.

| ID | 설명 | P |
|---|---|---|
| `sfx_hit_flesh` | 살 베는 소리. **변형 3~4개**(피치가 달라 반복감 줄임) | P0 |
| `sfx_hit_bone` | 뼈가 부서지는 소리 (해골용) | P0 |
| `sfx_hit_crit` | 크리티컬, 날카로운 금속음 + 저음 | P0 |
| `sfx_kill` | 처치 시 짧은 팝 | P0 |
| `sfx_swing` | 휘두르는 바람 소리 | P0 |
| `sfx_arrow` | 화살 발사 | P0 |
| `sfx_lightning` | 번개 | P0 |
| `sfx_xp` | 경험치 획득. 파일 1개면 연속 획득 시 피치를 코드가 올림 | P0 |
| `sfx_levelup` | 레벨업 팡파르 | P0 |
| `sfx_player_hurt` | 주인공 피격 | P0 |
| `sfx_gameover` | 사망 | P0 |
| `sfx_evolve` | 무기 진화 (웅장한 변신음) | P1 |
| `sfx_chest` | 상자 열기 | P1 |
| `sfx_hit_thump` | 타격 시 함께 깔리는 묵직한 저음(60~120Hz 펀치). 변형 2~3개 | P0 |
| `sfx_boss` | 보스 출현/스킬 경고음, 웅장하고 낮은 울림 | P1 |
| `bgm_dungeon` | 던전 배경음, 루프 가능, 90~120 BPM, 2분 이상 | P1 |
| `bgm_boss` | 보스전 배경음 (보스별로 `bgm_boss_0/1/2`를 넣으면 그것을 우선 사용) | P1 |
| `bgm_title` | 타이틀 | P2 |

---

## 6. 스토어 배포용 에셋

| 항목 | 규격 | 비고 |
|---|---|---|
| 앱 아이콘 | 1024×1024 PNG, 투명 없음, 모서리 둥글림 없음 | iOS/Android 공통 원본. 도트 주인공 + 몬스터 무리 |
| Android 적응형 아이콘 | 전경 432×432 (중앙 288 안전영역), 배경 별도 | |
| 스플래시 | 2732×2732, 중앙 1200×1200 안에 로고 | |
| Google Play 대표 이미지 | 1024×500 | |
| 스크린샷 | 6.7인치 iPhone 1290×2796, 최소 3장 최대 10장 | 몬스터 수백 마리가 나오는 장면, 진화 무기, 레벨업 선택 화면 |
| 프로모 문구 | 한국어, 영어 | |

---

## 7. 아틀라스 납품과 교체 방법

**파일 구조**

```
public/assets/
  atlas_monsters.png   + atlas_monsters.json
  atlas_fx.png         + atlas_fx.json
  atlas_ui.png         + atlas_ui.json
  tiles/tile_floor_a.png ...
  audio/sfx_hit_flesh_1.ogg ...
```

**JSON 형식**: Pixi `spritesheet` 포맷(TexturePacker "JSON (Array/Hash) for Pixi"). 프레임 이름 규칙은 `{ID}_{프레임번호}` 입니다. 예: `mon_skeleton_0`, `mon_skeleton_1`.

**교체 절차**
1. 아틀라스를 만들 때 프레임 사이 **2px 여백**과 가장자리 번짐(extrude 1px)을 넣습니다. 확대 시 이웃 프레임이 비치는 현상을 막습니다.
2. `public/assets/`에 넣으면 `src/game/atlas.ts`가 절차 생성 대신 이 파일을 읽도록 전환합니다(전환 코드는 에셋이 들어올 때 추가).
3. ID가 하나라도 없으면 해당 스프라이트만 임시 그래픽으로 대체합니다.

---

## 8. 이미지 생성 AI용 프롬프트 템플릿

AI가 만든 결과는 보통 **격자에 안 맞고 반투명 픽셀이 섞입니다.** 반드시 후처리(9장)를 거칩니다.
도트 크기가 작을수록 AI가 정확히 그리지 못합니다. 아래 순서를 권장합니다.
1. 큰 해상도(512~1024px)에서 도트 풍으로 생성합니다.
2. 목표 크기(16×16 등)로 nearest 방식 축소합니다.
3. 팔레트를 2장의 색으로 고정하고, 직접 손으로 다듬습니다.

**공통 접두사**

```
pixel art sprite, 16-bit dark fantasy dungeon style, side view facing right,
single character centered, 1px dark outline (#14101c), limited 16-color palette,
flat shading with light from top-left, no anti-aliasing, no gradient,
transparent background, sprite sheet of 2 walk frames side by side,
clean silhouette readable at small size
```

**몬스터 템플릿**

```
{공통 접두사}, {몬스터 설명}, dominant color {대표색}, 
distinct silhouette, game enemy sprite, 16x16 pixel grid
```

예시 (`mon_skeleton`)

```
{공통 접두사}, skeleton soldier with rusty sword and cracked round shield,
dominant color bone white and beige, distinct silhouette, game enemy sprite, 16x16 pixel grid
```

**무기 이펙트 템플릿**

```
pixel art effect animation, {효과 설명}, 4 frames in a row,
bright white core fading to {색} to transparent,
first frame biggest and brightest, no background, 48x48 pixel grid
```

**장비 아이콘 템플릿**

```
pixel art item icon, {슬롯 설명}, 32x32 grid, front view,
1px dark outline, 3-tone shading, centered, transparent background,
inventory icon for an action RPG, no text
```

**던전 타일 템플릿**

```
seamless tileable pixel art dungeon floor, top-down view, dark gray stone tiles,
subtle cracks, 32x32 pixel, muted palette #2a2630 #322e3a, no objects, no shadows
```

**스타일 일관성 유지 팁**
- 한 번에 한 종류만 생성하고, 마음에 드는 첫 결과를 **기준 이미지**로 다음 요청에 첨부합니다.
- 같은 시드와 같은 접두사를 유지합니다.
- 몬스터 간 크기 비율을 맞추려고 모두 같은 캔버스 크기에서 시작합니다.

---

## 9. 납품 전 검수 체크리스트

- [ ] 크기가 명세와 같고 홀수 크기 오차가 없다
- [ ] 배경이 완전 투명이고 반투명 픽셀이 없다 (이펙트 제외)
- [ ] 사용 색이 32색 이하이고 2장의 팔레트를 따른다
- [ ] 외곽선이 `#14101c` 1px로 통일되어 있다
- [ ] 오른쪽을 바라보고 있다
- [ ] 피벗(발 밑 중앙)이 프레임마다 같다
- [ ] 16px 크기로 줄여 봤을 때 몬스터끼리 실루엣이 구분된다
- [ ] 반복 타일은 이음매가 보이지 않는다
- [ ] 파일명이 ID와 정확히 같다 (소문자, 밑줄)
- [ ] 아틀라스 크기가 2048×2048 이하다
- [ ] 저작권 문제가 없는 독자 디자인이다 (원작 캐릭터를 그대로 베끼지 않았다)
