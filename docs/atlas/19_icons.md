# 19. 무기, 패시브, 보조 아이콘 (`icon_*`)

상태: spec / 셀 32×32 / 24프레임 / 이펙트가 아니라 UI 그림(외곽선 있음)

## 1. 역할과 코드 사용처
- 레벨업 카드(`ui.gd`)와 소지 무기 표시에 쓰는 아이콘입니다.
- `ui.gd` `_card()`: `TextureRect`에 `AtlasTexture`(`region = atlas.region(c["icon"])`)를 넣어 표시합니다. 지금 아이콘은 **게임 이펙트 그림을 임시로 가져다 씁니다**: 검격은 `fx_slash_arc`, 회전 검은 `proj_orbit_blade`, 화살은 `proj_arrow`, 번개는 `fx_spark`, **패시브 7종과 회복은 모두 `pick_xp`**(구분 불가).
- 이 md는 아이콘을 **전용 그림**으로 만들고, 진화 무기 아이콘은 **2프레임 반짝임**을 줍니다.
- 아이콘은 어두운 카드 배경(`ui_card`, 21번) 위에 보이므로 **밝고 읽기 쉬운 형태**여야 합니다.

## 2. 프레임 목록
피벗은 셀 중앙입니다. 외곽선은 `#14101c` 1px, 안쪽 음영은 3톤.

| ID | 설명 | 개수 |
|---|---|---|
| `icon_slash` | 빛나는 검과 베기 호 | 1 |
| `icon_orbit_blade` | 원형으로 배치된 칼 세 자루 | 1 |
| `icon_arrow` | 속도선이 있는 화살 | 1 |
| `icon_lightning` | 두 구슬 사이를 잇는 번개 | 1 |
| `icon_slash_evo_0..1` | 참수의 대검(금색 장식, 2프레임) | 2 |
| `icon_orbit_blade_evo_0..1` | 칼날 폭풍 | 2 |
| `icon_arrow_evo_0..1` | 폭풍 화살비 | 2 |
| `icon_lightning_evo_0..1` | 뇌신의 심판 | 2 |
| `icon_might` | 전사의 힘(근육 팔) | 1 |
| `icon_haste` | 신속의 장화(날개 달린 장화) | 1 |
| `icon_vitality` | 생명의 심장(하트) | 1 |
| `icon_magnet` | 자석 반지(말굽 자석) | 1 |
| `icon_swift` | 질풍의 장갑 | 1 |
| `icon_area` | 확장의 투구 | 1 |
| `icon_crit` | 살육의 부적(해골 부적) | 1 |
| `icon_heal` | 회복 카드(하트 + 십자) | 1 |
| `icon_gold` | 금화 더미(결과 화면) | 1 |
| `icon_chest` | 보물상자(결과 화면) | 1 |
| `icon_kills` | 해골(처치 수 표시) | 1 |
| `icon_time` | 모래시계(생존 시간 표시) | 1 |
| **합계** | | **24** |

## 3. 디자인과 모션

### 3.1 기본 무기 4종 (정지 그림)
| 아이콘 | 구성 | 주색 |
|---|---|---|
| `icon_slash` | 위로 향한 검 하나와 그 뒤에서 오른쪽으로 쓸어내린 **하늘색 베기 호** | 강철 `#c8d0d8`, 호 `#a8d8ff`, 금색 가드 |
| `icon_orbit_blade` | 작은 검 세 자루가 **원형**으로 배치되어 시계방향을 가리킴, 중앙에 빈 공간 | 강철, 금색 가드 |
| `icon_arrow` | 오른쪽 위를 가리키는 화살 하나, 뒤에 흰색 속도선 3줄 | 갈색 화살대, 강철 촉 |
| `icon_lightning` | 왼쪽 아래와 오른쪽 위의 작은 구슬 2개 사이를 번개가 이음, 구슬은 하늘색 | 하늘색, 흰색 코어 |

### 3.2 진화 무기 4종 (2프레임, 400ms로 번갈아)
기본보다 **크고, 금색 테두리 장식이 있고, 입자가 있는** 버전입니다. 두 프레임의 차이는 **반짝임 위치만**이라 형태는 같습니다.
| 아이콘 | 기본 대비 변화 | 프레임 0/1 차이 |
|---|---|---|
| `icon_slash_evo` | 검이 대검으로, 호가 이중 호(금색 + 흰색), 붉은 불꽃 점 | 0 불꽃 점이 왼쪽에, 1 오른쪽에 |
| `icon_orbit_blade_evo` | 검 여덟 자루가 불꽃에 싸여 원형, 가운데 금색 룬 | 0 불꽃이 위로, 1 불꽃이 옆으로 |
| `icon_arrow_evo` | 불타는 화살 세 발이 부채꼴로, 긴 불꽃 꼬리 | 0 꼬리가 위로 휨, 1 아래로 휨 |
| `icon_lightning_evo` | 굵은 번개 세 줄기가 한 점으로, 보라 가장자리 | 0 흰색 십자가 왼쪽, 1 오른쪽 |
모든 진화 아이콘은 **가장자리에 금색 `#f8d040` 프레임 장식**(모서리 4곳 작은 삼각형)을 가집니다.

