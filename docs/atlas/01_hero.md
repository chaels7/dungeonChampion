# 01. 주인공 전사 (`hero_*`)

상태: spec / 셀 24×24 / 31프레임 / 흰색 피격판(`#w`) 자동 생성 (총 62칸)

## 1. 역할과 코드 사용처
- 화면 중앙에 항상 보이는 유일한 캐릭터입니다. 이 줄의 스타일이 이후 모든 요소의 기준이 됩니다.
- `main.gd` `_render()`가 `hero_warrior_0|1`(+`#w`)을 씁니다. 지금은 대기 1장, 걷기 2장, 피격은 흰색판만 있습니다.
- 이 md는 모션을 대기/걷기/베기/사격/피격/레벨업/사망으로 늘립니다. 새 프레임을 재생하는 코드는 23번에서 추가합니다.

### 셀을 16×16에서 24×24로 키우는 이유
검을 휘두르는 프레임에서 검과 스미어가 16px 셀을 넘습니다. **몸 크기(약 14px)는 그대로**이고 여백만 늘립니다. 게임 화면의 몸 크기는 변하지 않습니다.
`docs/ASSETS.md`의 hero 16×16 항목은 확정 후 24×24로 고칩니다.

## 2. 프레임 목록
피벗은 셀 하단 중앙에서 2px 위(발바닥)입니다. 모든 프레임이 같은 위치에 서야 합니다. 도약/사망 프레임만 피벗에서 벗어납니다.

| 모션 | ID | 개수 | 루프 |
|---|---|---|---|
| 대기 | `hero_idle_0..3` | 4 | 예 |
| 걷기 | `hero_walk_0..5` | 6 | 예 |
| 베기(근접 무기 발동) | `hero_atk_0..4` | 5 | 아니오 |
| 사격(화살, 번개 발동) | `hero_shoot_0..2` | 3 | 아니오 |
| 피격 | `hero_hurt_0..1` | 2 | 아니오 |
| 레벨업 | `hero_levelup_0..3` | 4 | 아니오 |
| 사망 | `hero_die_0..6` | 7 | 아니오, 마지막에서 정지 |
| **합계** | | **31** | |

## 3. 디자인 고정 사항
기존 임시 도트(`atlas.ts`의 `hero()`)와 같은 인물입니다.
- 철 투구(`#c8d0d8`, 음영 `#6a7280`), 투구 위 **작은 빨간 깃털**(`#c02828`).
- 파란 갑옷(`#5a78c8`, 음영 `#3a54a0`), 갈색 허리띠, 짙은 파란 망토(`#2a3a8a`).
- 오른손에 검: 날 `#e8f0f8`, 가드 `#f8d040`, 손잡이 `#6a4018`.
- 갈색 장화(`#4a3020`). 왼손은 방패 없이 비어 있다. (사격 모션에서 쓴다.)
- 외곽선 `#14101c` 1px. 오른쪽을 본다. 머리가 크고 등신이 낮은 치비 비율.
- 몸통 높이 약 14px(발바닥에서 깃털 끝까지), 폭 약 8px. 24px 셀에서 위쪽에 여유 약 8px.

## 4. 모션 설계

표의 `ms`는 코드가 쓸 재생 시간입니다. 위치 값은 도트 단위이고 + 방향이 오른쪽/위입니다.

### 4.1 대기 `hero_idle_0..3` (루프)
숨 쉬기와 망토, 깃털 흔들림으로 "살아 있음"만 보여줍니다. 큰 동작은 금지합니다.

| 프레임 | 포즈 | ms |
|---|---|---|
| 0 | 기본 자세. 검 끝을 앞으로 비스듬히 내림 | 220 |
| 1 | 몸이 1px 내려감(숨 들이쉼). 깃털이 왼쪽으로 1px 휨 | 180 |
| 2 | 가장 낮음. 망토 끝이 1px 아래로 늘어짐, 검 끝이 1px 올라감 | 220 |
| 3 | 1px 올라옴(숨 내쉼). 깃털이 원위치로 복귀 | 180 |

### 4.2 걷기 `hero_walk_0..5` (루프)
6프레임 사이클입니다. 지금은 2프레임이라 훨씬 부드러워집니다. 발이 땅에 닿는 프레임에서 몸이 가장 낮습니다.

