# 12. 타격 이펙트 (`fx_hit_*`, `fx_blood_*`, `fx_dust_*`)

상태: spec / 셀 8~32 / 40프레임 / 이펙트라 흰색 피격판 없음

## 1. 역할과 코드 사용처
- 무기가 적을 맞출 때마다 보이는 **가장 자주 나오는 이펙트**입니다. 타격감의 절반이 여기서 결정됩니다.
- `fx.gd` `hit_burst()`: 평소 피 파편 `fx_dot` 2개 + `fx_spark` 1개(0.12초), 치명타는 파편 7개 + 큰 `fx_spark`(0.2초, 노란색). `death_burst()`: 파편 7~22개 + `fx_puff` 연기 1개. 파편은 중력 520, 속도 140~400.
- 이 파티클(`fx_dot`, `fx_puff`, `fx_spark`)은 **흰색 한 장을 코드가 색으로 칠하는** 방식이라 **그대로 유지**합니다. 이 md는 그 위에 **애니메이션 프레임 이펙트**를 더합니다.
- 성능 제한: 파편은 최대 1500개(`MAX_DEBRIS`). 이 md의 프레임 이펙트는 **이펙트 큐(최대 약 200개)** 로 따로 관리합니다(23번).

## 2. 프레임 목록
피벗은 셀 중앙입니다.

| ID | 설명 | 크기 | 개수 |
|---|---|---|---|
| `fx_hit_spark_0..3` | 일반 타격 불꽃(별 모양) | 16×16 | 4 |
| `fx_hit_crit_0..5` | 치명타 별 폭발 | 32×32 | 6 |
| `fx_hit_slashmark_0..4` | 적 몸에 새겨지는 칼자국 | 24×24 | 5 |
| `fx_hit_ring_0..4` | 충격파 링(다수 적중, 진화 무기) | 32×32 | 5 |
| `fx_blood_splat_0..5` | 피가 튀는 모양 | 16×16 | 6 |
| `fx_blood_drop_0..3` | 떨어지는 핏방울 | 8×8 | 4 |
| `fx_dust_0..5` | 먼지 연기 | 16×16 | 6 |
| `fx_dot`, `fx_puff`, `fx_spark`, `fx_shadow` | 기존 파티클과 그림자(유지) | 2/8/7/16×6 | 4 |
| **합계** | | | **40** |

### 기존 4종 (유지, 그림 변경 없음)
`fx_dot` 2×2 흰색 정사각, `fx_puff` 8×8 흰색 원, `fx_spark` 7×7 흰색 십자, `fx_shadow` 16×6 반투명 검은 타원(투명도 약 38%, **예외적으로 반투명 허용**). 현재 아틀라스의 그림을 그대로 옮깁니다. 이 4종은 AI로 만들지 않습니다.

## 3. 모션 설계

### 3.1 일반 타격 불꽃 `fx_hit_spark_0..3` (총 약 160ms)
| 프레임 | 모양 | ms |
|---|---|---|
| 0 | 흰색 4방향 별(가로세로 길이 12px) + 중심 노란 점. **가장 크고 밝음** | 40 |
| 1 | 별이 8px로 줄고 노란색, 사선 짧은 선 4개 추가 | 40 |
| 2 | 주황색 점 6개가 바깥으로 | 40 |
| 3 | 점 2~3개 | 40 |

### 3.2 치명타 별 폭발 `fx_hit_crit_0..5` (총 약 300ms)
일반 타격과 확실히 달라야 합니다. **금색과 주황**, 두꺼운 8방향 별입니다.

| 프레임 | 모양 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | 흰색 코어의 거대한 8방향 별(28px). 가장 밝음. 중심에 흰색 원 | 임팩트 | 40 |
| 1 | 금색 별 + 원형 충격 링, 별의 끝이 길게 뻗음 | 팽창 | 50 |
| 2 | 주황색 별, 링이 커지고 옅어짐 | 확산 | 50 |
| 3 | 별이 8개의 짧은 선으로 분리 | 분리 | 50 |
| 4 | 선이 점으로 | 소멸 | 50 |
| 5 | 점 몇 개 | 소멸 | 60 |

