# 16. 보스 이펙트 (`fx_boss_*`, `fx_telegraph_*`, `fx_summon_*`, `fx_enrage_*`, `fx_ground_crack_*`, `fx_dash_trail_*`)

상태: spec / 셀 32~64 / 30프레임 / 이펙트라 흰색 피격판 없음

## 1. 역할과 코드 사용처
- 보스전의 **경고, 예고, 분노** 표시입니다. 플레이어가 피할 수 있게 **패턴을 알려주는 것**이 가장 중요한 목적입니다.
- `boss.gd`: 해골왕 소환(7초마다 14마리를 반지름 90px 원형 배치), 도살자 돌진(예고 0.9초 → 돌진 0.7초, 속도 680), 마왕 방사탄(3.6초, 분노 시 2.8초와 조준탄 1.4초).
- 지금은 `g.toast("경고! ...")`와 화면 흔들림만 있습니다. 이 이펙트가 화면에서 보스의 **의도**를 보여줍니다.
- 이펙트는 몸 그림(05~07번)과 **같은 위치**에서 같은 시점에 재생됩니다.

## 2. 프레임 목록
| ID | 설명 | 크기 | 개수 |
|---|---|---|---|
| `fx_boss_warn_0..3` | 보스 등장 경고 해골 마크 | 64×64 | 4 |
| `fx_telegraph_dash_0..3` | 돌진 경로 예고선(3분할 늘림) | 64×32 | 4 |
| `fx_summon_portal_0..5` | 소환된 해골병사 아래 소환진 | 48×48 | 6 |
| `fx_summon_rune_0..3` | 해골왕 발밑 대형 룬 | 64×64 | 4 |
| `fx_enrage_aura_0..3` | 마왕 분노 오라 | 64×64 | 4 |
| `fx_ground_crack_0..4` | 바닥 균열(내려찍기/돌진 종료) | 64×64 | 5 |
| `fx_dash_trail_0..2` | 돌진 중 몸 뒤 잔상 | 64×32 | 3 |
| **합계** | | | **30** |

피벗은 셀 중앙입니다. 단, `fx_telegraph_dash`는 **왼쪽 중앙**(보스 위치에서 앞으로 뻗음), `fx_dash_trail`은 오른쪽 중앙(몸 뒤)입니다.

## 3. 모션 설계

### 3.1 등장 경고 `fx_boss_warn_0..3` (루프, 120ms, 약 2초간 반복)
화면 중앙 위쪽에 큼직하게 보이는 **해골 경고 마크**입니다. 글자 없음. 삼각형 경고 표지판 안에 해골.
- 프레임 0: 빨간 삼각형, 흰 해골, 외곽 흰색 가장자리 → **가장 밝음**
- 프레임 1: 삼각형이 어두운 빨강, 해골이 노란색
- 프레임 2: 가장 어두움(깜빡임의 아래)
- 프레임 3: 중간 밝기, 삼각형이 1px 커짐
삼각형 `#e03030`, 어두운 `#701414`, 해골 `#f8f0d0`, 가장자리 `#ffffff`.

### 3.2 돌진 예고선 `fx_telegraph_dash_0..3` (루프, 80ms, 예고 0.9초 동안)
**3분할 구조**(가로 64px): 왼쪽 16px(출발점), 가운데 32px(**가로로 늘려서 반복**), 오른쪽 16px(화살촉 끝). 코드가 가운데를 늘려 돌진 거리(약 476px)에 맞춥니다. 세로 32px 중 가운데 24px가 붉은 띠입니다.

| 프레임 | 모양 |
|---|---|
| 0 | 반투명이 아닌 **빨간 사선 줄무늬**(왼쪽 위에서 오른쪽 아래 `/`) 띠, 가장자리 밝은 선, 끝 화살촉 |
| 1 | 줄무늬가 오른쪽으로 8px 이동 |
| 2 | 줄무늬가 16px 이동 |
| 3 | 줄무늬가 24px 이동(가운데 32px의 반복 주기와 같음) |

**반복 주기는 가운데 32px 안에서 이어져야** 합니다. 줄무늬가 오른쪽으로 흘러 **화살표처럼 움직여** 돌진 방향을 알려줍니다. 색 `#e03030` 줄무늬, 어두운 `#701414` 줄무늬, 가장자리 `#ff8070`.
이 예고선은 **알파 0.45**로 코드가 칠해 바닥이 비치게 합니다(그림은 불투명).

