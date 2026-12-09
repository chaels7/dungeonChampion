# 37. 직업 기술 아이콘 (Q, E, R 버튼)

상태: 완료(아틀라스 반영) / 셀 48×48 / 15프레임
HUD 오른쪽 아래, 궁극기 버튼 왼쪽 위에 부채꼴로 놓이는 기술 버튼 3개 안에 들어간다. 35번 궁극기 아이콘(`ui_ult_*`)과 같은 굵기와 색감으로 그린다.

## 1. 역할과 코드 사용처
| 요소 | 쓰는 곳 | 지금 상태 |
|---|---|---|
| 기술 아이콘 15종 (직업마다 3개) | `ui.gd` `_build_skills()`가 버튼 안에 그림 | 직업 무기 아이콘(`Data.ACTIVES`의 `tmp`)에 기술 색을 입혀 씀 |

- 정식 아이콘 `skill_icon_<기술 ID>`가 공용 아틀라스에 들어오면 코드 수정 없이 바뀐다(흰색 그대로 그림).
- 버튼(둥근 어두운 판, 색 테두리, 쿨타임 고리)은 코드가 그린다. **아이콘에는 테두리나 둥근 판을 넣지 않는다.** 상징만 크게.
- 40px로 줄여도 읽혀야 한다. 쿨타임 중에는 코드가 어둡게(45%) 만든다.

## 2. 프레임 목록 (48×48, 한 줄에 직업 하나)
| 줄 | 직업 | ID | 그림 |
|---|---|---|---|
| 1 | 전사 | `skill_icon_leap` | 도끼를 들고 위에서 내리찍는 기사 실루엣 + 갈라진 땅 |
| 1 | 전사 | `skill_icon_whirl` | 원을 그리며 도는 도끼 3자루, 주황 잔상 |
| 1 | 전사 | `skill_icon_warcry` | 포효하는 투구 얼굴 + 빨간 충격파 고리 |
| 2 | 마법사 | `skill_icon_blink` | 번개 불꽃으로 흩어지는 사람 실루엣과 반대쪽에 나타나는 실루엣 |
| 2 | 마법사 | `skill_icon_ball` | 지지직거리는 노란 번개 구체 |
| 2 | 마법사 | `skill_icon_prison` | 얼음 덩어리 속에 갇힌 작은 괴물 |
| 3 | 엘프 | `skill_icon_vault` | 뒤로 뛰며 부채꼴로 화살을 쏘는 궁수 |
| 3 | 엘프 | `skill_icon_snipe` | 조준 고리를 꿰뚫는 빛나는 화살 하나 |
| 3 | 엘프 | `skill_icon_vines` | 땅에서 솟아 휘감는 가시 덩굴 |
| 4 | 성전사 | `skill_icon_nova` | 사방으로 퍼지는 금빛 + 가운데 하트 |
| 4 | 성전사 | `skill_icon_taunt` | 들어 올린 방패, 안쪽으로 모이는 화살표 |
| 4 | 성전사 | `skill_icon_release` | 후광에서 터지는 금빛 파동 |
| 5 | 네크로맨서 | `skill_icon_harvest` | 해골에서 빠져나와 날아가는 초록 영혼 |
| 5 | 네크로맨서 | `skill_icon_plague` | 해골 무늬가 있는 초록-노랑 독구름 |
| 5 | 네크로맨서 | `skill_icon_golem` | 거대한 뼈 골렘 주먹 |

색: 전사 빨강-주황, 마법사 하늘색-노랑, 엘프 초록, 성전사 금, 네크로맨서 초록-검정(보라 쓰지 않음).

## 3. 생성 프롬프트
```
{STYLE}
fifteen square skill icons for a dark fantasy action game, image size 1024x1536, magenta background,
48x48 game pixels each, five rows of three icons with wide magenta gaps, symbol only with no frame, no badge and no circle behind it,
bold silhouettes readable at 40px, same outline thickness as the attached ultimate icons,
row 1 warrior in red and orange: a knight leaping down with an axe onto cracked ground, three axes spinning in a circle, a roaring helmeted face with a red shockwave ring,
row 2 mage in light blue and yellow: a figure dissolving into lightning sparks and reappearing, a crackling ball of yellow lightning, a small monster frozen inside an ice block,
row 3 elf in green: an archer jumping backwards shooting a fan of arrows, one glowing arrow piercing an aiming ring, thorny green vines rising from the ground,
row 4 paladin in gold: a burst of holy golden light with a heart in the center, a raised shield with arrows pointing inward, a golden wave exploding from a halo,
row 5 necromancer in green and black (no purple): green souls flying out of skulls, a toxic green-yellow cloud with a skull pattern, a huge bone golem fist
```

## 4. 받은 뒤
1. `img/직업 기술 아이콘.png`로 저장한다.
2. `python3 tools/extract.py skill_icons` → `art/atlas_src/_contact/skill_icons.png`에서 순서(줄마다 전사, 마법사, 엘프, 성전사, 네크로맨서)를 눈으로 확인한다.
3. `python3 tools/pack_atlas.py` → `cd godot && godot --headless --import`. 공용 아틀라스에 들어간다(직업 아틀라스 아님).

## 5. 확정 체크리스트
- [x] 15개가 모두 따로 잘렸고 순서가 표와 같다
- [x] 40px 버튼 안에서 무엇인지 알아볼 수 있다
- [x] 아이콘 뒤에 둥근 판이나 테두리가 없다
