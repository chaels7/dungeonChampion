# 66. 기술·궁극기 실감 연출 (v3)

상태: spec / 2026-12-16 사용자 요청 "스킬과 궁극기가 더 활동적이고 실감 나게"
받음·연결(2026-12-16): 모두. 궁극기 5단계 `skills._ult_flourish`/`_ult_linger`, 컷인 `ui.ult_cutin`(그림은 `python3 tools/make_cutins.py`로 만든다), 기술 공용 층 `actives._skill_layer`, 수호 칼날 `main._guard_icon`·`cast_guard`, 해골 기술 `classes._skel_skills`, 마법사 회오리 `move_mage_sky`(`pack_atlas.FRAME_SWAP` 비움). 금빛·주황 시트는 마젠타가 섞인 분홍을 `extract.py` `despill`로 덜어 낸다.
작업 파일: `art/generate_v3/` (`python3 tools/make_gen_tasks.py`)

## 1. 왜 필요한가
- 지금 기술은 이펙트 한 장이 한 번 재생되고 끝나 "때리는 순간"만 있다. 실감 나게 하려면 **모으기 → 터짐 → 퍼짐 → 남음** 네 박자가 보여야 한다.
- 궁극기는 기존 그림(`ult_quake`, `ult_meteor` 등)을 크게 키워 쓴다. 화면을 꽉 채우는 단계별 그림과 시전 순간의 **컷인 그림**(영웅 얼굴이 화면을 가로지르는 띠)이 없다.
- 새로 생긴 기능(수호 칼날 버튼, 해골 레벨 기술)은 다른 그림을 빌려 써서 무엇인지 알기 어렵다.
- 마법사 기술 동작 회오리 칸은 반투명 보라가 마젠타 배경과 같이 지워져 깨졌다. **모든 v3 그림은 마젠타·분홍·보라를 쓰지 않는다**(보라가 필요한 네크로맨서·마법사도 청록·남색·초록으로 바꾼다).

## 2. 코드 연결 계획 (그림이 들어오면)
- 그림은 지금처럼 후보 목록 맨 앞에 넣는다. 없으면 지금 그림을 그대로 쓴다.
- 궁극기: `skills.gd` 궁극기 연출 표(`ULT_FX`)의 start/tick/end에 `ufx_<궁극기>_<층>`을 앞에 넣는다. 모으기(시전 0.4초) → 터짐 → 지속 중 층 반복 → 끝 여운.
- 컷인: 궁극기 시전 때 `ui`가 화면 가운데를 가로지르는 띠(0.6초, 왼쪽에서 밀려 들어와 멈췄다 빠짐)로 그린다. 판 중 노드 하나만 쓴다.
- 기술 공용 층: `actives._try_cast` 시전 순간 `skl_<직업>_cast`, 타격 지점 `skl_<직업>_impact`, 큰 기술(`SKILL_FEEL` 무거움)은 `_wave`와 `_debris`를 더한다. 지속 기술은 `_linger`를 바닥에 남긴다.
- 수호 칼날 버튼: `ui.set_guard` 아이콘 `icon_guard_blade`/`icon_guard_orb`, 시전 `fx_guard_summon`, 끝 `fx_guard_end`.
- 해골 기술: `classes._skel_skills` 후보 맨 앞에 `skx_*`.
- 마법사 회오리 칸: 받으면 `pack_atlas.FRAME_SWAP`의 `hero_mage_sky_2` 줄을 지운다.

## 3. 시트 목록과 프레임 ID

### 3.1 궁극기 단계 그림 `ufx_<궁극기>` (직업마다 1장, 직업 아틀라스, 1536×1024, 5줄 × 6칸 = 30칸, 셀 64×64)
| 줄 | ID | 칸 | 내용 |
|---|---|---|---|
| 1 | `ufx_<u>_charge` | 6 | 모으기: 영웅 둘레로 힘이 빨려 들어옴(루프) |
| 2 | `ufx_<u>_burst` | 6 | 터짐: 가장 큰 순간(칸을 꽉 채움) |
| 3 | `ufx_<u>_wave` | 6 | 퍼짐: 바닥을 따라 번지는 충격파 |
| 4 | `ufx_<u>_tick` | 6 | 지속: 궁극기 동안 적 자리마다 반복되는 작은 연출 |
| 5 | `ufx_<u>_linger` | 6 | 남음: 끝난 자리에 남는 흔적(루프, 서서히 사라짐) |
- u = quake(전사), meteor(마법사), storm(엘프), divine(성전사), legion(네크로맨서)

