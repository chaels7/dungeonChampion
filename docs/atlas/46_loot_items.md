# 46. 줍는 소모 아이템과 행운 아이콘 (`item_*`, `icon_luck`)

상태: spec / 셀 24×24 / 마나 물약 4프레임 + 결정 4프레임 + 아이콘 4개 + 회복 물약 4프레임 = 16프레임

## 1. 역할과 코드 사용처
- `item_heal_potion`: 회복 물약. 모든 직업이 줍는다. 최대 체력 25% 회복(`Data.POTION_HEAL`). 일반 처치 0.2%(체력 절반 아래면 2배), 정예 30%, 보스 2개. 4프레임 루프(붉은 물약이 출렁이고 하트 모양 거품이 오른다). 없으면 붉은 하트(`pick_heart`) 임시 그림.
- `item_mana_potion`: 마나 물약(기술 물약). 마나 직업은 마나, 다른 직업은 그 직업 자원을 채운다. 마나 직업(마법사, 엘프)만 줍는다. 처치·정예·보스가 떨어뜨리고 주우면 마나 +45(`loot.gd`). 4프레임 루프(물약이 출렁이고 거품이 오른다).
- `item_ult_crystal`: 궁극의 결정. 주우면 궁극기 사용 +1회. 정예 3%, 보스 1개. 4프레임 루프(금빛-주황 결정이 맥동하며 빛난다).
- `icon_luck`: 레벨업 카드 "행운의 클로버" 아이콘(네잎클로버, 초록+금빛 반짝임). 없으면 임시로 `icon_gold`를 쓴다.
- `icon_ult_scroll`, `icon_mana_potion`, `icon_luck_charm`: 상점 소모품과 보상 표시용 아이콘(궁극 두루마리: 주황 봉인이 붙은 두루마리 / 마나 물약: 파란 물약병 / 행운의 부적: 클로버가 새겨진 금 부적).
- 정식 그림이 아틀라스에 있으면 `skills.gd` `SPRITES`의 `loot_potion`, `loot_crystal`이 자동으로 쓴다. 지금은 하트·경험치 보석에 색을 입힌 임시 그림.

## 2. 프레임 목록 (3줄)
| 줄 | ID | 그림 |
|---|---|---|
| 1 | `item_mana_potion_0..3` | 둥근 파란 물약병, 코르크 마개, 안의 물약이 출렁이고 거품이 오름 |
| 2 | `item_ult_crystal_0..3` | 금빛-주황 다이아몬드 결정, 안쪽 빛이 맥동, 작은 반짝임 |
| 3 | `icon_luck`, `icon_ult_scroll`, `icon_mana_potion`, `icon_luck_charm` | 정지 아이콘 4개 |
| 4 | `item_heal_potion_0..3` | 둥근 붉은 물약병, 코르크 마개, 안의 물약이 출렁이고 작은 하트 거품이 오름 |

## 3. 생성 프롬프트
```
{STYLE}
consumable pickup items for a dark fantasy survivor game, 4 rows, image size 1536x1024, magenta background,
24x24 game pixels per cell, small bold silhouettes readable at 24px, strong dark outline,
row 1: a round blue mana potion bottle with a cork, liquid sloshing and bubbles rising, 4-frame loop,
row 2: a golden orange diamond crystal with a pulsing inner glow and small sparkles, 4-frame loop,
row 3: four static icons: a green four-leaf clover with a gold sparkle, a rolled parchment scroll with an orange wax seal, a blue potion bottle, a gold charm amulet engraved with a clover,
row 4: a round red healing potion bottle with a cork, liquid sloshing and small heart-shaped bubbles rising, 4-frame loop
```

## 4. 시트 파일과 추출
- 저장: `img/소모 아이템 시트.png`
- `tools/extract.py` 시트 키 `loot_items`:
```python
"loot_items": dict(cells=True, file="소모 아이템", f=4, K=0.54, labels=False, pv="c", colors=48, rows=[
    R(("item_mana_potion", 4)),
    R(("item_ult_crystal", 4)),
    R(("icon_luck", 1), ("icon_ult_scroll", 1), ("icon_mana_potion", 1), ("icon_luck_charm", 1)),
    R(("item_heal_potion", 4))]),
```
- 공용 아틀라스에 넣는다.

## 5. 확정 체크리스트
- 물약과 결정이 바닥 위에서 24px로도 구분된다(파랑 vs 금주황).
- 네잎클로버 아이콘이 카드 크기에서 선명하다.
