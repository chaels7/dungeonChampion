# 91. move_paladin

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/65_hero_skill_poses.md`](../../docs/atlas/65_hero_skill_poses.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/성전사 기술 동작.png`
- 첨부할 기준 이미지: `img/기준 성전사 대기.png`, `img/픽셀 성전사 애니메이션 스프라이트 시트.png`
- 메모: 성전사 기술 고유 동작 6개 × 4칸. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결)

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
skill motion sprite sheet for the attached hero (PALADIN), HERO LOOK (must match the attached idle sprite exactly, do not redesign): small stocky chibi paladin in bulky white-gold full plate armor, a closed great helm with a narrow visor and small white wings on the sides, a floating golden halo above the head, a big grey stone warhammer, a small red square shield with a gold sun emblem, NO blue cape, NO large cross shield, match the exact art style, scale, outline thickness and chibi proportions of the attached reference sheet, same cell size, magenta background, 6 rows of 4 cells, no labels, no text, facing right, each row reads as wind-up, action, peak, recover,
row 1 hammer slam: raises the hammer high with both hands, then smashes it into the ground, golden shockwave at the feet,
row 2 hammer throw: winds the hammer back over the shoulder, then hurls it forward, arm extended,
row 3 taunt: bangs the hammer on the shield, shouting, chin up, challenging,
row 4 sky judgment: points the hammer straight up to the sky, golden light pouring down on the head,
row 5 holy barrier: shield raised high in front, braced, glowing golden barrier around the shield,
row 6 prayer: kneels with head bowed and hands on the hammer handle, then rises with a halo of light
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/성전사 기술 동작.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py move_paladin` 로 자르고 `art/atlas_src/_contact/move_paladin.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
