# 06. cls_warrior_axe

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/28_class_warrior.md`](../../docs/atlas/28_class_warrior.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/전사 도끼 스프라이트 시트.png`
- 첨부할 기준 이미지: `img/픽셀 아트 회전 검과 불꽃 잔상 스프라이트 시트.png`

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
throwing axe projectile sprite sheet, 2 rows on magenta background, image size 1536x1024,
row 1: a small steel hand axe with a brown handle spinning, 4 cells rotated by 90 degrees each, 16x16 game pixels per cell,
row 2: evolved golden double-bladed battle axe spinning with a short orange flame trail, 4 cells, 24x24 game pixels per cell
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/전사 도끼 스프라이트 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py cls_warrior_axe` 로 자르고 `art/atlas_src/_contact/cls_warrior_axe.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
