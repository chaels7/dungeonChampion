# 63. 기술 조준 가이드 (방향·범위 표시, 움직이는 그림)

상태: spec / 그림 7장 / 아틀라스 아님

## 1. 역할과 코드 사용처
- 방향이 필요한 기술(대지가르기, 큰 화살, 망치 던지기, 방패 돌진, 불벽, 뼈 벽 등 12종, `actives.AIM_SHAPE`)은 버튼을 누르고 있으면 캐릭터에서 나가는 방향과 범위를 보여 주고, 끌어서 방향을 바꾼 뒤 손을 떼면 쓴다(리그 오브 레전드 방식).
- 지금은 선으로 그린다(`main._draw_aim`). 이 그림들이 있으면 그림으로 그린다(`skills.AimNode`). 없으면 선 그대로(후보 규칙).
- **가이드는 움직여야 한다**(2026-12-11 사용자 요청). 생성기는 프레임마다 모양을 똑같이 유지하기 어려워서, 그림을 **층으로 나눠** 받고 움직임은 코드가 만든다:
  - 띠 테두리(고정) 위로 화살표 무늬 타일이 기술 방향으로 **흐른다**(가로로 끝없이 이어 붙여 흘림).
  - 화살촉은 크기·밝기가 **고동친다**.
  - 사거리 원은 천천히 **돈다**.
  - 발밑은 안쪽 고리와 바깥 룬 고리가 서로 **반대로 돌고**, 처음 누를 때 크게 퍼졌다가 자리 잡는다.
  - 띠 끝의 불꽃만 **프레임 시트**(8칸)로 받아 돌린다.
- 그림은 **검정 배경에 빛나는 모양**으로 받는다. 게임은 더하기(additive) 섞기로 그려서 검정은 사라지고 빛만 남는다. 배경을 지울 필요가 없다.
- 색은 흰색에 가까운 밝은 하늘색 한 가지로 받는다. 게임에서 기술 색을 곱해 입힌다.
- 받으면 `godot/assets/ui/aim_<이름>.png`로 복사한다(줄이지 않는다).

| 순서 | 그림 | 저장할 파일 | 게임 파일 | 움직임 |
|---|---|---|---|---|
| 1 | 띠 테두리 | `img/조준 가이드 띠.png` | `aim_band.png` | 고정. 기술 길이·폭에 맞춰 늘인다 |
| 2 | 띠 흐름 무늬 | `img/조준 가이드 흐름.png` | `aim_flow.png` | 가로로 이어 붙여 기술 방향으로 흐른다(초당 무늬 한 칸 반) |
| 3 | 화살촉 | `img/조준 가이드 화살촉.png` | `aim_head.png` | 크기 ±6%, 밝기 고동(초당 2.5번) |
| 4 | 사거리 원 | `img/조준 가이드 사거리.png` | `aim_range.png` | 천천히 돈다(10초에 한 바퀴) |
| 5 | 발밑 안쪽 고리 | `img/조준 가이드 발밑.png` | `aim_origin.png` | 시계 방향으로 돈다, 처음 누를 때 1.6배에서 줄어들며 나타남 |
| 6 | 발밑 룬 고리 | `img/조준 가이드 룬.png` | `aim_runes.png` | 반시계 방향으로 돈다 |
| 7 | 끝 불꽃 시트 | `img/조준 가이드 불꽃.png` | `aim_spark.png` | 8칸 가로 시트, 초당 12프레임으로 반복 |

## 2. 공통 규칙
- 위에서 내려다본 평면 그림. 원근·입체·그림자 없음.
- 순수 검정 배경 #000000. 빛나는 부분만 밝게. 글자, 테두리 틀, 워터마크 없음.
- 도트 느낌은 게임과 맞추되 선은 깔끔하게.
- 돌릴 그림(4, 5, 6)은 정확한 원, 정가운데. 돌려도 어색하지 않게 무늬가 둘레를 따라 고르게 반복된다.
- 흘릴 그림(2)은 왼쪽 끝과 오른쪽 끝이 **정확히 이어져야** 한다(이음매 없는 타일).
- 시트(7)는 8칸이 같은 크기, 같은 중심. 칸 사이 경계선 없음.