| 프레임 | 포즈 | 몸 높이 | ms |
|---|---|---|---|
| 0 | 접지: 앞발 오른쪽, 뒷발 왼쪽으로 크게 벌림 | -1 | 90 |
| 1 | 내려감: 뒷발을 끌어옴, 몸이 가장 낮음 | -1 | 90 |
| 2 | 통과: 뒷발이 앞으로 지나감, 몸이 올라감 | 0 | 90 |
| 3 | 반대 접지: 앞발과 뒷발 교대 | -1 | 90 |
| 4 | 반대 내려감 | -1 | 90 |
| 5 | 반대 통과, 프레임 0으로 이어짐 | 0 | 90 |

- 망토는 몸보다 1프레임 늦게 뒤(왼쪽)로 휘날립니다. 접지 프레임에서 가장 길게 뻗습니다.
- 상체는 오른쪽으로 약 1px 숙입니다(달리는 느낌).

### 4.3 베기 `hero_atk_0..4` (1회)
`광휘의 검격`, `회전 검` 발동 시 재생합니다. **프레임 2가 임팩트**이고 나머지는 모두 그것을 위한 준비와 마무리입니다.

| 프레임 | 포즈 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | 예비 동작: 몸을 왼쪽으로 젖히고 검을 어깨 뒤로 들어 올림, 무릎 굽힘 | 예비 동작, 몸 높이 -1 | 70 |
| 1 | 최대 젖힘: 검이 머리 위 뒤쪽, 앞발 끌어당김, 망토가 앞으로 쏠림 | 홀드(긴장) | 80 hold |
| 2 | **임팩트**: 검이 앞으로 뻗어 수평. 검과 팔이 **긴 스미어 호**로 번짐. 몸이 +2px 앞으로 돌진, 세로 -1px 가로 +1px | 스미어, 스트레치 | 40 |
| 3 | 팔로스루: 검이 앞 아래로 내려감, 몸이 +3px 앞으로 오버슈트, 망토가 뒤로 크게 휘날림 | 오버슈트, 2차 동작 | 90 hold |
| 4 | 복귀: 몸이 +1px로 돌아오고 검을 세움, 깃털이 한 박자 늦게 흔들림 | 안정 | 120 |

### 4.4 사격 `hero_shoot_0..2` (1회)
화살과 번개 무기를 쏠 때 재생합니다. 검은 허리에 꽂고 **왼손을 앞으로 뻗는** 자세입니다.

| 프레임 | 포즈 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | 왼손을 뻗고 오른손을 뒤로 당김, 몸을 낮춤 | 예비 동작 | 60 |
| 1 | **발사**: 왼손 끝에 흰색 점광(2×2px), 몸이 뒤로 -1px 반동, 망토가 앞으로 쏠림 | 반동 | 60 |
| 2 | 복귀: 손을 내리고 자세 정리 | 안정 | 100 |

### 4.5 피격 `hero_hurt_0..1` (1회)
흰색 프레임은 코드가 따로 만듭니다. 이 두 프레임은 **몸이 반응하는 모양**입니다.

| 프레임 | 포즈 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | 몸이 왼쪽으로 -2px 밀리고 뒤로 젖혀짐. 눈을 감음(투구 틈 한 줄). 깃털이 곧게 섬 | 충격 | 80 hold |
| 1 | 비틀거리며 복구: 한 발 뒤로, 몸 높이 -1 | 복구 | 120 |

### 4.6 레벨업 `hero_levelup_0..3` (1회)
레벨업 빛기둥(`17_fx_player.md`) 위에서 재생하는 환호 동작입니다. 게임을 멈추는 시간이 짧아서 4프레임으로 끝냅니다.

| 프레임 | 포즈 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | 웅크림: 무릎을 깊게 굽히고 검을 아래로 | 예비 동작, 스쿼시 | 100 |
| 1 | 도약: 몸이 +4px 위로, 세로 +1px로 늘어남, 검을 위로 | 스트레치 | 90 |
| 2 | 정점: 검을 높이 치켜들고 망토가 위로 부풀어 오름. 왼손은 주먹 | 홀드 | 140 hold |
| 3 | 착지: 스쿼시(세로 -1, 가로 +1), 망토가 내려앉음 | 스쿼시 | 120 |

