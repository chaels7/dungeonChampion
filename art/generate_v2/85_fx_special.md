# 85. fx_special

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/64_skill_fx_extra.md`](../../docs/atlas/64_skill_fx_extra.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/특수기 이펙트.png`
- 첨부할 기준 이미지: `img/성전사 신성 이펙트 시트.png`
- 메모: 직업 특수기 발동 이펙트 4종(마법사·엘프·성전사·네크로맨서, 전사는 83번 분노 폭발)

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
class special move burst effects for a dark fantasy action game, 4 rows, image size 1536x1024, magenta background, each 6 cells 96x96, centered,
row 1: an elemental storm: fire, ice shards and lightning spiraling together and exploding,
row 2: a volley: a bundle of glowing arrows of light fanning out forward from a bowstring flash, pale green,
row 3: a holy burst: a golden radiant cross of light rising up with a round wave of light spreading out,
row 4: a corpse legion: a green magic circle on the ground with skeletal hands rising out of it
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/특수기 이펙트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py fx_special` 로 자르고 `art/atlas_src/_contact/fx_special.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
