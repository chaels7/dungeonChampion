# 12. cls_elf_focus

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/30_class_elf.md`](../../docs/atlas/30_class_elf.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/엘프 집중 이펙트 시트.png`
- 첨부할 기준 이미지: `img/마젠타 배경의 화살 스프라이트 시트.png`

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy game visual effect sheet, strict pixel grid where every game pixel is a solid square block,
crisp hard edges, no anti-aliasing, no soft glow, no blur, no gradients, no outline,
solid flat magenta background #FF00FF, evenly spaced cells, no text, no watermark,
limited palette, bright white core with colored edges, first frame the biggest and brightest
hunter focus effect sheet, 3 rows, image size 1536x1024, light blue and white palette,
row 1: a narrowing aiming ring under the feet with a small sparkle above, looping 4 cells 24x24,
row 2: a piercing light arrow with a long trail 3 cells 32x8, then a long tearing piercing flash in the arrow direction 5 cells 48x32,
row 3: short wind lines behind running feet 3 cells 24x12
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/엘프 집중 이펙트 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py cls_elf_focus` 로 자르고 `art/atlas_src/_contact/cls_elf_focus.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
