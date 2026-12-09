# 04. relics

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/39_relics.md`](../../docs/atlas/39_relics.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/회전 유물 시트.png`
- 첨부할 기준 이미지: `img/픽셀 아트 회전 검과 불꽃 잔상 스프라이트 시트.png`
- 메모: 직업마다 다른 회전 유물 15종 + 줍기 상자

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
orbiting relic items for a dark fantasy survivor game, 6 rows, image size 1536x1024, magenta background,
4-frame loop animation per item, 24x24 game pixels per cell, small bold silhouettes readable at 24px,
blades and feathers point to the right, orbs have no direction,
row 1 warrior: a silver longsword glinting, a double-bladed battle axe with orange trail, a spiked flail head on a short swinging chain,
row 2 mage: a flickering fire orb, a light blue ice crystal shard sparkling, a sphere crackling with yellow lightning,
row 3 elf: a sharp green leaf blade with wind streaks, a thorny seed with tiny wriggling vines, a brown and white hawk feather with a glowing tip,
row 4 paladin: a small golden war hammer with white glow, a round shield with a cross emblem and gold rim, a golden orb with a glowing heart mark,
row 5 necromancer (green and black, no purple): a chattering skull with green eyes, a teal soul flame with a faint face, a curved bone blade,
row 6: a small gold-rimmed jewel chest floating with light leaking upward, 4 frames
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/회전 유물 시트.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py relics` 로 자르고 `art/atlas_src/_contact/relics.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
