# 21. cls_necro

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/32_class_necromancer.md`](../../docs/atlas/32_class_necromancer.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/네크로맨서 해골 스프라이트 시트.png`
- 첨부할 기준 이미지: `img/마젠타 배경의 적 몬스터 스프라이트 시트.png (적 해골과 구분 확인용)`

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
necromancer ally sprite sheet, 4 rows, image size 1536x1024, no purple colors,
row 1: a bone spear projectile pointing right with a green soul trail 2 cells 32x8, then a skeleton crawling out of the ground 5 cells 16x24 (hand, torso, full body, eyes light up green),
row 2: a friendly skeleton warrior with green soul fire in the eyes and rib cage, rusty sword, walk 4 cells 16x16, slash 3 cells 24x16,
row 3: an evolved skeleton lord with a bone crown and a large scythe, green soul fire, walk 4 cells 24x24, scythe swing 3 cells 32x24,
row 4: a tiny flat bone pile corpse marker with a wisp of green vapor 2 cells 16x8, a tiny flying green soul 4 cells 8x8
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/네크로맨서 해골 스프라이트 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py cls_necro` 로 자르고 `art/atlas_src/_contact/cls_necro.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
