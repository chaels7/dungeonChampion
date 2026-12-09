# 09. cls_mage_fx

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/29_class_mage.md`](../../docs/atlas/29_class_mage.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/마법사 착탄 반응 시트.png`
- 첨부할 기준 이미지: `img/마젠타 픽셀 폭발 이펙트 스프라이트 시트.png`

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy game visual effect sheet, strict pixel grid where every game pixel is a solid square block,
crisp hard edges, no anti-aliasing, no soft glow, no blur, no gradients, no outline,
solid flat magenta background #FF00FF, evenly spaced cells, no text, no watermark,
limited palette, bright white core with colored edges, first frame the biggest and brightest
mage impact effect sheet, 5 rows, image size 1536x1024,
row 1: three small impact bursts, 4 cells each, 32x32: orange fire burst, cyan ice shard burst, yellow electric discharge,
row 2: a low burning ground fire patch loop, 4 cells, 32x16, plus an expanding ice ring with frost shards, 5 cells, 64x64,
row 3: elemental reaction explosions, 64x64: steam explosion 6 cells (white mushroom of steam with orange core), overload 6 cells (orange and yellow electric blast),
row 4: superconduct 5 cells 48x48 (blue electric ring collapsing inward), then three tiny status icons 12x12, 4 cells each: flame, snowflake, lightning bolt
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/마법사 착탄 반응 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py cls_mage_fx` 로 자르고 `art/atlas_src/_contact/cls_mage_fx.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