### 3.2 궁극기 컷인 `cutin_<직업>` (아틀라스 아님, 1536×1024 안 가운데 가로 띠, 마젠타 배경 → 지우고 띠만 잘라서 `godot/assets/ui/cutin_<직업>.png`)
- 영웅 상반신이 오른쪽을 보고 기술을 외치는 극적인 순간, 뒤로 직업 색 속도선. 왼쪽 1/3은 비워 둔다(궁극기 이름 글자 자리).

### 3.3 기술 공용 층 `skl_<직업>` (직업마다 1장, 1024×1024, 6줄 × 6칸, 직업 아틀라스, 셀 48×48)
| 줄 | ID | 칸 | 내용 |
|---|---|---|---|
| 1 | `skl_<c>_cast` | 6 | 시전 순간 손·무기 끝 번쩍임 |
| 2 | `skl_<c>_impact` | 6 | 타격 지점 큰 터짐 |
| 3 | `skl_<c>_wave` | 6 | 바닥을 따라 퍼지는 고리 충격파 |
| 4 | `skl_<c>_debris` | 6 | 튀어 오르는 파편(돌, 얼음 조각, 잎, 빛 조각, 뼈) |
| 5 | `skl_<c>_trail` | 6 | 투사체·돌진 꼬리 |
| 6 | `skl_<c>_linger` | 6 | 바닥에 남는 흔적(루프) |

### 3.4 수호 칼날 `guard_ui` (공용 아틀라스, 셀 48×48)
| 줄 | ID | 칸 | 내용 |
|---|---|---|---|
| 1 | `icon_guard_blade`, `icon_guard_orb` | 2 | 버튼 아이콘(칼날 세 자루가 원을 그림 / 불·얼음·번개 구슬 셋이 원을 그림), 64×64 |
| 2 | `fx_guard_summon` | 6 | 칼날이 소환되는 빛 소용돌이 |
| 3 | `fx_guard_end` | 5 | 칼날이 빛 조각으로 흩어짐 |

### 3.5 해골 기술 `skel_skill_fx` (네크로맨서 아틀라스, 셀 48×48)
| 줄 | ID | 칸 | 내용 |
|---|---|---|---|
| 1 | `skx_bone_proj` | 4 | 돌며 날아가는 뼈 |
| 2 | `skx_bone_hit` | 5 | 뼈가 부딪혀 부서짐 |
| 3 | `skx_spin` | 6 | 해골이 도는 초록 칼날 호 |
| 4 | `skx_howl` | 6 | 해골 입에서 퍼지는 공포 음파 |
| 5 | `skx_burst` | 7 | 해골이 무너지며 터지는 초록 영혼 폭발 |

### 3.6 마법사 회오리 칸 다시 그리기 `move_mage_sky` (마법사 아틀라스, 기술 동작과 같은 셀)
| 줄 | ID | 칸 | 내용 |
|---|---|---|---|
| 1 | `hero_mage_sky_0..3` | 4 | 지팡이를 들어 머리 위에 회오리를 일으킴. 회오리는 하늘색·흰색 |

## 4. 생성 프롬프트

