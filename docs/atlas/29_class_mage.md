# 29. 마법사 기술 (원소 구, 화염구, 서리 고리, 메테오, 원소 반응)

상태: spec / 셀 12~64 / 약 70프레임

## 1. 역할과 코드 사용처
| 기술 | 코드 | 지금 쓰는 임시 그림 | 바꿀 ID |
|---|---|---|---|
| 원소 구(시작 무기, 구현됨, 임시 그림) | 불→얼음→번개 순서로 쏘는 구 | 없음 | `proj_orb_fire/ice/shock`, `fx_orb_pop_*` |
| 화염구 | `skills.gd` `_fireballs` | 적 탄환 `es_fireball`(색이 같아 헷갈림) | `proj_fireball` |
| 불길 바닥 | `skills.gd` `_update_patches` | `fx_death_fire` 반복 | `fx_fire_patch` |
| 서리 고리 | `skills.gd` `_frost` | 선 고리 | `fx_frost_ring` |
| 메테오(궁극기) | `skills.gd` `_update_ult` | `es_fireball` 확대 + `fx_death_fire` | `ult_meteor`, `ult_meteor_hit` |
| 원소 상태 표시(구현됨, 임시 그림) | 적 머리 위에 붙는 표식 | 없음 | `fx_status_fire/ice/shock` |
| 원소 반응(구현됨, 임시 그림) | 다른 원소로 연달아 맞히면 폭발 | 없음 | `fx_react_steam`, `fx_react_overload`, `fx_react_supercond` |

### 원소 색 (모든 마법사 그림 공통, 24번 지팡이 보석과 같은 색)
| 원소 | 밝은 | 중간 | 어두운 |
|---|---|---|---|
| 불 | `#fff0a0` | `#f08a28` | `#c02828` |
| 얼음 | `#ffffff` | `#40c8f0` | `#2a6ab0` |
| 번개 | `#ffffff` | `#f8e040` | `#b08a20` |

## 2. 프레임 목록
| ID | 셀 | 프레임 | ms | 루프 | 설명 |
|---|---|---|---|---|---|
| `proj_orb_fire_0..3` | 16×16 | 4 | 60 | 예 | 불 구: 빙글빙글 도는 불꽃 공 |
| `proj_orb_ice_0..3` | 16×16 | 4 | 60 | 예 | 얼음 구: 각진 결정이 도는 공 |
| `proj_orb_shock_0..3` | 16×16 | 4 | 50 | 예 | 번개 구: 지직거리는 전기 공 |
| `fx_orb_pop_fire_0..3` | 32×32 | 4 | 45 | 아니오 | 불 구 착탄 폭발 |
| `fx_orb_pop_ice_0..3` | 32×32 | 4 | 45 | 아니오 | 얼음 파편 터짐 |
| `fx_orb_pop_shock_0..3` | 32×32 | 4 | 40 | 아니오 | 전기 방전 |
| `proj_fireball_0..3` | 16×16 | 4 | 50 | 예 | 플레이어 화염구(적 탄환과 다르게 **노란 심지 + 금색 테두리**) |
| `proj_fireball_evo_0..3` | 24×24 | 4 | 45 | 예 | 지옥불: 해골 모양 불꽃 |
| `fx_fire_patch_0..3` | 32×16 | 4 | 90 | 예 | 바닥 불길(낮은 불꽃 3~4개) |
| `fx_frost_ring_0..4` | 64×64 | 5 | 55 | 아니오 | 퍼지는 얼음 고리 + 얼음 파편 |
| `ult_meteor_0..2` | 32×48 | 3 | 60 | 예 | 떨어지는 운석: 불타는 바위 + 긴 불꽃 꼬리(오른쪽 위 → 왼쪽 아래 대각선) |
| `ult_meteor_hit_0..5` | 64×48 | 6 | 50 | 아니오 | 착탄: 섬광 → 불기둥 → 분화구 + 튀는 돌 |
| `fx_status_fire_0..3` | 12×12 | 4 | 90 | 예 | 적 머리 위 작은 불꽃 표식 |
| `fx_status_ice_0..3` | 12×12 | 4 | 120 | 예 | 작은 눈송이 표식 |
| `fx_status_shock_0..3` | 12×12 | 4 | 60 | 예 | 작은 번개 표식 |
| `fx_react_steam_0..5` | 64×64 | 6 | 50 | 아니오 | **증기 폭발**(불+얼음): 흰 증기 버섯구름 |
| `fx_react_overload_0..5` | 64×64 | 6 | 45 | 아니오 | **과부하**(불+번개): 주황과 노랑이 섞인 전기 폭발 |
| `fx_react_supercond_0..4` | 48×48 | 5 | 50 | 아니오 | **초전도**(얼음+번개): 파란 전기 고리가 안쪽으로 수축 |

