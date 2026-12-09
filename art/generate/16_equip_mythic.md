# 16. equip_mythic

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/34_equip_mythic.md`](../../docs/atlas/34_equip_mythic.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/신화 장비 아이콘.png`
- 첨부할 기준 이미지: `img/픽셀 아트 장비 아이콘 아틀라스 (1).png`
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
mythic tier RPG equipment icons, one row of 5 icons and a second row of the same 5 icons with sparkle highlights, image size 1536x1024,
32x32 game pixels per icon, front view, centered, more ornate than the attached legendary tier,
crimson and dark gold metal with rainbow gems:
a dragon horn helm with scales and a red forehead gem, a winged plate chest armor with a glowing core,
crimson clawed gauntlets with a cracked gem, boots with a pair of glowing ankle wings, a gold ring with a rainbow gem and tiny stars
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/신화 장비 아이콘.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py equip_mythic` 로 자르고 `art/atlas_src/_contact/equip_mythic.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