### 3.3 소환진 `fx_summon_portal_0..5` (48×48, 총 약 420ms)
소환된 해골병사 **한 마리마다** 발밑에 나타납니다.

| 프레임 | 모양 | ms |
|---|---|---|
| 0 | 땅 위에 작은 보라색 원 + 룬 점 4개 | 60 |
| 1 | 원이 커지고 푸른 빛이 위로 올라옴 | 60 |
| 2 | 가장 큼, 빛 기둥, 룬이 밝음 | 80 |
| 3 | 빛 기둥이 가장 밝음(이 시점에 해골병사가 서 있음) | 80 hold |
| 4 | 기둥이 가늘어짐, 원이 흐려짐 | 70 |
| 5 | 룬 점만 남음 | 70 |
색: 보라 `#9060d0`, 푸른 `#40a0f0`, 흰색.

### 3.4 해골왕 대형 룬 `fx_summon_rune_0..3` (64×64, 소환 모션 동안 루프, 100ms)
해골왕 발밑에 깔리는 **큰 원형 마법진**입니다. 소환(`skill_1` 임팩트부터 약 0.5초). 원, 오각별, 룬 문자 모양.
프레임 0 원 + 별이 밝은 보라, 1 룬 문자가 바깥에서 안으로 한 칸씩 밝아짐, 2 안쪽 룬이 밝아짐, 3 전체가 가장 밝고 푸른 빛 점이 위로. 이 4프레임이 루프하면 **룬이 돌아가는 느낌**이 납니다.

### 3.5 마왕 분노 오라 `fx_enrage_aura_0..3` (64×64, 루프, 80ms)
마왕의 HP가 50% 이하일 때 **몸 뒤**에 겹치는 불꽃 오라입니다. 몸 그림보다 **크게**(셀 전체) 그려 몸 둘레에 불꽃이 둘러 보이게 합니다. 가운데는 **비어 있어야** 합니다(몸이 보이게).
프레임 0~3: 불꽃 혀가 시계방향으로 한 칸씩 이동하며 높이가 달라짐. 색 `#c02828`, `#f08a28`, 끝 `#f8e030`. 외곽선 없음.

### 3.6 바닥 균열 `fx_ground_crack_0..4` (64×64, 총 약 650ms)
해골왕 내려찍기(05번 `atk_3`), 도살자 돌진 종료(06번 `skill_4`)에서 땅이 갈라집니다. **위에서 내려다본 균열**입니다.

| 프레임 | 모양 | ms |
|---|---|---|
| 0 | 중심에서 흰색 섬광 + 짧은 균열선 6개 | 50 |
| 1 | 균열이 길어짐, 틈에서 주황빛 | 70 |
| 2 | 균열이 가장 길고 넓음, 돌 파편 8개가 위로 | 100 hold |
| 3 | 파편이 낙하, 균열의 빛이 약해짐 | 200 |
| 4 | 균열이 어두운 선만 남음(약 0.2초 후 사라짐) | 230 |
색: 균열 `#14101c`, 빛 `#f08a28`, 파편 `#6a6478`.

### 3.7 돌진 잔상 `fx_dash_trail_0..2` (64×32, 50ms)
돌진하는 보스 몸 뒤에 생기는 **속도선과 먼지**입니다. 몸 그림 위가 아니라 뒤에 그립니다. 프레임 0 길고 굵은 흰색-회색 선 5줄 + 먼지, 1 선이 짧아짐, 2 점과 먼지 조각.

## 4. 생성 프롬프트
`{FX_STYLE}`은 `08_wpn_slash.md` 4장입니다.

### 4.1 경고
```
{FX_STYLE}
boss warning sign, a red triangular warning sign with a white skull inside and a white edge, no text,
4 cells in a single row, 64x64 game pixels per cell, flashing: cell 1 brightest, cell 2 dark red with a yellow skull, cell 3 darkest, cell 4 medium brightness and one pixel larger
```

### 4.2 돌진 예고선
```
{FX_STYLE}
charge attack warning lane, a horizontal red striped band with an arrowhead at the right end, 4 cells in a single row, 64x32 game pixels per cell,
the left 16 pixels are the start cap, the middle 32 pixels repeat seamlessly horizontally, the right 16 pixels are the arrowhead,
diagonal red stripes sliding to the right by 8 pixels per cell, bright pink edge lines, no transparency
```

