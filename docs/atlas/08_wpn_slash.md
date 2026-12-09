# 08. 광휘의 검격 `slash` + 진화 참수의 대검 `slash_evo`

상태: spec / 셀 48×48 (진화 96×96) / 24프레임 / 이펙트라 흰색 피격판 없음

## 1. 역할과 코드 사용처
- 플레이어가 **바라보는 방향으로 넓게 베는** 기본 무기. 쿨다운 1.05초(진화 0.75초). 레벨 4부터(진화는 항상) **반대쪽도 0.11초(진화 0.08초) 뒤에 한 번 더** 벱니다.
- `weapons.gd` `_do_slash()`가 `Arc` 객체를 만들고 `fx_slash_arc` **한 장을 확대**해서 그립니다. 폭 `half_w/15` 배율, 높이 0.85배, 알파 `1 - f²`로 사라집니다. 진화는 `GOLD` 틴트.
- 이 md의 그림은 **프레임 6장 애니메이션**으로 바꿔서 베기가 "그려지고, 번쩍이고, 흩어지는" 모션을 만듭니다.
- 이 무기는 게임에서 가장 자주 눈에 띄는 타격감의 핵심입니다. 첫 3프레임에 가장 많은 공을 들입니다.

## 2. 프레임 목록
피벗은 셀 중앙입니다. 호는 **오른쪽을 향하고**, 코드가 반대 방향은 가로 반전합니다.

| ID | 설명 | 크기 | 개수 |
|---|---|---|---|
| `fx_slash_arc_0..5` | 기본 베기(위에서 아래로 쓸어내림) | 48×48 | 6 |
| `fx_slash_arcb_0..5` | 반대쪽 추가 베기(아래에서 위로 쓸어올림) | 48×48 | 6 |
| `fx_slash_evo_0..5` | 진화 참수의 대검 | 96×96 | 6 |
| `fx_slash_wind_0..2` | 휘두를 때 주인공 뒤쪽 바람 선 | 48×48 | 3 |
| `fx_slash_hit_0..2` | 베인 적 위치의 임팩트 별 | 48×48 | 3 |
| **합계** | | | **24** |

색: 흰색 코어 `#ffffff` → 하늘색 `#a8d8ff` → 파랑 `#40a0f0` → 청색 `#2a60b0`. 진화는 흰색 → 금색 `#f8d040` → 주황 `#f08a28` → 붉은 불꽃 `#c02828`.
**기본 베기는 틴트가 없는 그림 그대로 쓰므로 색을 그림에 넣습니다.** (지금 코드의 `GOLD` 틴트는 진화 그림이 생기면 필요 없습니다.)

## 3. 모션 설계

### 3.1 기본 베기 `fx_slash_arc_0..5`
시간은 총 약 300ms입니다. 처음 2프레임이 짧고 강해야 합니다.

| 프레임 | 모양 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | **가장 큰 초승달 호.** 흰색 코어(두께 5px)와 하늘색 가장자리. 호의 끝이 오른쪽 아래로 길게 뻗음 | 임팩트. 가장 밝고 큼 | 40 |
| 1 | 호가 앞으로 밀려나가며 약간 얇아짐(두께 4px). 안쪽에 흰색 선 하나 더 | 스미어 | 50 |
| 2 | 호가 더 얇아지고 파란색으로. 호 끝에서 작은 불꽃 3개가 떨어져 나감 | 입자 분리 | 60 |
| 3 | 호가 끊어진 파란 조각 4~5개로 쪼개짐 | 소멸 시작 | 60 |
| 4 | 작은 점 6개가 호의 궤적을 따라 남음 | 잔상 | 60 |
| 5 | 점 2~3개만 남음 | 소멸 | 60 |

### 3.2 반대쪽 추가 베기 `fx_slash_arcb_0..5`
기본 베기와 **다른 각도**로 시각적 변화를 줍니다. 기본이 위→아래라면 이쪽은 **아래→위로 쓸어올리는** 호입니다(호의 열린 쪽이 반대).
프레임 구성과 시간은 3.1과 같습니다.

### 3.3 진화 참수의 대검 `fx_slash_evo_0..5` (96×96)
화면 절반을 가르는 거대한 검기입니다. 두 겹의 호가 있고 입자가 많습니다. 시간은 총 약 380ms.

| 프레임 | 모양 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | **거대한 이중 호.** 바깥 호는 금색, 안쪽 호는 흰색. 호 안쪽에 번쩍이는 흰 면(섬광). 붉은 불꽃 10개가 사방으로 튐 | 임팩트 + 섬광 | 50 |
| 1 | 이중 호가 앞으로 밀려나감, 호 뒤에 주황색 잔상 호가 하나 더 생김 | 스미어 | 60 |
| 2 | 바깥 호만 남고 붉은 불꽃이 호를 따라 흐름 | 불꽃 | 70 |
| 3 | 호가 금색 조각으로 쪼개지며 붉은 불씨가 위로 떠오름 | 소멸 시작 | 70 |
| 4 | 금색 조각이 작아지고 불씨만 가득 | 잔상 | 70 |
| 5 | 불씨 몇 개 | 소멸 | 60 |

### 3.4 바람 선 `fx_slash_wind_0..2`
검을 휘두르기 시작할 때 **주인공 뒤쪽**에 붙는 속도선입니다. 흰색과 하늘색의 가는 선 3~4줄이 왼쪽으로 흘러갑니다.
프레임 0 길고 밝음 → 1 짧아짐 → 2 점 몇 개. 각 50ms.

