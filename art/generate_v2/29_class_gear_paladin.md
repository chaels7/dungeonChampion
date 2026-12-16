# 29. class_gear_paladin

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/48_class_gear.md`](../../docs/atlas/48_class_gear.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/직업 장비 성전사.png`
- 첨부할 기준 이미지: `img/신화 장비 아이콘.png`, `img/직업 장비 전사.png (26번 결과)`
- 메모: 성전사 장비 29개(투구, 갑옷, 장갑, 장화, 보조 × 5종 + 직업 반지·목걸이 4)

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
paladin class equipment icons for a dark fantasy survivor game, 6 rows x 5 columns, image size 1024x1536, magenta background,
32x32 game pixels per cell, one item per cell, front view icon, bold readable silhouette at 32px, strong dark outline,
columns from left to right: helmet, body armor, gloves, boots, off-hand item; shared color theme: white, silver, holy gold, sky blue accents,
row 1: a silver paladin helm with a gold cross, shining silver holy plate with a gold sun, silver bracers with gold trim, simple brown pilgrim boots, a thick holy book with a gold cross,
row 2: a white helm with a floating golden halo, blessed chainmail with a white tabard, white gloves with prayer beads, silver crusade greaves, a white kite shield with a gold cross,
row 3: a closed crusader great helm with a cross visor, a cream pilgrim vestment with a blue stole, gold gauntlets glowing with holy light, shining silver boots with small wings, a small gold reliquary box glowing softly,
row 4: a silver helm with white angel wings, sacred white and gold armor glowing softly, silver gauntlets with a blessing rune, white boots with tiny angel wings, a round gold shield radiating light,
row 5: a heavy gold judicator helm, gold plate armor radiating light, white bracers emitting light rays, heavy gold judgment greaves, a small blue prayer book with a ribbon,
row 6 (only 4 items, last cell empty): a silver ring with a white holy gem, a gold oath ring with a cross, a sacred necklace with a glowing white gem, a silver cross necklace
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/직업 장비 성전사.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py cgear_paladin` 로 자르고 `art/atlas_src/_contact/cgear_paladin.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
