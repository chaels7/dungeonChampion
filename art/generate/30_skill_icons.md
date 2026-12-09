# 30. skill_icons

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/37_skill_icons.md`](../../docs/atlas/37_skill_icons.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/직업 기술 아이콘.png`
- 첨부할 기준 이미지: `img/직업 UI 키트.png (궁극기 아이콘 줄)`
- 메모: Q, E, R 기술 버튼. 넣으면 바로 게임에 보인다

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
fifteen square skill icons for a dark fantasy action game, image size 1024x1536, magenta background,
48x48 game pixels each, five rows of three icons with wide magenta gaps, symbol only with no frame, no badge and no circle behind it,
bold silhouettes readable at 40px, same outline thickness as the attached ultimate icons,
row 1 warrior in red and orange: a knight leaping down with an axe onto cracked ground, three axes spinning in a circle, a roaring helmeted face with a red shockwave ring,
row 2 mage in light blue and yellow: a figure dissolving into lightning sparks and reappearing, a crackling ball of yellow lightning, a small monster frozen inside an ice block,
row 3 elf in green: an archer jumping backwards shooting a fan of arrows, one glowing arrow piercing an aiming ring, thorny green vines rising from the ground,
row 4 paladin in gold: a burst of holy golden light with a heart in the center, a raised shield with arrows pointing inward, a golden wave exploding from a halo,
row 5 necromancer in green and black (no purple): green souls flying out of skulls, a toxic green-yellow cloud with a skull pattern, a huge bone golem fist
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/직업 기술 아이콘.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py skill_icons` 로 자르고 `art/atlas_src/_contact/skill_icons.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