## 3. 모션 설계
- **원소 구 3종**은 같은 크기, 같은 밝기여야 한다. 색과 모양(둥근 불꽃 / 각진 결정 / 지그재그 전기)만 다르다. 화면에서 지금 어떤 원소가 나갔는지 한눈에 보여야 한다.
- **반응 3종은 일반 착탄보다 확실히 커야** 한다(64px). 0프레임은 흰 섬광, 1~2프레임에 원소 색이 가장 크게 퍼지고, 3~5프레임에서 잔해만 남는다.
- **상태 표식**은 적 머리 위 4~6px 높이에 뜬다. 몬스터를 가리지 않게 12px 안에서 작게.
- **메테오**는 날아오는 동안 계속 보이므로 꼬리가 길어야 속도감이 난다. 착탄 0프레임이 메테오 시트에서 가장 밝다.

## 4. 생성 프롬프트
```
{FX_STYLE}
mage projectile sheet, 5 rows, image size 1536x1024, 16x16 game pixels per cell, 4 cells per row:
row 1 a spinning orange fire orb, row 2 a spinning cyan ice crystal orb with sharp facets, row 3 a crackling yellow lightning orb with zigzag sparks,
row 4 a player fireball with a yellow core and gold rim and a short tail, row 5 evolved hellfire skull-shaped flame 24x24
```
```
{FX_STYLE}
mage impact effect sheet, 5 rows, image size 1536x1024,
row 1: three small impact bursts, 4 cells each, 32x32: orange fire burst, cyan ice shard burst, yellow electric discharge,
row 2: a low burning ground fire patch loop, 4 cells, 32x16, plus an expanding ice ring with frost shards, 5 cells, 64x64,
row 3: elemental reaction explosions, 64x64: steam explosion 6 cells (white mushroom of steam with orange core), overload 6 cells (orange and yellow electric blast),
row 4: superconduct 5 cells 48x48 (blue electric ring collapsing inward), then three tiny status icons 12x12, 4 cells each: flame, snowflake, lightning bolt
```
```
{STYLE}
falling meteor sprite, 3 cells, 32x48 game pixels, a burning rock with a long fire tail pointing up-right, falling down-left diagonally;
then meteor impact 6 cells, 64x48 game pixels, 3/4 top-down: white flash, fire column, crater with flying rocks, smoke
```

## 5. 시트 파일과 추출
- 저장: `img/마법사 투사체 시트.png`, `img/마법사 착탄 반응 시트.png`, `img/메테오 시트.png`
```python
"cls_mage_proj": dict(cells=True, file="마법사 투사체", f=6, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
    R(("proj_orb_fire", 4)), R(("proj_orb_ice", 4)), R(("proj_orb_shock", 4)), R(("proj_fireball", 4)), R(("proj_fireball_evo", 4))]),
"cls_mage_fx": dict(cells=True, file="마법사 착탄 반응", f=3, K=0.54, labels=False, pv="c", colors=40, rgap=12, rows=[
    R(("fx_orb_pop_fire", 4), ("fx_orb_pop_ice", 4), ("fx_orb_pop_shock", 4)),
    R(("fx_fire_patch", 4), ("fx_frost_ring", 5)),
    R(("fx_react_steam", 6), ("fx_react_overload", 6)),
    R(("fx_react_supercond", 5), ("fx_status_fire", 4), ("fx_status_ice", 4), ("fx_status_shock", 4))]),
"cls_mage_meteor": dict(cells=True, file="메테오", f=4, K=0.54, labels=False, pv="c", colors=40, rgap=12, rows=[
    R(("ult_meteor", 3)), R(("ult_meteor_hit", 6), pv="b")]),
```

## 6. 코드 연결 (그림이 들어온 뒤)
- `skills.gd` `_init`: `fb_uvs`를 `es_fireball` → `proj_fireball`(진화 `proj_fireball_evo`).
- `_update_patches`: `fx_death_fire` → `fx_fire_patch`(루프, 남은 시간 동안).
- `_frost`: 선 고리는 그대로 두고 `fx_frost_ring` 1개를 겹친다(배율 1 이하, 확대 금지).
- 메테오: `render`의 낙하 그림 → `ult_meteor`, 착탄 `fx_death_fire` → `ult_meteor_hit`.
- 원소 구, 상태 표식, 반응은 마법사 고유 시스템 구현 때 연결. **도트 그림을 3배 넘게 키우지 않는다**(커지면 사각형 덩어리로 보인다).

## 7. 확정 체크리스트
- [ ] 원소 구 3종이 같은 크기와 밝기
- [ ] 플레이어 화염구가 적 화염탄(`es_fireball`)과 나란히 놓고 구분된다
- [ ] 반응 이펙트가 일반 착탄보다 확실히 크다
- [ ] 상태 표식이 12px 안에 들어간다
