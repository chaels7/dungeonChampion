# 이미지 생성 프롬프트 모음 (ASSET_PROMPTS.md)

`docs/ASSETS.md`의 규격과 ID를 이미지 생성 AI(Midjourney, DALL·E, Stable Diffusion, Gemini 등)에 넣을 수 있게 만든 프롬프트입니다.
복사해서 `{...}` 부분만 바꾸면 됩니다. 영어 프롬프트가 결과가 안정적이라 프롬프트 본문은 영어로 썼습니다.

---

## 0. 작업 순서 (중요)

AI는 16×16 같은 작은 도트를 정확히 그리지 못합니다. 아래 순서로 작업합니다.

1. **시트 단위로 큰 이미지를 생성**합니다. 한 장에 같은 종류 6~12개를 격자로 배치합니다.
2. **배경은 투명이 아니라 단색 마젠타(`#FF00FF`)로 요청**합니다. AI가 투명 배경을 잘 못 만들기 때문입니다. 나중에 이 색을 지웁니다.
3. 마음에 드는 시트를 **기준 이미지**로 정하고, 다음 시트 생성 때 첨부해 스타일을 맞춥니다.
4. 시트를 칸 단위로 자르고 **목표 크기로 nearest 방식 축소**합니다. (예: 256px 칸 → 16px)
5. 마젠타를 투명으로 바꾸고, **2장 팔레트(32색 이하)로 색을 줄입니다**. 반투명 픽셀을 없앱니다.
6. 파일명을 ID로 바꿔 `godot/assets/`에 넣습니다. 아틀라스 형식은 `ASSETS.md` 7장을 따릅니다.

**격자 규칙**: 시트는 `칸 한 변 = 목표 픽셀 × 16`으로 만듭니다. 16×16 스프라이트는 칸당 256px입니다. 32×32는 512px, 64×64는 1024px입니다.
프롬프트에 `each game pixel is a solid 16x16 block`을 넣으면 도트 격자가 더 정확해집니다.

---

## 1. 공통 프롬프트 블록

