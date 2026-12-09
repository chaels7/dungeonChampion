# 35. 직업·메뉴 UI (초상화, 직업 선택, 고유 게이지, 궁극기 버튼, 기술 아이콘)

상태: spec / 셀 12~96 / 약 45프레임
21번(`21_ui.md`)의 카드, 버튼, 바와 **같은 테두리 두께와 금속 재질**로 만든다. 21번 시트를 기준 이미지로 첨부한다.

## 1. 역할과 코드 사용처
| 요소 | 쓰는 곳 | 지금 상태 |
|---|---|---|
| 직업 초상화 5종 | 메인 화면 출정 패널, 직업 선택 화면(목록 + 상세) | 대기 첫 프레임(`hero_idle_0`)에 색을 입혀 씀 |
| 직업 목록 칸, 잠금 표시 | 직업 선택 화면 왼쪽 목록(직업이 5개라 카드 대신 목록으로 바꿈, 구현됨) | 없음 |
| 고유 게이지 | HUD 체력바 아래(분노, 원소, 집중, 신앙, 시체) | 없음(구현됨, 색 막대로 표시) |
| 궁극기 버튼 | HUD 오른쪽 아래 둥근 버튼 | `ui.gd`가 원형 상자로 그림 |
| 궁극기 아이콘 5종 | 궁극기 버튼 안 | 글자(이름) |
| 직업 무기 아이콘 | 레벨업 카드 | 다른 프레임에 색을 입혀 씀 |

## 2. 프레임 목록
### 2.1 초상화와 직업 선택
| ID | 셀 | 설명 |
|---|---|---|
| `portrait_warrior` | 64×64 | 전사 상반신, 오른쪽 3/4 방향, 검을 어깨에 |
| `portrait_mage` | 64×64 | 마법사, 지팡이 위에 원소 보석 3개 |
| `portrait_elf` | 64×64 | 엘프, 활을 들고 귀가 보임 |
| `portrait_paladin` | 64×64 | 성전사, 후광과 망치 |
| `portrait_necromancer` | 64×64 | 네크로맨서, 후드 속 초록 눈과 해골 지팡이 |
| `ui_row_0` / `ui_row_1` | 48×16 (9-slice, 여백 5px) | 직업 목록 한 칸: 보통 / 선택됨(금 테두리) |
| `ui_lock` | 16×16 | 잠금 자물쇠 |
| `ui_panel` | 32×32 (9-slice, 여백 8px) | 상세 설명 패널 배경(어두운 돌 + 금속 모서리) |

- 초상화는 게임 속 도트(24×24)를 **64×64로 다시 그린 상반신**이다. 24~27번과 01번의 색과 디자인을 그대로 따른다. 배경은 투명(패널이 깔린다).
- 다섯 장이 같은 구도(가슴 위, 오른쪽 3/4, 눈높이 같음)여야 목록에서 나란히 보기 좋다.

### 2.2 고유 게이지
| ID | 셀 | 설명 |
|---|---|---|
| `ui_gauge_frame` | 64×12 (9-slice, 여백 4px) | 게이지 테두리(21번 `ui_hp_frame`보다 얇게) |
| `ui_gauge_fill_rage` | 8×6 (가로 반복) | 분노: 빨강 → 주황 |
| `ui_gauge_fill_element` | 8×6 | 원소: 흰색(코드가 현재 원소 색을 입힘) |
| `ui_gauge_fill_focus` | 8×6 | 집중: 하늘색 |
| `ui_gauge_fill_faith` | 8×6 | 신앙: 금색 |
| `ui_gauge_fill_corpse` | 8×6 | 시체: 초록 |
| `ui_gauge_icon_rage/element/focus/faith/corpse` | 16×16 | 게이지 왼쪽 아이콘: 주먹+불꽃 / 원소 3색 삼각형 / 조준 고리 / 후광 / 해골 |

### 2.3 궁극기 버튼과 아이콘
| ID | 셀 | 설명 |
|---|---|---|
| `ui_ult_frame_0` | 64×64 | 둥근 버튼 테두리(어두운 돌 고리 + 금 테). 가운데는 투명(게이지 채움이 보임) |
| `ui_ult_frame_1` | 64×64 | 준비됨: 같은 테두리에 금빛 발광 점 6개 |
| `ui_ult_quake` | 48×48 | 대지 분쇄: 갈라진 땅을 치는 주먹 |
| `ui_ult_meteor` | 48×48 | 메테오: 떨어지는 불타는 운석 |
| `ui_ult_storm` | 48×48 | 화살 폭풍: 비처럼 쏟아지는 화살 |
| `ui_ult_divine` | 48×48 | 신의 심판: 하늘에서 내리꽂는 빛기둥과 날개 |
| `ui_ult_legion` | 48×48 | 사령의 군단: 땅에서 솟는 해골 손 여러 개 |

### 2.4 직업 무기 아이콘 (레벨업 카드, 32×32, 19번과 같은 규칙)
| 직업 | 아이콘 ID |
|---|---|
| 전사 | `icon_axe`, `icon_axe_evo`, `icon_shield` |
| 마법사 | `icon_orb`, `icon_orb_evo`, `icon_fireball`, `icon_fireball_evo`, `icon_frost` |
| 엘프 | `icon_trap`, `icon_trap_evo`, `icon_wolf` |
| 성전사 | `icon_hammer`, `icon_hammer_evo`, `icon_aura`, `icon_sanctuary` |
| 네크로맨서 | `icon_bonespear`, `icon_skeleton`, `icon_skeleton_evo`, `icon_corpse` |

