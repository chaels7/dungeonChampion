# 02. boss_frost_lich

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/41_bosses_v2.md`](../../docs/atlas/41_bosses_v2.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/보스 서리 리치.png`
- 첨부할 기준 이미지: `img/보스 버처 픽셀 아트 스프라이트 시트.png (크기, 외곽선 기준)`
- 메모: 4스테이지 보스

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
Frost Lich boss sprite sheet for a dark fantasy survivor game, 6 rows, image size 1536x1536, magenta background, 64x64 game pixels per cell, facing right, imposing boss silhouette filling the cell,
a floating skeletal mage in a tattered light blue robe, an ice crown, a staff topped with a blue crystal, frost mist at the feet, glowing cyan eye lights,
row 1 idle 4 cells (robe flowing, crystal pulsing), row 2 walk 6 cells (gliding, mist trailing), row 3 attack 5 cells (swings the staff and releases a ring of ice shards, frame 3 is the release),
row 4 skill 5 cells (raises both arms and summons a blizzard, snowflakes swirl), row 5 hurt 1 cell, row 6 death 8 cells (the ice crown cracks, the body shatters into ice shards and falls as a pile of frost)
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/보스 서리 리치.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py boss_frost_lich` 로 자르고 `art/atlas_src/_contact/boss_frost_lich.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
