# 48. auras

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/56_auras.md`](../../docs/atlas/56_auras.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/주인공 오라 시트.png`
- 첨부할 기준 이미지: `img/픽셀 효과 스프라이트 아틀라스.png (그림체 기준)`
- 메모: 분노·광전사·회복·보호막·힘·마나·바람·리치·저주·반사 오라 (가운데 비움)

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
character aura effect sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta background, 10 rows of 6 looping cells, 64x64 game pixels per cell, no labels, no text,
effects only: leave an empty space for a small 32 pixel character standing in the center of each cell, draw the aura around and behind that empty space, crisp 1 pixel dark outline,
row 1 rage: red and orange flames rising from the feet,
row 2 berserk: dark blood red aura with crackling red lightning,
row 3 heal: a green light ring on the ground with green crosses floating upward,
row 4 shield: a translucent golden bubble barrier around the body,
row 5 power up: a golden pillar of light with golden sparks rising,
row 6 mana shield: blue hexagon magic plates orbiting the body,
row 7 wind: light green wind ribbons spiraling around the body,
row 8 lich: dark green flames and skull-shaped smoke,
row 9 curse: a purple rune circle on the ground with black smoke,
row 10 reflect: a shining silver mirror shield floating in front of the body
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/주인공 오라 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py auras` 로 자르고 `art/atlas_src/_contact/auras.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