진화 아이콘(`_evo`)은 19번처럼 금 테두리와 밝은 색으로 원본보다 화려하게 그린다.

## 3. 생성 프롬프트
```
{STYLE}
five character portrait busts for a class select screen, one row, image size 1536x1024, 64x64 game pixels each,
same composition for all five: chest up, facing right in 3/4 view, eyes at the same height, transparent background,
1 armored knight with a red plume and sword on the shoulder, 2 young mage in a tall pointed blue hat with three floating gems,
3 elf ranger with pointed ears and a longbow, 4 holy paladin in white-gold plate with a small halo and a war hammer,
5 human necromancer in a black-green hood with glowing green eyes and a skull staff (no purple)
```
```
{STYLE}
dark fantasy game UI kit matching the attached UI sheet, image size 1536x1024, magenta background,
row 1: a list row frame 48x16 normal and selected (gold border), a padlock icon 16x16, a stone panel 32x32 with metal corners,
row 2: a thin gauge frame 64x12, five gauge fill tiles 8x6 (red-orange, white, light blue, gold, green), five 16x16 gauge icons (fist with flame, three color triangle, aiming ring, halo, skull),
row 3: a round skill button frame 64x64 (dark stone ring, gold rim, hollow center) and the same frame glowing with six gold dots,
row 4: five 48x48 ultimate skill icons: fist smashing cracked ground, flaming meteor, arrows raining, beam of light with wings, skeletal hands rising from the ground
```
```
{STYLE}
class weapon icons 32x32, two rows, image size 1774x887, same style as the attached weapon icon sheet:
row 1: throwing axe, golden battle axe (evolved), tower shield with speed lines, elemental orb with three colors, elemental storm (evolved), player fireball, hellfire skull (evolved), frost ring snowflake,
row 2: bear trap, poison thorn field (evolved), spirit wolf head, silver war hammer, golden hammer (evolved), golden aura circle, sun sanctuary sigil, bone spear, friendly skeleton, skeleton lord (evolved), bone pile corpse
```

## 4. 시트 파일과 추출
- 저장: `img/직업 초상화.png`, `img/직업 UI 키트.png`, `img/직업 무기 아이콘.png`
```python
"portraits": dict(cells=True, file="직업 초상화", f=4, K=0.54, labels=False, pv="c", colors=64, rows=[
    R(ids=[f"portrait_{c}" for c in ("warrior", "mage", "elf", "paladin", "necromancer")], groups=[("x", 5)])]),
"ui_class": dict(file="직업 UI 키트", order=True, raw=True, labels=False, f=5, K=0.54, pv="c", colors=48, rows=[], min_area=30,
    ids=["ui_row_0", "ui_row_1", "ui_lock", "ui_panel", "ui_gauge_frame",
         "ui_gauge_fill_rage", "ui_gauge_fill_element", "ui_gauge_fill_focus", "ui_gauge_fill_faith", "ui_gauge_fill_corpse",
         "ui_gauge_icon_rage", "ui_gauge_icon_element", "ui_gauge_icon_focus", "ui_gauge_icon_faith", "ui_gauge_icon_corpse",
         "ui_ult_frame_0", "ui_ult_frame_1",
         "ui_ult_quake", "ui_ult_meteor", "ui_ult_storm", "ui_ult_divine", "ui_ult_legion"]),
"icons_class": dict(cells=True, file="직업 무기 아이콘", f=5, K=0.54, labels=False, pv="c", colors=64, rows=[
    R(ids=["icon_axe", "icon_axe_evo", "icon_shield", "icon_orb", "icon_orb_evo", "icon_fireball", "icon_fireball_evo", "icon_frost"],
      groups=[("x", 8)]),
    R(ids=["icon_trap", "icon_trap_evo", "icon_wolf", "icon_hammer", "icon_hammer_evo", "icon_aura", "icon_sanctuary",
           "icon_bonespear", "icon_skeleton", "icon_skeleton_evo", "icon_corpse"], groups=[("x", 11)])]),
```
- `ui_class`는 21번 UI 시트처럼 `order=True`(위에서 아래, 왼쪽에서 오른쪽 순서로 ID 배정)다. **시트 안 배치 순서를 위 `ids` 순서와 똑같이** 그려야 한다.

## 5. 코드 연결
- 레벨업 카드 아이콘: `data.gd` `WEAPONS`의 `icon`을 새 ID로 바꾸고 임시 `color`를 지운다. 진화 카드는 `{icon}_evo`가 있으면 그것을 쓴다(`main.gd` `_open_evolve`는 지금 `{icon}_evo_0`을 찾으므로 그때 함께 맞춘다).
- 초상화: 직업 선택 화면 개편 때 `portrait_{id}`를 우선 쓰고 없으면 대기 프레임을 쓴다.
- 궁극기 버튼: `ui.gd` `setup`의 원형 `StyleBoxFlat`을 `ui_ult_frame_0/1` 텍스처로 바꾸고, 글자 대신 `ui_ult_{궁극기}` 아이콘을 넣는다.
- 고유 게이지: 직업 고유 시스템 구현 때 연결.

## 6. 확정 체크리스트
- [ ] 초상화 5장의 구도와 눈높이가 같다
- [ ] 궁극기 버튼 가운데가 투명하다
- [ ] 게이지 채움 타일이 가로로 이어 붙여도 이음매가 없다
- [ ] 무기 아이콘이 19번 아이콘과 같은 외곽선, 같은 크기감
