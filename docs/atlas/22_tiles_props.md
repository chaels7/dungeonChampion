# 22. 던전 타일과 소품 (`tile_*`, `prop_*`)

상태: spec / 타일 32×32 별도 파일, 소품은 아틀라스 25프레임

## 1. 역할과 코드 사용처
- 바닥은 화면 전체를 덮으므로 **움직임이 없어도 분위기를 결정**합니다. 소품은 바닥에 흩뿌려 단조로움을 깹니다.
- `main.gd`: `floor_spr`은 `Sprite2D`에 `assets/floor.png`(32×32)를 `TEXTURE_REPEAT_ENABLED`, `region_rect = Rect2(0,0,1400,900)`, 스케일 2로 반복합니다. 카메라가 움직이면 64px 단위로 위치를 맞춰 따라갑니다. **아틀라스에 넣을 수 없습니다**(반복 텍스처는 독립 파일이어야 함).
- 소품(`prop_*`)은 **지금 코드에 없습니다.** 이 md에서 그림을 준비하고, 배치 기능은 별도로 결정합니다.
- 바닥 변형을 쓰려면 **한 장에 여러 변형이 들어간 큰 타일**이 필요합니다(반복 한 번에 한 장의 텍스처만 쓰기 때문). 그래서 `tile_floor_a/b/c`(32×32)를 만든 뒤, 23번 스크립트가 `floor.png`(128×128)로 합칩니다.

## 2. 프레임 목록

### 2.1 바닥 타일 (아틀라스 밖, 개별 PNG)
| ID | 설명 | 크기 |
|---|---|---|
| `tile_floor_a` | 기본 돌바닥 | 32×32 |
| `tile_floor_b` | 이끼와 금간 돌 | 32×32 |
| `tile_floor_c` | 피 얼룩과 작은 뼈 조각 | 32×32 |
| `floor` (생성물) | a, b, c를 섞은 반복 타일 | 128×128 |

### 2.2 소품 (아틀라스)
| ID | 설명 | 크기 | 개수 |
|---|---|---|---|
| `prop_torch_0..3` | 벽 횃불(불꽃 4프레임) | 16×32 | 4 |
| `prop_pillar` | 돌기둥 | 32×48 | 1 |
| `prop_bones_0..2` | 뼈 더미 3종 | 16×16 | 3 |
| `prop_barrel_0..2` | 나무 통(온전, 맞음, 부서짐) | 16×16 | 3 |
| `prop_altar_0..3` | 저주받은 제단(룬이 깜빡임) | 32×32 | 4 |
| `prop_crack_0..2` | 바닥 금(데칼) 3종 | 16×16 | 3 |
| `prop_blood_0..2` | 바닥 핏자국(데칼) 3종 | 16×16 | 3 |
| `prop_candle_0..3` | 촛불(불꽃 4프레임) | 8×16 | 4 |
| **합계** | | | **25** |

피벗: `prop_torch`, `prop_pillar`, `prop_barrel`, `prop_candle`은 **하단 중앙**, 나머지는 셀 중앙.

## 3. 디자인과 모션

### 3.1 바닥 타일 (정지)
| 규칙 | 값 |
|---|---|
| 시점 | 위에서 내려다본 평면. 원근 없음 |
| 색 | `#2a2630`(기본), `#322e3a`(밝은 줄눈), `#1c1824`(어두운 금) |
| **대비** | **매우 낮게.** 몬스터와 이펙트가 가장 먼저 읽혀야 합니다. 가장 밝은 점이 몬스터 외곽선(`#14101c`)보다 훨씬 위가 아니게 |
| 이음매 | 상하좌우 모두 이어짐. 32×32를 3×3으로 배치해 테스트 |
| 반복 눈에 띄는 요소 금지 | 큰 얼룩, 큰 금, 특징적인 벽돌 하나는 반복 때문에 눈에 띔. 특징은 모서리로 몰지 않고 작게 |

