# 59. 새 기술 아이콘 45개 + 진화 궁극기 아이콘 5개 (`skill_icon_<id>`, `ult_icon_<id>_evo`)

상태: spec / 공용 아틀라스 / 시트 1장, 48×48, 6줄

## 1. 역할과 코드 사용처
- 기술 버튼과 기술 카드에 쓴다. 지금 아이콘(37번, 기존 15개)과 같은 그림체.
- 진화한 기술은 같은 아이콘에 금색 테두리를 코드로 그린다. 궁극기 진화만 새 아이콘.

## 2. 순서 (ID는 `docs/plans/2026-12-09-skill-fx-sound-plan.md` 1장)
| 줄 | 아이콘 9개 |
|---|---|
| 1 전사 | hook, rift, parry, slam, bloodlust, combo, berserk, execute, banner |
| 2 마법사 | firewall, manashield, iceslide, chain, pillar, missile, blizzard, overload, gravity |
| 3 엘프 | windwalk, bombtrap, shadowroll, arrowrain, poisonarrow, bigarrow, wolfking, hawkeye, grove |
| 4 성전사 | holydash, lightchain, hammerthrow, judgment, reflect, purge, guardian, sanctum, martyr |
| 5 네크로맨서 | corpseboom, bonewall, corpsestep, bonevolley, drain, curse, scythe, lich, deadgate |
| 6 궁극기 진화(5개) | worldbreak, starfall, skyhunt, descent, deathlord |

## 3. 생성 프롬프트
```
{STYLE}
fifty square skill icons for a dark fantasy action game, image size 1536x1024, magenta background, 48x48 game pixels each, six rows with wide magenta gaps, symbol only with no frame, no badge and no circle behind it,
bold silhouettes readable at 40px, same outline thickness as the attached skill icons,
row 1 warrior in red and orange (9): a chain hook, a ground crack line, a shield with a counter slash, a fist slamming a crater, a blood drop with fangs, three slash marks, a red roaring face, a falling giant blade, a red war banner,
row 2 mage in blue, yellow, orange and purple (9): a wall of fire, a blue hexagon shield, a figure sliding on ice, a branching lightning chain, a fire pillar, three homing purple orbs, a snowflake vortex, an orb with three elements, a black hole sphere,
row 3 elf in green and gold (9): a boot with wind, a snapping trap with a spark, a rolling shadow silhouette, arrows raining down, a green dripping arrow, one giant arrow, a big wolf head, a hawk eye, a small tree spirit,
row 4 paladin in gold and white (9): a charging shield with light trail, golden chains, a flying hammer, a pillar of light, a mirror shield, a dome of light, angel wings, a golden ground glyph, a heart pierced by light,
row 5 necromancer in green and black (9): an exploding corpse, a bone wall, green smoke footsteps, a burst of bone spears, a red life beam between two hearts, a curse rune, a huge scythe, a lich crown with green fire, a ghostly gate,
row 6 evolved ultimates (5, with a golden glow): a lava world crack, a giant meteor with three elements, a sky of arrows with a wolf, a descending angel, a death lord crown over skulls
```

## 4. 시트 파일과 추출
- 저장: `img/새 기술 아이콘.png`
- `tools/extract.py` 키 `skill_icons2`(37번 `skill_icons`와 같은 방식, `ids`로 줄마다 이름).

## 5. 확정 체크리스트
- [ ] 50개가 표 순서대로 잘렸다
- [ ] 40px에서 기술끼리 구분된다
