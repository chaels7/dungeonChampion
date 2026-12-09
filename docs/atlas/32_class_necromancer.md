# 32. 네크로맨서 기술 (뼈 창, 해골 병사, 시체 폭발, 사령의 군단, 시체)

상태: spec / 셀 8~96 / 약 50프레임
코드: 네크로맨서 직업은 **구현됨**. 지금은 기존 이펙트와 해골 몬스터 그림을 임시로 쓰고, 아래 ID가 아틀라스에 들어오면 자동으로 바뀐다(`skills.gd` `SPRITES`).

## 1. 역할
| 기술 | 내용 | ID |
|---|---|---|
| 뼈 창(시작 무기) | 가까운 적을 향해 직선으로 날아가며 여러 적을 관통 | `proj_bone_spear`, `fx_bone_hit` |
| 해골 병사 소환 | 시체에서 해골을 일으켜 함께 싸움 | `ally_skeleton_rise`, `ally_skeleton_walk`, `ally_skeleton_atk` |
| 진화: 해골 군주 | 더 크고 강한 해골, 수가 늘어남 | `ally_skeleton_lord_walk`, `ally_skeleton_lord_atk` |
| 시체 폭발 | 주변 시체를 터뜨려 범위 피해 | `fx_corpse_explode` |
| 사령의 군단(궁극기) | 8초간 해골 대군을 불러냄 | `ult_legion_rift` + 해골 병사 |
| 시체(고유 시스템) | 적이 죽은 자리에 잠시 남음 | `fx_corpse`, `fx_soul_wisp` |
| 뼈 방패(고유 시스템) | 맞으면 가까운 해골이 부서지며 대신 맞음 | `fx_bone_shield` |

### 네크로맨서 색 (27번과 같음)
영혼불 `#c8ffb0` / `#80f070` / `#3a8a3a`, 뼈 `#e8e0c8` / `#a89c80`, 그림자 `#1e2a22`. **보라색 금지**(적 강령사 색).

## 2. 프레임 목록
| ID | 셀 | 프레임 | ms | 루프 | 피벗 | 설명 |
|---|---|---|---|---|---|---|
| `proj_bone_spear_0..1` | 32×8 | 2 | 60 | 예 | 중앙 | 뼈 창(오른쪽이 앞). 뒤쪽에 초록 영혼 꼬리 |
| `fx_bone_hit_0..3` | 24×24 | 4 | 40 | 아니오 | 중앙 | 관통 타격: 뼈 파편과 초록 불티 |
| `ally_skeleton_rise_0..4` | 16×24 | 5 | 70 | 아니오 | 발바닥 | 땅에서 해골이 기어 나옴: 손 → 상반신 → 전신 → 눈에 초록 불 |
| `ally_skeleton_walk_0..3` | 16×16 | 4 | 90 | 예 | 발바닥 | **아군 해골**: 눈과 갈비뼈 사이에 초록 영혼불, 낡은 칼 |
| `ally_skeleton_atk_0..2` | 24×16 | 3 | 60 | 아니오 | 발바닥 | 칼 베기 |
| `ally_skeleton_lord_walk_0..3` | 24×24 | 4 | 90 | 예 | 발바닥 | 진화: 뼈 왕관과 큰 낫을 든 해골 군주 |
| `ally_skeleton_lord_atk_0..2` | 32×24 | 3 | 60 | 아니오 | 발바닥 | 낫 휘두르기 |
| `fx_corpse_0..1` | 16×8 | 2 | 400 | 예 | 발바닥 | 바닥의 시체 표식: 납작한 뼈 무더기 위로 초록 김이 피어오름 |
| `fx_soul_wisp_0..3` | 8×8 | 4 | 80 | 예 | 중앙 | 시체에서 주인공에게 날아가는 작은 영혼 |
| `fx_corpse_explode_0..5` | 64×64 | 6 | 45 | 아니오 | 중앙 | 시체 폭발: 초록 섬광 → 뼈 파편이 사방으로 → 초록 연기 |
| `ult_legion_rift_0..4` | 96×48 | 5 | 70 | 아니오 | 발바닥 | 바닥이 갈라지며 초록 빛이 솟는 균열(군단이 나오는 문) |
| `fx_bone_shield_0..3` | 32×32 | 4 | 50 | 아니오 | 중앙 | 뼈 방패: 해골이 부서지며 뼈 조각이 둥근 방패 모양으로 모였다가 초록 불티와 함께 흩어짐 |

