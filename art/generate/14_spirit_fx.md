# 14. spirit_fx

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/33_spirits.md`](../../docs/atlas/33_spirits.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/정령 공격 이펙트 시트.png`
- 첨부할 기준 이미지: `img/정령 요정 스프라이트 시트.png (13번 결과)`

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy game visual effect sheet, strict pixel grid where every game pixel is a solid square block,
crisp hard edges, no anti-aliasing, no soft glow, no blur, no gradients, no outline,
solid flat magenta background #FF00FF, evenly spaced cells, no text, no watermark,
limited palette, bright white core with colored edges, first frame the biggest and brightest
spirit attack effect sheet, 5 rows, image size 1536x1024,
row 1: a small red fire bolt 4 cells 12x12, a small fire burst 5 cells 32x32,
row 2: healing water droplets falling and spreading as a ripple 5 cells 32x32, light blue,
row 3: a wind vortex spreading outward from the center with small feathers 5 cells 64x64, mint green,
row 4: three stone chunks orbiting with an earthy outline, loop 4 cells 48x48, then the stones shattering outward 4 cells 48x48, sand brown
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/정령 공격 이펙트 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py spirit_fx` 로 자르고 `art/atlas_src/_contact/spirit_fx.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
