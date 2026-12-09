# 42. 스테이지 바닥 타일 (`godot/assets/floors/stage_<N>.png`)

상태: spec / 128×128 이음매 없는 타일 / 6장

## 1. 역할과 코드 사용처
- 스테이지마다 장소가 다르다(`Data.STAGES[].name`). 지금은 공용 바닥(`floor.png`)에 스테이지 색(`floor`)만 입힌다.
- `godot/assets/floors/stage_<N>.png`(N = 1~6)가 있으면 `main.start()`가 그 타일을 깔고 색은 입히지 않는다. 아틀라스에 넣지 않는 단독 이미지다.
- 128×128, 상하좌우가 이어지는 타일. 몬스터와 탄환이 잘 보이도록 **어둡고 대비가 낮게**. 기존 `floor.png`와 밝기를 맞춘다.

## 2. 목록
| N | 장소 | 그림 |
|---|---|---|
| 1 | 버려진 지하묘지 | 금 간 회색 돌바닥, 흩어진 뼈 조각 |
| 2 | 피의 도살장 | 붉게 얼룩진 나무판과 돌, 핏자국 |
| 3 | 독거미 늪 | 진흙과 이끼, 녹색 물웅덩이, 거미줄 조각 |
| 4 | 얼어붙은 성채 | 서리 낀 파란 돌판, 얼음 결정 |
| 5 | 용암 협곡 | 검은 현무암과 가는 용암 틈 |
| 6 | 마왕의 옥좌 | 붉은 융단 무늬가 섞인 검은 대리석 |

## 3. 생성 프롬프트 (장소마다 한 장)

### 1
```
{STYLE}
seamless tileable top-down dungeon floor texture, 128x128 game pixels, dark and low contrast so that monsters stay readable,
abandoned catacomb: cracked grey stone slabs with a few scattered bone fragments
```

### 2
```
{STYLE}
seamless tileable top-down dungeon floor texture, 128x128 game pixels, dark and low contrast so that monsters stay readable,
slaughterhouse: blood-stained wooden planks and stones with dried blood
```

### 3
```
{STYLE}
seamless tileable top-down dungeon floor texture, 128x128 game pixels, dark and low contrast so that monsters stay readable,
spider swamp: mud and moss with small green puddles and torn cobwebs
```

### 4
```
{STYLE}
seamless tileable top-down dungeon floor texture, 128x128 game pixels, dark and low contrast so that monsters stay readable,
frozen fortress: frosted blue stone tiles with small ice crystals
```

### 5
```
{STYLE}
seamless tileable top-down dungeon floor texture, 128x128 game pixels, dark and low contrast so that monsters stay readable,
lava canyon: black basalt with thin glowing lava cracks
```

### 6
```
{STYLE}
seamless tileable top-down dungeon floor texture, 128x128 game pixels, dark and low contrast so that monsters stay readable,
demon throne room: black marble with a faded red carpet pattern
```

## 4. 받은 뒤
- 128×128로 줄여 `godot/assets/floors/stage_<N>.png`로 저장하고 `cd godot && godot --headless --import`.
- 이음매가 보이면 이미지 편집기에서 반 칸 밀어 확인한다.