### 1.1 STYLE (모든 프롬프트 앞에 붙임)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
```

### 1.2 NEGATIVE (지원하는 도구에서만)

```
blurry, smooth shading, gradient, 3d render, realistic, photo, vector art, soft edges,
anti-aliased, glow bloom, text, letters, watermark, signature, frame, border, cropped,
inconsistent size, different art style, perspective, isometric, multiple outlines, noise
```

### 1.3 팔레트 힌트 (색을 통일하고 싶을 때 덧붙임)

```
palette: outline #14101c, bone #e8e0c8 and #a89c80, rot green #6a8a3a and #3e5424,
goblin green #58a040, blood red #c02828, ember orange #f08a28, gold #f8d040,
magic blue #40a0f0, magic purple #9060d0, steel #c8d0d8 and #6a7280
```

### 1.4 일관성 유지 팁
- 같은 도구에서 같은 STYLE 문구와 같은 시드를 씁니다.
- 첫 시트(주인공 또는 기본 몬스터)가 확정되면 이후 모든 요청에 **기준 이미지로 첨부**하고 `match the exact art style, outline thickness and palette of the reference image`를 추가합니다.
- 한 번에 안 맞으면 시트 전체를 다시 뽑지 말고, 해당 칸만 따로 뽑아 교체합니다.

---

## 2. 진화 조합표 (제안, 확정 후 코드에 반영)

이미지 ID가 이 표에 묶이므로 먼저 확정합니다. 장비 5종 중 투구는 아직 연결된 무기가 없습니다.

| 무기 (Lv8) | + 장비 | → 진화 무기 | ID |
|---|---|---|---|
| 광휘의 검격 | 장갑 | **참수의 대검** (화면 절반을 가르는 거대한 검기) | `slash_evo` |
| 회전 검 | 갑옷 | **칼날 폭풍** (검 수가 늘고 불꽃이 붙은 큰 검) | `orbit_evo` |
| 관통 화살 | 장화 | **폭풍 화살비** (불타는 화살이 쏟아짐) | `arrow_evo` |
| 연쇄 번개 | 반지 | **뇌신의 심판** (굵은 번개가 화면을 연쇄로 관통) | `lightning_evo` |
| (예약) | 투구 | 다음 무기 추가 시 사용 | - |

---

## 3. 캐릭터

### 3.1 주인공 전사 `hero_warrior` (P0)

시트 레이아웃: 가로 1줄 12칸 = idle 2 + walk 4 + hurt 1 + die 4 + 여유 1. 칸 256px (16×16).

```
{STYLE}
a sprite sheet of one armored warrior knight with a blue cape, steel helmet with a small red plume,
sword in right hand, 12 cells in a single row: 2 idle frames, 4 walk cycle frames,
1 hurt frame with white flash, 4 death frames (stagger, kneel, fall, lying), 1 empty cell,
16x16 game pixels per cell, small chibi proportions, big head, readable silhouette
```

### 3.2 다른 주인공 (P2)
- `hero_archer`: `... green hooded archer with a short bow and quiver ...`
- `hero_mage`: `... purple robed mage with a pointed hat and a glowing staff ...`

장비 착용 레이어(`hero_*_layer_helm` 등)는 장비 확정 후 별도 요청합니다.

---

## 4. 몬스터

몬스터 시트는 **한 시트에 5종 × 2프레임 = 10칸(가로 2칸 × 세로 5줄)**이 적당합니다. 칸 256px.

### 4.1 기본 5종 `mon_*` (P0)

```
{STYLE}
enemy sprite sheet, 2 columns x 5 rows, each row is one monster with 2 walk animation frames,
16x16 game pixels per cell, each monster has a distinct silhouette and a distinct dominant color,
row 1 mon_goblin: small fast goblin, pointed ears, bright green skin, tiny dagger, mischievous face
row 2 mon_skeleton: skeleton soldier with rusty sword and cracked round wooden shield, bone white
row 3 mon_bat: purple bat with wide spread wings (wings flap between frames), red eyes
row 4 mon_zombie: slow bulky rotting zombie, torn clothes, arms outstretched, green skin
row 5 mon_imp: small red demon imp with golden horns, tail, yellow eyes
```

### 4.2 추가 4종 (P1)

```
{STYLE}
enemy sprite sheet, 2 columns x 4 rows, 2 walk frames per monster, 16x16 game pixels per cell,
row 1 mon_ghoul: hunched grey-blue ghoul with very long arms and claws, pale skin
row 2 mon_wolf: grey-brown wolf running, long horizontal body, glowing eyes
row 3 mon_skeleton_archer: skeleton holding a bow, brown leather scraps
row 4 mon_fishman: teal fish-man (original design, not a copy of any known character), fins on head and arms, webbed hands, spear
```

### 4.3 추가 2종 (P2)

```
{STYLE}
enemy sprite sheet, 2 columns x 2 rows, 2 frames each, 16x16 game pixels per cell,
row 1 mon_succubus: winged female demon in magenta and purple, small horns, bat wings
row 2 mon_necromancer: hooded skeletal sorcerer in dark violet robe with a skull staff
```

### 4.4 엘리트 `mon_*_elite` (P1)

기본 몬스터를 기준 이미지로 첨부합니다. 칸 512px (32×32).

```
{STYLE}
Using the attached reference sprite as the base design, draw its ELITE version:
1.6x bigger, gold trim and spiked armor pieces added, glowing eyes, same colors and proportions,
32x32 game pixels per cell, 2 walk frames side by side, magenta background
```

### 4.5 보스 (P1~P2)

보스는 **한 마리당 한 시트**로 만듭니다. 칸 1024px (64×64). 가로 13칸 = idle 2 + walk 4 + atk 3 + die 4.

```
{STYLE}
boss sprite sheet, single huge monster, 13 cells in one row: 2 idle, 4 walk, 3 attack (wind-up, strike, recover), 4 death,
64x64 game pixels per cell, large imposing silhouette, strong readable shapes, subtle rim light from top-left,
{BOSS_DESCRIPTION}
```

| ID | `{BOSS_DESCRIPTION}` |
|---|---|
| `boss_skeleton_king` | `Skeleton King: giant skeleton in a cracked golden crown and tattered purple royal cape, huge rusty greatsword, glowing blue eye sockets` |
| `boss_butcher` | `Butcher: massive fat undead brute with a bloody leather apron, hook chains, giant cleaver, tiny angry eyes (original design)` |
| `boss_demon_lord` | `Demon Lord: towering horned red demon with huge bat wings, molten cracks glowing orange, flaming whip and spiked armor` |

---

## 5. 무기와 이펙트

### 5.1 기본 무기 투사체와 이펙트 (P0)

각각 별도 요청이 안정적입니다. 이펙트는 마젠타 배경 위에 **흰색 → 하늘색 → 투명** 순으로 그리게 합니다.

**`fx_slash_arc`** (48×48, 4프레임, 칸 768px)
```
{STYLE}
sword slash effect animation, 4 frames in a row, a wide crescent arc facing right,
frame 1 biggest and brightest pure white core with light blue edge, frame 2 slightly thinner,
frame 3 thin and faint blue, frame 4 almost gone, hard pixel edges, 48x48 game pixels per cell
```

**`proj_orbit_blade`** (16×16, 칸 256px)
```
{STYLE}
a single steel short sword pointing up, gold crossguard, brown grip, bright edge highlight, 16x16 game pixels
```

**`proj_arrow`** (16×8)
```
{STYLE}
a single arrow pointing right, grey feather fletching, brown wooden shaft, steel arrowhead, 16x8 game pixels
```

**`fx_lightning_seg`** (16×4, 2프레임)
```
{STYLE}
a short horizontal jagged lightning bolt segment, 2 frames, white core with cyan blue edge, 16x4 game pixels per frame
```

### 5.2 추가 무기 (P1)

| ID | 프롬프트의 `{설명}` |
|---|---|
| `proj_axe` (16×16, 4프레임 회전) | `a spinning throwing axe, 4 rotation frames in a row, steel head, wooden handle` |
| `proj_orb` (16×16, 2프레임) | `a glowing magic orb, 2 pulsing frames, purple core, light purple halo` |
| `fx_hammer_wave` (64×64, 5프레임) | `a ground shockwave ring expanding outward, 5 frames, brown dust and white crack lines` |
| `fx_fire_circle` (64×64, 4프레임) | `a magic fire summoning circle, 4 flickering frames, orange and yellow flames around a rune ring` |

```
{STYLE}
effect animation sheet, {설명}, frames in a single row, hard pixel edges, brightest at first frame
```

### 5.3 진화 무기 (P1)

기본 무기 이미지를 기준 이미지로 첨부하고 "더 크고, 더 밝고, 입자가 많게"를 요청합니다.

**`slash_evo` → `fx_slash_arc_evo`** (96×96, 5프레임)
```
{STYLE}
Evolved version of the attached sword slash: a gigantic crescent of white and gold energy with red sparks,
double layered arc, 5 frames in a row (huge flash first, then fading), 96x96 game pixels per cell, many spark particles
```

**`orbit_evo` → `proj_orbit_blade_evo`** (16×24)
```
{STYLE}
Evolved version of the attached short sword: a longer greatsword wrapped in orange flames, glowing gold runes on the blade,
ember particles, 16x24 game pixels
```

**`arrow_evo` → `proj_arrow_evo`** (24×8, 3프레임)
```
{STYLE}
Evolved version of the attached arrow: a flaming arrow with a long orange and yellow fire trail, 3 flicker frames, 24x8 game pixels per frame
```

**`lightning_evo` → `fx_lightning_seg_evo`** (24×8, 3프레임)
```
{STYLE}
Evolved version of the attached lightning segment: thick bright white-yellow lightning with violet outer glow and tiny sparks, 3 frames, 24x8 game pixels per frame
```

---

## 6. 무기 아이콘과 패시브 아이콘 (레벨업 카드용, 32×32, 칸 512px)

시트: 가로 4칸 × 세로 3줄 = 12칸.

```
{STYLE}
game UI icon sheet, 4 columns x 3 rows, 32x32 game pixels per icon, front view, centered, no text,
each icon has a thick dark outline and a bright readable shape on dark backgrounds,
row 1 weapons: icon_slash (glowing sword with slash arc), icon_orbit_blade (three swords in a circle), icon_arrow (arrow with motion lines), icon_lightning (lightning bolt chain between two orbs),
row 2 evolved weapons, bigger and golden-trimmed versions of row 1: icon_slash_evo, icon_orbit_blade_evo, icon_arrow_evo, icon_lightning_evo,
row 3 passives: icon_might (flexed arm), icon_haste (winged boot), icon_vitality (heart), icon_magnet (horseshoe magnet)
```

추가 패시브 `icon_swift`(질풍의 장갑), `icon_area`(확장의 투구), `icon_crit`(살육의 부적 skull charm)는 같은 방식으로 한 줄 더 요청합니다.

---

## 7. 장비 아이콘 (P1, 32×32, 칸 512px)

슬롯 5종 × 등급 4종 = 20개. 시트: **가로 4칸(등급 1~4) × 세로 5줄(슬롯)**.
등급 테두리 색은 코드가 입히므로 **형태와 재질로만** 구분합니다.

```
{STYLE}
RPG equipment icon sheet, 4 columns x 5 rows, 32x32 game pixels per icon, front view, centered, no text,
columns go from tier 1 (plain, cheap) to tier 4 (ornate, legendary with gold trim and glowing gem),
row 1 item_helm_1..4: leather cap, iron helm, horned helm, golden crown helm
row 2 item_armor_1..4: leather vest, chainmail, plate armor with shoulder spikes, ornate legendary plate with glowing core
row 3 item_gloves_1..4: cloth gloves, leather gauntlets, steel gauntlets, golden clawed gauntlets
row 4 item_boots_1..4: simple boots, leather boots, steel greaves, winged golden boots
row 5 item_ring_1..4: copper ring with small stone, silver ring with blue gem, gold ring with red gem, ornate gold ring with glowing orange gem
```

---

## 8. 획득물과 소형 이펙트 (P0~P1)

### 8.1 획득물 (칸 256px 기준, 크기별로 요청)

```
{STYLE}
pickup item sheet, 6 cells in one row, small glowing items, 16x16 game pixels per cell,
pick_xp_s small blue gem, pick_xp_m medium green gem, pick_xp_l large red gem,
pick_heart red heart, pick_gold_0..1 spinning gold coin 2 frames
```

`pick_chest`(24×24, 닫힘/열림 2칸)는 따로 요청합니다.
```
{STYLE}
treasure chest, 2 cells: closed and opened with golden light rays, wooden chest with iron bands, 24x24 game pixels per cell
```

### 8.2 소형 이펙트

```
{STYLE}
small effect sheet, 8 cells in one row, 8x8 game pixels per cell, white and yellow only,
fx_spark 3 frames (bright star burst shrinking), fx_dust 4 frames (grey smoke puff growing and fading), fx_blood_0..?? tiny red droplets
```

`fx_shadow`는 AI보다 직접 그리는 편이 빠릅니다. 16×6 검은 타원 하나(투명도 약 40%)입니다.

### 8.3 숫자 폰트 `font_digits` (5×7)

AI보다 직접 그리는 편이 정확합니다. 3×5 글리프 + 1px 외곽선이며 **흰색**으로 만듭니다(코드가 색을 입힙니다). 필요하면 다음 프롬프트를 씁니다.
```
{STYLE}
a bitmap number font, digits 0 to 9 in one row, each digit 3x5 game pixels white with 1 pixel dark outline,
chunky arcade style, 10 cells
```

---

## 9. 던전 타일과 소품

### 9.1 바닥 타일 (32×32, 이음매 없음)

```
seamless tileable pixel art dungeon floor texture, top-down view, dark grey-violet stone bricks,
subtle cracks, very low contrast so sprites stay readable, 32x32 game pixels, palette #2a2630 #322e3a #1c1824,
no objects, no shadows, edges must tile perfectly in all four directions
```
변형: `tile_floor_b`는 `+ moss patches and tiny cracks`, `tile_floor_c`는 `+ dried blood stains and scattered small bones`.

### 9.2 소품 (P1~P2)

```
{STYLE}
dungeon props sheet, top-down 3/4 view, 4 cells,
prop_torch wall torch with 4 flickering flame frames (16x32), prop_pillar stone pillar (32x48),
prop_bones bone pile (16x16), prop_barrel wooden barrel intact and broken (16x16)
```
`prop_altar`(32×32): `a cursed stone altar with a glowing purple rune and candles`.

---

## 10. UI (P1)

UI는 9-slice 프레임이라 AI보다 직접 만드는 편이 정확합니다. 그래도 분위기 기준은 이 프롬프트로 잡습니다.

```
{STYLE}
dark fantasy game UI kit, 9-slice friendly: a card frame with iron border and corner rivets (4 rarity color variants: grey, blue, yellow, orange),
a health bar frame, an experience bar frame, square equipment slot frame, round virtual joystick base and knob,
rectangular button normal and pressed, flat front view, no text, magenta background
```

---

## 11. 스토어용 아트 (P2)

앱 아이콘 `1024×1024`는 도트 원본을 정수배로 확대해 쓰는 것을 권장합니다.
```
mobile game app icon, square, pixel art knight hero in the foreground facing a horde of small pixel monsters,
dark dungeon background with orange torch glow, strong central composition, high contrast, bold readable at 60px,
no text, no border, full-bleed square, 1024x1024
```
스크린샷은 AI로 만들지 말고 **실제 게임 화면을 캡처**해서 씁니다. (스토어 정책상 실제 화면이어야 안전합니다.)

---

## 12. 오디오 (참고)

이미지 외에 효과음은 `ASSETS.md` 5장 목록을 따릅니다. 생성 도구(ElevenLabs SFX, Suno 등) 프롬프트 예시:
```
retro 16-bit game sound effect, short 0.2 second {sound}, punchy, dry, no reverb, mono
```
`{sound}` 예: `sword hit on flesh`, `bone breaking`, `critical hit with metallic ring and deep thump`, `arrow release`, `electric zap chain`, `level up fanfare`.

---

## 13. 납품 후 처리 체크리스트

- [ ] 시트를 칸 단위로 자른다 (칸 크기 = 목표 픽셀 × 16)
- [ ] nearest 방식으로 목표 크기까지 축소했다 (bilinear 금지)
- [ ] 마젠타 `#FF00FF`(근처 색 포함)를 투명으로 바꿨다
- [ ] 32색 이하 팔레트로 줄이고 반투명 픽셀을 없앴다
- [ ] 외곽선이 `#14101c` 1px로 통일되어 있다
- [ ] 오른쪽을 바라보고 있다
- [ ] 16px로 줄여 봤을 때 몬스터끼리 실루엣이 구분된다
- [ ] 파일명이 ID와 정확히 같다
- [ ] `ASSETS.md` 9장 검수 항목을 통과했다