### 3.3 패시브 7종 (정지 그림)
카드에 이름이 같이 보이므로 그림은 **한눈에 의미**를 주면 됩니다.
| 아이콘 | 구성 | 주색(코드의 `PASSIVES` 색과 맞춤) |
|---|---|---|
| `icon_might` | 불끈 쥔 팔뚝, 위에 번개 모양 힘 표시 | 주황 `#ff7448` |
| `icon_haste` | 날개 달린 장화, 뒤에 속도선 | 연두 `#99e680` |
| `icon_vitality` | 큰 하트 안에 십자 | 붉은 분홍 `#ff4d66` |
| `icon_magnet` | 말굽 자석, 양 끝에 하늘색 입자 | 파랑 `#66b3ff` |
| `icon_swift` | 가죽 장갑, 손목에 번개 무늬 | 노랑 `#ffd94d` |
| `icon_area` | 투구, 양쪽에 확장 화살표 | 연보라 `#cc99ff` |
| `icon_crit` | 해골 모양 부적, 빨간 눈, 목걸이 끈 | 주황 `#ff9933` |

### 3.4 보조 아이콘 5종
`icon_heal`: 붉은 하트 + 흰색 십자. `icon_gold`: 금화 세 개 쌓인 더미. `icon_chest`: 닫힌 상자(14번 `pick_chest_0`을 32px로 다시 그림). `icon_kills`: 해골 하나, 눈이 붉음. `icon_time`: 모래시계, 모래 `#f8d040`.

## 4. 생성 프롬프트
시트 하나에 한꺼번에 요청하는 대신 **줄 단위**(기본 무기 4, 진화 8, 패시브 7, 보조 5)로 4번 요청합니다.

### 4.1 기본 무기 (4칸)
```
{STYLE}
game UI icon sheet, 4 cells in a single row, 32x32 game pixels per icon, front view, centered, no text,
a thick dark outline and bright readable shapes for a dark card background,
1 icon_slash: an upright steel sword with a light blue crescent slash arc sweeping to the right behind it,
2 icon_orbit_blade: three small swords arranged in a circle pointing clockwise with an empty center,
3 icon_arrow: one arrow pointing up-right with three white speed lines behind it,
4 icon_lightning: a jagged lightning bolt connecting two small light blue orbs at the lower left and upper right
```

### 4.2 진화 무기 (기준 이미지로 4.1 첨부, 8칸)
```
{STYLE}
Using the attached icons as the base, draw their EVOLVED versions, 8 cells in 2 rows of 4 (frame A on row 1, frame B on row 2), 32x32 game pixels per icon,
each evolved icon is bigger and ornate with small gold #f8d040 triangle corner decorations and many particles, the shape is identical between frame A and frame B and only the sparkle positions change,
1 icon_slash_evo: a great sword with a double gold and white slash arc and red sparks,
2 icon_orbit_blade_evo: eight flame-wrapped swords in a circle with a gold rune in the center,
3 icon_arrow_evo: three flaming arrows in a fan with long fire trails,
4 icon_lightning_evo: three thick lightning bolts meeting at one point with violet edges
```

### 4.3 패시브 (7칸)
```
{STYLE}
game UI icon sheet, 7 cells in a single row, 32x32 game pixels per icon, front view, centered, no text, thick dark outline, bright colors,
icon_might a flexed forearm with a small lightning symbol in orange, icon_haste a winged boot with speed lines in light green,
icon_vitality a large red-pink heart with a cross inside, icon_magnet a horseshoe magnet with light blue particles at the ends,
icon_swift a leather glove with a lightning pattern on the wrist in yellow, icon_area a helmet with expanding arrows on both sides in light purple,
icon_crit a skull-shaped charm with red eyes on a necklace cord in orange
```

### 4.4 보조 (5칸)
```
{STYLE}
game UI icon sheet, 5 cells in a single row, 32x32 game pixels per icon, front view, centered, no text, thick dark outline,
icon_heal a red heart with a white cross, icon_gold a stack of three gold coins, icon_chest a closed wooden chest with iron bands and a gold lock,
icon_kills a white skull with red eyes, icon_time a golden hourglass with yellow sand
```

## 5. 후처리
1. 01~18번과 같은 절차입니다.
2. 패시브 아이콘은 **서로 다른 대표색**이 나란히 있을 때 구분되는지 확인합니다.
3. 진화 아이콘 두 프레임의 **실루엣이 같은지** 확인합니다(반짝임만 다르게).
4. 아이콘이 카드 배경(약 `#1c1824`)에서 대비가 충분한지 확인합니다.
5. `art/atlas_src/icons/{ID}.png`로 저장합니다.

## 6. 코드 연결 (23번에서 수정)
| 위치 | 지금 | 바꿀 내용 |
|---|---|---|
| `data.gd` `WEAPONS[...]["icon"]` | `fx_slash_arc`, `proj_orbit_blade`, `proj_arrow`, `fx_spark` | `icon_slash`, `icon_orbit_blade`, `icon_arrow`, `icon_lightning` |
| `data.gd` `PASSIVES` | `icon` 필드 없음 | 패시브마다 `icon_*` 필드 추가 |
| `main.gd` 카드 만들기 | 패시브와 회복 모두 `pick_xp` | `icon_{id}`, 회복은 `icon_heal` |
| 진화 카드 | 정지 | 400ms마다 `_0` ↔ `_1` 번갈아 표시(`ui.gd`의 `AtlasTexture.region` 교체) |
| 결과 화면 | 텍스트만 | `icon_kills`, `icon_time`, `icon_gold`, `icon_chest`를 숫자 옆에 |

## 7. 확정 체크리스트
- [ ] 기본 4종이 32px에서 한눈에 구분된다
- [ ] 진화 4종이 기본 4종보다 크고 금색 장식이 있다
- [ ] 진화 아이콘 두 프레임의 실루엣이 같다
- [ ] 패시브 7종의 대표색이 서로 다르다
- [ ] 어두운 카드 배경에서 대비가 충분하다
- [ ] 반투명 픽셀이 없다
