# 13. spirits

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/33_spirits.md`](../../docs/atlas/33_spirits.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/정령 요정 스프라이트 시트.png`
- 첨부할 기준 이미지: `img/픽셀 기사 애니메이션 스프라이트 시트.png (크기 비교용)`
- 메모: 넣으면 바로 게임에 보인다

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
four cute elemental spirit fairies sharing the same small round face with two big dot eyes, 4 rows, image size 1536x1024,
idle float animation 4 cells per row, 16x16 game pixels per cell, each spirit about 11 pixels tall:
row 1 fire spirit with flame hair and a body that fades into flames, orange and red,
row 2 water spirit with a droplet-shaped body and a tiny wave crown, light blue,
row 3 wind spirit with a swirling tail and small feather wings, mint green,
row 4 earth spirit with a round stone body, moss on top and two tiny floating crystals, sand brown
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/정령 요정 스프라이트 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py spirits` 로 자르고 `art/atlas_src/_contact/spirits.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
