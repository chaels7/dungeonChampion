# 09. 회전 검 `orbit` + 진화 칼날 폭풍 `orbit_evo`

상태: spec / 셀 16×24 (진화 24×32) / 16프레임 / 이펙트라 흰색 피격판 없음

## 1. 역할과 코드 사용처
- 주인공 주위를 도는 검입니다. 쿨다운 없이 항상 돌며 닿는 적에게 0.32초(진화 0.2초)마다 피해를 줍니다.
- `weapons.gd` `_update_orbit()`: 검 개수 `2 + lvl/2`(진화 8개), 반지름 82px(진화 104px), 각속도 `3.2 + 0.25*lvl` rad/s(진화 1.3배). `proj_orbit_blade` **한 장**을 `a + π/2` 각도로 회전시켜 그립니다.
- 이 md는 검에 **반짝임 4프레임**과 **꼬리 잔상**을 더해, 도는 모습이 "갈아버리는" 느낌이 나게 합니다. 검이 한꺼번에 8개까지 보이므로 **프레임이 달라도 실루엣이 같아야** 합니다.

## 2. 프레임 목록
검은 **위쪽을 가리키게** 그립니다(날 끝이 위). 코드가 회전합니다. 피벗은 **검의 손잡이 쪽 아래에서 1/3 지점**이 아니라 셀 중앙입니다(회전 중심을 단순하게).

| ID | 설명 | 크기 | 개수 |
|---|---|---|---|
| `proj_orbit_blade_0..3` | 기본 검, 날 위를 하이라이트가 지나감 | 16×24 | 4 |
| `fx_orbit_trail_0..3` | 기본 검 뒤쪽 휘어진 꼬리(잔상 호) | 24×24 | 4 |
| `proj_orbit_blade_evo_0..3` | 진화 대검, 불꽃에 휩싸임 | 24×32 | 4 |
| `fx_orbit_trail_evo_0..3` | 진화 꼬리(불꽃 궤적) | 32×32 | 4 |
| **합계** | | | **16** |

## 3. 모션 설계

### 3.1 기본 검 `proj_orbit_blade_0..3` (루프, 프레임당 70ms)
검의 모양은 **고정**이고 **반짝이는 광택이 날을 따라 이동**합니다. 몸통 형태가 바뀌면 여러 개가 겹칠 때 어지럽습니다.

| 프레임 | 하이라이트 위치 | 설명 |
|---|---|---|
| 0 | 날 밑동 | 흰색 하이라이트가 가드 위, 가드는 금색 |
| 1 | 날 중간 아래 | 하이라이트가 위로 이동 |
| 2 | 날 중간 위 | 하이라이트가 가장 길고 밝음 |
| 3 | 날 끝 | 끝에 흰 점 하나, 날 전체는 가장 어두움 |

디자인: 짧은 강철 검, 날 `#c8d0d8`, 하이라이트 `#ffffff`, 음영 `#6a7280`, 가드 금색 `#f8d040`, 손잡이 갈색 `#6a4018`. 외곽선 `#14101c` 1px.

### 3.2 기본 꼬리 `fx_orbit_trail_0..3` (루프, 70ms)
검이 지나간 **궤적의 일부**를 보여주는 초승달 모양입니다. 호는 검이 가는 방향의 **반대쪽**으로 휘어집니다(도는 중심 방향으로 곡률).
프레임 0 흰색에 가까운 하늘색 호(가장 밝음), 1 얇아짐, 2 끊어진 호, 3 점선. 4프레임이 루프되도록 프레임 3→0 전환에서 호가 다시 생기는 것처럼 보이게 합니다.

### 3.3 진화 대검 `proj_orbit_blade_evo_0..3` (루프, 60ms)
**불꽃이 날을 감싸는** 큰 검입니다. 검 자체의 형태는 고정이고 불꽃만 위로 흔들립니다.

| 프레임 | 불꽃 | 설명 |
|---|---|---|
| 0 | 불꽃이 왼쪽으로 기울고 중간 크기 | 날에 금색 룬 문양이 3개 빛남 |
| 1 | 불꽃이 위로 솟고 가장 큼 | 룬이 가장 밝음 |
| 2 | 불꽃이 오른쪽으로 기움 | 룬이 약해짐 |
| 3 | 불꽃이 작아지고 불씨가 날아감 | 불씨 3개가 날 위쪽으로 |