### 3.3 칼자국 `fx_hit_slashmark_0..4` (총 약 220ms)
**맞은 적 몸 위에** 사선으로 그어지는 흰색 상처입니다. 근접 무기(검격, 회전 검)의 타격을 더 날카롭게 보이게 합니다.
프레임 0 사선 흰색 선이 **왼쪽 위에서 오른쪽 아래로 그어지는 도중**(길이 60%), 1 선 전체(길이 100%, 가장 밝음), 2 선이 노란색으로, 3 선이 끊기며 작은 불꽃 2개, 4 점 몇 개. 각 40~50ms.

### 3.4 충격파 링 `fx_hit_ring_0..4` (총 약 250ms)
한 번에 **3마리 이상** 맞았을 때, 또는 진화 무기가 터질 때 한 번 얹습니다.
프레임 0 중심 흰색 점과 작은 링(8px), 1 링이 16px, 2 링이 24px로 얇아지며 주황 점 8개, 3 링이 30px로 옅어짐, 4 점. 각 50ms.
링은 **타원이 아니라 원**으로 그립니다. 원근 변형은 코드가 합니다.

### 3.5 피 튀김 `fx_blood_splat_0..5` (총 약 280ms)
`#c02828` 기본, 음영 `#801818`. **방향이 없는 별 모양 흩뿌림**이고 방향은 코드가 회전합니다.
프레임 0 가운데 작은 피 덩어리와 방사형 가지 5개, 1 가지가 길어짐, 2 가지 끝에 방울이 떨어져 나감, 3 방울이 흩어지고 몸이 작아짐, 4 점 몇 개, 5 거의 없음. 각 40~50ms.

### 3.6 핏방울 `fx_blood_drop_0..3` (총 약 160ms)
중력에 떨어지는 방울. 프레임 0 둥근 방울, 1 아래로 늘어남, 2 더 늘어나며 가늘어짐, 3 땅에 닿은 납작한 점. 각 40ms.

### 3.7 먼지 `fx_dust_0..5` (총 약 360ms)
**회색 연기** `#8a8498` / `#5a5468`. 프레임 0 작은 둥근 덩어리 3개, 1 커지며 뭉침, 2 가장 큼(14px), 3 가장자리가 흩어짐, 4 옅은 조각, 5 점. 각 60ms.
치명타 처치, 착지, 돌진 등에 씁니다.

## 4. 생성 프롬프트
`{FX_STYLE}`은 `08_wpn_slash.md` 4장입니다. 기존 4종(3.의 마지막 행)은 AI로 만들지 않습니다.

### 4.1 일반 타격 불꽃 (4셀)
```
{FX_STYLE}
hit spark effect, 4 cells in a single row, 16x16 game pixels per cell,
cell 1 a white four-pointed star with a yellow center dot, biggest and brightest, cell 2 smaller yellow star with four short diagonal lines,
cell 3 six orange dots flying outward, cell 4 two or three dots
```

### 4.2 치명타 (6셀)
```
{FX_STYLE}
critical hit explosion effect, 6 cells in a single row, 32x32 game pixels per cell,
cell 1 a huge white eight-pointed star with a bright white circle in the center,
cell 2 a gold star with a round shock ring and long spikes, cell 3 an orange star with the ring expanding and fading,
cell 4 the star breaking into eight short lines, cell 5 lines turned to dots, cell 6 a few dots
```

### 4.3 칼자국 (5셀)
```
{FX_STYLE}
claw slash mark effect, 5 cells in a single row, 24x24 game pixels per cell,
a diagonal slash from top-left to bottom-right, cell 1 the line 60 percent drawn in white, cell 2 the full line brightest white,
cell 3 the line turning yellow, cell 4 the line breaking with two small sparks, cell 5 a few dots
```

