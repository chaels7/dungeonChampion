# 35. boss_hd_skeleton_king

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/52_bosses_hd.md`](../../docs/atlas/52_bosses_hd.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/HD 보스 해골 왕.png`
- 첨부할 기준 이미지: `img/보스 버처 픽셀 아트 스프라이트 시트.png (크기, 외곽선 기준)`
- 메모: 1스테이지 보스 고해상도(셀 128 게임 픽셀). 넣으면 예전 그림 대신 자동으로 잘린다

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
Skeleton King: a giant skeleton in a cracked golden crown and a tattered purple royal cape, glowing blue eye sockets, spiked steel shoulder armor, a huge rusty greatsword in the right hand, a large visible ribcage, imposing silhouette,
row 1: idle 4 cells (cape swaying, eye light pulsing) then 1 hurt cell (recoiling, flashing),
row 2: walk 6 cells (slow heavy stomp, the sword tip dragging),
row 3: attack 5 cells (raises the greatsword and slams it down, cell 3 is the impact with a shock line),
row 4: skill 5 cells (raises the sword to the sky, blue soul fire rises from the ground, cell 3 is the summon flash),
rows 5 and 6: death 8 cells, 4 per row (the crown falls, the bones break apart and collapse into a pile with the sword stuck in it)
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/HD 보스 해골 왕.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py boss_skeleton_king` 로 자르고 `art/atlas_src/_contact/boss_skeleton_king.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
