# 11. 연쇄 번개 `lightning` + 진화 뇌신의 심판 `lightning_evo`

상태: spec / 셀 가변(16~32) / 26프레임 / 이펙트라 흰색 피격판 없음

## 1. 역할과 코드 사용처
- 적 사이를 튀며 연쇄 감전. 쿨다운 1.5초(진화 1.0초). 연쇄 `2 + lvl`회(진화 6회), 진화는 **번개 3줄기가 각각 연쇄**.
- `weapons.gd` `_chain()`: 플레이어 머리 위(`y-20`)에서 시작해 적마다 **5마디**의 꺾인 선을 만들고(마디마다 ±13px 흔들림), `bolt_node`가 **선으로 그립니다**(굵기 3px, 진화 5px, 색 하늘색/`EVO_COLOR`).
- 이 md는 선을 **스프라이트로 바꿔** 번개에 코어, 가장자리, 불꽃 입자를 입힙니다. 마디마다 스프라이트를 늘려 이어 붙이는 방식입니다.

## 2. 프레임 목록
| ID | 설명 | 크기 | 개수 |
|---|---|---|---|
| `fx_bolt_seg_0..3` | 번개 마디(가로 방향, 늘려서 사용) | 24×8 | 4 |
| `fx_bolt_seg_evo_0..3` | 진화 마디(굵고 보라 가장자리) | 32×12 | 4 |
| `fx_bolt_node_0..3` | 적에 닿은 순간의 감전 폭발 | 32×32 | 4 |
| `fx_bolt_node_evo_0..3` | 진화 감전 폭발 | 32×32 | 4 |
| `fx_bolt_origin_0..3` | 주인공 머리 위 발사점 불꽃 | 16×16 | 4 |
| `fx_bolt_strike_0..5` | 진화 시 하늘에서 내려꽂는 번개 기둥 | 32×64 | 6 |
| **합계** | | | **26** |

## 3. 모션 설계

### 3.1 번개 마디 `fx_bolt_seg_0..3` (루프, 40ms, 번개 수명 동안 반복)
**가로 방향으로 늘려서 쓰므로** 가운데 12px 구간이 가로로 반복해도 이음매가 없어야 합니다. 양 끝 4px는 마디끼리 이어지는 접점입니다.

| 프레임 | 모양 |
|---|---|
| 0 | 흰색 코어 2px, 하늘색 가장자리 1px, 위로 한 번 꺾임 |
| 1 | 아래로 한 번 꺾임, 코어 두께 3px로 굵어짐 |
| 2 | 위로 두 번 꺾임, 코어가 가늘어짐(1px) |
| 3 | 꺾임 없이 거의 직선, 작은 불꽃 가지 1개 |

프레임이 빨리 바뀌어 **지직거림**을 만듭니다. 4프레임은 마디마다 시작 프레임을 어긋나게 재생합니다.
색: 코어 `#ffffff`, 가장자리 `#a8d8ff`, 바깥 `#40a0f0`.

### 3.2 진화 마디 `fx_bolt_seg_evo_0..3` (40ms)
굵은 흰색-노란색 코어(3~4px), 보라 바깥 빛(`#9060d0`)과 작은 불꽃 가지 2개. 프레임마다 가지 위치가 달라집니다.
색: 코어 `#ffffff`, 중간 `#f8e030`, 바깥 `#9060d0`.

### 3.3 감전 폭발 `fx_bolt_node_0..3` (50ms)
번개가 **적에게 닿은 곳**에 얹습니다. 연쇄마다 한 번씩입니다.

| 프레임 | 모양 |
|---|---|
| 0 | 흰색 큰 별(8방향) + 하늘색 원형 섬광. **가장 밝고 큼** |
| 1 | 별이 작아지고 가지 모양의 번개 4개가 튀어나감 |
| 2 | 가지가 짧아지고 파란 점들이 흩어짐 |
| 3 | 점 5개 |

### 3.4 진화 감전 폭발 `fx_bolt_node_evo_0..3` (60ms)
프레임 0 노란 코어 + 보라 원형 파동 + 흰색 별, 1 번개 가지 6개 + 보라 링, 2 링이 커지며 옅어짐, 3 불꽃 점들.

### 3.5 발사점 `fx_bolt_origin_0..3` (50ms)
번개가 시작되는 **주인공 머리 위** 작은 불꽃입니다. 프레임 0 흰색 점 + 십자 4방향, 1 하늘색 확대, 2 가지 번개 3개, 3 점 몇 개.

### 3.6 진화 낙뢰 `fx_bolt_strike_0..5` (32×64, 총 약 360ms)
진화 번개는 3줄기이고 각 줄기가 **하늘에서 내려와 첫 목표를 먼저 때리는** 연출입니다. 셀 세로(64px)가 번개의 높이입니다. 피벗은 셀 **하단 중앙**(번개가 땅에 닿는 점)입니다.

