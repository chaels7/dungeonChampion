# 32. ally_wolf_motion

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/50_ally_motion.md`](../../docs/atlas/50_ally_motion.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/늑대 움직임 시트.png`
- 첨부할 기준 이미지: `img/엘프 기술 스프라이트 시트.png`
- 메모: 엘프 늑대: 종종걸음, 질주, 앉기, 도약, 울기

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
friendly ghostly spirit wolf animation sheet, pale mint green and white with light blue eyes, same wolf as the attached elf skill sheet, side view facing right, 5 rows, image size 1536x1024, magenta background,
row 1: a relaxed trot cycle with the head low, diagonal legs moving together, 6 cells 24x16,
row 2: a full speed gallop cycle, body stretching and gathering, ears back, 6 cells 24x16,
row 3: sitting and resting, chest breathing, ear twitch, tail wag, 4 cells 24x16,
row 4: a pounce: crouch low, spring up stretched out, airborne with front paws spread and jaws open, landing, 4 cells 24x16,
row 5: sitting and howling with the head raised to the sky, a faint mint glow from the mouth, 4 cells 24x16
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/늑대 움직임 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py ally_wolf_motion` 로 자르고 `art/atlas_src/_contact/ally_wolf_motion.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
