# 28. 전사 기술 (투척 도끼, 방패 돌진, 대지 분쇄, 분노)

상태: spec / 셀 16~128 / 약 40프레임
공통 규칙: 몸과 투사체는 `{STYLE}`, 이펙트는 `{FX_STYLE}`(외곽선 없음). `00_INDEX.md` 1장.

## 1. 역할과 코드 사용처
| 기술 | 코드 | 지금 쓰는 임시 그림 | 바꿀 ID |
|---|---|---|---|
| 투척 도끼 | `skills.gd` `_throw_axes`, `render` | `proj_orbit_blade`에 주황색 | `proj_axe`, `proj_axe_evo` |
| 방패 돌진 | `skills.gd` `_shield`, `_update_dash` | `fx_dash_trail`, `fx_guard` | `fx_shield_dash`, `fx_shield_bash` |
| 대지 분쇄(궁극기) | `skills.gd` `_quake` | `fx_ground_crack` + 선 고리 | `ult_quake`, `ult_quake_rock` |
| 분노(고유 시스템, 구현됨, 임시 그림) | 분노가 높을 때 몸 주위 오라 | 없음 | `fx_rage_aura`, `fx_rage_gain` |
| 아이콘 | 레벨업 카드, 궁극기 버튼 | 다른 아이콘에 색 | `icon_axe`, `icon_axe_evo`, `icon_shield`, `ui_ult_quake` (35번에서 함께 생성) |

## 2. 프레임 목록
| ID | 셀 | 프레임 | ms | 루프 | 피벗 | 설명 |
|---|---|---|---|---|---|---|
| `proj_axe_0..3` | 16×16 | 4 | 50 | 예 | 중앙 | 회전하는 손도끼. 90°씩 돌아간 4장 |
| `proj_axe_evo_0..3` | 24×24 | 4 | 40 | 예 | 중앙 | 진화(회전 전투도끼): 금빛 양날 도끼 + 불꽃 꼬리 |
| `fx_shield_dash_0..2` | 48×24 | 3 | 50 | 아니오 | 중앙 | 돌진 잔상: 방패 모양 흰 속도선. 오른쪽이 진행 방향 |
| `fx_shield_bash_0..3` | 48×48 | 4 | 45 | 아니오 | 중앙 | 제자리 방패 밀치기: 반원형 충격파(오른쪽으로 열림) |
| `ult_quake_0..5` | 128×64 | 6 | 55 | 아니오 | 발바닥 | 땅을 내리찍은 충격파와 갈라진 땅. 0이 가장 크고 밝다 |
| `ult_quake_rock_0..3` | 16×16 | 4 | 60 | 아니오 | 중앙 | 튀어 오르는 바위 파편(위로 솟았다 떨어짐) |
| `fx_rage_aura_0..3` | 32×32 | 4 | 90 | 예 | 발바닥 | 분노 최대치 때 몸 주위에 솟는 붉은 불꽃 오라 |
| `fx_rage_gain_0..2` | 12×12 | 3 | 50 | 아니오 | 중앙 | 분노가 쌓일 때 몸에서 튀는 빨간 불티 |

## 3. 모션 설계
### 3.1 `proj_axe` (회전)
- 0: 도끼날이 위, 1: 오른쪽, 2: 아래, 3: 왼쪽. 날 끝에 흰 하이라이트 1px.
- 날 `#c8d0d8`/`#6a7280`, 손잡이 `#8a5a2a`, 날에 주황 반사 `#f08a28` 1px(전사 색).
- 진화판은 날이 양쪽, 금 `#f8d040`, 각 프레임 뒤쪽으로 불꽃 꼬리 3~5px.

### 3.2 `fx_shield_dash`
| 0 | 가장 길고 밝다. 흰 방패 실루엣 + 뒤로 긴 수평 속도선 4줄 |
|---|---|
| 1 | 선이 짧아지고 강철 파랑 `#6a9ad8`로 |
| 2 | 선 2줄만 남고 거의 사라짐 |