---

## 14. 직업 기술 (전용 무기, 궁극기)

> 이 장은 요약입니다. 실제 생성은 `docs/atlas/28~32`(직업별 기술), `33`(정령), `34`(신화 장비), `35`(초상화·UI·아이콘), `24~27`(주인공 시트)의 프롬프트와 시트 규칙을 따르세요. ID가 다르면 atlas 문서가 우선합니다.

지금은 기존 프레임을 빌려 쓰는 임시 그래픽입니다(괄호 안). 같은 ID로 아틀라스에 넣으면 교체됩니다. 공통 STYLE 블록(1.1)을 앞에 붙입니다.

| ID | 크기, 프레임 | 프롬프트 `{설명}` | 현재 임시 |
|---|---|---|---|
| `icon_axe`, `icon_shield`, `icon_fireball`, `icon_frost`, `icon_trap`, `icon_wolf` | 32×32, 1 | 레벨업 카드 아이콘: throwing axe / tower shield with motion lines / fireball / frost ring snowflake / spiked bear trap / wolf head | 다른 프레임에 색 |
| `icon_axe_evo`, `icon_fireball_evo`, `icon_trap_evo` | 32×32, 1 | 진화 아이콘: golden spinning battle axe / hellfire skull flame / poison thorn field | 위와 같음 |
| `proj_axe` | 16×16, 4 (회전) | `a spinning throwing axe, steel head, wooden handle` | proj_orbit_blade |
| `proj_axe_evo` | 24×24, 4 | `a huge golden battle axe with orange fire trail` | 〃 |
| `fx_shield_dash` | 48×24, 3 | `a shield charge streak, white and steel blue speed lines` | fx_dash_trail |
| `proj_fireball` | 16×16, 4 | `a mage fireball, bright yellow core, orange flame tail` | es_fireball |
| `fx_fire_patch` | 32×16, 4 (반복) | `burning ground fire patch, low flames, loopable` | fx_death_fire |
| `fx_frost_ring` | 64×64, 5 | `an expanding ice ring with frost shards, white and cyan` | 선 고리 |
| `skill_trap` | 24×16, 2 | `a spiked bear trap on the ground, top-down 3/4 view, green glow` | fx_summon_rune |
| `skill_trap_evo` | 32×20, 2 | `a field of poison thorns, sickly green` | 〃 |
| `skill_wolf_run` | 24×16, 4 | `a friendly spirit wolf running, pale green-white glow` | mon_wolf_move 에 색 |
| `ult_quake` | 128×64, 6 | `a massive ground slam shockwave, cracked earth chunks flying, dust` | fx_ground_crack + 선 고리 |
| `ult_meteor` | 32×48, 3 | `a falling meteor, flaming rock with long fire tail, diagonal` | es_fireball 확대 |
| `ult_meteor_hit` | 64×48, 6 | `meteor impact explosion with crater, fire and rocks` | fx_death_fire |
| `ult_arrow_rain` | 8×24, 1 | `a single arrow falling straight down, glowing tip` | proj_arrow 회전 |
| `ui_ult_btn` | 64×64, 2 | `round skill button frame, dark stone ring, gold rim; frame 2 glowing ready` | 원형 상자 |
| `ui_ult_quake`, `ui_ult_meteor`, `ui_ult_storm` | 48×48, 1 | 궁극기 버튼 안 아이콘: fist hitting cracked ground / meteor / arrows raining | 글자 |
