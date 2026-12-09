# 50. sx_mage

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/57_class_skill_fx.md`](../../docs/atlas/57_class_skill_fx.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/마법사 새 기술 효과.png`
- 첨부할 기준 이미지: `img/픽셀 효과 스프라이트 아틀라스.png (그림체 기준)`
- 메모: 마법사 새 기술 9개 + 궁극기 진화 효과

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
mage skill effect sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta background, 10 rows of 5 to 6 cells, 48x48 game pixels per cell, no labels, no text, effects only with no characters, fire orange, ice blue, lightning yellow and arcane purple,
row 1 a wall of fire flames (loop), row 2 a blue hexagon magic shield cracking and breaking, row 3 shards of an ice path,
row 4 a lightning bolt jumping between points, row 5 a pillar of fire erupting from the ground, row 6 a purple arcane missile orb with a tail,
row 7 a swirling blizzard vortex with snowflakes (loop), row 8 an orb with fire, ice and lightning orbiting it, row 9 a dark purple gravity sphere sucking in debris then exploding,
row 10 ultimate: a giant meteor falling and exploding into fire, ice and lightning
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/마법사 새 기술 효과.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py sx_mage` 로 자르고 `art/atlas_src/_contact/sx_mage.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
