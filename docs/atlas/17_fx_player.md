# 17. 플레이어 이펙트 (`fx_levelup_*`, `fx_evolve_*`, `fx_guard_*`, `fx_heal_*`, `fx_run_dust_*`)

상태: spec / 셀 8~64 / 35프레임 / 이펙트라 흰색 피격판 없음

## 1. 역할과 코드 사용처
- 레벨업, 무기 진화, 무적, 회복, 이동 때 **주인공 주변**에 나오는 이펙트입니다. 성장의 쾌감이 여기서 나옵니다.
- 지금 코드: 레벨업은 카드 선택 화면(`ui.gd`)으로 바로 넘어가고, 무적(`iframes`)은 주인공을 깜빡이게(알파 0.55) 할 뿐이며, 이동 이펙트는 없습니다.
- 레벨업과 진화는 **게임이 잠깐 멈추는 순간**이므로 가장 화려해야 합니다. 이동 먼지와 회복은 **자주 나오므로 작고 조용하게** 합니다.

## 2. 프레임 목록
| ID | 설명 | 크기 | 개수 |
|---|---|---|---|
| `fx_levelup_pillar_0..7` | 레벨업 빛기둥 | 48×64 | 8 |
| `fx_levelup_ring_0..4` | 레벨업 발밑 링 | 48×16 | 5 |
| `fx_evolve_0..7` | 무기 진화 폭발 | 64×64 | 8 |
| `fx_guard_0..3` | 무적(피격 직후) 보호막 | 24×24 | 4 |
| `fx_heal_0..5` | 회복 십자 반짝임 | 16×16 | 6 |
| `fx_run_dust_0..3` | 이동 먼지 | 8×8 | 4 |
| **합계** | | | **35** |

피벗: `fx_levelup_pillar`는 **셀 하단 중앙**(발밑), `fx_levelup_ring`은 셀 중앙, 나머지는 셀 중앙입니다.

## 3. 모션 설계

### 3.1 레벨업 빛기둥 `fx_levelup_pillar_0..7` (48×64, 총 약 700ms)
주인공 위로 솟는 **금빛 기둥**. 01번 `hero_levelup_0..3`(환호 동작) 위에서 재생합니다.

| 프레임 | 모양 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | 발밑에서 가는 흰색 선 하나가 위로 솟음(높이 20px) | 예고 | 50 |
| 1 | 기둥이 위로 쭉 뻗음(높이 48px), 폭 6px, 흰색 | 도약 | 50 |
| 2 | **기둥이 가장 굵고 높음**(폭 24px, 셀 위까지), 흰색 코어 + 금색 | 임팩트 | 100 hold |
| 3 | 기둥 가장자리에 빛 입자가 위로 떠오름 | 홀드 | 100 |
| 4 | 폭이 줄어듦(16px), 입자 더 많음 | 소멸 시작 | 100 |
| 5 | 폭 10px, 입자가 위로 올라가며 작아짐 | 소멸 | 100 |
| 6 | 선 하나 + 입자 몇 개 | 소멸 | 100 |
| 7 | 입자 점만 | 소멸 | 100 |
색: 코어 `#ffffff`, 중간 `#fff4a0`, 금 `#f8d040`, 가장자리 `#f08a28`. 외곽선 없음.

### 3.2 레벨업 링 `fx_levelup_ring_0..4` (48×16, 총 약 450ms)
발밑에서 **퍼져 나가는 타원 링**(원근 반영). 기둥 프레임 1과 같은 시점에 시작합니다.
프레임 0 작은 흰색 타원(폭 12px), 1 중간(폭 24px, 금색), 2 크게(폭 36px, 얇음), 3 셀 폭 가득(옅은 금색), 4 점선처럼 끊김. 각 80~100ms.

