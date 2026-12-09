# 02. hero_elf

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/25_hero_elf.md`](../../docs/atlas/25_hero_elf.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/픽셀 엘프 애니메이션 스프라이트 시트.png`
- 첨부할 기준 이미지: `img/픽셀 기사 애니메이션 스프라이트 시트.png`
- 메모: 지금 고를 수 있는 직업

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
one slender elf ranger, chibi proportions with a big head, long pointed ears sticking out sideways,
pale blond hair tied in a ponytail, green hood pulled back and a short green cape reaching the waist,
brown leather vest and pants, a wooden longbow as tall as the body held in the left hand,
a quiver with red-fletched arrows on the back, light brown boots, facing right, character animation sprite sheet with 7 labeled rows, 24x24 game pixels per cell, image size 1659x948,
row 1 idle 4 cells, row 2 run 6 cells (long strides, leaning forward), row 3 attack 5 cells (kneel and shoot an arrow straight up, cell 3 smear),
row 4 shoot 3 cells (draw bowstring to the ear, release with string snap and a small flash, recover),
row 5 hurt 2 cells, row 6 level up 4 cells (somersault, bow raised at the top), row 7 death 7 cells (falls sideways, broken bow, last cell still),
match the exact art style, scale, outline thickness and chibi proportions of the attached reference knight sheet, same cell size and same row layout
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/픽셀 엘프 애니메이션 스프라이트 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py hero_elf` 로 자르고 `art/atlas_src/_contact/hero_elf.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
