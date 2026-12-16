# 69. witem3_necromancer

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/61_weapon_items3.md`](../../docs/atlas/61_weapon_items3.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/무기 아이템3 네크로맨서.png`
- 첨부할 기준 이미지: `img/무기 아이템 네크로맨서.png`
- 메모: 네크로맨서 추가 무기 종류 4개 × 등급 5 = 20개 (없으면 비슷한 그림에 색을 입혀 쓴다)

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
twenty necromancer weapon item icons for a dark fantasy RPG inventory; bone, black iron, sickly green and purple,
image size 1536x1024, magenta background, 32x32 game pixels per icon, 4 rows of 5 icons with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right (round items upright), symbol only with no frame and no background plate,
every row is one weapon type: row 1 a short wand made of bone, row 2 a coiled chain glowing with pale-blue souls, row 3 a small funeral urn with a skull lid, row 4 a stitched voodoo curse doll with pins,
in every row the 5 icons go from weakest to strongest left to right and look clearly better each step:
icon 1 common (rusty, worn, dull grey), icon 2 fine (clean steel), icon 3 superior (polished, small green gem),
icon 4 rare (ornate, blue gems, faint blue glow), icon 5 unique (gold ornaments, strong golden aura)
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/무기 아이템3 네크로맨서.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py witem3_necromancer` 로 자르고 `art/atlas_src/_contact/witem3_necromancer.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