### 3.3 진화 폭발 `fx_evolve_0..7` (64×64, 총 약 800ms)
무기가 진화할 때(레벨 8 + 장비). **레벨업보다 크고 화려해야** 합니다. 방향성이 없는 중심 폭발이고, **룬 원형 마법진**이 포함됩니다.

| 프레임 | 모양 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | 화면 중앙에 흰색 점이 빛남 | 예고 | 60 |
| 1 | 금색 룬 원이 주위에 나타남(지름 40px) | 확장 | 80 |
| 2 | **흰색 섬광 폭발**(셀의 80%), 중심에 금색 코어 | 임팩트 | 80 hold |
| 3 | 금색 12방향 별 + 룬 원이 커짐 | 확산 | 100 |
| 4 | 주황색 불꽃 링이 셀 끝까지 | 확산 | 100 |
| 5 | 링이 옅어지고 금색 입자가 위로 | 소멸 시작 | 120 |
| 6 | 입자 감소, 룬 원이 희미함 | 소멸 | 120 |
| 7 | 룬 원의 점 몇 개 | 소멸 | 100 |
색: 흰색, 금 `#f8d040`, 주황 `#f08a28`, 진화 무기 색은 코드가 `modulate`로 약하게 섞음(무기별).

### 3.4 무적 보호막 `fx_guard_0..3` (24×24, 루프, 80ms)
**피격 후 약 0.6초** 주인공 주변에 있는 얇은 보호막입니다. 지금 코드의 깜빡임(알파 0.55) 위에 얹습니다. 눈에 너무 띄지 않게 그립니다.
프레임 0 흰색 원호 3개(120도씩), 1 시계방향으로 30도 회전, 2 60도, 3 90도(원호 사이 간격이 보임). 하늘색 `#a8d8ff`, 흰색 점이 원호 끝에.

### 3.5 회복 `fx_heal_0..5` (16×16, 총 약 480ms)
하트나 회복 효과를 먹었을 때 **초록 십자가 위로** 올라갑니다. 프레임 0 초록 십자 작음(4px), 1 십자가 위로 이동하며 커짐(8px), 2 가장 큼(10px) 흰색 코어, 3 십자 옆에 작은 십자 2개, 4 십자 점선, 5 점. 초록 `#58e868`, 흰색 중심. 각 80ms.

### 3.6 이동 먼지 `fx_run_dust_0..3` (8×8, 총 약 300ms)
주인공이 걸을 때 **발밑**에서 0.15초마다 한 번 얹는 작은 먼지입니다. 프레임 0 작은 점 3개, 1 구름 하나(6px), 2 구름이 옅어짐, 3 점 하나. 회색 `#8a8498`. 각 75ms.

## 4. 생성 프롬프트
`{FX_STYLE}`은 `08_wpn_slash.md` 4장입니다.

### 4.1 레벨업 기둥 (8셀, 4셀씩 2줄)
```
{FX_STYLE}
level up light pillar effect part 1 of 2, 4 cells in a single row, 48x64 game pixels per cell, golden light, the ground point at the bottom center of the cell,
cell 1 a thin white line rising 20 pixels, cell 2 the line shooting up to 48 pixels at 6 pixels wide,
cell 3 the thickest pillar 24 pixels wide reaching the top of the cell with a white core and golden edge, cell 4 the pillar with light particles rising along its edges
```
```
{FX_STYLE}
level up light pillar effect part 2 of 2, 4 cells in a single row, 48x64 game pixels per cell, golden light, the ground point at the bottom center of the cell,
cell 1 the pillar narrower at 16 pixels with more particles, cell 2 narrower at 10 pixels with particles rising and shrinking,
cell 3 one thin line with a few particles, cell 4 only particle dots
```

### 4.2 레벨업 링
```
{FX_STYLE}
expanding ground ring seen at an angle as a flat ellipse, 5 cells in a single row, 48x16 game pixels per cell, white to gold,
cell 1 a small white ellipse 12 pixels wide, cell 2 24 pixels wide in gold, cell 3 36 pixels wide and thin, cell 4 full width and faint, cell 5 a dotted ellipse
```

