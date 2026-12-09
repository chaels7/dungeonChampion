# 44. 정령 성장 모습 (`spirit_<id>_f2_idle`, `spirit_<id>_f3_idle`)

상태: spec / 성장 24×24, 각성 32×32 / 정령마다 4프레임 루프

## 1. 역할과 코드 사용처
- 정령은 유대 경험치로 Lv1~5까지 자란다(`Data.SPIRIT_XP`, 시련 `SPIRIT_GATE`). 모습은 3단계(`Data.spirit_form`):
  - Lv1~2 **아기**: 지금의 `spirit_<id>_idle`(33번, 16×16 요정). 코드가 작게(0.5~0.58배) 그린다.
  - Lv3~4 **성장**: `spirit_<id>_f2_idle`. 아기보다 키가 크고 몸이 또렷한 소년·소녀 정령.
  - Lv5 **각성**: `spirit_<id>_f3_idle`. 위엄 있는 성체(불사조, 파도의 여왕, 폭풍왕, 대지의 거인). 코드가 후광과 도는 불티를 더한다.
- 그림이 없으면 아기 그림을 키워서 쓴다(`spirit.gd` `body_scale`). 들어오면 코드 수정 없이 바뀐다.
- 이름: 불(불씨 꼬마 → 불꽃 정령 → 불사조 이그니스), 물(물방울 아기 → 샘의 정령 → 파도의 여왕 마리스), 바람(산들바람 꼬마 → 질풍의 정령 → 폭풍왕 실바), 대지(조약돌 아기 → 바위 정령 → 대지의 거인 테라곤).

## 2. 프레임 목록
| 시트 | 줄 | ID | 그림 |
|---|---|---|---|
| 성장 | 1 | `spirit_fire_f2_idle_0..3` | 불꽃 머리가 길어진 소년 정령, 팔에 불꽃 소매 |
| 성장 | 2 | `spirit_water_f2_idle_0..3` | 물결 치마를 입은 소녀 정령, 물방울 왕관이 커짐 |
| 성장 | 3 | `spirit_wind_f2_idle_0..3` | 깃털 날개가 커진 장난꾸러기 소년, 소용돌이 스카프 |
| 성장 | 4 | `spirit_earth_f2_idle_0..3` | 바위 갑옷을 두른 둥근 꼬마 골렘, 이끼 머리, 수정 셋 |
| 각성 | 1 | `spirit_fire_f3_idle_0..3` | 불사조: 날개를 편 불새, 꼬리 불꽃이 길게 흐름, 금빛 눈 |
| 각성 | 2 | `spirit_water_f3_idle_0..3` | 파도의 여왕: 물로 된 긴 머리와 드레스, 삼지창, 진주 왕관 |
| 각성 | 3 | `spirit_wind_f3_idle_0..3` | 폭풍왕: 구름 망토와 번개가 감도는 큰 날개, 바람 왕관 |
| 각성 | 4 | `spirit_earth_f3_idle_0..3` | 대지의 거인: 바위와 수정으로 된 듬직한 거인, 어깨에 이끼와 꽃 |

## 3. 생성 프롬프트
```
{STYLE}
four elemental spirits in their grown-up teen form, the same faces and colors as the attached baby spirit fairies but older and more defined, 4 rows, image size 1536x1024,
idle float animation 4 cells per row, 24x24 game pixels per cell, each spirit about 18 pixels tall:
row 1 fire spirit boy with long flame hair and flame sleeves, orange and red,
row 2 water spirit girl with a wave skirt and a bigger droplet crown, light blue,
row 3 wind spirit boy with larger feather wings and a swirling scarf, mint green,
row 4 earth spirit as a small round golem in rock armor with moss hair and three floating crystals, sand brown
```
```
{STYLE}
four awakened majestic elemental spirit lords, powerful and impressive, the same color themes as the attached spirits, 4 rows, image size 1536x1024,
idle float animation 4 cells per row, 32x32 game pixels per cell, each about 28 pixels tall, glowing:
row 1 a fire phoenix with spread wings and long flowing flame tail feathers, golden eyes,
row 2 a water queen with long hair and a dress made of flowing water, holding a trident, pearl crown, light blue,
row 3 a storm king with a cloud cape and large wings crackling with small lightning, a wind crown, mint green and white,
row 4 an earth giant made of rocks and crystals with moss and small flowers on the shoulders, sturdy and calm, sand brown
```

## 4. 시트 파일과 추출
- 저장: `img/정령 성장 모습.png`, `img/정령 각성 모습.png`
- `tools/extract.py`에 33번 `spirits`와 같은 모양으로 `spirit_forms2`(f=4), `spirit_forms3`(f=3) 키를 추가한다(rows는 위 표 순서). 공용 아틀라스.

## 5. 확정 체크리스트
- [ ] 아기 → 성장 → 각성이 같은 정령으로 보이면서 확실히 멋있어진다
- [ ] 각성 모습이 주인공 옆에서 너무 가리지 않는다(코드 배율 0.75)
