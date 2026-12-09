# 04. ui_class

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/35_ui_classes.md`](../../docs/atlas/35_ui_classes.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/직업 UI 키트.png`
- 첨부할 기준 이미지: `img/픽셀 아트 판타지 게임 UI 스프라이트 시트.png`
- 메모: 배치 순서가 ID 순서와 같아야 한다(35번 4장)

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
dark fantasy game UI kit matching the attached UI sheet, image size 1536x1024, magenta background,
row 1: a list row frame 48x16 normal and selected (gold border), a padlock icon 16x16, a stone panel 32x32 with metal corners,
row 2: a thin gauge frame 64x12, five gauge fill tiles 8x6 (red-orange, white, light blue, gold, green), five 16x16 gauge icons (fist with flame, three color triangle, aiming ring, halo, skull),
row 3: a round skill button frame 64x64 (dark stone ring, gold rim, hollow center) and the same frame glowing with six gold dots,
row 4: five 48x48 ultimate skill icons: fist smashing cracked ground, flaming meteor, arrows raining, beam of light with wings, skeletal hands rising from the ground
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/직업 UI 키트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py ui_class` 로 자르고 `art/atlas_src/_contact/ui_class.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