### 4.3 진화 폭발 (8셀, 4셀씩 2줄)
```
{FX_STYLE}
weapon evolution burst effect part 1 of 2, 4 cells in a single row, 64x64 game pixels per cell, centered,
cell 1 a small white glowing dot, cell 2 a golden rune circle about 40 pixels wide appearing around it,
cell 3 a huge white flash filling 80 percent of the cell with a golden core and the rune circle, cell 4 a golden twelve-pointed star with the rune circle growing
```
```
{FX_STYLE}
weapon evolution burst effect part 2 of 2, 4 cells in a single row, 64x64 game pixels per cell, centered,
cell 1 an orange fire ring reaching the edge of the cell, cell 2 the ring fading and golden particles rising,
cell 3 fewer particles and a faint rune circle, cell 4 a few rune dots
```

### 4.4 무적 보호막
```
{FX_STYLE}
protective barrier effect, 4 cells in a single row, 24x24 game pixels per cell, three thin white and pale blue #a8d8ff arc segments forming a broken circle,
the arcs rotate clockwise by 30 degrees each cell, small white dots at the arc ends
```

### 4.5 회복 / 이동 먼지
```
{FX_STYLE}
healing sparkle effect, 6 cells in a single row, 16x16 game pixels per cell, green #58e868 plus signs with white centers rising upward,
cell 1 a small plus, cell 2 bigger and higher, cell 3 the biggest with a white core, cell 4 plus a few small plus signs around, cell 5 dotted plus, cell 6 dots
```
```
{FX_STYLE}
small footstep dust puff, 4 cells in a single row, 8x8 game pixels per cell, grey #8a8498,
cell 1 three tiny dots, cell 2 a 6 pixel puff, cell 3 a fading puff, cell 4 one dot
```

## 5. 후처리
1. 01~16번과 같은 절차입니다.
2. 기둥은 **위쪽이 셀 위 경계에 닿아 잘려도** 됩니다.
3. 진화 폭발의 룬 원이 `16_fx_boss.md`의 룬 원과 너무 닮지 않게, 색을 **금색과 흰색 중심**으로(보라 사용 금지) 차별화합니다.
4. 이동 먼지는 16배 확대된 큰 이미지가 아니라 8px에 가까운 작은 이미지로 요청해도 되고, 직접 그려도 됩니다.
5. `art/atlas_src/fx_player/{ID}.png`로 저장합니다.

## 6. 코드 연결 (23번에서 수정)
| 위치 | 지금 | 바꿀 내용 |
|---|---|---|
| 레벨업 처리(`main.gd`) | 바로 카드 선택 | 카드 선택 UI 전에 **0.45초** 기둥 + 링 + `hero_levelup` 재생(게임은 멈추고 UI 대기). 연속 레벨업은 이펙트 생략 |
| 무기 진화 | 효과음/토스트 | `fx_evolve`를 주인공 위치에, 흔들림 0.5, 히트스톱 0.08 |
| 무적 | 깜빡임 | 깜빡임 유지 + `fx_guard`를 주인공에 겹침 |
| 회복 | 없음(`heal` 카드) | `fx_heal`을 주인공 머리 위 |
| 이동 | 없음 | `pmoving` 중 0.15초마다 발밑에 `fx_run_dust`(이펙트 큐 한도 안에서) |

## 7. 확정 체크리스트
- [ ] 레벨업 프레임 2가 가장 굵고 높다
- [ ] 진화 폭발이 레벨업보다 확실히 크고 화려하다
- [ ] 보호막이 주인공 몸을 가리지 않는다
- [ ] 이동 먼지가 눈에 거슬리지 않는다
- [ ] 진화 룬 원과 소환 룬 원이 색으로 구분된다
- [ ] 반투명 픽셀이 없다
