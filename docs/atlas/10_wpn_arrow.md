# 10. 관통 화살 `arrow` + 진화 폭풍 화살비 `arrow_evo`

상태: spec / 셀 24×16 ~ 32×16 / 18프레임 / 이펙트라 흰색 피격판 없음

## 1. 역할과 코드 사용처
- 가장 가까운 적에게 자동으로 쏘는 관통 화살. 쿨다운 0.85초(진화 0.6초). 발수 `1 + lvl/2`(진화 7발), 관통 `1 + lvl/3`(진화 8), 속도 640(진화 720), 수명 1.1초.
- `weapons.gd` `_fire_arrows()`가 화살 객체(`projs`)를 만들고, `_render()`가 `proj_arrow` 한 장을 `pr.vel.angle()`로 회전해서 그립니다. 진화 화살은 같은 그림을 쓰고 색만 다릅니다.
- 이 md는 **발사 섬광, 날아가는 화살, 꿰뚫는 순간의 불꽃**을 더해 화살이 "꽂히는" 타격감을 만듭니다.

## 2. 프레임 목록
화살은 **오른쪽을 가리키게** 그립니다(촉이 오른쪽). 코드가 회전합니다. 피벗은 셀 중앙입니다.

| ID | 설명 | 크기 | 개수 |
|---|---|---|---|
| `proj_arrow_0..2` | 날아가는 기본 화살(깃털이 떨림) | 24×16 | 3 |
| `proj_arrow_evo_0..3` | 불타는 화살(불꽃 꼬리가 흔들림) | 32×16 | 4 |
| `fx_arrow_muzzle_0..2` | 발사 순간 섬광(주인공 앞) | 16×16 | 3 |
| `fx_arrow_hit_0..3` | 기본 관통 순간 불꽃 | 16×16 | 4 |
| `fx_arrow_hit_evo_0..3` | 진화 관통 순간 폭발 | 24×24 | 4 |
| **합계** | | | **18** |

## 3. 모션 설계

### 3.1 기본 화살 `proj_arrow_0..2` (루프, 50ms)
화살 몸통은 직선으로 **고정**이고 깃털과 바람 선만 움직입니다.

| 프레임 | 설명 |
|---|---|
| 0 | 깃털이 위로 1px 벌어짐. 화살 뒤에 흰색 속도선 1줄(길이 4px) |
| 1 | 깃털이 평평함. 속도선 2줄(길이 6px) |
| 2 | 깃털이 아래로 1px 벌어짐. 속도선 1줄(길이 3px) |

디자인: 갈색 화살대 `#8a5a28`, 강철 촉 `#c8d0d8` + 흰색 끝점, 회색 깃털 `#e0e0e0`, 외곽선 `#14101c` 1px. 길이 약 16px.
화살 뒤의 속도선은 **외곽선 밖**에 흰색으로 그립니다. 속도감을 위한 가장 싼 방법입니다.

### 3.2 진화 화살 `proj_arrow_evo_0..3` (루프, 50ms)
**불타는 화살 + 긴 불꽃 꼬리**. 몸통 모양은 고정, 꼬리 불꽃이 위아래로 일렁입니다.

| 프레임 | 불꽃 꼬리 |
|---|---|
| 0 | 길게 뻗고 끝이 위로 꺾임. 주황/노랑 |
| 1 | 가장 길고 곧음. 끝에 불씨 2개 |
| 2 | 끝이 아래로 꺾임. 짧아짐 |
| 3 | 가장 짧고 굵음. 불씨 3개 흩어짐 |

촉은 불꽃으로 둘러싸입니다. 화살대는 검게 그을림(`#3a2a1a`), 불꽃은 `#f08a28`, `#f8e030`, 가장자리 `#c02828`. 길이 약 24px.

### 3.3 발사 섬광 `fx_arrow_muzzle_0..2` (60ms)
주인공이 쏘는 순간 **발사 지점**에 한 번만 보입니다. 조준 방향(오른쪽)으로 길쭉한 흰색 섬광입니다.
프레임 0 흰색 큰 별(가로가 긴 타원) + 불꽃 4방향, 1 노란색으로 작아짐, 2 점 몇 개.

### 3.4 기본 관통 불꽃 `fx_arrow_hit_0..3` (50ms)
화살이 적을 **꿰뚫는 순간** 적 위에 얹습니다. 화살이 적 중심을 통과하므로 **가로로 길게** 뻗는 불꽃입니다.
프레임 0 흰색 가로 십자(가로가 훨씬 김), 1 노란색, 2 주황 점 6개, 3 사라짐.

