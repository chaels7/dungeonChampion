# 47. move_fx

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/55_status_move_fx.md`](../../docs/atlas/55_status_move_fx.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/이동 타격 효과 시트.png`
- 첨부할 기준 이미지: `img/픽셀 효과 스프라이트 아틀라스.png (그림체 기준)`
- 메모: 점멸, 속도선, 돌진, 구르기, 관통 궤적·출구, 밀쳐내기, 땅 가르기

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
movement and impact effect sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta background, 9 rows, 48x48 game pixels per cell, no labels, no text,
effects only (no characters), crisp 1 pixel dark outline, bright cores,
row 1 blink out: a glowing human-shaped light sucked inward and vanishing into scattering sparks, 5 cells,
row 2 blink in: sparks gathering and bursting into a flash, 5 cells,
row 3 speed lines: white streaks and wind flowing backward to the left, 4 cells looping,
row 4 dash start: a burst of dust at the feet with a shock blast stretching backward, 5 cells,
row 5 roll: a half circle of dust, 4 cells,
row 6 pierce trail: a thin horizontal piercing beam of light, bright at the right tip fading to the left, 4 cells looping,
row 7 pierce exit: shards and light bursting out to the right as if something passed through a body, 5 cells,
row 8 knockback: a round shock ring with dust puffs, 5 cells,
row 9 ground rift: the ground splitting in a long horizontal line with rock chunks flying, 6 cells
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/이동 타격 효과 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py move_fx` 로 자르고 `art/atlas_src/_contact/move_fx.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
