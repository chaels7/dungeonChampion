# 57. 직업 새 기술 효과 (`sx_<기술>_*`, `ux_<궁극기>_*`)

상태: spec / 직업 아틀라스 / 직업마다 시트 1장(10줄: 새 기술 9개 + 궁극기 진화 1개), 셀 48×48(넓은 것은 2칸 폭)

## 1. 역할과 코드 사용처
- `docs/plans/2026-12-09-class-skills-list.md`의 새 기술 45개와 진화 궁극기 5개에 고유 효과를 준다. 기존 기술 15개는 지금 그림을 쓴다.
- 진화한 기술은 같은 그림을 더 크게, 금빛 테두리 색을 입혀 쓴다(새 그림 없음).
- 그림이 오기 전에는 비슷한 기존 효과에 색을 입혀 쓴다(`fx_play` 후보 목록).

## 2. 직업별 줄 (각 줄 5~6프레임, 아니오 루프 = 한 번 재생)
| 직업 | 줄 1~9 (새 기술) | 줄 10 (궁극기 진화) |
|---|---|---|
| 전사 | `sx_hook` 사슬 갈고리 날아감·감김, `sx_rift` 갈라지는 땅 충격파, `sx_parry` 방패 막기 번쩍임·반격 호, `sx_slam` 큰 원형 충격, `sx_bloodlust` 적에게서 빨려 오는 핏줄기, `sx_combo` 세 갈래 베기 호, `sx_berserk` 몸에서 터지는 붉은 함성 고리, `sx_execute` 위에서 내리꽂히는 거대 칼날, `sx_banner` 땅에 꽂히는 붉은 전쟁 깃발(펄럭임 루프) | `ux_worldbreak` 용암이 솟는 거대 균열 |
| 마법사 | `sx_firewall` 불길 벽(루프), `sx_manashield` 깨지는 파란 육각 방패, `sx_iceslide` 얼음 길 조각, `sx_chain` 적 사이를 잇는 번개 줄기, `sx_pillar` 솟는 불기둥, `sx_missile` 보라 마력탄(꼬리 달린 구), `sx_blizzard` 눈보라 소용돌이(루프), `sx_overload` 세 원소가 도는 폭주 구, `sx_gravity` 빨아들이는 검보라 중력 구체 + 폭발 | `ux_starfall` 거대 운석 낙하와 세 원소 폭발 |
| 엘프 | `sx_windwalk` 발밑 바람 칼날, `sx_bombtrap` 땅의 덫과 폭발, `sx_shadowroll` 그림자 잔상 연기, `sx_arrowrain` 하늘에서 쏟아지는 화살 다발, `sx_poisonarrow` 초록 독 화살과 독 퍼짐, `sx_bigarrow` 거대한 빛 화살(2칸 폭), `sx_wolfking` 소환되는 큰 영혼 늑대 형상, `sx_hawkeye` 눈 모양 조준 문양, `sx_grove` 땅에서 솟는 나무 정령(걷기 루프) | `ux_skyhunt` 하늘을 뒤덮는 빛 화살과 늑대 무리 돌진 |
| 성전사 | `sx_holydash` 돌진 뒤 빛의 길, `sx_lightchain` 금빛 사슬 묶음, `sx_hammerthrow` 날아가 박히는 빛 망치 + 충격, `sx_judgment` 떨어지는 빛기둥, `sx_reflect` 은빛 거울 반사 섬광, `sx_purge` 둥근 빛 장막(루프), `sx_guardian` 등 뒤 천사 날개 펼침, `sx_sanctum` 땅의 금빛 성역 문양(루프), `sx_martyr` 피와 빛이 섞인 결의 기둥 | `ux_descent` 하늘에서 내려오는 거대 천사 형상과 빛기둥 |
| 네크로맨서 | `sx_corpseboom` 시체 폭발(초록 피), `sx_bonewall` 솟는 뼈 벽, `sx_corpsestep` 초록 연기 순간이동, `sx_bonevolley` 사방으로 나는 뼈 창, `sx_drain` 적과 이어지는 붉은 생명줄(루프), `sx_curse` 보라 저주 표식, `sx_scythe` 거대한 낫 베기 호(2칸 폭), `sx_lich` 리치 변신 초록 불꽃 기둥, `sx_deadgate` 땅의 유령 문과 나오는 유령 | `ux_deathlord` 해골 대군 위로 솟는 죽음의 군주 그림자 |

