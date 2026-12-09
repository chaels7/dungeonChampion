# 59. skill_icons2

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/59_skill_icons2.md`](../../docs/atlas/59_skill_icons2.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/새 기술 아이콘.png`
- 첨부할 기준 이미지: `img/직업 기술 아이콘.png`
- 메모: 새 기술 45개 + 진화 궁극기 5개

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
fifty square skill icons for a dark fantasy action game, image size 1536x1024, magenta background, 48x48 game pixels each, six rows with wide magenta gaps, symbol only with no frame, no badge and no circle behind it,
bold silhouettes readable at 40px, same outline thickness as the attached skill icons,
row 1 warrior in red and orange (9): a chain hook, a ground crack line, a shield with a counter slash, a fist slamming a crater, a blood drop with fangs, three slash marks, a red roaring face, a falling giant blade, a red war banner,
row 2 mage in blue, yellow, orange and purple (9): a wall of fire, a blue hexagon shield, a figure sliding on ice, a branching lightning chain, a fire pillar, three homing purple orbs, a snowflake vortex, an orb with three elements, a black hole sphere,
row 3 elf in green and gold (9): a boot with wind, a snapping trap with a spark, a rolling shadow silhouette, arrows raining down, a green dripping arrow, one giant arrow, a big wolf head, a hawk eye, a small tree spirit,
row 4 paladin in gold and white (9): a charging shield with light trail, golden chains, a flying hammer, a pillar of light, a mirror shield, a dome of light, angel wings, a golden ground glyph, a heart pierced by light,
row 5 necromancer in green and black (9): an exploding corpse, a bone wall, green smoke footsteps, a burst of bone spears, a red life beam between two hearts, a curse rune, a huge scythe, a lich crown with green fire, a ghostly gate,
row 6 evolved ultimates (5, with a golden glow): a lava world crack, a giant meteor with three elements, a sky of arrows with a wolf, a descending angel, a death lord crown over skulls
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/새 기술 아이콘.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py skill_icons2` 로 자르고 `art/atlas_src/_contact/skill_icons2.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