### 4.7 사망 `hero_die_0..6` (1회, 마지막 프레임 정지)
게임 오버 화면 직전의 연출입니다. 무게를 느끼게 **천천히 시작해서 빠르게 쓰러지고 한 번 튕깁니다**.

| 프레임 | 포즈 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | 큰 충격: 몸이 뒤로 -3px 젖혀짐, 검이 손에서 빠지기 시작 | 충격 | 90 hold |
| 1 | 비틀거림: 한 무릎이 꺾임, 검이 공중에 뜸 | 예비 동작 | 90 |
| 2 | 무릎 꿇음: 두 무릎이 바닥에 닿음, 고개가 숙임. 검은 바닥에 꽂힘 | 무게 | 110 |
| 3 | 앞으로 쓰러지는 중: 몸이 오른쪽으로 기울고 투구가 앞으로 | 가속 | 70 |
| 4 | 땅에 닿음: 몸이 납작해짐(스쿼시), 투구 깃털이 튕겨 위로 | 스쿼시 | 70 |
| 5 | 튕김: 몸이 +1px 떴다가 다시 내려옴, 망토가 몸 위로 덮임 | 오버슈트 | 100 |
| 6 | 정지: 엎드린 채 움직임 없음. 투구가 옆으로 굴러 있음 | 마침표 | 정지 |

## 5. 생성 프롬프트

공통: 마젠타 배경, 한 줄에 해당 모션의 셀만 가로로 나열합니다. 셀 개수와 비율이 맞는지 먼저 확인합니다.
`{STYLE}`과 `{MOTION}`은 `00_INDEX.md` 1장의 블록입니다.
`{HERO}`는 아래 고정 설명입니다.

```
{HERO} =
one armored warrior knight, chibi proportions with a big head, steel helmet with a small red plume,
blue plate armor with a brown belt, dark blue cape, brown boots, steel sword with a gold crossguard in the right hand,
facing right
```

**작업 순서**: 4.1 대기 → 4.2 걷기 → 확정 → 나머지. 대기 첫 줄에서 **캐릭터 디자인을 확정**하고 기준 이미지로 정합니다.

### 5.1 대기 (4셀)
```
{STYLE} {MOTION}
{HERO}, idle animation, 4 cells in a single row, 24x24 game pixels per cell,
subtle breathing: body lowers by one pixel then rises, cape tip sways, plume sways, sword tip bobs slightly,
loops seamlessly from cell 4 back to cell 1
```

### 5.2 걷기 (6셀)
```
{STYLE} {MOTION}
{HERO}, walk cycle animation, 6 cells in a single row, 24x24 game pixels per cell,
contact pose, down pose, passing pose, then the same three with legs swapped, torso leans forward slightly,
cape flows backward and lags one frame behind the body, body is lowest on contact frames,
loops seamlessly from cell 6 back to cell 1
```

### 5.3 베기 (5셀)
```
{STYLE} {MOTION}
{HERO}, powerful sword slash attack animation, 5 cells in a single row, 24x24 game pixels per cell,
cell 1 crouch and lean back with the sword raised behind the shoulder (anticipation),
cell 2 maximum wind-up tension, sword high behind the head,
cell 3 IMPACT: sword and arm are a long white motion-smear arc extended horizontally forward, body lunges forward and is stretched,
cell 4 follow-through: sword swung down and forward, body overshoots forward, cape flies backward,
cell 5 recovery: sword raised upright, plume still swaying
```

### 5.4 사격 (3셀)
```
{STYLE} {MOTION}
{HERO}, ranged casting animation, 3 cells in a single row, 24x24 game pixels per cell,
sword sheathed at the belt, left hand thrust forward,
cell 1 crouch with the right hand pulled back, cell 2 RELEASE: tiny white 2x2 spark at the left fingertips and the body recoils backward,
cell 3 recover to a ready stance
```

### 5.5 피격 (2셀)
```
{STYLE} {MOTION}
{HERO}, taking a hit animation, 2 cells in a single row, 24x24 game pixels per cell,
cell 1 knocked backward, body arched back, plume stiff and upright, helmet slit narrowed like closed eyes,
cell 2 staggering recovery with one foot stepping back
```

