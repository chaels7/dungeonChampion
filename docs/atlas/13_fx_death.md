# 13. 처치와 등장 이펙트 (`fx_death_*`, `fx_spawn_*`)

상태: spec / 셀 24~96 / 54프레임 / 이펙트라 흰색 피격판 없음

## 1. 역할과 코드 사용처
- 몬스터를 처치하는 순간은 이 게임에서 **가장 반복되는 보상**입니다. 몬스터 종류에 따라 다르게 터져야 질리지 않습니다.
- `fx.gd` `death_burst()`는 지금 파편 7개(큰 처치는 22개)와 연기 한 조각만 만듭니다. `main.gd` `_on_death`가 호출합니다.
- 이 md는 종류별 **터지는 이펙트 5종**, 엘리트 폭발, 보스 폭발, 등장(스폰) 이펙트를 더합니다.
- 02~04번 사망 프레임(몸)과 **동시에 재생**됩니다. 이 이펙트가 몸 위에 얹힙니다.

## 2. 종류별 매핑
| 이펙트 | 대상 몬스터 |
|---|---|
| `fx_death_bone` | skeleton, skeleton_archer |
| `fx_death_flesh` | goblin, wolf, fishman, ghoul |
| `fx_death_soul` | zombie, necromancer |
| `fx_death_smoke` | bat |
| `fx_death_fire` | imp, succubus |
| `fx_death_elite` | 모든 엘리트 (종류 이펙트와 함께 얹음) |
| `fx_death_boss` | 보스 3종 |

## 3. 프레임 목록
피벗은 셀 중앙(몬스터 몸 중심)입니다.

| ID | 설명 | 크기 | 개수 |
|---|---|---|---|
| `fx_death_bone_0..5` | 뼈 조각 폭발 | 32×32 | 6 |
| `fx_death_flesh_0..5` | 살점과 피 폭발 | 32×32 | 6 |
| `fx_death_soul_0..5` | 영혼이 위로 올라감 | 32×32 | 6 |
| `fx_death_smoke_0..5` | 검은 연기 터짐 | 32×32 | 6 |
| `fx_death_fire_0..5` | 불꽃 폭발 | 32×32 | 6 |
| `fx_death_elite_0..7` | 엘리트 금빛 폭발 | 48×48 | 8 |
| `fx_death_boss_0..9` | 보스 대폭발 | 96×96 | 10 |
| `fx_spawn_0..5` | 땅이 갈라지며 등장 | 24×24 | 6 |
| **합계** | | | **54** |

## 4. 모션 설계

### 4.1 공통 구성
일반 처치 이펙트는 모두 **6프레임, 약 300ms**입니다. 구성은 같습니다.
- 프레임 0: **가장 크고 밝은 순간**(흰색 섬광 + 종류의 색). 몬스터의 흰색 피격 프레임과 어울리도록 흰색을 씁니다.
- 프레임 1~2: 조각이 바깥으로 퍼짐.
- 프레임 3~4: 조각이 중력으로 떨어지며 작아짐.
- 프레임 5: 거의 사라짐.

| 프레임 | 시간(ms) |
|---|---|
| 0 | 40 |
| 1 | 50 |
| 2 | 50 |
| 3 | 60 |
| 4 | 60 |
| 5 | 60 |

### 4.2 종류별 차이
| 이펙트 | 프레임 0 | 프레임 1~2 | 프레임 3~5 | 색 |
|---|---|---|---|---|
| bone | 흰색 원형 섬광 + 뼈 조각 3개 | 뼈 조각 8개(막대, 둥근 조각)가 방사 | 조각이 회전하며 낙하, 두개골 한 점이 위로 | 뼈 `#e8e0c8`, `#a89c80` |
| flesh | 붉은 원형 섬광 | 살점 덩어리와 피 방울이 방사, 피 얼룩이 중앙에 | 핏방울이 아래로 흐름 | 피 `#c02828`, 살 `#8a4a3a`, 몬스터 대표색 점 |
| soul | 흰색 섬광 + 중앙에 작은 영혼 모양 | 영혼이 위로 올라가며 꼬리가 늘어남 | 영혼이 희미해지며 위에서 소멸 | 청백 `#a8d8ff`, 연청 `#6a98d0` |
| smoke | 검은 연기 구름이 한 번에 터짐 | 구름이 커지고 가장자리가 흩어짐 | 연기가 위로 올라가며 옅어짐 | 어두운 보라 `#3a2a4a`, 회색 `#6a6478` |
| fire | 주황색 큰 섬광 + 노란 코어 | 불꽃이 8방향으로 퍼짐 | 불씨가 위로 떠오름 | `#f08a28`, `#f8e030`, `#c02828` |

