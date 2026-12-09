# 15. 적 투사체 (`es_*`)

상태: spec / 셀 16×16 ~ 24×16 / 24프레임 / 이펙트라 흰색 피격판 없음

## 1. 역할과 코드 사용처
- 적이 쏘는 탄입니다. **플레이어가 피해야 하는 탄**이므로 무엇보다 **눈에 잘 띄고 몬스터 및 아군 이펙트와 확실히 달라야** 합니다.
- `eshots.gd`: 최대 160발, 반지름 12px, 피해 12, 수명 5초. 지금은 `fx_spark` 한 장을 주황색으로 칠하고 `1 + 0.12*sin(time*18)`로 맥동합니다.
- 사용처: 마왕 방사탄(속도 220), 마왕 조준탄(속도 320), 03번 원거리 몬스터(해골궁수, 어인, 강령사)의 공격.
- 아군 이펙트(하늘색, 흰색, 금색)와 혼동되지 않게 **적 탄은 주황-빨강-보라 계열**로 고정합니다.

## 2. 프레임 목록
피벗은 셀 중앙입니다. 방향성 있는 탄(`aimed`, `arrow`)은 **오른쪽**을 가리키게 그리고 코드가 회전합니다.

| ID | 설명 | 크기 | 개수 |
|---|---|---|---|
| `es_fireball_0..3` | 마왕 방사 화염탄 | 16×16 | 4 |
| `es_fireball_trail_0..3` | 화염탄 꼬리(탄 뒤에 얹음) | 16×16 | 4 |
| `es_aimed_0..3` | 마왕 조준탄(길쭉한 불꽃 창) | 24×16 | 4 |
| `es_bone_0..3` | 던지는 뼈(회전) | 16×16 | 4 |
| `es_arrow_0..1` | 해골궁수의 화살 | 24×16 | 2 |
| `es_orb_0..3` | 강령사의 영혼 구슬 | 16×16 | 4 |
| `es_hit_0..1` | 플레이어에 맞는 순간 | 16×16 | 2 |
| **합계** | | | **24** |

## 3. 모션 설계

### 3.1 화염탄 `es_fireball_0..3` (루프, 60ms)
둥근 불덩이. 중심이 가장 밝고 바깥으로 갈수록 붉습니다. **탄 자체의 지름은 고정(약 12px)** 이고 불꽃 가장자리만 일렁입니다.
- 프레임 0: 노란 코어, 주황 외곽, 가장자리에 불꽃 가지 3개(위, 오른쪽 아래, 왼쪽 아래)
- 프레임 1: 가지가 시계방향으로 회전
- 프레임 2: 가지 4개
- 프레임 3: 가지가 반시계방향으로
색: 코어 `#f8e030`, 중간 `#f08a28`, 가장자리 `#c02828`, 외곽선 `#701414`(적 탄은 `#14101c` 대신 어두운 붉은 외곽선으로 **빛나는 느낌**).

### 3.2 화염탄 꼬리 `es_fireball_trail_0..3` (60ms)
탄이 **날아가는 반대 방향**으로 길게 뻗는 불꽃(방향은 코드가 회전). 프레임 0 길이 12px 주황, 1 길이 10px 붉음, 2 길이 8px, 3 길이 6px과 불씨 점. 오른쪽(탄 쪽)이 가장 밝고 왼쪽 끝으로 갈수록 어두워짐.

### 3.3 조준탄 `es_aimed_0..3` (루프, 50ms)
방사탄보다 **빠르고 위험**하므로 길쭉하게, 색을 **더 밝게**(흰색에 가까운 노랑) 그립니다.
- 프레임 0: 앞이 뾰족한 불꽃 창(길이 20px), 중심 흰색, 외곽 노랑과 주황, 뒤에 짧은 꼬리
- 프레임 1: 꼬리가 길어짐
- 프레임 2: 꼬리가 갈라짐
- 프레임 3: 꼬리가 짧아지고 불씨

### 3.4 던지는 뼈 `es_bone_0..3` (루프, 60ms)
**90도씩 회전하는** 뼈 한 조각(막대 양 끝이 둥근 모양). 프레임 0 가로, 1 오른쪽 아래 대각선, 2 세로, 3 오른쪽 위 대각선. 뼈색 `#e8e0c8`, 음영 `#a89c80`, 외곽선 `#14101c`. **그림자 윤곽**을 위해 외곽선 바깥에 붉은 외곽선 1px을 더해 적 탄임을 표시합니다.

### 3.5 해골궁수 화살 `es_arrow_0..1` (루프, 80ms)
아군 화살(10번)과 혼동되지 않게 **깃털이 검붉고, 촉이 뼈색**입니다. 프레임 0, 1은 깃털이 위/아래로 번갈아 보입니다. 속도선 없음.

### 3.6 영혼 구슬 `es_orb_0..3` (루프, 80ms)
**보라/연초록** 구슬(강령사의 색 `#6aff8a` 초록 눈과 맞춤). 지름 약 12px. 중심 흰색, 가장자리 초록, 바깥에 보라 테두리.
프레임 0 구슬 + 해골 모양 안개 한 조각이 왼쪽 위에, 1 안개가 왼쪽에, 2 왼쪽 아래에, 3 뒤쪽에. 안개가 구슬 주위를 맴돌아 **영혼이 따라오는 느낌**을 줍니다.

