# 33. 정령 4종 (불, 물, 바람, 대지)

상태: spec / 셀 8~64 / 약 50프레임

## 1. 역할과 코드 사용처
- 정령은 주인공 왼쪽 위(`spirit.gd` `update`)를 둥실 떠다니며 따라다닌다. 지금은 흰 원 세 겹(`fx_puff`)에 원소 색을 입혀 빛 구슬로 그린다.
- `spirit.gd` `setup`은 아틀라스에 **`spirit_{id}_idle`이 있으면 자동으로 그 그림을 쓴다**. 몸체 그림은 코드 수정 없이 바로 바뀐다.
- 공격 이펙트는 아래 "코드 연결"의 지점을 바꿔야 한다.

| 정령 | 하는 일 | 지금 임시 그림 | 바꿀 ID |
|---|---|---|---|
| 불 | 화염탄 → 폭발 | `es_fireball`, `fx_death_fire` + 선 고리 | `proj_spirit_fire`, `fx_spirit_fire_burst` |
| 물 | 주기적 회복 | `fx_heal` + 선 고리 | `fx_spirit_heal` |
| 바람 | 이동속도, 돌풍 밀치기 | `fx_slash_wind` + 선 고리 | `fx_spirit_gust` |
| 대지 | 공격을 막는 보호막 | `fx_guard` 색 입힘, `fx_ground_crack` | `fx_spirit_shield`, `fx_spirit_shield_break` |
| 선택 화면 | 정령 카드 아이콘 | `fx_puff`에 색 | `icon_spirit_fire/water/wind/earth` |

## 2. 프레임 목록
| ID | 셀 | 프레임 | ms | 루프 | 설명 |
|---|---|---|---|---|---|
| `spirit_fire_idle_0..3` | 16×16 | 4 | 125 | 예 | 작은 불꽃 요정: 불꽃 머리카락, 두 눈, 몸 아래가 불꽃으로 흩어짐 |
| `spirit_water_idle_0..3` | 16×16 | 4 | 125 | 예 | 물방울 요정: 반투명해 보이는 물방울 몸, 위에 작은 물결 왕관 |
| `spirit_wind_idle_0..3` | 16×16 | 4 | 125 | 예 | 바람 요정: 소용돌이 꼬리와 깃털 같은 날개 |
| `spirit_earth_idle_0..3` | 16×16 | 4 | 125 | 예 | 돌 요정: 둥근 돌 몸에 이끼, 작은 수정 두 개가 떠 있음 |
| `proj_spirit_fire_0..3` | 12×12 | 4 | 60 | 예 | 불 정령의 작은 화염탄(마법사 화염구보다 작고 붉은빛) |
| `fx_spirit_fire_burst_0..4` | 32×32 | 5 | 45 | 아니오 | 작은 화염 폭발 |
| `fx_spirit_heal_0..4` | 32×32 | 5 | 70 | 아니오 | 물방울이 주인공 위로 떨어져 퍼지는 회복 물결 |
| `fx_spirit_gust_0..4` | 64×64 | 5 | 50 | 아니오 | 주인공을 중심으로 바깥으로 퍼지는 바람 소용돌이(깃털 섞임) |
| `fx_spirit_shield_0..3` | 48×48 | 4 | 120 | 예 | 주인공 주위를 도는 돌 조각 3개 + 흙빛 테두리 |
| `fx_spirit_shield_break_0..3` | 48×48 | 4 | 45 | 아니오 | 보호막이 막고 깨질 때 돌 조각이 사방으로 튐 |
| `icon_spirit_fire/water/wind/earth` | 32×32 | 1 | - | - | 선택 화면 카드 아이콘(각 정령의 얼굴) |