### 4.4 충격 링 (5셀)
```
{FX_STYLE}
shockwave ring effect, 5 cells in a single row, 32x32 game pixels per cell,
a perfectly circular ring seen from the front, cell 1 a white center dot with a small ring, cell 2 the ring larger,
cell 3 the ring larger and thinner with eight orange dots, cell 4 the ring faint at the edge of the cell, cell 5 a few dots
```

### 4.5 피 튀김 (6셀) / 핏방울 (4셀)
```
{FX_STYLE}
blood splatter effect, 6 cells in a single row, 16x16 game pixels per cell, red #c02828 with dark red shade #801818,
cell 1 a small blob with five radial branches, cell 2 longer branches, cell 3 droplets detaching from the branch ends,
cell 4 scattered droplets with a smaller blob, cell 5 a few dots, cell 6 almost nothing
```
```
{FX_STYLE}
falling blood droplet, 4 cells in a single row, 8x8 game pixels per cell, red #c02828,
cell 1 round drop, cell 2 stretched downward, cell 3 stretched thinner, cell 4 a flat dot on the ground
```

### 4.6 먼지 (6셀)
```
{FX_STYLE}
dust smoke puff effect, 6 cells in a single row, 16x16 game pixels per cell, grey #8a8498 and dark grey #5a5468,
cell 1 three small round puffs, cell 2 merging and growing, cell 3 the largest puff 14 pixels wide,
cell 4 the edges dispersing, cell 5 faint pieces, cell 6 a few dots
```

## 5. 후처리
1. 01~11번과 같은 절차입니다. 이 요소는 모두 **외곽선이 없습니다**.
2. 첫 프레임이 가장 크게 보이는지 확인합니다. 작으면 요청 문구에 `biggest and brightest`를 강조해 다시 요청합니다.
3. 불꽃과 먼지는 밝은 배경과 어두운 배경에서 모두 읽히는지 `#2a2630` 위와 `#ffffff` 위에서 확인합니다.
4. `art/atlas_src/fx_hit/{ID}.png`로 저장합니다.

## 6. 코드 연결 (23번에서 수정)
| 위치 | 지금 | 바꿀 내용 |
|---|---|---|
| `fx.gd` `hit_burst()` | `fx_spark` 파티클 1개 | 일반: `fx_hit_spark` 재생, 치명타: `fx_hit_crit`. 파편(`fx_dot`)은 유지 |
| `fx.gd` `death_burst()` | 파편과 `fx_puff` | 13번의 처치 이펙트로 확장. 먼지는 `fx_dust` |
| 이펙트 큐(새) | 없음 | `{id, pos, t, frames, tint}` 목록. 최대 200개. 가득 차면 새 이펙트 무시 |
| 근접 무기 | 없음 | 맞은 적에게 `fx_hit_slashmark`. **같은 적에게 0.2초 안에 중복 금지** |
| 다수 적중 | `hits >= 3` 시 히트스톱 | `hits >= 3`이면 `fx_hit_ring` 한 번 |
| 피 | `fx_dot` 파편만 | 적중마다 `fx_blood_splat` 30% 확률(많은 적중에서 과부하 방지) |

## 7. 확정 체크리스트
- [ ] 일반 불꽃과 치명타가 한눈에 구분된다 (색, 크기)
- [ ] 첫 프레임이 가장 크고 밝다
- [ ] 어두운 바닥과 밝은 배경에서 모두 읽힌다
- [ ] 충격 링이 정원이다
- [ ] 기존 4종(`fx_dot`, `fx_puff`, `fx_spark`, `fx_shadow`)이 이전과 같은 모양으로 옮겨졌다
- [ ] 반투명 픽셀이 없다 (`fx_shadow` 제외)