## 3. 디자인 메모
- **아군 해골과 적 해골을 반드시 구분**한다. 적 해골(`mon_skeleton`, 뼈색 + 갈색 방패)과 다르게, 아군은 **눈과 가슴의 초록 영혼불**이 가장 먼저 보여야 한다. 몸 외곽에 1px 초록 테두리를 둘러도 좋다.
- 시체 표식은 화면에 수십 개가 동시에 깔린다. **작고 어둡게**(16×8, 밝은 픽셀은 김 부분 2~3개뿐) 그린다.
- 시체 폭발은 네크로맨서의 주력 타격감이다. 0프레임 초록 섬광이 가장 크고, 1~2프레임에 뼈 파편이 크게 튄다.

## 4. 생성 프롬프트
```
{STYLE}
necromancer ally sprite sheet, 4 rows, image size 1536x1024, no purple colors,
row 1: a bone spear projectile pointing right with a green soul trail 2 cells 32x8, then a skeleton crawling out of the ground 5 cells 16x24 (hand, torso, full body, eyes light up green),
row 2: a friendly skeleton warrior with green soul fire in the eyes and rib cage, rusty sword, walk 4 cells 16x16, slash 3 cells 24x16,
row 3: an evolved skeleton lord with a bone crown and a large scythe, green soul fire, walk 4 cells 24x24, scythe swing 3 cells 32x24,
row 4: a tiny flat bone pile corpse marker with a wisp of green vapor 2 cells 16x8, a tiny flying green soul 4 cells 8x8
```
```
{FX_STYLE}
necromancer effect sheet, 4 rows, image size 1536x1024, palette pale green, green, dark green, bone white, no purple,
row 1: bone shard impact with green embers 4 cells 24x24,
row 2: corpse explosion 6 cells 64x64 (green flash, bone shards flying outward, green smoke),
row 3: a ground rift opening with green light rising, flat ellipse 3/4 top-down, 5 cells 96x48,
row 4: bone shield, bone fragments snapping together into a round shield shape then shattering outward with green embers, 4 cells 32x32
```

## 5. 시트 파일과 추출
- 저장: `img/네크로맨서 해골 스프라이트 시트.png`, `img/네크로맨서 이펙트 시트.png`
```python
"cls_necro": dict(cells=True, file="네크로맨서 해골", f=5, K=0.54, labels=False, pv="b", colors=40, rgap=12, rows=[
    R(("proj_bone_spear", 2), ("ally_skeleton_rise", 5)), R(("ally_skeleton_walk", 4), ("ally_skeleton_atk", 3)),
    R(("ally_skeleton_lord_walk", 4), ("ally_skeleton_lord_atk", 3)), R(("fx_corpse", 2), ("fx_soul_wisp", 4))]),
"cls_necro_fx": dict(cells=True, file="네크로맨서 이펙트", f=3, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
    R(("fx_bone_hit", 4)), R(("fx_corpse_explode", 6)), R(("ult_legion_rift", 5), pv="b"), R(("fx_bone_shield", 4))]),
```
- `proj_bone_spear`, `fx_soul_wisp`의 피벗은 중앙이다. 추출 후 `meta.json`에서 확인한다.

## 6. 코드 연결 (구현 때)
- 해골 하수인은 엘프 늑대와 같은 아군 이동 코드를 쓴다(`skills.gd` `_update_wolves`를 일반화). 일어날 때 `ally_skeleton_rise` 1회.
- 시체 표식은 바닥 MultiMesh(`ground`). 최대 수를 정해(예: 120개) 오래된 것부터 지운다.

## 7. 확정 체크리스트
- [ ] 보라색이 없다
- [ ] 아군 해골이 적 해골과 한눈에 구분된다
- [ ] 시체 표식이 작고 어두워 수십 개가 깔려도 화면이 지저분하지 않다
- [ ] 시체 폭발 0프레임이 가장 밝다
