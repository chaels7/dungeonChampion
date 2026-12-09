# 07. cls_warrior_fx

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/28_class_warrior.md`](../../docs/atlas/28_class_warrior.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/전사 기술 이펙트 시트.png`
- 첨부할 기준 이미지: `img/보스 스킬 이펙트 픽셀 시트.png`

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy game visual effect sheet, strict pixel grid where every game pixel is a solid square block,
crisp hard edges, no anti-aliasing, no soft glow, no blur, no gradients, no outline,
solid flat magenta background #FF00FF, evenly spaced cells, no text, no watermark,
limited palette, bright white core with colored edges, first frame the biggest and brightest
warrior skill effect sheet, 4 rows, image size 1536x1024,
row 1: shield charge speed streak, 3 cells, 48x24 game pixels, a white shield silhouette with long horizontal speed lines trailing left, fading to steel blue,
row 2: shield bash half-circle shockwave opening to the right, 4 cells, 48x48 game pixels,
row 3: ground slam shockwave seen from a 3/4 top-down view, 6 cells, 128x64 game pixels, white flash then radial cracks glowing orange, a dust ring expanding outward, the cracks fading last,
row 4: 4 cells of small flying rock debris 16x16, then 4 cells of a red flame aura rising from the feet 32x32 (edges only, hollow center), then 3 cells of red embers 12x12
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/전사 기술 이펙트 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py cls_warrior_fx` 로 자르고 `art/atlas_src/_contact/cls_warrior_fx.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
