# 84. fx_extra_vine

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/64_skill_fx_extra.md`](../../docs/atlas/64_skill_fx_extra.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/추가 덩굴 뼈창.png`
- 첨부할 기준 이미지: `img/네크로맨서 해골 스프라이트 시트.png`
- 메모: 엘프 덩굴 기술, 네크로맨서 뼈 일제 발사 창

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
pixel art, 16-bit dark fantasy game visual effect sheet, strict pixel grid where every game pixel is a solid square block,
crisp hard edges, no anti-aliasing, no soft glow, no blur, no gradients, no outline,
solid flat magenta background #FF00FF, evenly spaced cells, no text, no watermark,
limited palette, bright white core with colored edges, first frame the biggest and brightest
elf and necromancer skill effect sheet, 2 rows, image size 1536x1024, magenta background,
row 1: thorny green vines bursting out of the ground seen from 3/4 top-down, twisting up, wrapping and squeezing, then withering, 6 cells 96x64, bottom-centered,
row 2: a flying bone spear pointing right with a small green soul flame at the tip, 2 cells 32x12
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/추가 덩굴 뼈창.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py fx_extra_vine` 로 자르고 `art/atlas_src/_contact/fx_extra_vine.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
