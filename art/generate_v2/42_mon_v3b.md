# 42. mon_v3b

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/53_monsters_v3.md`](../../docs/atlas/53_monsters_v3.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/새 몬스터 시트 B.png`
- 첨부할 기준 이미지: `img/새 몬스터 시트 A.png (41번 결과, 같은 크기)`
- 메모: 장소 4~6 새 몬스터 6종: 얼음 정령, 설인, 불도마뱀, 마그마 슬라임, 지옥견, 악마 마법사

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
monster sprite sheet for a dark fantasy survivor game, magenta #FF00FF background, 6 rows and 9 columns, 48x48 game pixels per cell, no labels, no grid lines, no text,
each row is one monster facing right: 4 move cells, then 2 attack cells, then 3 death cells, same size and same feet height within a row, crisp 1 pixel black outline, flat shading, no blur,
row 1 Ice Wisp: a floating pale blue ice crystal core with orbiting snow shards (move: bobbing and spinning; attack: crystal flashes and fires a shard; death: shatters into ice dust),
row 2 Yeti: a big white-furred yeti with a blue face and huge fists (move: lumbering; attack: leaps and smashes both fists; death: topples into the snow),
row 3 Salamander: an orange lizard with a flaming mane along its back (move: crawling quickly; attack: opens the mouth and spits a fireball; death: the flames go out, turns grey),
row 4 Magma Slime: an orange lava slime with a cracked black crust (move: bouncing; attack: swelling and glowing; death: bursts into a splash of lava),
row 5 Hellhound: a dark red hound with a burning mane and tail and yellow eyes (move: running; attack: lunging bite; death: collapses and burns to ash),
row 6 Demon Mage: a small horned demon in a black robe holding purple fire in its hands (move: hovering walk; attack: thrusts both hands forward with purple fire; death: dissolves into purple smoke)
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/새 몬스터 시트 B.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py mon_v3b` 로 자르고 `art/atlas_src/_contact/mon_v3b.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
