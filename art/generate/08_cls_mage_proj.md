# 08. cls_mage_proj

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/29_class_mage.md`](../../docs/atlas/29_class_mage.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/마법사 투사체 시트.png`
- 첨부할 기준 이미지: `img/레트로 픽셀 투사체 스프라이트 시트.png`
- 메모: 적 화염탄과 구분되게(29번 7장)

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy game visual effect sheet, strict pixel grid where every game pixel is a solid square block,
crisp hard edges, no anti-aliasing, no soft glow, no blur, no gradients, no outline,
solid flat magenta background #FF00FF, evenly spaced cells, no text, no watermark,
limited palette, bright white core with colored edges, first frame the biggest and brightest
mage projectile sheet, 5 rows, image size 1536x1024, 16x16 game pixels per cell, 4 cells per row:
row 1 a spinning orange fire orb, row 2 a spinning cyan ice crystal orb with sharp facets, row 3 a crackling yellow lightning orb with zigzag sparks,
row 4 a player fireball with a yellow core and gold rim and a short tail, row 5 evolved hellfire skull-shaped flame 24x24
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/마법사 투사체 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py cls_mage_proj` 로 자르고 `art/atlas_src/_contact/cls_mage_proj.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