## 3. 생성 프롬프트 (직업마다 한 장)
```
{STYLE}
warrior skill effect sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta background, 10 rows of 5 to 6 cells, 48x48 game pixels per cell, no labels, no text, effects only with no characters, red orange and steel colors,
row 1 a heavy iron chain hook flying forward and wrapping, row 2 a straight ground rift shockwave cracking forward, row 3 a shield block flash followed by a counter slash arc,
row 4 a big circular ground slam shockwave, row 5 red blood streams being sucked inward, row 6 three quick slash arcs in a row,
row 7 a red roaring shock ring bursting outward, row 8 a giant blade falling from above and stabbing the ground, row 9 a red war banner planted in the ground waving (loop),
row 10 ultimate: a huge glowing crack in the ground with lava erupting
```
```
{STYLE}
mage skill effect sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta background, 10 rows of 5 to 6 cells, 48x48 game pixels per cell, no labels, no text, effects only with no characters, fire orange, ice blue, lightning yellow and arcane purple,
row 1 a wall of fire flames (loop), row 2 a blue hexagon magic shield cracking and breaking, row 3 shards of an ice path,
row 4 a lightning bolt jumping between points, row 5 a pillar of fire erupting from the ground, row 6 a purple arcane missile orb with a tail,
row 7 a swirling blizzard vortex with snowflakes (loop), row 8 an orb with fire, ice and lightning orbiting it, row 9 a dark purple gravity sphere sucking in debris then exploding,
row 10 ultimate: a giant meteor falling and exploding into fire, ice and lightning
```
```
{STYLE}
elf ranger skill effect sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta background, 10 rows of 5 to 6 cells, 48x48 game pixels per cell, no labels, no text, effects only with no characters, forest green, wind white and gold,
row 1 small wind blades at the feet, row 2 a ground trap snapping and exploding, row 3 a dark shadow afterimage smoke,
row 4 a volley of arrows raining down from the sky, row 5 a green poison arrow and spreading poison mist, row 6 a giant glowing arrow two cells wide,
row 7 a large spirit wolf silhouette appearing, row 8 an eye-shaped aiming glyph glowing, row 9 a small tree spirit rising from the ground and walking (loop),
row 10 ultimate: a sky full of light arrows with a spirit wolf pack charging
```
```
{STYLE}
paladin skill effect sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta background, 10 rows of 5 to 6 cells, 48x48 game pixels per cell, no labels, no text, effects only with no characters, holy gold, white and silver,
row 1 a trail of holy light on the ground, row 2 golden chains binding, row 3 a glowing hammer flying and striking the ground with a shockwave,
row 4 a pillar of holy light falling from the sky, row 5 a silver mirror flash reflecting, row 6 a round dome of holy light (loop),
row 7 golden angel wings spreading open, row 8 a golden sanctuary glyph on the ground (loop), row 9 a pillar of mixed blood red and holy light,
row 10 ultimate: a giant angel silhouette descending with pillars of light
```
```
{STYLE}
necromancer skill effect sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta background, 10 rows of 5 to 6 cells, 48x48 game pixels per cell, no labels, no text, effects only with no characters, sickly green, bone white and black (little purple),
row 1 a corpse exploding in green gore, row 2 a wall of bones rising from the ground, row 3 green smoke teleport puff,
row 4 bone spears flying outward, row 5 a red life-drain beam (loop), row 6 a curse mark glyph,
row 7 a huge scythe slash arc two cells wide, row 8 a pillar of green flame for a lich transformation, row 9 a ghostly gate opening in the ground with ghosts flying out,
row 10 ultimate: the shadow of a towering death lord rising over a skeleton army
```

## 4. 시트 파일과 추출
- 저장: `img/전사 새 기술 효과.png`, `img/마법사 새 기술 효과.png`, `img/엘프 새 기술 효과.png`, `img/성전사 새 기술 효과.png`, `img/네크로맨서 새 기술 효과.png`
- `tools/extract.py` 키 `sx_warrior` 등(받은 뒤 추가), `pack_atlas.py` `CLASS_OF_SHEET`에 직업 연결.

## 5. 확정 체크리스트
- [ ] 줄마다 기술이 표 순서대로다
- [ ] 직업 색이 지켜졌다(네크로맨서는 보라를 적게)
