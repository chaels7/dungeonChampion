# 87. ally_skel_tiers

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/64_skill_fx_extra.md`](../../docs/atlas/64_skill_fx_extra.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/해골 등급 시트.png`
- 첨부할 기준 이미지: `img/네크로맨서 해골 스프라이트 시트.png`
- 메모: 네크로맨서 해골 전사(Lv3)·해골 기사(Lv5) 걷기·서기·공격

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
animation sprite strip, every cell is one animation frame of the SAME character in the SAME position and scale,
feet/pivot on the same baseline in every cell, identical outline thickness and palette in every cell,
exaggerated game-feel poses: strong anticipation, squash and stretch, smear frames on fast swings,
overshoot then settle, secondary motion on cape / tail / hair / weapon trails that lags behind the body,
silhouette changes clearly between neighboring frames, no empty cells in between, cells read left to right in time order
friendly undead skeleton soldiers with green soul fire in the eyes and rib cage, same style and colors as the attached necromancer skeleton sheet, side view facing right, 2 rows, image size 1536x1024, magenta background,
row 1: a skeleton warrior with a bone helmet, a small round shield and a rusty sword: a shambling walk 6 cells 16x16, standing idle swaying 4 cells 16x16, an overhead slash 3 cells 20x16,
row 2: a bigger skeleton knight in rusty plate armor with green fire seeping from the joints and a large sword: a heavy walk 6 cells 20x20, standing idle with the eye fire flickering 4 cells 20x20, a big downward smash with a green ground shock 3 cells 28x20
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/해골 등급 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py ally_skel_tiers` 로 자르고 `art/atlas_src/_contact/ally_skel_tiers.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
