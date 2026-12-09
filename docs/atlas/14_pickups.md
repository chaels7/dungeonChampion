# 14. 획득물 (`pick_*`, `fx_pick_*`, `fx_xp_trail_*`)

상태: spec / 셀 8~24 / 30프레임 / 이펙트라 흰색 피격판 없음

## 1. 역할과 코드 사용처
- 경험치 보석(수천 개가 바닥에 쌓일 수 있음), 금화, 하트, 보물상자와 획득 순간 이펙트입니다.
- `main.gd` `_render_gems()`는 지금 `pick_xp` **흰색 보석 한 장**을 가치에 따라 **크기(2.2/2.8/3.4배)와 틴트**(파랑/초록/빨강)로 나눠 그립니다. 최대 1500개(`MAX_GEMS`).
- 금화, 하트, 상자는 **지금 코드에 없는 기능**입니다. 이 md에서 그림을 만들지만, 기능 추가는 별도로 결정합니다.
- 성능: 보석은 개수가 많으므로 **프레임을 3개로 제한하고 시작 프레임을 어긋나게** 합니다. 틴트 대신 **색이 이미 들어간 그림**을 씁니다. 틴트를 지우면 코드가 단순해집니다.

## 2. 프레임 목록
피벗은 셀 중앙입니다. 보석의 반짝임은 **크기가 변하지 않고** 하이라이트만 이동합니다(바닥에 놓인 물체이므로).

| ID | 설명 | 크기 | 개수 |
|---|---|---|---|
| `pick_xp_s_0..2` | 작은 보석(가치 1~4, 파랑) | 8×8 | 3 |
| `pick_xp_m_0..2` | 중간 보석(가치 5~19, 초록) | 10×10 | 3 |
| `pick_xp_l_0..2` | 큰 보석(가치 20 이상, 빨강) | 12×12 | 3 |
| `pick_gold_0..5` | 회전하는 금화 | 8×8 | 6 |
| `pick_heart_0..3` | 회복 하트(통통 뜀) | 10×10 | 4 |
| `pick_chest_0..3` | 보물상자(닫힘, 흔들림, 열림, 빛) | 24×24 | 4 |
| `fx_pick_flash_0..3` | 획득 순간 섬광 | 16×16 | 4 |
| `fx_xp_trail_0..2` | 자석에 끌려갈 때 꼬리 | 8×8 | 3 |
| **합계** | | | **30** |

## 3. 모션 설계

### 3.1 경험치 보석 (루프, 프레임당 120ms)
세 크기 모두 같은 구성입니다. 보석 모양은 고정이고 **하이라이트만 이동**합니다.

| 프레임 | 하이라이트 |
|---|---|
| 0 | 왼쪽 위 면에 흰색 점 2개 |
| 1 | 중앙 위로 이동, 작은 십자 반짝임 |
| 2 | 오른쪽 위로 이동, 점 1개 |

| 크기 | 본색 | 음영 | 설명 |
|---|---|---|---|
| `s` | 파랑 `#40a0f0` | `#2a60b0` | 작은 다이아 |
| `m` | 초록 `#58c860` | `#2a8040` | 중간 다이아, 윗면이 넓음 |
| `l` | 빨강 `#e03030` | `#901818` | 큰 보석, 윗면 가장자리에 금색 테두리, 외곽선 안쪽에 흰색 점 3개 |

보석 외곽선은 `#14101c` 1px. 대표색이 **어두운 바닥(`#2a2630`)에서 가장 먼저 눈에 띄어야** 합니다.

### 3.2 금화 `pick_gold_0..5` (루프, 80ms)
회전하는 금화입니다. 정면 → 옆면 → 정면.
프레임 0 정면(원형, 중앙에 `$` 대신 별 무늬), 1 약간 좁아짐(타원 70%), 2 옆면(세로선 2px), 3 반대 타원, 4 정면에 가까움, 5 정면, 반짝임 점 1개. 금색 `#f8d040`, 음영 `#c09020`, 하이라이트 `#fff4a0`.

### 3.3 하트 `pick_heart_0..3` (루프, 100ms)
**통통 뛰는** 하트입니다. 프레임 0 기본, 1 세로로 1px 늘어남(+위로), 2 최대로 늘어남(높이 +2px, 가로 -1px), 3 아래로 눌림(세로 -1px, 가로 +1px). 하트 `#e03050`, 음영 `#901830`, 하이라이트 흰색 점.

### 3.4 보물상자 `pick_chest_0..3` (24×24)
| 프레임 | 모양 | ms |
|---|---|---|
| 0 | 닫힌 나무 상자(철 띠 둘레, 금색 자물쇠) | 정지(대기) |
| 1 | 뚜껑이 1px 들썩이며 틈에서 금빛이 새어 나옴(상자를 열기 직전) | 100 |
| 2 | **뚜껑이 열림**: 금빛 광선이 위로, 상자 안에 반짝이는 보물 | 200 hold |
| 3 | 열린 상태, 금빛이 약해지고 반짝임 점 몇 개 | 대기(정지) |