색: 날 `#e8f0f8`, 룬 `#f8d040`, 불꽃 `#f08a28` / `#f8e030`, 가장자리 붉은색 `#c02828`.

### 3.4 진화 꼬리 `fx_orbit_trail_evo_0..3`
불꽃 궤적입니다. 프레임 0 주황과 노랑의 굵은 호, 1 호 끝에서 불씨가 떨어져 나감, 2 호가 가늘어지고 붉어짐, 3 불씨만 남음. 70ms.

## 4. 생성 프롬프트
{FX_STYLE}은 `08_wpn_slash.md` 4장에 있습니다. 검은 외곽선을 쓰므로 **STYLE**을, 꼬리는 `{FX_STYLE}`을 씁니다.

### 4.1 기본 검 (4셀)
```
{STYLE}
a single short steel sword pointing straight up, gold crossguard, brown grip, 4 animation cells in a single row, 16x24 game pixels per cell,
the sword shape is identical in every cell, only a bright white highlight travels along the blade:
cell 1 highlight at the base of the blade, cell 2 lower middle, cell 3 upper middle and longest, cell 4 a single white dot at the tip
```

### 4.2 기본 꼬리 (4셀)
```
{FX_STYLE}
crescent motion trail effect, 4 cells in a single row, 24x24 game pixels per cell,
a curved arc trail, cell 1 bright near-white light blue arc, cell 2 thinner arc, cell 3 broken arc segments, cell 4 dotted line
```

### 4.3 진화 대검 (4셀)
```
{STYLE}
Evolved version of the attached short sword: a longer greatsword wrapped in orange flames with three glowing gold runes on the blade,
4 animation cells in a single row, 24x32 game pixels per cell, the sword shape identical in every cell, only the flames and runes animate:
cell 1 flames leaning left with medium size, cell 2 flames shooting up and biggest with the brightest runes,
cell 3 flames leaning right with dimmer runes, cell 4 smaller flames with three embers flying up
```
(기준 이미지로 4.1 확정 줄을 첨부합니다.)

### 4.4 진화 꼬리 (4셀)
```
{FX_STYLE}
fire trail effect, 4 cells in a single row, 32x32 game pixels per cell,
cell 1 a thick curved arc of orange and yellow flame, cell 2 the arc with embers breaking off its end,
cell 3 a thinner red arc, cell 4 only embers
```

## 5. 후처리
1. 01~08번과 같은 절차입니다.
2. 검 4프레임의 **외곽선 실루엣이 완전히 같아야** 합니다. 다르면 가장 마음에 드는 프레임의 실루엣을 복사해 하이라이트만 다시 칠합니다.
3. 검은 셀 중앙에 세로로 놓고, 날 끝이 위쪽 경계에서 1px 떨어지게 합니다.
4. `art/atlas_src/wpn_orbit/{ID}.png`로 저장합니다.

## 6. 코드 연결 (23번에서 수정)
| 위치 | 지금 | 바꿀 내용 |
|---|---|---|
| `weapons.gd` `_render()` | `uv_blade` 한 장 | 시간으로 프레임 선택. **검마다 시작 프레임을 어긋나게**(`b % 4`) 해서 반짝임이 한꺼번에 깜빡이지 않게 함 |
| 꼬리 | 없음 | 검마다 뒤에 `fx_orbit_trail`을 먼저 그림. 개수가 8개라면 최대 16 인스턴스 |
| 진화 | 같은 그림을 1.1배 | `blade_evo`와 `trail_evo`로 교체. 판정 반지름 `br 26`과 그림 크기를 맞춤 |
| 검과 적 | 판정만 | 맞은 적 위치에 `12_fx_hit.md`의 `fx_hit_spark`를 얹음(0.32초에 한 번만이라 부담 적음) |
| 아이콘 | `icon: proj_orbit_blade` | 19번 `icon_orbit_blade`로 교체 |

## 7. 확정 체크리스트
- [ ] 검 4프레임의 실루엣이 같다
- [ ] 검 8개를 원형으로 배치해 돌려도 어지럽지 않다
- [ ] 기본 꼬리가 도는 방향에 맞는 곡률이다
- [ ] 진화판이 기본판보다 크고 불꽃이 있어 한눈에 구분된다
- [ ] 16px 크기로 줄여도 검 모양이 읽힌다
- [ ] 반투명 픽셀이 없다
