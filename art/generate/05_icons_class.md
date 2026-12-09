# 05. icons_class

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/35_ui_classes.md`](../../docs/atlas/35_ui_classes.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/직업 무기 아이콘.png`
- 첨부할 기준 이미지: `img/마젠타 배경 픽셀 무기 아이콘 스프라이트 시트.png`

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
class weapon icons 32x32, two rows, image size 1774x887, same style as the attached weapon icon sheet:
row 1: throwing axe, golden battle axe (evolved), tower shield with speed lines, elemental orb with three colors, elemental storm (evolved), player fireball, hellfire skull (evolved), frost ring snowflake,
row 2: bear trap, poison thorn field (evolved), spirit wolf head, silver war hammer, golden hammer (evolved), golden aura circle, sun sanctuary sigil, bone spear, friendly skeleton, skeleton lord (evolved), bone pile corpse
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/직업 무기 아이콘.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py icons_class` 로 자르고 `art/atlas_src/_contact/icons_class.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
