# 55. pose_mage

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/58_hero_cast.md`](../../docs/atlas/58_hero_cast.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/마법사 기술 자세.png`
- 첨부할 기준 이미지: `img/기준 마법사 대기.png`, `img/픽셀 마법사 애니메이션 스프라이트 시트.png`
- 메모: 마법사 시전·돌진·힘 모으기·방어 자세. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결)

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
skill pose sprite sheet for the attached hero (MAGE), HERO LOOK (must match the attached idle sprite exactly, do not redesign): small chibi boy mage with short brown hair, a tall floppy deep blue pointed wizard hat with a gold band, a deep blue robe with gold trim and an orange sash, a curly brown wooden staff with a blue gem and small floating orange, blue and yellow orbs, NO hood, NO purple robe, match the exact art style, scale, outline thickness and chibi proportions of the attached reference sheet, same cell size, magenta background, 4 rows, no labels, no text, facing right,
row 1 cast 4 cells: raises the staff then points it forward with a blue-yellow magic flash,
row 2 dash 3 cells: leaning forward gliding, robe flowing back, sparkles at the feet,
row 3 power up 4 cells: floating slightly, arms spread, fire ice and lightning glowing around,
row 4 guard 2 cells: staff held horizontally in front with a blue barrier glint
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/마법사 기술 자세.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py pose_mage` 로 자르고 `art/atlas_src/_contact/pose_mage.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
