# 03. portraits

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/35_ui_classes.md`](../../docs/atlas/35_ui_classes.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/직업 초상화.png`
- 첨부할 기준 이미지: `img/픽셀 기사 애니메이션 스프라이트 시트.png`, `img/픽셀 마법사 애니메이션 스프라이트 시트.png (01번 결과)`, `img/픽셀 엘프 애니메이션 스프라이트 시트.png (02번 결과)`
- 메모: 성전사, 네크로맨서는 26·27 정의서의 디자인 고정 사항을 따른다

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
five character portrait busts for a class select screen, one row, image size 1536x1024, 64x64 game pixels each,
same composition for all five: chest up, facing right in 3/4 view, eyes at the same height, transparent background,
1 armored knight with a red plume and sword on the shoulder, 2 young mage in a tall pointed blue hat with three floating gems,
3 elf ranger with pointed ears and a longbow, 4 holy paladin in white-gold plate with a small halo and a war hammer,
5 human necromancer in a black-green hood with glowing green eyes and a skull staff (no purple)
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/직업 초상화.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py portraits` 로 자르고 `art/atlas_src/_contact/portraits.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
