# 11. cls_elf

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/30_class_elf.md`](../../docs/atlas/30_class_elf.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/엘프 기술 스프라이트 시트.png`
- 첨부할 기준 이미지: `img/마젠타 배경 몬스터 픽셀 아트 시트.png (적 늑대와 구분 확인용)`

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
elf skill sprite sheet, 4 rows, image size 1536x1024,
row 1: a flat steel bear trap with open teeth lying on the ground, 3/4 top-down view, 2 cells 24x24 (second cell teeth tips glow green), then a pulsing patch of poison green thorns 3 cells 32x20,
row 2: a friendly ghostly spirit wolf, pale mint green and white with light blue eyes, running cycle 4 cells 24x16, then a lunging bite 3 cells,
row 3: three variations of a glowing arrow falling straight down, 8x24 each,
row 4 (no outline, effect style): a bear trap snapping shut with green thorn shards 4 cells 32x32, arrow hitting the ground with dirt 4 cells 24x16
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/엘프 기술 스프라이트 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py cls_elf` 로 자르고 `art/atlas_src/_contact/cls_elf.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
