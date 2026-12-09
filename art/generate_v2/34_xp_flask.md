# 34. xp_flask

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/51_xp_flask.md`](../../docs/atlas/51_xp_flask.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/경험치 물약병.png`
- 첨부할 기준 이미지: `img/직업 UI 키트.png`
- 메모: 판 중 오른쪽 위 경험치 물약병: 채움 8단계 + 레벨 업 번쩍 4프레임

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
UI experience potion flask for a dark fantasy survivor game HUD, 2 rows x 8 columns, image size 1536x1024, magenta background,
64x64 game pixels per cell, the exact same flask in every cell at the same position and size, centered,
a round-bottomed glass potion flask with a short thick neck and a brown cork, thick dark outline, glossy glass highlight on the upper left,
the empty inside of the glass is dark navy so a white number drawn on top stays readable,
row 1: eight fill stages of glowing emerald green potion liquid inside the flask, from empty to completely full: 0%, 14%, 28%, 43%, 57%, 71%, 86%, 100%, the liquid surface is a slightly wavy bright line, the liquid is brighter at the top and darker at the bottom, a few tiny bubbles,
row 2: four frames of a level-up burst on the completely full flask: the whole flask glows bright gold, then a white flash with eight golden light rays bursting outward, then the rays spread wider and fade, then a soft golden afterglow
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/경험치 물약병.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py xp_flask` 로 자르고 `art/atlas_src/_contact/xp_flask.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
