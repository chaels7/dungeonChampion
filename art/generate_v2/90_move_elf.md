# 90. move_elf

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/65_hero_skill_poses.md`](../../docs/atlas/65_hero_skill_poses.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `img/엘프 기술 동작.png`
- 첨부할 기준 이미지: `img/기준 엘프 대기.png`, `img/픽셀 엘프 애니메이션 스프라이트 시트.png`
- 메모: 엘프 기술 고유 동작 6개 × 4칸. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결)

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon crawler style, game sprite sheet,
strict pixel grid where every game pixel is a solid square block, crisp hard edges,
no anti-aliasing, no gradients, no blur, no dithering noise, no soft shadows,
1 pixel dark outline color #14101c around every sprite, flat 3-tone shading,
light coming from the top-left, limited palette of at most 24 colors,
side view facing right, each sprite centered in its own square cell with equal margins,
solid flat magenta background #FF00FF, evenly spaced grid, no text, no labels, no watermark
skill motion sprite sheet for the attached hero (ELF RANGER), HERO LOOK (must match the attached idle sprite exactly, do not redesign): small chibi elf girl with long pointed ears, blonde hair in a high ponytail, a green hood down on the shoulders, a green tunic and green cloak, brown belt and boots, a quiver on the back, a curved wooden longbow, match the exact art style, scale, outline thickness and chibi proportions of the attached reference sheet, same cell size, magenta background, 6 rows of 4 cells, no labels, no text, facing right, each row reads as wind-up, action, peak, recover,
row 1 back flip: crouches, then flips backward in the air, lands lightly in a crouch,
row 2 wind stance: spins on one foot with green wind wrapping around the body, cloak swirling,
row 3 plant: kneels on one knee and presses a palm to the ground, green leaves and sparks rising,
row 4 aimed shot: kneels on one knee and draws the bow to full, holds, then releases with a strong recoil,
row 5 sky volley: leans back and draws the bow pointing high into the sky, releases upward,
row 6 call: two fingers in the mouth whistling, the other arm raised, a faint wolf-shaped green glow behind
```

## 받은 뒤
1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.
2. `img/엘프 기술 동작.png` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)
3. `python3 tools/extract.py move_elf` 로 자르고 `art/atlas_src/_contact/move_elf.png` 미리보기를 확인한다.
   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.
4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.
5. 정의서의 확정 체크리스트를 채운다.