### 4.1 궁극기 단계 그림
```
{STYLE}
ultimate skill effect sprite sheet for a dark fantasy survivor game, WARRIOR ultimate EARTHQUAKE, image size 1536x1024, magenta background, exactly 5 rows of exactly 6 cells each (30 cells, evenly spaced square cells), 64x64 game pixels per cell, no labels, no text, effects only with no characters, red orange lava, brown earth and steel colors, NEVER use magenta, pink or purple anywhere in the effects, very dynamic and heavy, big readable shapes, strong motion lines and speed streaks,
row 1 charge 6 cells (loop): red-orange energy and small rocks being sucked inward toward a center point, ground trembling,
row 2 burst 6 cells (the biggest effect, filling each cell edge to edge): a gigantic ground slam explosion, a dome of rock and lava blasting outward, bright white core then orange then brown dust,
row 3 wave 6 cells: a wide earth shockwave ring rolling outward along the ground with cracked earth and flying rubble,
row 4 tick 6 cells: a rock spike bursting up from the ground under an enemy then crumbling,
row 5 linger 6 cells (loop): glowing lava cracks in the ground with rising heat and embers, slowly fading
```
```
{STYLE}
ultimate skill effect sprite sheet for a dark fantasy survivor game, MAGE ultimate METEOR, image size 1536x1024, magenta background, exactly 5 rows of exactly 6 cells each (30 cells, evenly spaced square cells), 64x64 game pixels per cell, no labels, no text, effects only with no characters, fire orange, ice blue, lightning yellow and deep navy, NEVER use magenta, pink or purple anywhere in the effects, very dynamic, big readable shapes, strong motion lines,
row 1 charge 6 cells (loop): a huge rotating magic circle of fire ice and lightning runes in the sky, seen at an angle,
row 2 burst 6 cells (the biggest effect, filling each cell edge to edge): a giant flaming meteor slamming down and exploding into a massive fireball with a white flash,
row 3 wave 6 cells: a ring of fire, frost and sparks racing outward along the ground,
row 4 tick 6 cells: a small meteor falling diagonally with a long fire trail and a small explosion,
row 5 linger 6 cells (loop): a burning crater with flames, ice crystals and crackling sparks, slowly fading
```
```
{STYLE}
ultimate skill effect sprite sheet for a dark fantasy survivor game, ELF RANGER ultimate ARROW STORM, image size 1536x1024, magenta background, exactly 5 rows of exactly 6 cells each (30 cells, evenly spaced square cells), 64x64 game pixels per cell, no labels, no text, effects only with no characters, forest green, wind white, gold light, NEVER use magenta, pink or purple anywhere in the effects, very dynamic, big readable shapes, strong motion lines and wind streaks,
row 1 charge 6 cells (loop): green wind and leaves spiraling inward into a glowing gold arrowhead,
row 2 burst 6 cells (the biggest effect, filling each cell edge to edge): a giant glowing arrow of light shooting upward and splitting into hundreds of arrows across the sky,
row 3 wave 6 cells: a ring of wind and torn leaves sweeping outward along the ground,
row 4 tick 6 cells: a single light arrow streaking down from the sky and bursting into green sparks on the ground,
row 5 linger 6 cells (loop): glowing arrows stuck in the ground with green wind swirling, slowly fading
```
```
{STYLE}
ultimate skill effect sprite sheet for a dark fantasy survivor game, PALADIN ultimate DIVINE JUDGMENT, image size 1536x1024, magenta background, exactly 5 rows of exactly 6 cells each (30 cells, evenly spaced square cells), 64x64 game pixels per cell, no labels, no text, effects only with no characters, holy gold, white and silver light, NEVER use magenta, pink or purple anywhere in the effects, very dynamic, big readable shapes, strong light rays,
row 1 charge 6 cells (loop): a golden halo circle opening in the sky with light rays pouring down,
row 2 burst 6 cells (the biggest effect, filling each cell edge to edge): a gigantic pillar of holy light crashing down and exploding outward with golden feathers,
row 3 wave 6 cells: a ring of golden light and sacred runes spreading along the ground,
row 4 tick 6 cells: a narrow beam of light striking down onto an enemy with a cross-shaped flash,
row 5 linger 6 cells (loop): a glowing golden sanctuary glyph on the ground with floating feathers and sparkles, slowly fading
```
```
{STYLE}
ultimate skill effect sprite sheet for a dark fantasy survivor game, NECROMANCER ultimate DEATH LEGION, image size 1536x1024, magenta background, exactly 5 rows of exactly 6 cells each (30 cells, evenly spaced square cells), 64x64 game pixels per cell, no labels, no text, effects only with no characters, sickly toxic green, bone white, black smoke and dark teal, NEVER use magenta, pink or purple anywhere in the effects, very dynamic, big readable shapes, strong motion,
row 1 charge 6 cells (loop): a green death sigil circle glowing on the ground with souls spiraling inward,
row 2 burst 6 cells (the biggest effect, filling each cell edge to edge): the ground cracking open and a huge eruption of green soul fire and bones blasting upward,
row 3 wave 6 cells: a wave of black smoke and green ghost faces rolling outward along the ground,
row 4 tick 6 cells: skeletal hands bursting out of the ground and grabbing, then sinking back,
row 5 linger 6 cells (loop): a dark green soul pool on the ground with wisps rising, slowly fading
```

