# 18. hero_necromancer

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/27_hero_necromancer.md`](../../docs/atlas/27_hero_necromancer.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/픽셀 네크로맨서 애니메이션 스프라이트 시트.png`
- 첨부할 기준 이미지: `img/픽셀 기사 애니메이션 스프라이트 시트.png`
- 메모: 직업 구현과 함께 쓰인다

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
one human necromancer, chibi proportions with a big head, slightly hunched posture,
a long tattered black-green hooded robe covering the whole body with a hem torn into three strips,
pale face hidden in the hood shadow with two glowing green eyes, small bone shoulder pauldrons,
a bone staff topped with a small skull burning with green soul fire, two tiny bone fragments floating around the body,
no purple colors, not a skeleton, facing right, character animation sprite sheet with 7 labeled rows, 24x24 game pixels per cell, image size 1659x948,
row 1 idle 4 cells (soul fire flickers, bone fragments float opposite to the body), row 2 glide walk 6 cells (feet hidden, robe strips trail),
row 3 summon 5 cells (raise staff, cell 3 staff stabbed into the ground with a green flash and smear),
row 4 cast 3 cells (palm thrust launching a bone shard), row 5 hurt 2 cells,
row 6 level up 4 cells (levitates with arms spread, four bone fragments orbit), row 7 death 7 cells (robe collapses empty, a green soul rises, last cell only robe and staff),
match the exact art style, scale, outline thickness and chibi proportions of the attached reference knight sheet, same cell size and same row layout
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/픽셀 네크로맨서 애니메이션 스프라이트 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py hero_necromancer` 로 자르고 `art/atlas_src/_contact/hero_necromancer.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