### 3.7 피격 `es_hit_0..1` (플레이어 위치, 60ms)
탄이 플레이어에 닿는 순간입니다. 프레임 0 흰색 십자 섬광과 붉은 원형 충격(가장 크고 밝음), 1 붉은 점 6개로 흩어짐. 탄 종류별 색은 코드가 틴트합니다(**흰색과 밝은 붉은색 중심**).

## 4. 생성 프롬프트
`{STYLE}`/`{FX_STYLE}`은 `00_INDEX.md`, `08_wpn_slash.md`입니다. 탄은 외곽선이 있는 것과 없는 것이 섞입니다.

### 4.1 화염탄
```
{FX_STYLE}
enemy fireball projectile animation, 4 cells in a single row, 16x16 game pixels per cell, round fireball about 12 pixels wide,
yellow core, orange middle, red edge, a thin dark red outline, the ball size identical in every cell, only the flame tips rotate:
cell 1 three flame tips at top, lower right and lower left, cell 2 the tips rotated clockwise, cell 3 four tips, cell 4 the tips rotated counterclockwise
```
```
{FX_STYLE}
fireball motion trail, 4 cells in a single row, 16x16 game pixels per cell, pointing left from the right edge, brightest near the right,
cell 1 twelve pixels long orange, cell 2 ten pixels red, cell 3 eight pixels, cell 4 six pixels with ember dots
```

### 4.2 조준탄
```
{FX_STYLE}
fast aimed enemy projectile, a pointed flame spear pointing right, 4 cells in a single row, 24x16 game pixels per cell,
white-yellow core, orange and yellow edges, thin dark red outline, cell 1 pointed front 20 pixels long with a short tail, cell 2 longer tail,
cell 3 the tail splitting in two, cell 4 short tail with embers
```

### 4.3 뼈
```
{STYLE}
a single thrown bone, rod with round ends, bone white, rotating 90 degrees per cell, 4 cells in a single row, 16x16 game pixels per cell,
cell 1 horizontal, cell 2 diagonal down-right, cell 3 vertical, cell 4 diagonal up-right, an extra 1 pixel dark red outline outside the dark outline
```

### 4.4 해골궁수 화살
```
{STYLE}
a single enemy arrow pointing right, bone-colored arrowhead, dark brown shaft, dark red fletching, 2 animation cells in a single row, 24x16 game pixels per cell,
the fletching alternates up and down between the cells, no speed lines
```

### 4.5 영혼 구슬
```
{FX_STYLE}
necromancer soul orb projectile animation, 4 cells in a single row, 16x16 game pixels per cell, a round orb 12 pixels wide,
white center, green #6aff8a edge, purple outer rim, a small skull-shaped wisp orbiting around the orb: cell 1 top-left, cell 2 left, cell 3 bottom-left, cell 4 behind
```

### 4.6 피격
```
{FX_STYLE}
player hit impact effect, 2 cells in a single row, 16x16 game pixels per cell,
cell 1 a white cross flash with a red circular shock, biggest brightest, cell 2 six red dots scattering
```

## 5. 후처리
1. 01~14번과 같은 절차입니다.
2. **가독성 검사**: 화면에 아군 이펙트(10~11번)와 적 탄을 같이 올리고 16px 크기에서 구분되는지 봅니다. 구분이 어렵다면 적 탄의 **붉은 외곽선**을 더 굵게 합니다.
3. 방향성 있는 탄(`aimed`, `arrow`)은 **탄 중심이 셀 중심 가로선과 같은 높이**여야 코드의 회전이 맞습니다.
4. `art/atlas_src/enemy_proj/{ID}.png`로 저장합니다.

## 6. 코드 연결 (23번에서 수정)
| 위치 | 지금 | 바꿀 내용 |
|---|---|---|
| `eshots.gd` `render()` | `fx_spark` 주황 틴트 + 맥동 | 탄 종류(`fireball`, `aimed`, `bone`, `arrow`, `orb`) 필드 추가, 종류별 프레임과 시작 프레임 어긋남 적용. 틴트와 맥동 삭제 |
| `eshots.gd` `fire()` | `(p, v)` | `(p, v, kind)`로 확장 |
| 꼬리 | 없음 | `fireball`과 `aimed`는 탄 뒤에 꼬리를 한 번 더 그림(인스턴스 2배, 160발 → 최대 320) |
| 판정 | 반지름 12px | 그림이 12px 지름이라 같음. 조준탄은 길어도 판정 12px 유지 |
| 맞음 | 피해만 | `es_hit`을 주인공 위치에, 탄 종류에 따라 틴트 |
| `boss.gd` | `shots.fire(bp, v)` | 마왕 방사탄은 `fireball`, 조준탄은 `aimed` |
| 원거리 몬스터 | 없음 | 03번 AI 추가 시 연결 |

## 7. 확정 체크리스트
- [ ] 아군 이펙트와 적 탄이 16px에서도 구분된다
- [ ] 방사탄 12~18발이 한꺼번에 날아가도 탄 하나하나가 읽힌다
- [ ] 조준탄이 방사탄보다 위험해 보인다(길쭉, 밝음)
- [ ] 탄 크기가 프레임마다 같다(판정과 일치)
- [ ] 반투명 픽셀이 없다
