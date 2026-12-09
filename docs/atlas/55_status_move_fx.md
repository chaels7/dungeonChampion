# 55. 상태 이상, 이동, 관통 효과 (`st_*`, `mv_*`, `hx_*`)

상태: spec / 공용 아틀라스 / 시트 2장(A 상태 이상 32×32, B 이동·타격 48×48)

## 1. 역할과 코드 사용처
- 기술이 몬스터에게 거는 상태를 눈으로 보이게 한다. 몬스터 위에 겹쳐 그리고(MultiMesh 한 장), 기절이면 멈추고 좌우로 흔들리며, 얼음이면 하늘색으로 멈춘다(`docs/plans/2026-12-09-skill-fx-sound-plan.md` 2장).
- 주인공 이동(점멸, 질주, 돌진, 구르기)과 관통·밀쳐내기 타격도 이 시트를 쓴다.
- 그림이 오기 전에는 지금 효과(`fx_status_ice`, `fx_dash_trail`, `fx_hit_ring` 등)에 색을 입혀 쓴다.

## 2. 시트 A: 상태 이상 (셀 32×32, 10줄)
| 줄 | ID | 프레임 | 루프 | 그림 |
|---|---|---|---|---|
| 1 | `st_stun_0..5` | 6 | 예 | 머리 위를 도는 노란 별 세 개와 작은 새 |
| 2 | `st_freeze_0..3` | 4 | 아니오 | 얼음 덩어리가 아래에서 위로 덮어 가둠(마지막이 완전히 갇힌 모습) |
| 3 | `st_burn_0..3` | 4 | 예 | 몸에 붙은 작은 주황 불꽃들 |
| 4 | `st_poison_0..3` | 4 | 예 | 초록 거품이 올라와 터짐 |
| 5 | `st_bleed_0..3` | 4 | 예 | 붉은 핏방울이 떨어짐 |
| 6 | `st_slow_0..3` | 4 | 예 | 발목의 푸른 얼음 족쇄, 서리 입김 |
| 7 | `st_root_0..3` | 4 | 예 | 땅에서 감아 오르는 초록 덩굴 |
| 8 | `st_fear_0..3` | 4 | 예 | 머리 위 떨리는 보라 해골 표시 |
| 9 | `st_curse_0..3` | 4 | 예 | 발밑의 보라 룬 고리와 위로 오르는 검은 연기 |
| 10 | `st_break_0..3` | 4 | 아니오 | 금 간 방패 표시가 깨져 흩어짐(방어 깨짐) |

## 3. 시트 B: 이동·타격 (셀 48×48, 9줄)
| 줄 | ID | 프레임 | 루프 | 그림 |
|---|---|---|---|---|
| 1 | `mv_blink_out_0..4` | 5 | 아니오 | 사람 모양 빛이 안쪽으로 빨려 들며 사라짐, 흩어지는 빛 조각 |
| 2 | `mv_blink_in_0..4` | 5 | 아니오 | 빛 조각이 모여 터지며 나타남 |
| 3 | `mv_speed_0..3` | 4 | 예 | 뒤로 흐르는 흰 속도선과 바람 |
| 4 | `mv_dash_0..4` | 5 | 아니오 | 돌진 시작: 발밑 먼지 폭발과 뒤로 뻗는 충격 |
| 5 | `mv_roll_0..3` | 4 | 아니오 | 구르기 먼지 반원 |
| 6 | `hx_pierce_trail_0..3` | 4 | 예 | 가로로 꿰뚫는 가는 빛줄기(앞이 밝고 뒤로 갈수록 흐림) |
| 7 | `hx_pierce_exit_0..4` | 5 | 아니오 | 몸을 뚫고 나가는 쪽으로 튀는 파편과 빛 |
| 8 | `hx_knock_0..4` | 5 | 아니오 | 밀쳐내기: 둥근 충격 고리와 먼지 |
| 9 | `hx_rift_0..5` | 6 | 아니오 | 땅이 일직선으로 갈라지며 돌 조각이 튐(가로로 긴 그림) |

## 4. 생성 프롬프트
```
{STYLE}
status effect sprite sheet for a dark fantasy survivor game, image size 1536x1024, magenta background, 10 rows, 32x32 game pixels per cell, no labels, no text,
effects only (no characters), each effect centered in its cell, bright readable colors with a 1 pixel dark outline,
row 1 stun: three yellow stars and a tiny bird circling in a ring above a head position, 6 cells,
row 2 freeze: a pale blue ice block growing from the bottom up until it fully encases an empty space, 4 cells,
row 3 burn: small orange and yellow flames flickering, 4 cells,
row 4 poison: green bubbles rising and popping, 4 cells,
row 5 bleed: red blood drops falling, 4 cells,
row 6 slow: blue ice shackles with frost breath, 4 cells,
row 7 root: green thorny vines twisting upward from the ground, 4 cells,
row 8 fear: a trembling purple skull mark, 4 cells,
row 9 curse: a purple rune ring on the ground with black smoke rising, 4 cells,
row 10 armor break: a cracked shield icon shattering into pieces, 4 cells
```
```
{STYLE}
movement and impact effect sprite sheet for a dark fantasy survivor game, image size 1536x1536, magenta background, 9 rows, 48x48 game pixels per cell, no labels, no text,
effects only (no characters), crisp 1 pixel dark outline, bright cores,
row 1 blink out: a glowing human-shaped light sucked inward and vanishing into scattering sparks, 5 cells,
row 2 blink in: sparks gathering and bursting into a flash, 5 cells,
row 3 speed lines: white streaks and wind flowing backward to the left, 4 cells looping,
row 4 dash start: a burst of dust at the feet with a shock blast stretching backward, 5 cells,
row 5 roll: a half circle of dust, 4 cells,
row 6 pierce trail: a thin horizontal piercing beam of light, bright at the right tip fading to the left, 4 cells looping,
row 7 pierce exit: shards and light bursting out to the right as if something passed through a body, 5 cells,
row 8 knockback: a round shock ring with dust puffs, 5 cells,
row 9 ground rift: the ground splitting in a long horizontal line with rock chunks flying, 6 cells
```

## 5. 시트 파일과 추출
- 저장: `img/상태 이상 효과 시트.png`, `img/이동 타격 효과 시트.png`
- `tools/extract.py` 키 `status_fx`, `move_fx`(받은 뒤 추가). 공용 아틀라스, 월드 배율은 FX 기본(`FX_WS`).

## 6. 확정 체크리스트
- [ ] 줄 순서와 프레임 수가 표와 같다
- [ ] 몬스터(약 40px) 위에 겹쳤을 때 상태가 한눈에 구분된다
