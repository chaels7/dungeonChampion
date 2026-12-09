# 36. boss_hd_butcher

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/52_bosses_hd.md`](../../docs/atlas/52_bosses_hd.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/HD 보스 도살자.png`
- 첨부할 기준 이미지: `img/보스 버처 픽셀 아트 스프라이트 시트.png (크기, 외곽선 기준)`
- 메모: 2스테이지 보스 고해상도(셀 128 게임 픽셀). 넣으면 예전 그림 대신 자동으로 잘린다

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
HIGH RESOLUTION boss sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta #FF00FF background, 6 rows, cells of 256x256 px, 128x128 game pixels per cell (each game pixel = 2x2 screen pixels), no labels, no grid lines, no text,
facing right, crisp 1 game pixel black outline, 3 to 4 flat shading steps, no blur, no gradients, no anti-aliasing, every cell the same character size with the feet at the same height,
Butcher: a massive fat undead brute with a bloody leather apron, pale grey-green bare arms, chains and meat hooks over the shoulders, a sack-like hood with tiny angry red eyes, a giant wide rectangular cleaver in the right hand,
row 1: idle 4 cells (cleaver on the shoulder, belly jiggling, chains swinging) then 1 hurt cell,
row 2: walk 6 cells (heavy waddling steps),
row 3: attack 5 cells (a wide horizontal cleaver swing, cell 3 is the swing with a red slash arc),
row 4: skill 5 cells (throws a meat hook on a chain forward, cell 3 is the chain fully extended),
rows 5 and 6: death 8 cells, 4 per row (drops the cleaver, falls to the knees, collapses face down in a pool of blood)
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/HD 보스 도살자.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py boss_butcher` 로 자르고 `art/atlas_src/_contact/boss_butcher.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