### 5.6 레벨업 (4셀)
```
{STYLE} {MOTION}
{HERO}, victory jump animation for leveling up, 4 cells in a single row, 24x24 game pixels per cell,
cell 1 deep crouch squash, cell 2 jump stretched upward with the sword pointing up,
cell 3 apex with the sword raised high and the cape billowing up and left fist clenched, cell 4 landing squash with the cape settling
```

### 5.7 사망 (7셀)
```
{STYLE} {MOTION}
{HERO}, death animation, 7 cells in a single row, 24x24 game pixels per cell,
cell 1 heavy hit and body thrown back, sword slipping from the hand,
cell 2 one knee buckles with the sword in the air, cell 3 kneeling with the head bowed and the sword stuck in the ground,
cell 4 falling forward, cell 5 hits the ground squashed with the plume bouncing up,
cell 6 small bounce with the cape covering the body, cell 7 lying still face down with the helmet rolled sideways
```

## 6. 후처리
1. 줄 이미지를 셀 수로 **균등 분할**합니다. 셀 사이 틈이 보이면 먼저 수동으로 가이드를 맞춥니다.
2. 셀마다 마젠타와 비슷한 색(허용 오차 약 60)을 투명으로 바꿉니다.
3. 셀 안 캐릭터의 **발바닥 위치를 맞춥니다**. 모든 프레임에서 발바닥이 셀 하단 중앙에서 2px 위에 오게 정렬합니다. (도약, 사망 프레임은 4.6, 4.7 표의 값만큼 벗어납니다.)
4. nearest로 24×24까지 줄입니다.
5. 팔레트를 `ASSETS.md` 2장 + 이 md 3장 색으로 고정하고 반투명 픽셀을 없앱니다. 스미어 프레임의 흰색/하늘색 번짐은 불투명 도트로 처리합니다.
6. 외곽선을 `#14101c` 1px로 통일합니다. 스미어 프레임은 외곽선이 끊겨도 됩니다.
7. `art/atlas_src/hero/{ID}.png`로 저장합니다.

## 7. 코드 연결 (23번에서 수정)
| 위치 | 지금 | 바꿀 내용 |
|---|---|---|
| `main.gd` `_render()` | `hero_warrior_%d` 0/1만 재생 | 상태(대기/걷기/베기/사격/피격/레벨업/사망)별 프레임 선택과 `ms` 타이머 |
| `main.gd` `_render()` | `ppos.y - sz.y*sc*0.25` 로 발 위치 보정 | 셀이 24×24가 되므로 피벗(하단 중앙에서 2px 위) 기준으로 변경 |
| `weapons.gd` | 무기 발동 시 동작 없음 | 무기 종류에 따라 `atk` 또는 `shoot` 상태 시작. 임팩트 프레임(`atk_2`, `shoot_1`)과 판정/이펙트 시작 시점을 맞춤 |
| `fx.gd` | 히트스톱은 있음 | 임팩트 프레임 hold 시간과 히트스톱을 같이 쓰도록 연결 |
| `main.gd` 게임 오버 | 즉시 종료 | `hero_die_*` 재생 후 결과 화면 |
| `atlas.json` 별칭 | `hero_warrior_0`, `hero_warrior_0#w` | `hero_warrior_0 = hero_idle_0`, `hero_warrior_1 = hero_walk_0` 별칭을 남겨 이전 코드가 깨지지 않게 함 |

임팩트 프레임과 무기 판정이 **같은 시점**이어야 타격감이 삽니다. 판정이 프레임 2보다 앞서면 맞기 전에 적이 죽어 보입니다.

## 8. 확정 체크리스트
- [ ] 대기 첫 줄에서 디자인을 확정했고 기준 이미지로 저장했다
- [ ] 7개 모션 31프레임이 모두 있다
- [ ] 모든 프레임에서 발바닥 위치가 같다 (도약/사망 제외)
- [ ] 베기 프레임 2(임팩트)가 한눈에 가장 크고 밝다
- [ ] 걷기 6프레임이 루프에서 튀지 않는다
- [ ] 24px와 16px로 줄여도 7개 모션이 구분된다
- [ ] 반투명 픽셀이 없고 사용 색이 32색 이하다
- [ ] 외곽선과 팔레트가 `ASSETS.md`와 같다
- [ ] 몬스터 후보(02번)와 나란히 놓았을 때 스타일이 맞는다