### 4.2 궁극기 컷인
```
{STYLE}
ultimate cut-in banner illustration for a pixel art game, image size 1536x1024, solid flat magenta background #FF00FF, the whole illustration fits inside a wide horizontal band across the vertical middle (about 1536x560), plain magenta above and below the band, the attached WARRIOR KNIGHT hero (round steel-grey helmet with a dark visor slit, a single dark red plume, steel-blue armor, long dark blue cape, short silver sword, NO shield) shown from the chest up on the right two thirds, facing right, shouting a battle cry, sword raised, dramatic low angle, red-orange speed lines and flying rocks streaking from right to left behind him, the left third empty for title text, bold pixel art, NEVER use pink or purple, no text, no letters
```
```
{STYLE}
ultimate cut-in banner illustration for a pixel art game, image size 1536x1024, solid flat magenta background #FF00FF, the whole illustration fits inside a wide horizontal band across the vertical middle (about 1536x560), plain magenta above and below the band, the attached MAGE hero (boy with short brown hair, tall floppy deep blue pointed wizard hat with a gold band, deep blue robe with gold trim and an orange sash, curly brown wooden staff with a blue gem) shown from the chest up on the right two thirds, facing right, eyes glowing, staff raised to the sky, a burning meteor reflected behind him, fire, ice and lightning speed lines streaking from right to left, the left third empty for title text, bold pixel art, NEVER use pink or purple, no text, no letters
```
```
{STYLE}
ultimate cut-in banner illustration for a pixel art game, image size 1536x1024, solid flat magenta background #FF00FF, the whole illustration fits inside a wide horizontal band across the vertical middle (about 1536x560), plain magenta above and below the band, the attached ELF RANGER hero (elf girl with long pointed ears, blonde hair in a high ponytail, green hood down on the shoulders, green tunic and cloak, curved wooden longbow) shown from the chest up on the right two thirds, facing right, drawing the bow at full tension aimed upward, green wind and leaves and golden arrow streaks rushing from right to left behind her, the left third empty for title text, bold pixel art, NEVER use pink or purple, no text, no letters
```
```
{STYLE}
ultimate cut-in banner illustration for a pixel art game, image size 1536x1024, solid flat magenta background #FF00FF, the whole illustration fits inside a wide horizontal band across the vertical middle (about 1536x560), plain magenta above and below the band, the attached PALADIN hero (bulky white-gold full plate armor, closed great helm with small white wings on the sides, floating golden halo, big grey stone warhammer, small red square shield with a gold sun emblem) shown from the chest up on the right two thirds, facing right, warhammer raised high, heavenly golden light rays and feathers streaming from right to left behind him, the left third empty for title text, bold pixel art, NEVER use pink or purple, no text, no letters
```
```
{STYLE}
ultimate cut-in banner illustration for a pixel art game, image size 1536x1024, solid flat magenta background #FF00FF, the whole illustration fits inside a wide horizontal band across the vertical middle (about 1536x560), plain magenta above and below the band, the attached NECROMANCER hero (fully hidden in a ragged dark grey-black hooded cloak, black void face with two glowing green eyes, bone staff topped with a skull wreathed in green flame) shown from the chest up on the right two thirds, facing right, staff thrust forward, green soul fire and skeletal shapes streaking from right to left behind, the left third empty for title text, bold pixel art, NEVER use pink or purple, no text, no letters
```