### 3.3 `ult_quake` (가장 중요한 타격감)
| 프레임 | 그림 | 장치 |
|---|---|---|
| 0 | **임팩트**: 중앙 흰 섬광 + 땅이 방사형으로 갈라짐, 가장 크고 밝다 | 임팩트 프레임 |
| 1 | 섬광이 주황으로, 갈라진 틈에서 빛이 새어 나옴, 먼지 고리가 바깥으로 | 홀드(코드 히트스톱) |
| 2 | 먼지 고리 확장, 틈이 갈색으로 식음 | |
| 3 | 먼지가 흩어짐, 갈라진 땅만 선명 | |
| 4 | 갈라진 땅이 흐려짐 | |
| 5 | 틈 몇 줄만 남음 | 마침 |
- 땅 `#5e4228`, 틈 빛 `#f08a28`→`#f8d040`, 먼지 `#a89c80`. 바닥 타일(`#2a2630`)과 대비가 있어야 한다.

### 3.4 `fx_rage_aura`
- 발밑에서 위로 솟는 3갈래 붉은 불꽃(`#c02828`, 심지 `#f08a28`). 몸을 가리지 않게 **가장자리만** 그린다. 4프레임 루프.

## 4. 생성 프롬프트
```
{STYLE}
throwing axe projectile sprite sheet, 2 rows on magenta background, image size 1536x1024,
row 1: a small steel hand axe with a brown handle spinning, 4 cells rotated by 90 degrees each, 16x16 game pixels per cell,
row 2: evolved golden double-bladed battle axe spinning with a short orange flame trail, 4 cells, 24x24 game pixels per cell
```
```
{FX_STYLE}
warrior skill effect sheet, 4 rows, image size 1536x1024,
row 1: shield charge speed streak, 3 cells, 48x24 game pixels, a white shield silhouette with long horizontal speed lines trailing left, fading to steel blue,
row 2: shield bash half-circle shockwave opening to the right, 4 cells, 48x48 game pixels,
row 3: ground slam shockwave seen from a 3/4 top-down view, 6 cells, 128x64 game pixels, white flash then radial cracks glowing orange, a dust ring expanding outward, the cracks fading last,
row 4: 4 cells of small flying rock debris 16x16, then 4 cells of a red flame aura rising from the feet 32x32 (edges only, hollow center), then 3 cells of red embers 12x12
```

## 5. 시트 파일과 추출
- 저장: `img/전사 도끼 스프라이트 시트.png`, `img/전사 기술 이펙트 시트.png`
- `f`는 **원본 셀 폭 ÷ 목표 셀 폭**. 받은 시트에서 셀 폭을 재서 넣고 `_contact` 미리보기로 확인한다(아래는 1536×1024 기준 추정값).
```python
"cls_warrior_axe": dict(cells=True, file="전사 도끼", f=6, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
    R(("proj_axe", 4)), R(("proj_axe_evo", 4))]),
"cls_warrior_fx": dict(cells=True, file="전사 기술 이펙트", f=3, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
    R(("fx_shield_dash", 3)), R(("fx_shield_bash", 4)), R(("ult_quake", 6), pv="b"),
    R(("ult_quake_rock", 4), ("fx_rage_aura", 4), ("fx_rage_gain", 3))]),
```

## 6. 코드 연결 (그림이 들어온 뒤)
- `skills.gd` `_init`: `uv_axe`를 `proj_axe` 애니메이션으로 바꾸고 `render`에서 회전 대신 프레임을 돌린다(진화면 `proj_axe_evo`).
- `_shield`: `fx_dash_trail` → `fx_shield_dash`, `fx_guard` → `fx_shield_bash`.
- `_quake`: `fx_ground_crack` 6개 → `ult_quake` 1개 + `ult_quake_rock` 6~8개(사방으로). 선 고리는 유지.
- 분노 오라는 고유 시스템 구현 때 연결.

## 7. 확정 체크리스트
- [ ] 도끼 4프레임이 같은 크기로 매끄럽게 돈다
- [ ] 대지 분쇄 0프레임이 시트 전체에서 가장 밝다
- [ ] 분노 오라가 몸을 가리지 않는다(가운데가 비어 있다)
- [ ] 이펙트에 외곽선이 없다