상자 몸 `#6a4a2a`, 음영 `#4a3018`, 철 띠 `#6a7280`, 금 `#f8d040`.

### 3.5 획득 섬광 `fx_pick_flash_0..3` (50ms)
보석을 먹는 순간 주인공 위치에 한 번 깜빡입니다. 프레임 0 흰색 작은 십자(가장 밝음), 1 하늘색으로 확대, 2 점 4개가 위로, 3 사라짐. 보석 색에 따라 코드가 틴트합니다(**흰색 그림**).

### 3.6 경험치 꼬리 `fx_xp_trail_0..2` (60ms)
자석 범위 안으로 들어온 보석이 날아갈 때 **보석 뒤에 남는 짧은 꼬리**입니다. 프레임 0 길이 6px 흰색 선, 1 4px, 2 2px. 방향은 코드가 회전합니다. 보석당 하나씩이 아니라 **속도가 빠른 상위 100개에만** 붙입니다.

## 4. 생성 프롬프트
보석은 8~12px로 매우 작습니다. AI가 정확히 못 그리므로 **큰 이미지에서 3종을 한꺼번에** 요청하고, 후처리에서 **직접 다듬는 것을 전제**로 합니다.

### 4.1 경험치 보석 (3종 × 3셀)
```
{STYLE}
gem pickup animation sheet, 3 rows by 3 columns, each row is one gem type, each row has 3 animation cells,
the gem shape is identical in each row and only the white highlight moves: left top, center top with a small cross sparkle, right top,
row 1 small blue diamond gem 8x8 game pixels, row 2 medium green diamond gem 10x10 game pixels, row 3 large red gem 12x12 game pixels with a gold rim,
thick dark outline, bright readable colors on a dark floor
```

### 4.2 금화 (6셀)
```
{STYLE}
spinning gold coin animation, 6 cells in a single row, 8x8 game pixels per cell, gold #f8d040 with darker shade #c09020,
cell 1 front view, cell 2 narrowing, cell 3 edge-on thin vertical line, cell 4 narrowing from the other side, cell 5 nearly front, cell 6 front with one white sparkle
```

### 4.3 하트 (4셀)
```
{STYLE}
bouncing heart pickup animation, 4 cells in a single row, 10x10 game pixels per cell, red #e03050,
cell 1 normal, cell 2 slightly stretched upward, cell 3 most stretched and narrower, cell 4 squashed wide and short
```

### 4.4 보물상자 (4셀)
```
{STYLE}
treasure chest animation, 4 cells in a single row, 24x24 game pixels per cell, wooden chest with iron bands and a gold lock,
cell 1 closed, cell 2 the lid lifts one pixel with golden light leaking from the gap, cell 3 fully open with golden light rays rising and glittering treasure,
cell 4 open with dimmer light and a few glitter dots
```

### 4.5 획득 섬광과 꼬리
```
{FX_STYLE}
pickup flash effect, 4 cells in a single row, 16x16 game pixels per cell, white and light blue only,
cell 1 a small white cross, brightest, cell 2 light blue and bigger, cell 3 four dots rising, cell 4 gone
```
```
{FX_STYLE}
short motion trail, 3 cells in a single row, 8x8 game pixels per cell, white,
a horizontal line pointing left, cell 1 six pixels long, cell 2 four pixels long, cell 3 two pixels long
```

## 5. 후처리
1. 01~13번과 같은 절차입니다.
2. 보석은 목표 크기가 작아서 AI 결과를 줄인 뒤 **픽셀 단위로 직접 다듬습니다.** 외곽선이 끊기거나 하이라이트가 번지면 수정합니다.
3. 보석 3크기의 대표색이 `#2a2630` 바닥 위에서 구분되는지 확인합니다. 파랑이 가장 어두워 보이므로 필요하면 `#50b0ff`로 올립니다.
4. `art/atlas_src/pickups/{ID}.png`로 저장합니다.

## 6. 코드 연결 (23번에서 수정)
| 위치 | 지금 | 바꿀 내용 |
|---|---|---|
| `main.gd` `_render_gems()` | `pick_xp` 한 장 + 크기/틴트 | 가치로 `s/m/l` 선택, **틴트 삭제**, 프레임은 `(time*8 + i) % 3` |
| 자석 | 보석이 빨라져 날아감 | 상위 100개에 `fx_xp_trail` |
| 획득 | 소리만 | `fx_pick_flash`를 주인공 위치에 |
| 금화, 하트, 상자 | **코드 없음** | 그림만 먼저 준비. 기능은 별도 결정 |
| 별칭 | `pick_xp` | `pick_xp = pick_xp_s_0`로 남김 |

## 7. 확정 체크리스트
- [ ] 보석 3크기가 어두운 바닥에서 구분된다
- [ ] 보석 모양은 같고 하이라이트만 움직인다
- [ ] 금화 회전이 부드럽게 이어진다
- [ ] 상자 프레임 2(열림)가 가장 화려하다
- [ ] 보석 8px에서 외곽선이 끊기지 않았다
- [ ] 반투명 픽셀이 없다
