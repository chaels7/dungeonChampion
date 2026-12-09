# 54. 중간 보스 6명 (`mid_gravekeeper` ~ `mid_hell_knight`)

상태: 적용됨(2026-12-09, 시트 1·2는 atk 6칸) / 셀 96×96 게임 픽셀 / 중간 보스마다 16프레임(move 6, atk 4, die 6) / 시트 3장(한 장에 2명)

## 1. 역할과 코드 사용처
- 몬스터 번호 29~34(`Data.MIDBOSSES`). 1장 3~6스테이지와 2장부터 모든 스테이지에서 처치 목표의 절반에 한 번 나온다(`Data.stage_mid`, `main._director`). 기술은 `midboss.gd`(사방 탄, 조준 부채, 예고 원, 웅덩이, 부하 소환, 돌진).
- 그림이 오기 전에는 정예 몬스터 그림에 색을 입혀 1.6~1.7배로 그린다. 정식 그림(`<id>_move`)이 생기면 자동으로 그것을 쓴다(`monsters.gd`).
- 화면 높이는 `TARGET`으로 100px(정예 62px와 보스 150px 사이). 처치 연출은 `<id>_die`.
- `atk` 4프레임은 지금 쓰지 않는다(기술 시전 자세용으로 미리 받는다).

## 2. 디자인
| 번호 | ID | 이름 | 장소 | 디자인 | 기술 |
|---|---|---|---|---|---|
| 29 | `mid_gravekeeper` | 무덤지기 | 1 던전 | 등이 굽은 거구의 묘지기, 누더기 망토, 거대한 삽, 허리에 등불 | 내리치기, 해골 소환, 사방 뼈 |
| 30 | `mid_flesh_golem` | 고기 골렘 | 2 묘지 | 실로 꿰맨 거대한 살덩이, 팔 하나는 갈고리, 등에 박힌 못 | 돌진, 피 웅덩이, 소환 |
| 31 | `mid_bog_witch` | 늪 마녀 | 3 늪 | 이끼 덮인 꼬부랑 마녀, 해골 지팡이, 초록 독 연기, 두꺼비 친구 | 독 세 갈래, 독 웅덩이, 두꺼비 소환 |
| 32 | `mid_frost_knight` | 서리 기사 | 4 얼음 | 얼음이 낀 푸른 판금 기사, 얼음 대검, 투구 틈 하늘빛 눈 | 얼음 고리, 돌진, 내리치기 |
| 33 | `mid_lava_drake` | 용암 드레이크 | 5 화산 | 작은 날개의 검은 비늘 용, 비늘 틈 용암빛, 입에 불 | 불 뿜기, 운석, 사방 불 |
| 34 | `mid_hell_knight` | 지옥 기사 | 6 지옥 | 뿔 투구의 검붉은 갑옷 기사, 불타는 장검, 찢어진 붉은 망토 | 돌진, 조준 탄, 지옥견 소환 |

## 3. 시트 구성 (세 장 같음)
- 1536×1536, 마젠타 배경, 6줄 × 6칸(칸 256px), 셀 하나에 96×96 게임 픽셀. 줄 이름표·격자선·글자 없음.
- 줄 1~3이 첫 번째 중간 보스, 줄 4~6이 두 번째: move 6칸 / atk 4칸 / die 6칸. 오른쪽을 본다.

## 4. 생성 프롬프트
```
{STYLE}
mini-boss sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta #FF00FF background, 6 rows and 6 columns, cells of 256x256 px, 96x96 game pixels per cell, no labels, no grid lines, no text,
two different mini-bosses, each facing right, crisp 1 game pixel black outline, 3 flat shading steps, no blur, same size and same feet height for all cells of one character,
rows 1 to 3 Gravekeeper: a huge hunched grave keeper in a ragged cloak with a giant shovel and a lantern on the belt,
row 1 move 6 cells (slow limping walk, the shovel dragging), row 2 attack 4 cells (lifts the shovel high and slams the ground, cell 3 is the impact), row 3 death 6 cells (drops the shovel, kneels, falls, the lantern goes out),
rows 4 to 6 Flesh Golem: a huge stitched golem of flesh with a meat hook for one arm and rusty nails in its back,
row 4 move 6 cells (lurching heavy walk), row 5 attack 4 cells (crouches and charges forward, cell 3 is the charge), row 6 death 6 cells (the stitches tear open, it collapses into a bloody heap)
```
```
{STYLE}
mini-boss sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta #FF00FF background, 6 rows and 6 columns, cells of 256x256 px, 96x96 game pixels per cell, no labels, no grid lines, no text,
two different mini-bosses, each facing right, crisp 1 game pixel black outline, 3 flat shading steps, no blur, same size and same feet height for all cells of one character,
rows 1 to 3 Bog Witch: a hunched moss-covered swamp witch with a skull staff, green poison smoke and a toad on her shoulder,
row 1 move 6 cells (hobbling walk, smoke trailing), row 2 attack 4 cells (swings the staff and sprays three streams of green poison, cell 3 is the spray), row 3 death 6 cells (shrieks, melts into a green bog puddle),
rows 4 to 6 Frost Knight: a knight in blue plate armor covered in ice, an ice greatsword, glowing pale blue eyes in the visor,
row 4 move 6 cells (heavy armored march), row 5 attack 4 cells (raises the ice greatsword and releases a ring of frost, cell 3 is the release), row 6 death 6 cells (the armor freezes solid, cracks and shatters into ice chunks)
```
```
{STYLE}
mini-boss sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta #FF00FF background, 6 rows and 6 columns, cells of 256x256 px, 96x96 game pixels per cell, no labels, no grid lines, no text,
two different mini-bosses, each facing right, crisp 1 game pixel black outline, 3 flat shading steps, no blur, same size and same feet height for all cells of one character,
rows 1 to 3 Lava Drake: a small-winged black-scaled drake with lava glowing between its scales and fire in its mouth, wings kept inside the cell,
row 1 move 6 cells (prowling walk with small wing flaps), row 2 attack 4 cells (rears up and breathes a cone of fire, cell 3 is the breath), row 3 death 6 cells (falls on its side, the lava glow fades to dark rock),
rows 4 to 6 Hell Knight: a dark red armored knight with a horned helmet, a burning longsword and a torn red cape,
row 4 move 6 cells (striding walk, cape flowing), row 5 attack 4 cells (lowers the burning sword and dashes forward, cell 3 is the dash with a fire trail), row 6 death 6 cells (kneels on the sword, the flames die, the armor crumbles into embers)
```

## 5. 시트 파일과 추출
- 저장: `img/중간 보스 시트 1.png`(무덤지기, 고기 골렘), `img/중간 보스 시트 2.png`(늪 마녀, 서리 기사), `img/중간 보스 시트 3.png`(용암 드레이크, 지옥 기사)
- `tools/extract.py` 키 `mid_1`, `mid_2`, `mid_3`(`f=2.5`, `grid_len=2000`, 약 75px 프레임). `pack_atlas.py` `TARGET`은 각 시트의 첫 중간 보스 `_move`를 100px로, 흰 피격판 접두어에 `mid_`가 들어 있다.

## 6. 확정 체크리스트
- [ ] 두 명이 섞이지 않고 줄 순서대로 잘렸다(move 6, atk 4, die 6)
- [ ] 화면에서 정예보다 확실히 크고 보스보다 작다
- [ ] `--stage=N --mid`로 정식 그림이 나온다