### 4.3 엘리트 폭발 `fx_death_elite_0..7` (48×48, 약 480ms)
일반 이펙트 **위에** 얹어서 엘리트가 확실히 다르게 보이게 합니다.

| 프레임 | 구성 | ms |
|---|---|---|
| 0 | 금색 코어 섬광(흰색 중심) + 원형 충격 링 | 50 |
| 1 | 링이 커지고 금색 조각 8개가 방사 | 50 |
| 2 | 금색 별 모양 8방향 + 링 | 60 |
| 3 | 별이 분리, 금색 동전 모양 조각이 낙하 시작 | 60 |
| 4 | 금빛 불씨가 위로 떠오름 | 70 |
| 5 | 불씨 감소 | 70 |
| 6 | 불씨 몇 개 | 60 |
| 7 | 거의 없음 | 60 |

### 4.4 보스 대폭발 `fx_death_boss_0..9` (96×96, 약 1100ms)
보스는 몸 사망 8프레임(05~07번) 동안 **화면 전체를 흔드는** 연출을 합니다. 이 폭발은 몸 사망 프레임 5~7 시점에 시작합니다. 보스마다 색을 코드 틴트로 바꿀 수 있게 **흰색, 노란색, 주황색 중심**으로 그립니다.

| 프레임 | 구성 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | **화면을 채우는 흰색 섬광**(셀 전체의 70%), 중심에 금색 코어 | 섬광 | 60 hold |
| 1 | 섬광이 원형 충격파 링 + 금색 별 12방향으로 변함 | 팽창 | 60 |
| 2 | 링이 셀 끝까지 확장, 안쪽에 주황 불꽃 구름 | 확산 | 80 |
| 3 | 불꽃 구름이 가장 큼, 사이사이 검은 연기 | 최대 | 100 hold |
| 4 | 구름 가장자리가 갈라지며 불씨 40개가 튐 | 분리 | 100 |
| 5 | 연기가 위로 올라가고 불씨가 낙하 | 소멸 시작 | 120 |
| 6 | 연기가 옅어지고 불씨 감소 | 소멸 | 120 |
| 7 | 연기 조각 몇 개 | 소멸 | 120 |
| 8 | 불씨 점들 | 소멸 | 120 |
| 9 | 거의 없음 | 소멸 | 120 |

### 4.5 등장 `fx_spawn_0..5` (24×24, 약 360ms)
몬스터가 **땅에서 나타나는** 순간입니다. 화면 바깥에서 나타나는 몬스터가 대부분이라 **보스 소환(해골왕)과 엘리트 등장에만** 씁니다.
프레임 0 땅 위에 보라색 균열선 3줄, 1 균열이 넓어지며 빛이 새어 나옴, 2 균열 중심에서 먼지와 빛 기둥, 3 먼지가 퍼짐(가장 큼), 4 빛이 사라지고 먼지가 옅어짐, 5 점. 각 60ms.

## 5. 생성 프롬프트
`{FX_STYLE}`은 `08_wpn_slash.md` 4장입니다. 일반 5종은 같은 템플릿입니다.

### 5.1 일반 5종 템플릿
```
{FX_STYLE}
enemy death burst effect, 6 cells in a single row, 32x32 game pixels per cell,
cell 1 the biggest brightest moment: a white round flash {FRAME1},
cells 2 and 3 {FRAME23}, cells 4 to 6 {FRAME456}, palette {PALETTE}
```

| 종류 | FRAME1 | FRAME23 | FRAME456 | PALETTE |
|---|---|---|---|---|
| bone | `with three bone fragments` | `eight bone pieces (rods and chunks) flying outward in a radial pattern` | `the pieces rotating and falling with one small skull shape rising` | `bone white #e8e0c8 and #a89c80` |
| flesh | `with a red tint` | `chunks of flesh and blood droplets flying outward with a blood stain in the middle` | `the droplets falling down` | `blood red #c02828, flesh #8a4a3a` |
| soul | `with a tiny ghost shape in the center` | `the ghost rising upward with a lengthening tail` | `the ghost fading out higher up` | `pale blue #a8d8ff and #6a98d0` |
| smoke | `with a dark smoke cloud bursting` | `the cloud growing with the edges dispersing` | `the smoke rising and thinning` | `dark purple #3a2a4a and grey #6a6478` |
| fire | `with a large orange flash and a yellow core` | `flames spreading in eight directions` | `embers floating upward` | `orange #f08a28, yellow #f8e030, red #c02828` |

