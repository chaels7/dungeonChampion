# 06. spirit_portraits

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/40_spirit_portraits.md`](../../docs/atlas/40_spirit_portraits.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/정령 초상화.png`
- 첨부할 기준 이미지: `img/정령 요정 스프라이트 시트.png`, `img/직업 초상화.png`
- 메모: 정령 만남 대화 창

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
four dialogue portraits of cute elemental spirit fairies, 1 row of 4, image size 1536x1024, magenta background,
96x96 game pixels per portrait, bust shot, the same round face with two big dot eyes as the attached spirit sheet, looking slightly to the left,
1 fire spirit with flame hair and a playful confident grin, orange and red,
2 water spirit with a droplet body and a tiny wave crown, a gentle smile, light blue,
3 wind spirit with a swirling tail and small feather wings, a mischievous laugh, mint green,
4 earth spirit with a round stone body, moss on top and two floating crystals, a calm wise look, sand brown
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/정령 초상화.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py spirit_portraits` 로 자르고 `art/atlas_src/_contact/spirit_portraits.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