- `tile_floor_a`: 돌 벽돌 모양 줄눈 2~3줄, 아주 작은 점 몇 개.
- `tile_floor_b`: a와 같은 벽돌 위에 이끼 점(`#3e5424`, 매우 어둡게) 3~4개와 짧은 금 1개.
- `tile_floor_c`: a와 같은 벽돌 위에 핏자국(`#4a1a22`, 매우 어둡게)과 작은 뼈 조각 1개.

`floor`(128×128)는 4×4칸 중 a가 약 11칸, b가 3칸, c가 2칸이 되도록 섞고 **가장자리는 상하좌우가 이어지게** 합니다.

### 3.2 횃불 `prop_torch_0..3` (루프, 100ms)
벽에 걸린 횃불. 철 받침(`#6a7280`)과 나무 막대(`#6a4a2a`) + 불꽃. **막대는 고정이고 불꽃만 움직입니다.**
| 프레임 | 불꽃 |
|---|---|
| 0 | 중간 크기, 끝이 왼쪽으로 휨, 주황 + 노랑 코어 |
| 1 | 위로 길게, 불씨 1개 |
| 2 | 오른쪽으로 휨, 작음 |
| 3 | 가장 작고 둥글며 불씨 2개 |
불꽃 색 `#f08a28`, `#f8e030`, 가장자리 `#c02828`.

### 3.3 기둥 `prop_pillar` (정지)
돌기둥. 왼쪽 위 조명으로 왼쪽 밝고 오른쪽 어두움. 상단에 금간 흔적, 아래에 이끼. 몬스터가 뒤로 가려지는 높이감 때문에 **위에서 3/4로** 그립니다.

### 3.4 뼈 더미 `prop_bones_0..2` (정지)
3종: 두개골 하나 + 갈비뼈, 팔다리 뼈 3개, 두개골 둘. 바닥 위 장식이라 **어두운 뼈색**(`#a89c80`, `#6a6050`)으로 눈에 덜 띄게.

### 3.5 통 `prop_barrel_0..2`
| 프레임 | 상태 |
|---|---|
| 0 | 온전한 나무 통, 철 띠 2개 |
| 1 | 맞은 직후, 통이 1px 기울고 금이 감, 파편 2개 |
| 2 | 부서진 잔해(널빤지 4개, 철 띠 1개) |
파괴 흐름: 0 → (맞음) 1을 80ms → 2. 안에서 보석이 나오는 연출은 코드가 합니다.

### 3.6 제단 `prop_altar_0..3` (루프, 200ms)
돌 제단 위에 **보라색 룬**(`#9060d0`)과 양초 두 개. 프레임 0 룬 약함, 1 룬 중간 + 위로 푸른 불꽃 하나, 2 룬이 가장 밝음 + 불꽃 둘, 3 룬 약함. 제단 몸체는 고정.

### 3.7 바닥 데칼 `prop_crack_*`, `prop_blood_*` (정지)
바닥 위에 올리는 장식입니다. 금은 어두운 선(`#14101c`) 위주, 핏자국은 `#4a1a22`, `#6a2028`. 외곽선 없이 불규칙한 덩어리. **배경 타일 위에서 거의 보이지 않을 만큼** 대비를 낮춥니다.

### 3.8 촛불 `prop_candle_0..3` (루프, 120ms)
작은 양초(8×16). 양초 몸은 고정, 불꽃(`#f8e030` 코어, `#f08a28`)이 위로 1px 흔들림. 프레임 0 중간, 1 높음, 2 낮음, 3 중간 + 좌로 기울어짐.

## 4. 생성 프롬프트

