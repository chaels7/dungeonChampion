# 33. ally_skel_motion

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/50_ally_motion.md`](../../docs/atlas/50_ally_motion.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/해골 움직임 시트.png`
- 첨부할 기준 이미지: `img/네크로맨서 해골 스프라이트 시트.png`
- 메모: 네크로맨서 해골: 비틀걸음, 서 있기, 무너짐 (군주 포함)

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
friendly undead skeleton animation sheet, green soul fire in the eyes and rib cage, same skeletons as the attached necromancer sheet, side view facing right, 2 rows, image size 1536x1024, magenta background,
row 1: a small skeleton warrior with a rusty sword: a shambling walk dragging one leg with the shoulders rocking and the jaw rattling 6 cells 16x16, standing idle swaying with the head tilting 4 cells 16x16, collapsing into a pile of bones as the green fire fades 5 cells 16x24,
row 2: a skeleton lord with a bone crown and a large scythe: a heavy shambling walk dragging the scythe 6 cells 24x24, standing idle with the crown fire flickering 4 cells 24x24, collapsing with the scythe falling to the ground 5 cells 24x24
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/해골 움직임 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py ally_skel_motion` 로 자르고 `art/atlas_src/_contact/ally_skel_motion.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