## 3. 디자인 고정 사항
- 네 정령은 **같은 크기, 같은 귀여운 얼굴형**(큰 눈 두 점)을 공유하고 몸 재질만 다르다. 한 무리로 보여야 한다.
- 정령은 주인공보다 작아야 한다(16px 셀 안에 10~12px). 주인공보다 눈에 띄면 안 된다.
- 색은 `data.gd` `SPIRITS`의 색과 맞춘다: 불 `#ff8030`, 물 `#59b8ff`, 바람 `#80ff9e`, 대지 `#e6b360`.
- 대기 4프레임: 몸이 1px 위아래로 떠다니고, 불꽃/물결/소용돌이/수정이 한 단계씩 움직인다.

## 4. 생성 프롬프트
```
{STYLE}
four cute elemental spirit fairies sharing the same small round face with two big dot eyes, 4 rows, image size 1536x1024,
idle float animation 4 cells per row, 16x16 game pixels per cell, each spirit about 11 pixels tall:
row 1 fire spirit with flame hair and a body that fades into flames, orange and red,
row 2 water spirit with a droplet-shaped body and a tiny wave crown, light blue,
row 3 wind spirit with a swirling tail and small feather wings, mint green,
row 4 earth spirit with a round stone body, moss on top and two tiny floating crystals, sand brown
```
```
{FX_STYLE}
spirit attack effect sheet, 5 rows, image size 1536x1024,
row 1: a small red fire bolt 4 cells 12x12, a small fire burst 5 cells 32x32,
row 2: healing water droplets falling and spreading as a ripple 5 cells 32x32, light blue,
row 3: a wind vortex spreading outward from the center with small feathers 5 cells 64x64, mint green,
row 4: three stone chunks orbiting with an earthy outline, loop 4 cells 48x48, then the stones shattering outward 4 cells 48x48, sand brown
```
```
{STYLE}
four 32x32 game icons on magenta, front view faces of the fire, water, wind and earth spirit fairies, same style as the reference spirits
```

## 5. 시트 파일과 추출
- 저장: `img/정령 요정 스프라이트 시트.png`, `img/정령 공격 이펙트 시트.png`, `img/정령 아이콘.png`
```python
"spirits": dict(cells=True, file="정령 요정", f=6, K=0.54, labels=False, pv="c", colors=40, rgap=12, rows=[
    R(("spirit_fire_idle", 4)), R(("spirit_water_idle", 4)), R(("spirit_wind_idle", 4)), R(("spirit_earth_idle", 4))]),
"spirit_fx": dict(cells=True, file="정령 공격", f=3, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
    R(("proj_spirit_fire", 4), ("fx_spirit_fire_burst", 5)), R(("fx_spirit_heal", 5)), R(("fx_spirit_gust", 5)),
    R(("fx_spirit_shield", 4), ("fx_spirit_shield_break", 4))]),
"spirit_icons": dict(cells=True, file="정령 아이콘", f=5, K=0.54, labels=False, pv="c", colors=48, rows=[
    R(ids=["icon_spirit_fire", "icon_spirit_water", "icon_spirit_wind", "icon_spirit_earth"], groups=[("x", 4)])]),
```

## 6. 코드 연결
- 몸체: 자동(`spirit_{id}_idle`). 정령 그림은 오른쪽을 보게 그리고, 코드가 주인공이 보는 방향에 맞춰 뒤집는다.
- 불: `_shoot`/`render`의 `es_fireball` → `proj_spirit_fire`, `_explode`의 `fx_death_fire` → `fx_spirit_fire_burst`.
- 물: `update`의 `_heal_fx()` 옆에 `fx_spirit_heal`. 바람: `_gust`의 `fx_slash_wind` → `fx_spirit_gust`(원본 배율 그대로, 선 고리는 유지).
- 대지: `render`의 `fx_guard` → `fx_spirit_shield`, `absorb`의 `fx_ground_crack` → `fx_spirit_shield_break`.
- 선택 화면: `main.gd` `_open_spirits`의 `"icon": "fx_puff"` → `icon_spirit_{id}`(있을 때).

## 7. 확정 체크리스트
- [ ] 네 정령이 같은 얼굴형, 같은 크기
- [ ] 정령이 주인공보다 작고 덜 눈에 띈다
- [ ] 색이 `SPIRITS` 색과 맞는다
