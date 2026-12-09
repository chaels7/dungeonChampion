# 46. status_fx

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/55_status_move_fx.md`](../../docs/atlas/55_status_move_fx.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/상태 이상 효과 시트.png`
- 첨부할 기준 이미지: `img/픽셀 효과 스프라이트 아틀라스.png (그림체 기준)`
- 메모: 몬스터 상태: 기절 별, 얼음, 화상, 독, 출혈, 둔화, 묶임, 공포, 저주, 방어 깨짐

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
status effect sprite sheet for a dark fantasy survivor game, image size 1536x1024, magenta background, 10 rows, 32x32 game pixels per cell, no labels, no text,
effects only (no characters), each effect centered in its cell, bright readable colors with a 1 pixel dark outline,
row 1 stun: three yellow stars and a tiny bird circling in a ring above a head position, 6 cells,
row 2 freeze: a pale blue ice block growing from the bottom up until it fully encases an empty space, 4 cells,
row 3 burn: small orange and yellow flames flickering, 4 cells,
row 4 poison: green bubbles rising and popping, 4 cells,
row 5 bleed: red blood drops falling, 4 cells,
row 6 slow: blue ice shackles with frost breath, 4 cells,
row 7 root: green thorny vines twisting upward from the ground, 4 cells,
row 8 fear: a trembling purple skull mark, 4 cells,
row 9 curse: a purple rune ring on the ground with black smoke rising, 4 cells,
row 10 armor break: a cracked shield icon shattering into pieces, 4 cells
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/상태 이상 효과 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py status_fx` 로 자르고 `art/atlas_src/_contact/status_fx.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
