# 31. 성전사 기술 (신성 망치, 심판의 오라, 축복의 빛, 신의 심판, 신앙)

상태: spec / 셀 12~96 / 약 45프레임
코드: 성전사 직업은 **구현됨**. 지금은 기존 이펙트를 임시로 쓰고, 아래 ID가 아틀라스에 들어오면 자동으로 바뀐다(`skills.gd` `SPRITES`).

## 1. 역할
| 기술 | 내용 | ID |
|---|---|---|
| 신성 망치(시작 무기) | 가까운 적에게 던지면 날아갔다가 돌아온다. 갈 때와 올 때 모두 때린다 | `proj_hammer`, `fx_hammer_hit` |
| 진화: 천벌의 망치 | 망치 3개, 돌아올 때 빛 폭발 | `proj_hammer_evo`, `fx_hammer_burst` |
| 심판의 오라 | 몸 주위 원 안의 적을 태우고, 맞힌 만큼 체력을 회복 | `fx_holy_aura` |
| 축복의 빛 | 발밑에 성역을 깔아 적을 느리게 하고 주인공이 받는 피해를 줄임 | `skill_sanctuary` |
| 신의 심판(궁극기) | 3초 무적 + 적 위로 빛기둥이 떨어짐 | `ult_divine_pillar`, `ult_divine_shield` |
| 신앙(고유 시스템) | 처치로 모으고, 큰 피해를 받는 순간 신앙을 써서 막음 | `fx_faith_block`, `fx_faith_gain` |

### 성전사 색 (모든 그림 공통, 26번과 같음)
흰 빛 `#ffffff`, 성광 `#fff0a0`, 금 `#f8d040`, 어두운 금 `#b08a20`, 은 `#c8d0d8`. 빨강 `#c02828`은 휘장에만 쓴다.

## 2. 프레임 목록
| ID | 셀 | 프레임 | ms | 루프 | 피벗 | 설명 |
|---|---|---|---|---|---|---|
| `proj_hammer_0..3` | 16×16 | 4 | 50 | 예 | 중앙 | 회전하는 은빛 망치, 머리에 금 띠 |
| `proj_hammer_evo_0..3` | 24×24 | 4 | 45 | 예 | 중앙 | 금빛 망치 + 성광 꼬리 |
| `fx_hammer_hit_0..3` | 24×24 | 4 | 40 | 아니오 | 중앙 | 망치 타격: 금색 별 모양 섬광 |
| `fx_hammer_burst_0..4` | 64×64 | 5 | 45 | 아니오 | 중앙 | 진화 망치가 돌아올 때 터지는 성광 폭발(십자 모양 금지, 태양 방사형) |
| `fx_holy_aura_0..3` | 64×32 | 4 | 120 | 예 | 발바닥 | 발밑의 금빛 원(3/4 시점 타원), 가장자리에 작은 빛 점이 돈다. **안쪽은 비워** 몬스터를 가리지 않는다 |
| `skill_sanctuary_0..3` | 96×48 | 4 | 110 | 예 | 발바닥 | 바닥의 태양 문양 성역(타원), 문양 선이 천천히 밝아졌다 어두워짐 |
| `ult_divine_pillar_0..5` | 32×96 | 6 | 50 | 아니오 | 발바닥 | 하늘에서 내리꽂는 빛기둥: 가는 선 → 굵은 기둥 → 바닥 섬광 → 사라짐 |
| `ult_divine_shield_0..3` | 48×48 | 4 | 90 | 예 | 중앙 | 무적 동안 몸을 감싸는 금빛 구체(테두리만) |
| `fx_faith_block_0..3` | 48×48 | 4 | 45 | 아니오 | 중앙 | 신앙으로 막는 순간: 앞에 금빛 방패 문양이 번쩍 |
| `fx_faith_gain_0..2` | 12×12 | 3 | 60 | 아니오 | 중앙 | 처치 때 주인공에게 날아오는 작은 금빛 점 |

## 3. 디자인 메모
- 성전사는 **"막고 버틴다"**가 핵심이므로 `fx_faith_block`이 가장 또렷해야 한다. 0프레임에 흰 방패 실루엣이 가장 크고, 1프레임에 금색 파편이 튄다.
- 빛기둥은 위에서 아래로 떨어지는 느낌이 있어야 한다: 0프레임 가는 세로선(예고), 1프레임 굵은 기둥(임팩트, 가장 밝음), 2프레임 바닥에 금빛 고리, 3~5 사라짐.
- 오라와 성역은 오래 깔리는 바닥 그림이다. **밝기를 낮게, 선 위주로** 그려 몬스터와 탄환이 잘 보이게 한다.
- 실제 종교 상징(십자가 등)은 쓰지 않는다. 태양, 방사형 빛, 날개 문양을 쓴다.

## 4. 생성 프롬프트
```
{STYLE}
holy hammer projectile sheet, 2 rows, image size 1536x1024,
row 1: a spinning silver war hammer with a gold band, 4 cells rotated 90 degrees each, 16x16 game pixels,
row 2: an evolved golden hammer with a short holy light trail, 4 cells, 24x24 game pixels
```
```
{FX_STYLE}
paladin holy effect sheet, 5 rows, image size 1536x1024, palette white, pale gold, gold, dark gold, no crosses or religious symbols, use sun and radial light motifs,
row 1: gold star-shaped hammer impact 4 cells 24x24, then a radial holy light burst 5 cells 64x64,
row 2: a flat golden aura ellipse on the ground seen from 3/4 top-down, hollow center, small light dots orbiting the rim, 4 cells 64x32,
row 3: a sun emblem sanctuary sigil on the ground, flat ellipse, lines slowly brightening and dimming, 4 cells 96x48,
row 4: a beam of light striking down from the sky, 6 cells 32x96 (thin warning line, thick beam, ground flash ring, fade),
row 5: a golden protective sphere outline 4 cells 48x48, a golden shield emblem flash blocking a hit 4 cells 48x48, small gold sparks 3 cells 12x12
```

## 5. 시트 파일과 추출
- 저장: `img/성전사 망치 스프라이트 시트.png`, `img/성전사 신성 이펙트 시트.png`
```python
"cls_paladin_hammer": dict(cells=True, file="성전사 망치", f=6, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
    R(("proj_hammer", 4)), R(("proj_hammer_evo", 4))]),
"cls_paladin_fx": dict(cells=True, file="성전사 신성", f=3, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
    R(("fx_hammer_hit", 4), ("fx_hammer_burst", 5)), R(("fx_holy_aura", 4), pv="b"), R(("skill_sanctuary", 4), pv="b"),
    R(("ult_divine_pillar", 6), pv="b"), R(("ult_divine_shield", 4), ("fx_faith_block", 4), ("fx_faith_gain", 3))]),
```

## 6. 코드 연결 (구현 때)
- 망치: 회전은 프레임으로, 진화면 `proj_hammer_evo` + 돌아올 때 `fx_hammer_burst`.
- 오라, 성역: 바닥 MultiMesh(`skills.gd`의 `ground`)에 그린다. 반경에 맞춰 키우되 **원본의 2배를 넘으면 큰 셀(96×48)을 쓴다**.
- 궁극기: 빛기둥은 `fx_over`, 무적 구체는 주인공 위 MultiMesh.

## 7. 확정 체크리스트
- [ ] 종교 상징이 없다
- [ ] 오라와 성역이 몬스터를 가리지 않을 만큼 어둡고 가운데가 비어 있다
- [ ] 신앙 방어 0프레임이 성전사 시트에서 가장 또렷하다
- [ ] 빛기둥 1프레임이 가장 밝다