| 프레임 | 모양 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | 위에서 아래로 내려오는 가는 선(예고, 흰색) | 예고 | 40 |
| 1 | **굵은 기둥 전체**, 가장자리 보라, 땅에서 흰색 섬광 | 임팩트 | 50 |
| 2 | 기둥이 가장 굵고 노란색, 땅에서 불꽃이 퍼짐 | 홀드 | 70 hold |
| 3 | 기둥이 얇아지며 가지 번개가 옆으로 | 소멸 시작 | 60 |
| 4 | 기둥이 끊어진 파란 조각으로 | 잔상 | 70 |
| 5 | 땅에서 불꽃 점들만 | 소멸 | 70 |

## 4. 생성 프롬프트
`{FX_STYLE}`은 `08_wpn_slash.md` 4장입니다.

### 4.1 마디 (4셀)
```
{FX_STYLE}
a short horizontal jagged lightning bolt segment that can be stretched and tiled horizontally,
4 cells in a single row, 24x8 game pixels per cell, white core with light blue edge and blue outer layer,
the left and right 4 pixels are connection points at the same height, cell 1 one upward kink, cell 2 one downward kink with a thicker core,
cell 3 two upward kinks with a thinner core, cell 4 almost straight with one small spark branch
```

### 4.2 진화 마디 (4셀)
```
{FX_STYLE}
Evolved version of the attached lightning segment: thick bright white-yellow lightning with a violet outer glow and two tiny spark branches,
4 cells in a single row, 32x12 game pixels per cell, connection points at both ends at the same height, the branches change position in each cell
```

### 4.3 감전 폭발 (4셀)
```
{FX_STYLE}
electric shock burst effect, 4 cells in a single row, 32x32 game pixels per cell,
cell 1 a large white eight-pointed star with a light blue round flash, cell 2 the star smaller with four jagged lightning branches shooting out,
cell 3 shorter branches with scattered blue dots, cell 4 five dots
```

### 4.4 진화 감전 폭발 (4셀)
```
{FX_STYLE}
Evolved electric shock burst, 4 cells in a single row, 32x32 game pixels per cell,
cell 1 a yellow core with a violet round shockwave and a white star, cell 2 six lightning branches with a violet ring,
cell 3 the ring expanding and fading, cell 4 scattered spark dots
```

### 4.5 발사점 (4셀)
```
{FX_STYLE}
small electric spark effect at a point, 4 cells in a single row, 16x16 game pixels per cell,
cell 1 a white dot with a four-way cross, cell 2 expanding light blue, cell 3 three small lightning branches, cell 4 a few dots
```

### 4.6 낙뢰 (6셀)
```
{FX_STYLE}
a vertical lightning strike from the sky hitting the ground, 6 cells in a single row, 32x64 game pixels per cell, the ground contact point at the bottom center,
cell 1 a thin white line coming down (warning), cell 2 a thick full column with violet edges and a white flash on the ground,
cell 3 the thickest yellow column with sparks spreading on the ground, cell 4 the column thinning with side branches,
cell 5 the column broken into blue pieces, cell 6 only spark dots on the ground
```

## 5. 후처리
1. 01~08번과 같은 절차입니다.
2. **마디 이음매 테스트**: 마디 4프레임을 가로로 3번 이어 붙여 선이 끊기지 않는지 확인합니다. 끊기면 양 끝 4px를 복사해 맞춥니다.
3. 마디 양 끝의 세로 위치(번개 중심의 높이)는 모든 프레임에서 같아야 합니다.
4. 낙뢰는 위쪽이 셀 위 경계에 닿아 잘려 보여도 됩니다(하늘에서 오는 느낌).
5. `art/atlas_src/wpn_lightning/{ID}.png`로 저장합니다.

## 6. 코드 연결 (23번에서 수정)
| 위치 | 지금 | 바꿀 내용 |
|---|---|---|
| `bolt_node` | `pts`를 선으로 그림 | 두 점 사이에 `fx_bolt_seg`를 **회전해 늘려서** 그림(길이 = 점 간 거리, 높이는 고정). 마디마다 시작 프레임을 어긋나게 40ms 재생 |
| 수명 | `t`가 커지며 사라짐 | 마지막 120ms는 알파를 0으로 서서히(그림이 아닌 코드에서) |
| 적에 닿음 | 없음 | 각 목표 위치에 `fx_bolt_node`(진화는 `_evo`) |
| 발사 | 없음 | 플레이어 머리 위 `fx_bolt_origin`, 주인공은 `hero_shoot_*`(01번) 재생 |
| 진화 | 줄기 3개 | 각 줄기의 첫 목표 위치에 `fx_bolt_strike` 먼저 재생(50ms 후에 판정과 연쇄 시작) |
| 아이콘 | `icon: fx_spark` | 19번 `icon_lightning`으로 교체 |

## 7. 확정 체크리스트
- [ ] 마디 4프레임을 이어 붙였을 때 선이 끊기지 않는다
- [ ] 진화 번개가 보라 가장자리로 한눈에 구분된다
- [ ] 감전 폭발이 연쇄마다 눈에 띄지만 화면을 가리지 않는다
- [ ] 낙뢰 프레임 1이 가장 굵게 번쩍인다
- [ ] 하늘색(기본)과 보라(진화)가 다른 이펙트와 겹치지 않는다
- [ ] 반투명 픽셀이 없다
