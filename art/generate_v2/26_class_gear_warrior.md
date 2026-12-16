# 26. class_gear_warrior

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/48_class_gear.md`](../../docs/atlas/48_class_gear.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/직업 장비 전사.png`
- 첨부할 기준 이미지: `img/신화 장비 아이콘.png`
- 메모: 전사 장비 29개(투구, 갑옷, 장갑, 장화, 보조 × 5종 + 직업 반지·목걸이 4)

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
warrior class equipment icons for a dark fantasy survivor game, 6 rows x 5 columns, image size 1024x1536, magenta background,
32x32 game pixels per cell, one item per cell, front view icon, bold readable silhouette at 32px, strong dark outline,
columns from left to right: helmet, body armor, gloves, boots, off-hand item; shared color theme: steel grey, dark iron, crimson accents,
row 1: a plain round iron helmet with a nose guard, a heavy steel plate breastplate, heavy steel gauntlets, iron-plated boots, a round iron shield with a boss,
row 2: an iron helmet with two curved horns, a chainmail shirt with leather trim, brown leather bracers with buckles, leather boots with steel shin plates, a dark shield covered in spikes,
row 3: a closed knight helm with a slit visor and a red plume, a spiked dark war harness with crimson cloth, spiked steel knuckle gauntlets, tall steel greaves, a tall rectangular tower shield with a crimson stripe,
row 4: a captain helm with a gold crest, a brown leather cuirass, gladiator gloves with arm straps, sturdy brown battle boots, a small round wooden buckler,
row 5: a red berserker hood with a bone mask, green dragonscale armor, leather gloves stained with blood, light boots with wind streaks, a kite shield with a red dragon crest,
row 6 (only 4 items, last cell empty): a heavy iron signet ring with a sword mark, a bronze fighter ring, a war medal on a red ribbon, a necklace of wolf fangs
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/직업 장비 전사.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py cgear_warrior` 로 자르고 `art/atlas_src/_contact/cgear_warrior.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