### 3.5 베기 임팩트 `fx_slash_hit_0..2`
**맞은 적 위에** 한 번씩 얹는 별 모양입니다. (`12_fx_hit.md`의 `fx_hit_slashmark`와 겹치지 않게, 이쪽은 **큰 십자 섬광**)
프레임 0 흰색 십자(가로 선이 세로 선보다 길다) + 중심 흰 점, 1 십자가 작아지고 하늘색, 2 점 4개로 흩어짐. 각 50ms.

## 4. 생성 프롬프트
이펙트는 마젠타 배경 위에 그립니다. 외곽선은 **쓰지 않습니다**(이펙트는 빛이므로). STYLE 중 "1 pixel dark outline" 문장은 지우고, 다음 `{FX_STYLE}`을 씁니다.

```
{FX_STYLE} =
pixel art, 16-bit dark fantasy game visual effect sheet, strict pixel grid where every game pixel is a solid square block,
crisp hard edges, no anti-aliasing, no soft glow, no blur, no gradients, no outline,
solid flat magenta background #FF00FF, evenly spaced cells, no text, no watermark,
limited palette, bright white core with colored edges, first frame the biggest and brightest
```

### 4.1 기본 베기 (6셀)
```
{FX_STYLE}
sword slash effect animation, 6 cells in a single row, 48x48 game pixels per cell,
a wide crescent arc facing right sweeping from top to bottom, white core with light blue edge and blue outer layer,
cell 1 biggest brightest crescent with a long tail, cell 2 pushed forward slightly thinner with an extra white inner line,
cell 3 thin blue with three small sparks falling off, cell 4 broken into 4-5 blue fragments,
cell 5 six tiny dots left along the trail, cell 6 two or three dots
```

### 4.2 반대쪽 베기 (6셀)
```
{FX_STYLE}
sword slash effect animation, 6 cells in a single row, 48x48 game pixels per cell,
a wide crescent arc facing right sweeping upward from the bottom, the opening of the crescent facing down, white core with light blue edge,
same fade as the first slash: biggest and brightest first, then thinner, fragments, dots, almost gone
```

### 4.3 진화 대검기 (6셀)
```
{FX_STYLE}
Evolved version of the attached sword slash: a gigantic double-layered crescent of white and gold energy with red-orange sparks,
6 cells in a single row, 96x96 game pixels per cell,
cell 1 a huge flash with outer gold arc and inner white arc and ten red sparks flying outward,
cell 2 pushed forward with an orange afterimage arc behind, cell 3 only the outer arc remaining with red fire flowing along it,
cell 4 breaking into gold fragments with red embers rising, cell 5 small fragments and many embers, cell 6 a few embers
```
(기준 이미지로 4.1의 확정 줄을 첨부합니다.)

### 4.4 바람 선 (3셀)
```
{FX_STYLE}
speed lines effect, 3 cells in a single row, 48x48 game pixels per cell,
thin white and light blue horizontal streak lines flowing to the left, cell 1 long and bright with four lines,
cell 2 shorter with three lines, cell 3 a few dots
```

### 4.5 베기 임팩트 (3셀)
```
{FX_STYLE}
slash impact flash effect, 3 cells in a single row, 48x48 game pixels per cell,
cell 1 a white cross-shaped flash, horizontal bar longer than the vertical bar, with a bright center dot,
cell 2 the cross smaller and light blue, cell 3 four small dots scattering
```

## 5. 후처리
1. 줄을 셀 수로 균등 분할하고 마젠타를 투명으로 바꿉니다.
2. 외곽선이 없으므로 **밝은 코어가 알파로 부드럽게 퍼지면 안 됩니다.** 모든 픽셀을 불투명으로, 색 단계는 4단계 이하로 정합니다.
3. 호의 **중심 위치**(호의 가장 안쪽 점)가 모든 프레임에서 같아야 합니다. 어긋나면 베기가 흔들려 보입니다.
4. nearest로 48×48(진화 96×96)까지 줄입니다.
5. `art/atlas_src/wpn_slash/{ID}.png`로 저장합니다.

## 6. 코드 연결 (23번에서 수정)
| 위치 | 지금 | 바꿀 내용 |
|---|---|---|
| `weapons.gd` `Arc` | 한 장을 확대, 알파 `1-f²` | `Arc`에 `t` 시간과 프레임 목록 보관. ms 표대로 프레임 전환, **알파는 1로 고정** |
| 크기 배율 | `ar.s = half_w/15` (32px 기준) | 48px 셀이므로 `half_w/22.5`로 보정해 판정 범위와 화면 크기를 맞춤. 진화는 96px 셀 기준 `half_w/45` |
| 틴트 | 진화에서 `GOLD` | 삭제(그림에 색이 있음) |
| 반대쪽 베기 | 같은 호를 반전 | `fx_slash_arcb` 사용 |
| 발동 | `g.sfx.swing()` | 같은 프레임에 `fx_slash_wind` 재생. 주인공은 `hero_atk_*`(01번)을 재생하고 **임팩트(atk_2) 시점에 판정과 호를 시작** |
| 적 피격 | 불꽃·피 파편 | 맞은 적마다 `fx_slash_hit`를 얹음. 한 베기에 4개 초과 금지(과부하 방지) |
| 아이콘 | `icon: fx_slash_arc` | 19번에서 `icon_slash`로 교체 |

## 7. 확정 체크리스트
- [ ] 기본, 반대쪽, 진화 3종 모두 첫 프레임이 가장 크고 밝다
- [ ] 호 중심이 프레임마다 같은 위치다
- [ ] 반투명 픽셀이 없고 색이 5단계 이하다
- [ ] 진화판이 기본판과 한눈에 구분된다(크기, 금색, 이중 호)
- [ ] 흰 배경이 아닌 어두운 던전 바닥(`#2a2630`)에 올렸을 때 읽힌다
- [ ] 주인공 베기 프레임 2(01번)와 임팩트 시점이 어울린다
