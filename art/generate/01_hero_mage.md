# 01. hero_mage

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/24_hero_mage.md`](../../docs/atlas/24_hero_mage.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/픽셀 마법사 애니메이션 스프라이트 시트.png`
- 첨부할 기준 이미지: `img/픽셀 기사 애니메이션 스프라이트 시트.png`
- 메모: 지금 고를 수 있는 직업. 넣으면 바로 게임에 보인다

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark,
animation sprite strip, every cell is one animation frame of the SAME character in the SAME position and scale,
feet/pivot on the same baseline in every cell, identical outline thickness and palette in every cell,
exaggerated game-feel poses: strong anticipation, squash and stretch, smear frames on fast swings,
overshoot then settle, secondary motion on cape / tail / hair / weapon trails that lags behind the body,
silhouette changes clearly between neighboring frames, no empty cells in between, cells read left to right in time order
one young elemental mage, chibi proportions with a big head, tall pointed wizard hat bent backward at the tip,
deep blue robe with gold trim reaching the ankles, no armor, no cape,
long wooden hooked staff taller than the body held in the right hand,
three tiny floating gems (orange fire, cyan ice, yellow lightning) circling above the staff head,
brown shoes, facing right, character animation sprite sheet with 7 labeled rows, 24x24 game pixels per cell, image size 1659x948,
row 1 idle 4 cells, row 2 walk 6 cells, row 3 attack 5 cells (staff slam on the ground, cell 3 is the impact with a smear arc),
row 4 cast 3 cells (left palm thrust with a small glowing dot), row 5 hurt 2 cells, row 6 level up 4 cells (jump with staff raised, gems form a triangle),
row 7 death 7 cells (falls forward, hat pops off, gems scatter on the floor, last cell lying still),
match the exact art style, scale, outline thickness and chibi proportions of the attached reference knight sheet, same cell size and same row layout
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/픽셀 마법사 애니메이션 스프라이트 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py hero_mage` 로 자르고 `art/atlas_src/_contact/hero_mage.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
