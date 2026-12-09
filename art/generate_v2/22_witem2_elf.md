# 22. witem2_elf

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/45_weapon_items2.md`](../../docs/atlas/45_weapon_items2.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/무기 아이템2 엘프.png`
- 첨부할 기준 이미지: `img/무기 아이템 엘프.png`
- 메모: 새 무기 종류 아이콘 11개

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
eleven elf weapon item icons for a dark fantasy RPG inventory; wood, leaf green and silver,
image size 1536x1024, magenta background, 32x32 game pixels per icon, 3 rows (4, 4, 3 icons) with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right, symbol only with no frame and no background plate,
icon 1 a crossbow, icon 2 a pair of crossed short blades, icon 3 a short bow, icon 4 a pair of crossed short blades, icon 5 a crossbow, icon 6 a pair of crossed short blades, icon 7 a crossbow, icon 8 a pair of crossed short blades, icon 9 a crossbow, icon 10 a pair of crossed short blades, icon 11 a pair of crossed short blades,
the icons go from weakest to strongest in reading order and look clearly better each step:
icons 1-2 common (rusty, worn, dull grey), icons 3-4 fine (clean steel), icons 5-6 superior (polished, small green gem),
icons 7-8 rare (ornate, blue gems, faint blue glow), icons 9-10 unique (gold ornaments, strong golden aura),
icon 11 legendary (most elaborate, glowing orange-red runes and flames)
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/무기 아이템2 엘프.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py witem2_elf` 로 자르고 `art/atlas_src/_contact/witem2_elf.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
