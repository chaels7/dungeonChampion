# 20. cls_paladin_fx

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/31_class_paladin.md`](../../docs/atlas/31_class_paladin.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/성전사 신성 이펙트 시트.png`
- 첨부할 기준 이미지: `img/픽셀 효과 스프라이트 아틀라스.png`

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy game visual effect sheet, strict pixel grid where every game pixel is a solid square block,
crisp hard edges, no anti-aliasing, no soft glow, no blur, no gradients, no outline,
solid flat magenta background #FF00FF, evenly spaced cells, no text, no watermark,
limited palette, bright white core with colored edges, first frame the biggest and brightest
paladin holy effect sheet, 5 rows, image size 1536x1024, palette white, pale gold, gold, dark gold, no crosses or religious symbols, use sun and radial light motifs,
row 1: gold star-shaped hammer impact 4 cells 24x24, then a radial holy light burst 5 cells 64x64,
row 2: a flat golden aura ellipse on the ground seen from 3/4 top-down, hollow center, small light dots orbiting the rim, 4 cells 64x32,
row 3: a sun emblem sanctuary sigil on the ground, flat ellipse, lines slowly brightening and dimming, 4 cells 96x48,
row 4: a beam of light striking down from the sky, 6 cells 32x96 (thin warning line, thick beam, ground flash ring, fade),
row 5: a golden protective sphere outline 4 cells 48x48, a golden shield emblem flash blocking a hit 4 cells 48x48, small gold sparks 3 cells 12x12
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/성전사 신성 이펙트 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py cls_paladin_fx` 로 자르고 `art/atlas_src/_contact/cls_paladin_fx.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