### 5.2 엘리트 폭발 (8셀)
```
{FX_STYLE}
elite enemy death explosion effect, 8 cells in a single row, 48x48 game pixels per cell,
cell 1 a gold core flash with a white center and a round shock ring, cell 2 the ring expanding with eight gold fragments flying out,
cell 3 an eight-pointed gold star with the ring, cell 4 the star separating while coin-shaped gold pieces start to fall,
cell 5 golden embers rising, cell 6 fewer embers, cell 7 a few embers, cell 8 almost nothing
```

### 5.3 보스 대폭발 (10셀, 5셀씩 2줄 요청)
```
{FX_STYLE}
boss death mega explosion effect part 1 of 2, 5 cells in a single row, 96x96 game pixels per cell,
cell 1 a screen-filling white flash covering 70 percent of the cell with a gold core, cell 2 a round shockwave ring and a twelve-pointed gold star,
cell 3 the ring reaching the edge of the cell with an orange fire cloud inside, cell 4 the largest fire cloud with black smoke between,
cell 5 the cloud edges splitting and forty embers flying out
```
```
{FX_STYLE}
boss death mega explosion effect part 2 of 2, 5 cells in a single row, 96x96 game pixels per cell,
cell 1 smoke rising while embers fall, cell 2 thinner smoke and fewer embers, cell 3 a few smoke wisps,
cell 4 ember dots only, cell 5 almost nothing
```

### 5.4 등장 (6셀)
```
{FX_STYLE}
ground crack spawn effect, 6 cells in a single row, 24x24 game pixels per cell, purple #9060d0,
cell 1 three purple crack lines on the ground, cell 2 the cracks widening with light leaking out, cell 3 dust and a pillar of light from the center,
cell 4 the dust spreading widest, cell 5 the light gone and the dust fading, cell 6 a few dots
```

## 6. 후처리
1. 01~12번과 같은 절차입니다.
2. 보스 폭발은 한 장이 96×96으로 크기 때문에 **프레임 4, 5의 불씨 점은 2px 이하**로 둡니다. 큰 점이 많으면 가독성이 떨어집니다.
3. 종류별 이펙트의 **섬광 프레임 0이 모두 같은 크기**(약 22px)인지 확인합니다.
4. `art/atlas_src/fx_death/{ID}.png`로 저장합니다.

## 7. 코드 연결 (23번에서 수정)
| 위치 | 지금 | 바꿀 내용 |
|---|---|---|
| `fx.gd` `death_burst()` | 파편 + 연기 | 파편은 유지(7개로 줄여도 됨). 종류 이펙트를 이펙트 큐에 추가 |
| 종류 선택 | 없음 | `data.gd`에 몬스터별 `death_fx` 배열(위 2장 매핑) |
| 엘리트 | `big` 인자만 | 종류 이펙트 + `fx_death_elite`, 흔들림 0.3 |
| 보스 | `big` 인자만 | 몸 `die_5` 시점에 `fx_death_boss`, 흔들림 1.0, 히트스톱 0.1 |
| 등장 | 없음 | `boss.gd` 종류 0의 소환 시 소환된 위치마다 `fx_spawn`(14개 위치는 3개마다 하나로 줄임) |
| 이펙트 큐 | 12번과 같은 큐 | 큐 한도 초과 시 `fx_death_*`를 우선 유지(타격 이펙트를 먼저 버림) |

## 8. 확정 체크리스트
- [ ] 5종 일반 이펙트가 한눈에 다르게 읽힌다 (뼈, 살, 영혼, 연기, 불꽃)
- [ ] 모든 이펙트에서 프레임 0이 가장 크고 밝다
- [ ] 엘리트 폭발이 일반 이펙트와 확실히 구분된다 (금색 + 링)
- [ ] 보스 폭발 프레임 3이 가장 크다
- [ ] 한꺼번에 20개가 터져도 화면이 지저분하지 않다 (밝기, 크기)
- [ ] 반투명 픽셀이 없다
