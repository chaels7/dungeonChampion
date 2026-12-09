# 41. mon_v3a

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/53_monsters_v3.md`](../../docs/atlas/53_monsters_v3.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/새 몬스터 시트 A.png`
- 첨부할 기준 이미지: `img/마젠타 배경 몬스터 픽셀 아트 시트.png (크기, 외곽선 기준)`
- 메모: 장소 1~3 새 몬스터 6종: 망령, 해골 방패병, 구더기 떼, 돼지 도살꾼, 독두꺼비, 독거미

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
row 1 Wraith: a translucent light blue ghost with a torn hood, long claws and a smoky tail instead of legs (move: floating sway; attack: claws forward; death: fades into wisps),
row 2 Bone Guard: a skeleton soldier with a rusty round shield, a short spear and a dented helmet (move: marching with the shield up; attack: spear thrust; death: bones fall apart, shield drops),
row 3 Maggot Swarm: a clump of three or four fat white maggots wriggling together (move: squirming; attack: rearing up; death: squashed into goo),
row 4 Pig Butcher: a fat pig-headed butcher with a bloody apron and a small cleaver (move: running waddle; attack: cleaver chop; death: falls on its back),
row 5 Poison Toad: a green toad with purple spots and an inflated throat sac (move: hopping; attack: spits a green poison glob; death: bursts into green slime),
row 6 Venom Spider: a black spider with green venom markings and red eyes (move: scuttling; attack: spits a web strand; death: legs curl up)
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/새 몬스터 시트 A.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py mon_v3a` 로 자르고 `art/atlas_src/_contact/mon_v3a.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