### 4.1 바닥 타일
```
seamless tileable pixel art dungeon floor texture, top-down view, dark grey-violet stone bricks, subtle mortar lines, very low contrast so sprites stay readable,
32x32 game pixels, palette #2a2630 #322e3a #1c1824, no objects, no shadows, no large features, edges must tile perfectly in all four directions
```
- `b`: 위 프롬프트 뒤에 `, with 3 to 4 very dark moss patches #3e5424 and one short crack`
- `c`: 위 프롬프트 뒤에 `, with a very dark dried blood stain #4a1a22 and one tiny bone fragment`

### 4.2 횃불 / 촛불
```
{STYLE}
a wall torch animation, 4 cells in a single row, 16x32 game pixels per cell, iron bracket, wooden handle, the torch body identical in every cell,
only the flame changes: cell 1 medium flame leaning left, cell 2 tall flame with one ember, cell 3 small flame leaning right, cell 4 smallest round flame with two embers
```
```
{STYLE}
a small candle animation, 4 cells in a single row, 8x16 game pixels per cell, candle body identical in every cell, flame wobbling by one pixel: medium, tall, low, medium leaning left
```

### 4.3 정지 소품
```
{STYLE}
dungeon props sheet, 3/4 top-down view, 1 a stone pillar 32x48 game pixels with cracks and moss, light from the top-left,
2 three bone piles of 16x16 game pixels in dark bone colors (a skull with ribs, three long bones, two skulls),
3 floor decals 16x16 game pixels: three cracks in the stone and three dark dried blood stains, very low contrast, no outlines
```

### 4.4 통
```
{STYLE}
a wooden barrel destruction animation, 3 cells in a single row, 16x16 game pixels per cell,
cell 1 an intact barrel with two iron bands, cell 2 the barrel tilted one pixel with a crack and two splinters flying, cell 3 a heap of four planks and one iron band
```

### 4.5 제단
```
{STYLE}
a cursed stone altar with a glowing purple rune on top and two candles, 4 animation cells in a single row, 32x32 game pixels per cell, the altar body identical in every cell,
cell 1 dim rune, cell 2 medium rune with one blue flame above it, cell 3 brightest rune with two blue flames, cell 4 dim rune
```

## 5. 후처리
1. 바닥 타일은 **3×3으로 이어 붙여** 이음매를 확인합니다. 이음매가 보이면 `offset`(반쯤 이동)한 뒤 경계를 수작업으로 고칩니다.
2. 바닥 타일은 **몬스터가 올라간 화면 캡처**(`--shot` 디버그 인자)에서 몬스터 가독성이 떨어지지 않는지 확인합니다.
3. 소품 프레임은 01~21번과 같은 절차입니다.
4. 타일은 `art/atlas_src/tiles/tile_floor_{a,b,c}.png`, 소품은 `art/atlas_src/props/{ID}.png`로 저장합니다.

## 6. 코드 연결 (23번에서 수정)
| 위치 | 지금 | 바꿀 내용 |
|---|---|---|
| `main.gd` `floor_spr` | `floor.png` 32×32, 스케일 2 | 128×128 `floor.png`, 스케일 2로 유지. `region_rect`와 64px 정렬 값을 **256px 단위**로 조정(타일 128 × 스케일 2) |
| `atlas.gd` | `floor.png` 로드 | 그대로 |
| 소품 배치(새 기능) | 없음 | 청크 단위로 시드 난수로 소품을 흩뿌림. 횃불/촛불은 밝기 이펙트 없음(그림만). **필요 여부는 별도 결정** |
| 통(새 기능) | 없음 | 부술 수 있는 오브젝트. **별도 결정** |

## 7. 확정 체크리스트
- [ ] 바닥 3종이 3×3 배치에서 이음매가 없다
- [ ] 합친 `floor` 128×128에 반복 패턴이 눈에 띄지 않는다
- [ ] 바닥이 몬스터와 이펙트보다 눈에 띄지 않는다
- [ ] 횃불과 촛불의 몸체가 프레임마다 같다
- [ ] 통의 3상태가 한 번에 읽힌다
- [ ] 반투명 픽셀이 없다