## 3. 생성 프롬프트

### 1. 띠 테두리
```
game UI skill aim indicator texture for a top-down mobile action game, flat top-down view, pixel art style with clean edges,
one long horizontal band shape filling the whole image width, like a targeting lane on the ground,
bright pale cyan-white glowing outline on the top and bottom edges (thick, 6 game pixels), very faint translucent fill inside that is slightly brighter near the edges,
no pattern inside the band, plain and empty inside,
left and right ends cut flat and straight, no arrow head, no rounded ends,
image size 2048x512, band touches the left and right edges, equal black margin above and below,
pure black background #000000, single color glow only, no text, no frame, no watermark, no perspective, no shadow
```

### 2. 띠 흐름 무늬 (이음매 없는 타일)
```
seamless horizontally tileable texture for a game UI aim lane, flat top-down view, pixel art style with clean edges,
a single row of three evenly spaced chevron arrows pointing right, bright pale cyan-white glow, each chevron fading from bright tip to faint tail,
the pattern must tile perfectly: the left edge continues exactly into the right edge, equal spacing including across the edge,
image size 1024x256, chevrons vertically centered and about 60% of the image height,
pure black background #000000, single color glow only, no text, no frame, no watermark, no perspective, no shadow
```

### 3. 화살촉
```
game UI skill aim indicator arrow head for a top-down mobile action game, flat top-down view, pixel art style with clean edges,
one large triangular arrow head pointing right, the left side flat and open so it attaches to the end of a band,
bright pale cyan-white glowing thick outline (6 game pixels), very faint translucent fill inside, a small bright diamond spark at the tip,
image size 512x512, arrow head centered vertically, its flat left side touches the left edge of the image,
pure black background #000000, single color glow only, no text, no frame, no watermark, no perspective, no shadow
```

### 4. 사거리 원
```
game UI skill range circle for a top-down mobile action game, flat top-down view, pixel art style with clean edges,
one thin perfect circle ring showing the maximum skill range on the ground,
bright pale cyan-white glow, the ring made of evenly spaced short dashes with small rune marks every 45 degrees, rotationally symmetric,
very faint translucent fill inside the circle, fading toward the center,
image size 1024x1024, perfect circle exactly centered, ring touching the image edges with a 16 pixel margin,
pure black background #000000, single color glow only, no text, no frame, no watermark, no perspective, no shadow
```

### 5. 발밑 안쪽 고리
```
game UI aim origin marker for a top-down mobile action game, flat top-down view, pixel art style with clean edges,
one small magic circle under the character's feet: a solid bright inner ring and four short tick marks at the top, bottom, left and right, plus four small triangles pointing outward between them,
rotationally symmetric, bright pale cyan-white glow, very faint fill,
image size 512x512, perfect circle exactly centered with equal margins,
pure black background #000000, single color glow only, no text, no frame, no watermark, no perspective, no shadow
```

### 6. 발밑 룬 고리
```
game UI rotating rune ring for a top-down mobile action game, flat top-down view, pixel art style with clean edges,
one thin circular band of small glowing magic runes evenly spaced all the way around, the center completely empty,
rotationally symmetric, bright pale cyan-white glow,
image size 512x512, ring exactly centered, outer edge 24 pixels from the image edges, ring thickness about 12% of the image,
pure black background #000000, single color glow only, no readable letters, no text, no frame, no watermark, no perspective, no shadow
```

### 7. 끝 불꽃 시트 (8칸)
```
game UI effect sprite sheet, 8 frames in one horizontal row, pixel art style with clean edges,
a small looping magic spark burst at the end of an aim line: frame 1 a tiny bright point, frames 2 to 4 the spark grows into a four-pointed star with small particles, frames 5 to 7 it fades and the particles drift outward, frame 8 almost gone, so frame 8 loops smoothly back to frame 1,
bright pale cyan-white glow, every frame the same size with the spark exactly centered in its cell,
image size 2048x256, 8 equal square cells of 256x256, no grid lines between cells,
pure black background #000000, single color glow only, no text, no frame, no watermark, no perspective, no shadow
```
