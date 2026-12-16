# 27. class_gear_mage

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/48_class_gear.md`](../../docs/atlas/48_class_gear.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/직업 장비 마법사.png`
- 첨부할 기준 이미지: `img/신화 장비 아이콘.png`, `img/직업 장비 전사.png (26번 결과)`
- 메모: 마법사 장비 29개(투구, 갑옷, 장갑, 장화, 보조 × 5종 + 직업 반지·목걸이 4)

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
mage class equipment icons for a dark fantasy survivor game, 6 rows x 5 columns, image size 1024x1536, magenta background,
32x32 game pixels per cell, one item per cell, front view icon, bold readable silhouette at 32px, strong dark outline,
columns from left to right: helmet, body armor, gloves, boots, off-hand item; shared color theme: deep blue, violet, starry gold accents,
row 1: a tall pointed blue wizard hat with a wide brim, a simple blue mage robe with a rope belt, thin white silk gloves, soft blue cloth shoes with curled toes, a glowing blue mana orb on a small stand,
row 2: a violet pointed cone hat sprinkled with gold stars, an elegant violet silk vestment with gold trim, dark gloves with glowing orange runes, shoes leaving a violet teleport sparkle, a clear crystal ball with a gold clover glint,
row 3: a thin gold circlet with a blue gem, a dark cloak with glowing blue rune lines, hand wraps crackling with blue mana, dark boots with a gold star buckle, an orb swirling with fire, ice and lightning,
row 4: a deep purple archmage hood with gold runes, a long archmage coat with a high collar and stars, red gloves wrapped in small flames, white shoes on a small cloud, a thick open spellbook with floating letters,
row 5: a crown of living flames, a pale icy silk robe with frost patterns, dark blue gloves with tiny star sparkles, boots engraved with glowing runes, an orb crackling with yellow lightning,
row 6 (only 4 items, last cell empty): a silver ring with a glowing blue mana gem, a ring with three tiny elemental gems, a necklace with a blue mana crystal, a gold star pendant
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/직업 장비 마법사.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py cgear_mage` 로 자르고 `art/atlas_src/_contact/cgear_mage.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
