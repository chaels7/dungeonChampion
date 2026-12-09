# 52. 보스 6명 고해상도 다시 그리기 (`boss_*` HD)

상태: 적용됨(2026-12-09, 받은 시트 1254px, 화염 골렘만 죽음 5+4=9프레임) / 셀 128×128 게임 픽셀 / 보스마다 29프레임(idle 4, hurt 1, walk 6, atk 5, skill 5, die 8)

## 1. 왜 다시 그리나
- 예전 보스 시트(05~07, 41)는 셀 64×64 게임 픽셀 그림을 1/3로 줄여(`f=3`) 약 61px 프레임이 됐다. 게임은 이것을 화면 높이 150~165px로 키워 그려서 계단 현상이 생기고 그림이 깨져 보인다(2026-12-09 사용자 지적).
- 새 시트는 셀 하나에 128×128 게임 픽셀(원본 2px = 게임 1px)을 그린다. `f=2`로 잘라 128px 프레임이 되므로 확대 배율이 반으로 줄고 윤곽이 깨끗하다.
- **시트 키와 프레임 ID는 예전과 같다**(`boss_skeleton_king_idle_0` 등). `tools/pack_atlas.py`의 `TARGET`이 화면 높이를 맞추므로 코드는 고치지 않는다.

## 2. 공통 규칙
- 1536×1536, 마젠타 배경(#FF00FF), 6줄 × 최대 6칸(칸 256px). 줄 이름표·숫자·격자선을 그리지 않는다.
- 오른쪽을 본다. 칸을 꽉 채우되 칸 경계에 닿지 않게 사방 8px 이상 비운다.
- 외곽선 1 게임 픽셀 검정, 안쪽 명암 3~4단. 흐림, 그라데이션, 안티에일리어싱 없음.
- 같은 보스의 모든 칸은 크기와 발 위치(칸 아래에서 16px 위)가 같다.

| 줄 | 내용 | 칸 |
|---|---|---|
| 1 | idle 0~3 + hurt 0 | 5 |
| 2 | walk 0~5 | 6 |
| 3 | atk 0~4 (2번 칸이 발사/타격) | 5 |
| 4 | skill 0~4 (2번 칸이 소환/내리침) | 5 |
| 5 | die 0~3 | 4 |
| 6 | die 4~7 (마지막은 바닥에 남은 잔해) | 4 |

## 3. 생성 프롬프트 (보스마다 한 장)
```
{STYLE}
HIGH RESOLUTION boss sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta #FF00FF background, 6 rows, cells of 256x256 px, 128x128 game pixels per cell (each game pixel = 2x2 screen pixels), no labels, no grid lines, no text,
facing right, crisp 1 game pixel black outline, 3 to 4 flat shading steps, no blur, no gradients, no anti-aliasing, every cell the same character size with the feet at the same height,
Skeleton King: a giant skeleton in a cracked golden crown and a tattered purple royal cape, glowing blue eye sockets, spiked steel shoulder armor, a huge rusty greatsword in the right hand, a large visible ribcage, imposing silhouette,
row 1: idle 4 cells (cape swaying, eye light pulsing) then 1 hurt cell (recoiling, flashing),
row 2: walk 6 cells (slow heavy stomp, the sword tip dragging),
row 3: attack 5 cells (raises the greatsword and slams it down, cell 3 is the impact with a shock line),
row 4: skill 5 cells (raises the sword to the sky, blue soul fire rises from the ground, cell 3 is the summon flash),
rows 5 and 6: death 8 cells, 4 per row (the crown falls, the bones break apart and collapse into a pile with the sword stuck in it)
```
```
{STYLE}
HIGH RESOLUTION boss sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta #FF00FF background, 6 rows, cells of 256x256 px, 128x128 game pixels per cell (each game pixel = 2x2 screen pixels), no labels, no grid lines, no text,
facing right, crisp 1 game pixel black outline, 3 to 4 flat shading steps, no blur, no gradients, no anti-aliasing, every cell the same character size with the feet at the same height,
Butcher: a massive fat undead brute with a bloody leather apron, pale grey-green bare arms, chains and meat hooks over the shoulders, a sack-like hood with tiny angry red eyes, a giant wide rectangular cleaver in the right hand,
row 1: idle 4 cells (cleaver on the shoulder, belly jiggling, chains swinging) then 1 hurt cell,
row 2: walk 6 cells (heavy waddling steps),
row 3: attack 5 cells (a wide horizontal cleaver swing, cell 3 is the swing with a red slash arc),
row 4: skill 5 cells (throws a meat hook on a chain forward, cell 3 is the chain fully extended),
rows 5 and 6: death 8 cells, 4 per row (drops the cleaver, falls to the knees, collapses face down in a pool of blood)
```
```
{STYLE}
HIGH RESOLUTION boss sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta #FF00FF background, 6 rows, cells of 256x256 px, 128x128 game pixels per cell (each game pixel = 2x2 screen pixels), no labels, no grid lines, no text,
facing right, crisp 1 game pixel black outline, 3 to 4 flat shading steps, no blur, no gradients, no anti-aliasing, every cell the same character size with the feet at the same height,
Demon Lord: a towering horned red demon with huge curved horns, huge bat wings, a molten cracked chest glowing orange, a fiery whip in the right hand, floating slightly above the ground, wings kept inside the cell,
row 1: idle 4 cells (wings slowly beating, chest cracks pulsing) then 1 hurt cell,
row 2: walk 6 cells (floating forward with big wing beats, the whip trailing),
row 3: attack 5 cells (whirls the fiery whip and lashes forward, cell 3 is the lash with a fire arc),
row 4: skill 5 cells (spreads the wings wide and raises both arms, a red summoning circle glows below, cell 3 is the brightest flash),
rows 5 and 6: death 8 cells, 4 per row (the chest cracks burst with light, the wings tear, the body crumbles into glowing ash)
```
```
{STYLE}
HIGH RESOLUTION boss sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta #FF00FF background, 6 rows, cells of 256x256 px, 128x128 game pixels per cell (each game pixel = 2x2 screen pixels), no labels, no grid lines, no text,
facing right, crisp 1 game pixel black outline, 3 to 4 flat shading steps, no blur, no gradients, no anti-aliasing, every cell the same character size with the feet at the same height,
Spider Queen: a giant black spider lower body with a pale queen torso, eight red eyes, a crown of horns, green venom sacs on the back,
row 1: idle 4 cells (legs shifting, venom sacs pulsing) then 1 hurt cell,
row 2: walk 6 cells (legs scuttling),
row 3: attack 5 cells (rears back and spits three strands of web, cell 3 is the spit),
row 4: skill 5 cells (raises the abdomen and pours out small spiders, green venom drips, cell 3 is the pour),
rows 5 and 6: death 8 cells, 4 per row (legs curl, the body collapses into a venom puddle)
```
```
{STYLE}
HIGH RESOLUTION boss sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta #FF00FF background, 6 rows, cells of 256x256 px, 128x128 game pixels per cell (each game pixel = 2x2 screen pixels), no labels, no grid lines, no text,
facing right, crisp 1 game pixel black outline, 3 to 4 flat shading steps, no blur, no gradients, no anti-aliasing, every cell the same character size with the feet at the same height,
Frost Lich: a floating skeletal mage in a tattered light blue robe, an ice crown, a staff topped with a blue crystal, frost mist at the feet, glowing cyan eye lights,
row 1: idle 4 cells (robe flowing, crystal pulsing) then 1 hurt cell,
row 2: walk 6 cells (gliding, mist trailing),
row 3: attack 5 cells (swings the staff and releases a ring of ice shards, cell 3 is the release),
row 4: skill 5 cells (raises both arms and summons a blizzard, snowflakes swirl, cell 3 is the peak),
rows 5 and 6: death 8 cells, 4 per row (the ice crown cracks, the body shatters into ice shards and falls as a pile of frost)
```
```
{STYLE}
HIGH RESOLUTION boss sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta #FF00FF background, 6 rows, cells of 256x256 px, 128x128 game pixels per cell (each game pixel = 2x2 screen pixels), no labels, no grid lines, no text,
facing right, crisp 1 game pixel black outline, 3 to 4 flat shading steps, no blur, no gradients, no anti-aliasing, every cell the same character size with the feet at the same height,
Flame Golem: a massive golem of black basalt rocks with molten lava flowing through the cracks, a fire burning on top of the head, huge fists, a glowing orange core in the chest,
row 1: idle 4 cells (lava pulsing, head fire flickering) then 1 hurt cell,
row 2: walk 6 cells (heavy stomping steps),
row 3: attack 5 cells (opens the chest and blasts a ring of fireballs, cell 3 is the blast),
row 4: skill 5 cells (raises both fists and slams the ground, cell 3 is the slam with cracks of lava),
rows 5 and 6: death 8 cells, 4 per row (cracks spread, lava bursts out, the rocks crumble into a cooling pile)
```

## 4. 시트 파일과 추출
- 저장: `img/HD 보스 해골 왕.png`, `img/HD 보스 도살자.png`, `img/HD 보스 마왕.png`, `img/HD 보스 거미 여왕.png`, `img/HD 보스 서리 리치.png`, `img/HD 보스 화염 골렘.png`
- `tools/extract.py`의 `HD_BOSS`가 `img/`에 HD 파일이 있으면 예전 설정 대신 HD 설정(`f=2`, 위 줄 구성)으로 같은 시트 키를 자른다. 파일이 없으면 예전 그림을 그대로 쓴다.
- 확인: `_contact/boss_<보스>.png`에서 idle·hurt가 한 줄에서 제대로 나뉘었는지, die 8장이 0→7 순서인지 본다.
- 실제 설정: `ycuts`(보스마다 잰 줄 경계), `even=True`(줄 폭을 칸 수로 나누고 가장 빈 세로줄에서 자름), `grid_len=2000`(큰 그림 안 곧은 선이 격자선으로 지워지지 않게), `f=2.5`(약 80px 프레임). `f=2`면 공용 아틀라스가 4096×4096로 커져 2.5로 맞췄다.

## 5. 확정 체크리스트
- [ ] 보스마다 29프레임이 표 순서대로 잘렸다
- [ ] 화면(150~165px 높이)에서 계단 없이 또렷하다
- [ ] atk, skill의 발사 프레임이 2번(0부터)에 있다
