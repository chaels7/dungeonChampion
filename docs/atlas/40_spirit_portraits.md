# 40. 정령 대화 초상화 (`portrait_spirit_<id>`)

상태: spec / 셀 96×96 / 4프레임

## 1. 역할과 코드 사용처
- 정령은 판 중에 아주 드물게 만난다(2분 이후 1분마다 8%). 다가가면 대화 창(`ui.spirit_talk`)이 열리고, 정령 초상화가 오른쪽, 주인공 초상화(`portrait_<직업>`)가 왼쪽에 나온다.
- `portrait_spirit_<id>`가 있으면 그것, 없으면 `icon_spirit_<id>`(32×32)를 키워 쓴다.
- 33번 정령 요정과 같은 얼굴(둥근 얼굴, 큰 점 눈)을 크게 그린 가슴 위 초상화. 말을 거는 느낌으로 살짝 왼쪽(주인공 쪽)을 본다.

## 2. 프레임 목록
| ID | 그림 |
|---|---|
| `portrait_spirit_fire` | 불꽃 머리카락, 장난스럽고 자신만만한 표정, 주황-빨강 |
| `portrait_spirit_water` | 물방울 몸, 작은 물결 왕관, 다정한 미소, 하늘색 |
| `portrait_spirit_wind` | 소용돌이 꼬리, 깃털 날개, 장난꾸러기 웃음, 민트색 |
| `portrait_spirit_earth` | 둥근 돌 몸, 이끼 모자, 떠 있는 수정 두 개, 차분한 표정, 모래색 |

## 3. 생성 프롬프트
```
{STYLE}
four dialogue portraits of cute elemental spirit fairies, 1 row of 4, image size 1536x1024, magenta background,
96x96 game pixels per portrait, bust shot, the same round face with two big dot eyes as the attached spirit sheet, looking slightly to the left,
1 fire spirit with flame hair and a playful confident grin, orange and red,
2 water spirit with a droplet body and a tiny wave crown, a gentle smile, light blue,
3 wind spirit with a swirling tail and small feather wings, a mischievous laugh, mint green,
4 earth spirit with a round stone body, moss on top and two floating crystals, a calm wise look, sand brown
```

## 4. 시트 파일과 추출
- 저장: `img/정령 초상화.png`
- `tools/extract.py`에 `spirit_portraits` 키: `R(("portrait_spirit_fire", 1), ("portrait_spirit_water", 1), ("portrait_spirit_wind", 1), ("portrait_spirit_earth", 1))`. 공용 아틀라스.

## 5. 확정 체크리스트
- [ ] 4장이 33번 정령과 같은 얼굴로 보인다
- [ ] 대화 창 150px 칸에서 또렷하다