### 3.5 진화 관통 폭발 `fx_arrow_hit_evo_0..3` (60ms)
불타는 화살이 꿰뚫을 때의 작은 폭발입니다. 프레임 0 흰색 코어 + 주황 원형 섬광, 1 불꽃 8방향으로 퍼짐, 2 붉은 불씨와 연기 한 조각, 3 불씨 점 몇 개.

## 4. 생성 프롬프트
### 4.1 기본 화살 (3셀)
```
{STYLE}
a single arrow pointing right, brown wooden shaft, steel arrowhead with a white tip, grey feather fletching, thin dark outline,
3 animation cells in a single row, 24x16 game pixels per cell, the arrow body identical in every cell,
only the fletching flutters (up, flat, down) and short white speed lines trail behind the arrow outside the outline
```

### 4.2 진화 화살 (4셀)
```
{STYLE}
Evolved version of the attached arrow: a flaming arrow with a long orange and yellow fire trail behind it, charred dark shaft,
the head wrapped in flame, 4 animation cells in a single row, 32x16 game pixels per cell, the arrow body identical in every cell,
only the fire trail flickers: cell 1 long and bent up, cell 2 longest and straight with 2 embers, cell 3 bent down and shorter, cell 4 shortest and thick with 3 scattered embers
```

### 4.3 발사 섬광 (3셀)
```
{FX_STYLE}
muzzle flash effect, 3 cells in a single row, 16x16 game pixels per cell,
cell 1 a white horizontal elongated starburst with four flame spikes, cell 2 smaller and yellow, cell 3 a few dots
```

### 4.4 기본 관통 (4셀)
```
{FX_STYLE}
arrow pierce hit effect, 4 cells in a single row, 16x16 game pixels per cell,
cell 1 a white horizontal cross much longer horizontally than vertically, cell 2 yellow and smaller, cell 3 six orange dots, cell 4 almost gone
```

### 4.5 진화 관통 폭발 (4셀)
```
{FX_STYLE}
flaming arrow pierce explosion effect, 4 cells in a single row, 24x24 game pixels per cell,
cell 1 a white core with an orange round flash, cell 2 flames bursting in eight directions, cell 3 red embers and one puff of smoke, cell 4 a few ember dots
```
`{FX_STYLE}`은 `08_wpn_slash.md` 4장입니다.

## 5. 후처리
1. 01~08번과 같은 절차입니다.
2. 화살 촉이 **셀 오른쪽 가장자리에서 2px 안쪽**에 오도록 정렬하고, 화살 중심이 셀 중앙 세로선에 오게 합니다.
3. 화살 3프레임의 **몸통 픽셀이 완전히 같게** 합니다.
4. `art/atlas_src/wpn_arrow/{ID}.png`로 저장합니다.

## 6. 코드 연결 (23번에서 수정)
| 위치 | 지금 | 바꿀 내용 |
|---|---|---|
| `weapons.gd` `_render()` | `uv_arrow` 한 장 | 화살마다 시작 프레임을 어긋나게 해서 재생(50ms). 진화는 `proj_arrow_evo` |
| `_fire_arrows()` | `sfx.arrow()`만 | 발사 위치에 `fx_arrow_muzzle` 한 번 |
| `_update_projectiles()` | 맞으면 `g.hit()` | 맞은 순간 `fx_arrow_hit`(진화는 `_evo`). 진화는 7발 × 관통 8로 수가 많으므로 **히트 이펙트는 1프레임에 최대 12개** 제한 |
| 크기 | `sz_arrow.x * sc` 16px 기준 | 24px 셀이라 화살 길이가 같게 유지되는지 확인 |
| 아이콘 | `icon: proj_arrow` | 19번 `icon_arrow`로 교체 |

## 7. 확정 체크리스트
- [ ] 화살 몸통 픽셀이 프레임마다 같다
- [ ] 진화 화살이 기본 화살과 한눈에 구분된다(불꽃, 길이)
- [ ] 화살 7발이 부채꼴로 날아갈 때 어지럽지 않다
- [ ] 관통 불꽃이 가로로 길어서 "꿰뚫는" 느낌이 난다
- [ ] 반투명 픽셀이 없다