### 4.3 기술 공용 층
```
{STYLE}
skill impact layer sprite sheet for a dark fantasy survivor game, WARRIOR, image size 1024x1024, magenta background, exactly 6 rows of exactly 6 cells (36 evenly spaced square cells), 48x48 game pixels per cell, no labels, no text, effects only with no characters, red orange, steel white and brown earth, NEVER use magenta, pink or purple, punchy and heavy, strong motion lines,
row 1 cast: a sharp red-orange flash bursting from a sword tip,
row 2 impact: a heavy hit explosion with a white core, red sparks and a dust puff,
row 3 wave: a flat ground shockwave ring with dust kicking up,
row 4 debris: chunks of rock and dirt flying up and falling,
row 5 trail: a red motion streak with sparks for a dash or a thrown weapon,
row 6 linger (loop): a scorched cracked mark on the ground with small embers
```
```
{STYLE}
skill impact layer sprite sheet for a dark fantasy survivor game, MAGE, image size 1024x1024, magenta background, exactly 6 rows of exactly 6 cells (36 evenly spaced square cells), 48x48 game pixels per cell, no labels, no text, effects only with no characters, fire orange, ice blue, lightning yellow and deep navy, NEVER use magenta, pink or purple, bright and magical, strong motion lines,
row 1 cast: a bright spell flash with small runes bursting from a staff gem,
row 2 impact: an elemental explosion mixing fire, frost and sparks,
row 3 wave: a ring of magic energy spreading on the ground,
row 4 debris: ice shards, embers and sparks flying up and falling,
row 5 trail: a glowing comet tail for spell projectiles,
row 6 linger (loop): a glowing rune circle on the ground with crackling energy
```
```
{STYLE}
skill impact layer sprite sheet for a dark fantasy survivor game, ELF RANGER, image size 1024x1024, magenta background, exactly 6 rows of exactly 6 cells (36 evenly spaced square cells), 48x48 game pixels per cell, no labels, no text, effects only with no characters, forest green, wind white and gold, NEVER use magenta, pink or purple, light and fast, strong wind streaks,
row 1 cast: a gold-green flash at an arrow nock with wind burst,
row 2 impact: an arrow hit burst with green sparks and splinters,
row 3 wave: a ring of wind with torn leaves spreading on the ground,
row 4 debris: leaves, twigs and grass flying up and drifting down,
row 5 trail: a long white wind streak with a gold glint for arrows and dashes,
row 6 linger (loop): green wind swirling over grass on the ground
```
```
{STYLE}
skill impact layer sprite sheet for a dark fantasy survivor game, PALADIN, image size 1024x1024, magenta background, exactly 6 rows of exactly 6 cells (36 evenly spaced square cells), 48x48 game pixels per cell, no labels, no text, effects only with no characters, holy gold, white and silver, NEVER use magenta, pink or purple, radiant and heavy, strong light rays,
row 1 cast: a golden cross-shaped flash with rays,
row 2 impact: a heavy holy hit burst with a white core and gold shards,
row 3 wave: a golden ring of light with runes spreading on the ground,
row 4 debris: gold light shards and white feathers flying up and drifting down,
row 5 trail: a golden light streak for hammers and charges,
row 6 linger (loop): a glowing gold glyph on the ground with sparkles
```
```
{STYLE}
skill impact layer sprite sheet for a dark fantasy survivor game, NECROMANCER, image size 1024x1024, magenta background, exactly 6 rows of exactly 6 cells (36 evenly spaced square cells), 48x48 game pixels per cell, no labels, no text, effects only with no characters, toxic green, bone white, black smoke and dark teal, NEVER use magenta, pink or purple, eerie and heavy,
row 1 cast: a green soul flash bursting from a skull staff,
row 2 impact: a green necrotic explosion with bone fragments and smoke,
row 3 wave: a ring of black smoke and green wisps spreading on the ground,
row 4 debris: bone shards and green droplets flying up and falling,
row 5 trail: a green ghostly smoke trail for bone spears and teleports,
row 6 linger (loop): a green toxic puddle on the ground with bubbles and rising wisps
```

### 4.4 수호 칼날
```
{STYLE}
guard blades sprite sheet for a dark fantasy survivor game, image size 1024x1024, magenta background, exactly 3 rows (row 1 has 2 large cells, row 2 has 6 cells, row 3 has 5 cells), no labels, no text, steel white, cyan light and gold, NEVER use magenta, pink or purple,
row 1 two button icons 64x64 game pixels each: three short silver blades circling in a ring with cyan motion trails; three small orbs of fire, ice and lightning circling in a ring,
row 2 6 cells 48x48: a cyan light vortex forming and short blades appearing out of it,
row 3 5 cells 48x48: short blades breaking apart into cyan light shards and fading
```

### 4.5 해골 기술
```
{STYLE}
skeleton minion skill effect sprite sheet for a dark fantasy survivor game, image size 1024x1024, magenta background, exactly 5 rows with 4, 5, 6, 6 and 7 cells, 48x48 game pixels per cell, no labels, no text, effects only with no characters, bone white, toxic green and black, NEVER use magenta, pink or purple,
row 1 4 cells: a single bone spinning in flight,
row 2 5 cells: a bone smashing on impact into splinters with a green puff,
row 3 6 cells: a green curved blade arc spinning in a full circle,
row 4 6 cells: green sound wave rings of terror spreading from a point with a faint skull face,
row 5 7 cells: a green soul explosion with flying bones and a rising skull-shaped smoke
```

