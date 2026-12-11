# 63. 기술 조준 가이드 (방향·범위 표시)

상태: spec / 그림 4장 / 아틀라스 아님

## 1. 역할과 코드 사용처
- 방향이 필요한 기술(대지가르기, 큰 화살, 망치 던지기, 방패 돌진, 불벽, 뼈 벽 등 12종, `actives.AIM_SHAPE`)은 버튼을 누르고 있으면 캐릭터에서 나가는 방향과 범위를 보여 주고, 끌어서 방향을 바꾼 뒤 손을 떼면 쓴다(리그 오브 레전드 방식).
- 지금은 선으로 그린다(`main._draw_aim`: 사각 테두리, 가운데 선, 화살촉, 사거리 원). 이 그림들이 있으면 그림으로 그린다. 없으면 지금 선 그대로(후보 규칙).
- 그림은 **검정 배경에 빛나는 모양**으로 받는다. 게임은 더하기(additive) 섞기로 그려서 검정은 사라지고 빛만 남는다. 그래서 배경을 지울 필요가 없다.
- 색은 흰색에 가까운 밝은 하늘색 한 가지로 받는다. 게임에서 직업·상태 색(준비 = 하늘색, 쿨타임 = 빨강)을 곱해 입힌다.
- 받으면 `godot/assets/ui/aim_<이름>.png`로 복사한다(줄이지 않는다).

| 순서 | 그림 | 저장할 파일 | 게임 파일 | 그리는 법 |
|---|---|---|---|---|
| 1 | 방향 띠 몸통 | `img/조준 가이드 띠.png` | `aim_band.png` | 캐릭터 발밑에서 기술 길이만큼 가로로 늘인다. 세로(폭)도 기술 폭에 맞춰 늘인다 |
| 2 | 화살촉 | `img/조준 가이드 화살촉.png` | `aim_head.png` | 띠 끝에 붙인다. 늘리지 않고 폭에 맞춰 같은 비율로 키운다 |
| 3 | 사거리 원 | `img/조준 가이드 사거리.png` | `aim_range.png` | 캐릭터 둘레, 기술 최대 거리 반지름 |
| 4 | 발밑 고리 | `img/조준 가이드 발밑.png` | `aim_origin.png` | 캐릭터 발밑, 띠가 시작하는 곳 |

## 2. 공통 규칙
- 위에서 내려다본 평면 그림. 원근·입체·그림자 없음.
- 순수 검정 배경 #000000. 빛나는 부분만 밝게. 글자, 테두리, 워터마크 없음.
- 도트 느낌은 게임과 맞추되 선은 깔끔하게: 굵은 바깥 테두리 + 아주 옅은 안쪽 채움 + 흐르는 무늬(룬, 빗금, 점선).
- 늘려 쓸 그림(1번)은 가로로 늘여도 어색하지 않게 무늬가 가로로 고르게 반복되어야 한다. 양 끝은 잘린 듯 평평하게.

## 3. 생성 프롬프트

### 1. 방향 띠 몸통
```
game UI skill aim indicator texture for a top-down mobile action game, flat top-down view, pixel art style with clean edges,
one long horizontal band shape filling the whole image width, like a targeting lane on the ground,
bright pale cyan-white glowing outline on the top and bottom edges (thick, 6 game pixels), very faint translucent fill inside,
inside the band a subtle repeating pattern of small chevron arrows pointing right, evenly spaced so the band can be stretched horizontally,
left and right ends cut flat and straight, no arrow head, no rounded ends,
image size 2048x512, band touches the left and right edges, equal black margin above and below,
pure black background #000000, single color glow only, no text, no frame, no watermark, no perspective, no shadow
```

### 2. 화살촉
```
game UI skill aim indicator arrow head for a top-down mobile action game, flat top-down view, pixel art style with clean edges,
one large triangular arrow head pointing right, the left side flat and open so it attaches to the end of a band,
bright pale cyan-white glowing thick outline (6 game pixels), very faint translucent fill inside, a small bright diamond spark at the tip,
image size 512x512, arrow head centered vertically, its flat left side touches the left edge of the image,
pure black background #000000, single color glow only, no text, no frame, no watermark, no perspective, no shadow
```

### 3. 사거리 원
```
game UI skill range circle for a top-down mobile action game, flat top-down view, pixel art style with clean edges,
one thin perfect circle ring showing the maximum skill range on the ground,
bright pale cyan-white glow, the ring made of evenly spaced short dashes with small rune marks every 45 degrees,
very faint translucent fill inside the circle, fading toward the center,
image size 1024x1024, circle centered, ring touching the image edges with a 16 pixel margin,
pure black background #000000, single color glow only, no text, no frame, no watermark, no perspective, no shadow
```

### 4. 발밑 고리
```
game UI aim origin marker for a top-down mobile action game, flat top-down view, pixel art style with clean edges,
one small magic circle placed under the character's feet: a solid inner ring, an outer ring of small runes, four short tick marks at the top, bottom, left and right,
bright pale cyan-white glow, very faint fill,
image size 512x512, circle centered with equal margins,
pure black background #000000, single color glow only, no text, no frame, no watermark, no perspective, no shadow
```