### 4.3 소환진
```
{FX_STYLE}
summoning circle effect on the ground, 6 cells in a single row, 48x48 game pixels per cell, purple #9060d0 and blue #40a0f0,
cell 1 a small purple circle with four rune dots, cell 2 the circle growing with blue light rising, cell 3 the biggest with a light pillar and bright runes,
cell 4 the brightest pillar, cell 5 the pillar thin and the circle fading, cell 6 only rune dots
```
```
{FX_STYLE}
large magic rune circle seen from above, a circle with a five-pointed star and rune symbols, 4 cells in a single row, 64x64 game pixels per cell,
purple with blue light, cell 1 circle and star bright, cell 2 runes lighting up from the outside inward, cell 3 inner runes bright, cell 4 everything brightest with blue light dots rising
```

### 4.4 분노 오라
```
{FX_STYLE}
rage fire aura ring, flames surrounding an EMPTY center so a character can be seen inside, 4 cells in a single row, 64x64 game pixels per cell,
red #c02828, orange #f08a28, yellow tips #f8e030, the flame tongues rotate clockwise by one step per cell and change height
```

### 4.5 바닥 균열
```
{FX_STYLE}
ground crack effect seen from above, 5 cells in a single row, 64x64 game pixels per cell, dark cracks with orange glow and grey rock debris,
cell 1 a white flash with six short crack lines, cell 2 longer cracks with orange light, cell 3 the longest widest cracks with eight rock pieces flying up,
cell 4 the pieces falling and the glow dimming, cell 5 only dark crack lines
```

### 4.6 돌진 잔상
```
{FX_STYLE}
charge speed lines and dust trail behind a heavy monster, pointing left from the right edge, 3 cells in a single row, 64x32 game pixels per cell,
cell 1 five long thick white-grey lines with dust, cell 2 shorter lines, cell 3 dots and dust fragments
```

## 5. 후처리
1. 01~15번과 같은 절차입니다.
2. **돌진 예고선 이음매 테스트**: 가운데 32px를 가로로 6번 이어 붙여 줄무늬가 끊기지 않는지 확인합니다. 4프레임을 차례로 재생해 줄무늬가 계속 오른쪽으로 흐르는지 봅니다.
3. **분노 오라의 가운데가 비어 있는지** 확인하고, 05~07번 보스 몸을 올려서 가리지 않는지 봅니다.
4. `art/atlas_src/fx_boss/{ID}.png`로 저장합니다.

## 6. 코드 연결 (23번에서 수정)
| 위치 | 바꿀 내용 |
|---|---|
| `boss.gd` `spawn()` | 등장 시 `fx_boss_warn`을 화면 중앙 위(UI 레이어) 2초간. `toast` 유지 |
| `boss.gd` 종류 0 | 소환 14마리 위치마다 `fx_summon_portal`, 보스 발밑에 `fx_summon_rune` |
| `boss.gd` 종류 1 `state 1` | 예고 동안 보스 위치에서 `dash_dir` 방향으로 `fx_telegraph_dash`(가운데를 `680*0.7` 길이로 늘림). 돌진 중 `fx_dash_trail`, 종료 시 `fx_ground_crack` |
| `boss.gd` 종류 2 | `enraged`일 때 몸 뒤에 `fx_enrage_aura`. 발사 직전 보스 주변에 소환진 대신 `fx_hit_ring`(12번) 한 번 |
| 렌더 순서 | 예고선 → 균열 → 몸 → 오라(몸 뒤) → 경고(UI) 순으로 깊이 정리 |

## 7. 확정 체크리스트
- [ ] 돌진 예고선의 가운데 구간이 어떤 길이로 늘려도 줄무늬가 끊기지 않는다
- [ ] 경고 마크가 깜빡이며 한눈에 위험하다고 읽힌다
- [ ] 분노 오라 가운데가 비어 있다
- [ ] 소환진 프레임 3에서 해골병사가 서 있는 모습과 어울린다
- [ ] 균열이 바닥 타일(22번)과 대비된다
- [ ] 반투명 픽셀이 없다 (알파는 코드가 처리)