### 4.6 마법사 회오리 칸
```
{STYLE}
skill motion sprite strip for the attached hero (MAGE), HERO LOOK (must match the attached idle sprite exactly, do not redesign): small chibi boy mage with short brown hair, a tall floppy deep blue pointed wizard hat with a gold band, a deep blue robe with gold trim and an orange sash, a curly brown wooden staff with a blue gem and small floating orange, blue and yellow orbs, NO hood, NO purple robe, match the exact art style, scale, outline thickness and chibi proportions of the attached reference sheet, image size 1024x1024, magenta background, exactly 1 row of 4 square cells across the vertical middle (same cell size as the attached sheet), plain magenta above and below, no labels, no text, facing right,
the mage raises the staff to the sky and a tornado forms above his head, the tornado is made only of light sky-blue and white wind lines with small ice sparkles, fully opaque pixels, NEVER use purple, pink or magenta, cell 1 standing, cell 2 staff raised, cell 3 tornado at full size above and around him, cell 4 recover
```

### 4.7 메인 화면 성전사 다시 받기 (2026-12-18, 메인 그림이 게임 속 그림과 달라서)
```
pixel art character portrait for a mobile game main menu, high resolution pixel art, 16-bit dark fantasy style,
EXACTLY the same PALADIN as the attached idle sprite (기준 성전사 대기.png), only bigger and more detailed, do not redesign: a short bulky chibi knight in white-silver full plate armor with gold trim lines, a closed rounded great helm with a dark T-shaped visor slit and gold cross lines, small golden-brown wings on both sides of the helm, a thin floating golden halo above the helm, a big grey stone square warhammer held up in the right hand, a small square red shield with a gold sun emblem on the front at the waist, NO hood, NO face visible, NO long cape, NO blue cross shield, NO woman,
one single full-body character from head to feet, standing idle pose, three-quarter view facing right, same chunky chibi proportions as the reference (head and helm about one third of the height),
character about 160 game pixels tall, every game pixel a crisp solid square, 1 pixel dark outline #14101c, flat 3-4 tone shading, light from the top-left,
no anti-aliasing, no blur, no gradients, no glow halo around the body,
image size 1024x1024, character centered with equal margins, feet at 90% height,
solid flat magenta background #FF00FF, NEVER use pink or purple in the character, no ground, no pedestal, no shadow, no text, no frame, no watermark
```

### 4.8 메인 화면 네크로맨서 다시 받기 (2026-12-18)
```
pixel art character portrait for a mobile game main menu, high resolution pixel art, 16-bit dark fantasy style,
EXACTLY the same NECROMANCER as the attached idle sprite (기준 네크로맨서 대기.png), only bigger and more detailed, do not redesign: a small hunched figure fully hidden in a ragged dark grey-olive hooded cloak with torn hem strips, the hood is a pure black void with only two glowing green eyes, NO face, NO hair, NO skin visible except two pale bony hands, a crooked dark wooden staff topped with a small bone-white skull wreathed in bright toxic green flame held in the right hand, one small bone floating near the left hand, NO green robe with gold trim, NO amulet,
one single full-body character from head to feet, standing idle pose slightly hunched, three-quarter view facing right, same chibi proportions as the reference,
character about 160 game pixels tall, every game pixel a crisp solid square, 1 pixel dark outline #14101c, flat 3-4 tone shading, light from the top-left,
no anti-aliasing, no blur, no gradients, no glow halo around the body,
image size 1024x1024, character centered with equal margins, feet at 90% height,
solid flat magenta background #FF00FF, NEVER use pink or purple in the character, no ground, no pedestal, no shadow, no text, no frame, no watermark
```

## 5. 확정 체크리스트
- [ ] 마젠타·분홍·보라가 그림 안에 없다(배경 지우기 후 구멍이 없다)
- [ ] 궁극기 그림 줄 수·칸 수가 표와 같다(5줄 × 6칸)
- [ ] 컷인의 영웅 옷차림이 걷는 그림과 같다
- [ ] 받은 뒤 `tools/extract.py`에 시트 키(`ufx_<u>`, `skl_<c>`, `guard_ui`, `skel_skill_fx`, `move_mage_sky`)를 넣는다
