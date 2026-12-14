# 88. move_warrior

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/65_hero_skill_poses.md`](../../docs/atlas/65_hero_skill_poses.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/전사 기술 동작.png`
- 첨부할 기준 이미지: `img/기준 전사 대기.png`, `img/픽셀 기사 애니메이션 스프라이트 시트.png`
- 메모: 전사 기술 고유 동작 6개 × 4칸. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결)

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
skill motion sprite sheet for the attached hero (WARRIOR KNIGHT), HERO LOOK (must match the attached idle sprite exactly, do not redesign): small chibi knight, round steel-grey helmet with a dark visor slit and the face visible below it, a single dark red plume on top of the helmet, steel-blue armor, a long dark blue cape, brown boots, a short silver sword in the right hand, NO shield, NO red cape, NO gold trim, match the exact art style, scale, outline thickness and chibi proportions of the attached reference sheet, same cell size, magenta background, 6 rows of 4 cells, no labels, no text, facing right, each row reads as wind-up, action, peak, recover,
row 1 shoulder charge: crouches low, then a hard forward lunge leading with the shoulder and the sword, dust at the feet,
row 2 chain hook throw: arm pulled back, then hurls a chain hook forward, arm fully extended, then yanks it back,
row 3 overhead chop: jumps with the sword raised over the head in both hands, then slams it down to the ground, knees bent on landing,
row 4 parry: sword angled up across the body, leaning back, a white spark where the blade blocks,
row 5 three-hit combo: quick horizontal slash, backhand slash, then a forward thrust, motion lines,
row 6 war cry: chest out, head thrown back, mouth open roaring, fists clenched, red rage glow around the body
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/전사 기술 동작.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py move_warrior` 로 자르고 `art/atlas_src/_contact/move_warrior.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
