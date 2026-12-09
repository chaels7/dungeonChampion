# 17. hero_paladin

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/26_hero_paladin.md`](../../docs/atlas/26_hero_paladin.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/픽셀 성전사 애니메이션 스프라이트 시트.png`
- 첨부할 기준 이미지: `img/픽셀 기사 애니메이션 스프라이트 시트.png`
- 메모: 직업 구현과 함께 쓰인다

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark,
animation sprite strip, every cell is one animation frame of the SAME character in the SAME position and scale,
feet/pivot on the same baseline in every cell, identical outline thickness and palette in every cell,
exaggerated game-feel poses: strong anticipation, squash and stretch, smear frames on fast swings,
overshoot then settle, secondary motion on cape / tail / hair / weapon trails that lags behind the body,
silhouette changes clearly between neighboring frames, no empty cells in between, cells read left to right in time order
one holy paladin, chibi proportions with a big head, bulky white-silver plate armor with gold trim, shoulders slightly wider than a normal knight,
closed great helm with small gold wing ornaments, a tiny glowing halo floating above the head,
red tabard with a gold sun emblem (no religious cross), a round gold-rimmed shield with a sun emblem worn on the back,
a short silver war hammer held in the right hand, armored boots, facing right, character animation sprite sheet with 7 labeled rows, 24x24 game pixels per cell, image size 1659x948,
row 1 idle 4 cells (hammer resting on the shoulder, halo bobbing), row 2 heavy walk 6 cells (short heavy steps, squash on contact),
row 3 throw 5 cells (wind up behind the head, cell 3 the empty hand thrown forward with a smear arc),
row 4 catch 3 cells (catch the returning hammer), row 5 hurt 2 cells (swing the shield to the front),
row 6 level up 4 cells (kneel, rise, raise the hammer high, halo grows), row 7 death 7 cells (kneels on the hammer, falls onto the shield, halo fades),
match the exact art style, scale, outline thickness and chibi proportions of the attached reference knight sheet, same cell size and same row layout
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/픽셀 성전사 애니메이션 스프라이트 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py hero_paladin` 로 자르고 `art/atlas_src/_contact/hero_paladin.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
