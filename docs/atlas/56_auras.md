# 56. 주인공 오라와 버프 (`au_*`)

상태: spec / 공용 아틀라스 / 시트 1장, 셀 64×64, 10줄 × 6칸(루프)

## 1. 역할과 코드 사용처
- 기술이나 자원이 주인공을 강하게 만드는 동안 주인공 둘레에 그린다. 뒤쪽 층(땅·몸 뒤)과 앞쪽 층(위로 오르는 입자)을 같은 그림 하나로 쓴다.
- 분노·투기 가득, 광전사, 회복(체력이 찰 때), 보호막, 힘 상승(깃발·결의), 마나 방패, 바람 걸음·질풍, 리치 변신, 저주, 반사 방패.
- 그림이 오기 전에는 `fx_enrage_aura`, `fx_holy_aura`, `fx_heal`, `fx_spirit_shield`에 색을 입혀 쓴다.

## 2. 프레임 목록 (모두 6프레임 루프, 주인공 32px가 가운데 서 있다고 보고 그 둘레를 그린다)
| 줄 | ID | 그림 |
|---|---|---|
| 1 | `au_rage` | 발밑에서 솟아오르는 붉은·주황 불꽃 오라 |
| 2 | `au_berserk` | 진한 핏빛 오라와 튀는 붉은 번개 |
| 3 | `au_heal` | 초록 빛 고리와 위로 떠오르는 초록 십자 |
| 4 | `au_shield` | 몸을 감싸는 반투명 금빛 방울 보호막 |
| 5 | `au_power` | 금빛 기둥 빛과 위로 튀는 금빛 입자 |
| 6 | `au_mana` | 몸 둘레를 도는 파란 육각 마법 방패 |
| 7 | `au_wind` | 몸 둘레를 감는 연녹색 바람 띠 |
| 8 | `au_lich` | 어두운 초록 불꽃과 해골 연기 |
| 9 | `au_curse` | 보라 룬 고리와 검은 연기 |
| 10 | `au_reflect` | 몸 앞의 반짝이는 은빛 거울 방패 |

## 3. 생성 프롬프트
```
{STYLE}
character aura effect sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta background, 10 rows of 6 looping cells, 64x64 game pixels per cell, no labels, no text,
effects only: leave an empty space for a small 32 pixel character standing in the center of each cell, draw the aura around and behind that empty space, crisp 1 pixel dark outline,
row 1 rage: red and orange flames rising from the feet,
row 2 berserk: dark blood red aura with crackling red lightning,
row 3 heal: a green light ring on the ground with green crosses floating upward,
row 4 shield: a translucent golden bubble barrier around the body,
row 5 power up: a golden pillar of light with golden sparks rising,
row 6 mana shield: blue hexagon magic plates orbiting the body,
row 7 wind: light green wind ribbons spiraling around the body,
row 8 lich: dark green flames and skull-shaped smoke,
row 9 curse: a purple rune circle on the ground with black smoke,
row 10 reflect: a shining silver mirror shield floating in front of the body
```

## 4. 시트 파일과 추출
- 저장: `img/주인공 오라 시트.png`
- `tools/extract.py` 키 `auras`(받은 뒤 추가, 칸 고정이라 `ycuts` + `even=True` 권장). 공용 아틀라스.

## 5. 확정 체크리스트
- [ ] 가운데가 비어 있어 주인공을 가리지 않는다
- [ ] 6프레임이 끊김 없이 돈다
