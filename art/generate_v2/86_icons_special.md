# 86. icons_special

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/64_skill_fx_extra.md`](../../docs/atlas/64_skill_fx_extra.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/특수기 아이콘.png`
- 첨부할 기준 이미지: `img/직업 기술 아이콘.png`
- 메모: 특수기 버튼 아이콘 5 + 자물쇠 + 금화 주머니

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
seven game UI icons, 32x32 game pixels each, one row with wide magenta gaps, image size 1536x512, magenta background, symbol only with no frame and no background plate:
1 a burning red fist, 2 an orb with fire ice and lightning swirling around it, 3 a bundle of three glowing arrows,
4 a shining silver shield with a gold cross, 5 three small skulls with green eye fire, 6 a closed iron padlock, 7 a leather pouch overflowing with gold coins
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/특수기 아이콘.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py icons_special` 로 자르고 `art/atlas_src/_contact/icons_special.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
