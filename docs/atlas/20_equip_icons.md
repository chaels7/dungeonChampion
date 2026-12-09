# 20. 장비 아이콘 (`item_*`)

상태: spec / 셀 32×32 / 25프레임 / UI 그림(외곽선 있음)

## 1. 역할과 코드 사용처
- 장비 슬롯 6개(`helm`, `armor`, `gloves`, `boots`, `ring1`, `ring2`)에 착용하는 장비의 아이콘입니다. 종류 5(`helm`, `armor`, `gloves`, `boots`, `ring`) × 등급 4(일반, 마법, 희귀, 전설).
- `data.gd`: `KINDS`, `ITEM_NAMES`(종류별 4개 이름), `TIER_COLORS`(일반 회색, 마법 파랑, 희귀 노랑, 전설 주황). 장비 이름은 이미 있습니다(가죽 모자, 철 투구, 뿔 투구, 왕관 등).
- **지금은 아이콘이 없고** 텍스트로만 표시됩니다. 이 md의 그림은 `ui.gd`의 장비 표시와 레벨업 카드에서 쓰입니다.
- **등급 색 테두리는 코드가 입힙니다.** 그림은 **형태와 재질**로만 등급을 나타냅니다.

## 2. 프레임 목록
`item_{종류}_{등급}` (등급 1~4). 전설(4등급)은 **반짝임 2번째 프레임**이 있습니다.

| 종류 | 1 (일반) | 2 (마법) | 3 (희귀) | 4 (전설) |
|---|---|---|---|---|
| helm (`ITEM_NAMES`) | 가죽 모자 | 철 투구 | 뿔 투구 | 왕관 |
| armor | 가죽 조끼 | 사슬 갑옷 | 판금 갑옷(어깨 가시) | 전설의 판금 갑옷(빛나는 코어) |
| gloves | 천 장갑 | 가죽 건틀릿 | 강철 건틀릿 | 황금 갈퀴 장갑 |
| boots | 낡은 장화 | 가죽 장화 | 강철 정강이받이 | 황금 날개 장화 |
| ring | 구리 반지 | 은 반지(파란 보석) | 금 반지(붉은 보석) | 화려한 금 반지(주황 빛나는 보석) |

| ID | 개수 |
|---|---|
| `item_{종류}_{1..4}` | 20 |
| `item_{종류}_4_glow` (전설 반짝임 프레임) | 5 |
| **합계** | **25** |

피벗은 셀 중앙입니다.

## 3. 디자인과 모션

### 3.1 등급을 형태와 재질로 나타내는 규칙
| 등급 | 재질 | 장식 | 색 폭 |
|---|---|---|---|
| 1 | 천, 가죽, 구리 (갈색, 회갈색) | 장식 없음, 단순한 형태 | 2~3색 |
| 2 | 철, 사슬, 은 (회색, 강철) | 리벳, 작은 파란 보석 | 3~4색 |
| 3 | 강철, 금속 장식 (밝은 강철) | 뿔, 가시, 붉은 보석 | 4~5색 |
| 4 | 금, 보석, 빛 (금색 + 보석) | **금 장식 전체, 빛나는 코어/보석, 날개** | 5~6색 |

등급이 오를수록 **실루엣이 커지고 복잡**해져야 합니다(형태만으로 등급 순서가 읽힘).

### 3.2 전설 반짝임 `item_{종류}_4_glow` (2프레임을 400ms로 번갈아)
4등급 기본 프레임과 **같은 실루엣**이고, 반짝이는 위치만 다릅니다.
| 종류 | 기본(`_4`) | 반짝임(`_4_glow`) |
|---|---|---|
| helm | 왕관 보석이 밝은 주황 | 왕관 보석이 흰색, 왕관 끝에 십자 반짝임 |
| armor | 가슴 코어가 주황 | 코어가 흰색, 어깨 가시 끝에 반짝임 |
| gloves | 손톱이 금색 | 손톱 끝에 흰색 점, 손등 보석이 흰색 |
| boots | 날개가 펴짐 | 날개 끝에 흰색 반짝임, 깃털 한 장이 위로 |
| ring | 보석이 주황 | 보석이 흰색, 십자 반짝임 4방향 |

## 4. 생성 프롬프트
종류마다 한 줄(등급 1~4)로 5번 요청하고, 마지막에 4등급 반짝임 줄을 요청합니다.

### 4.1 종류별 줄
```
{STYLE}
RPG equipment icon row, 4 cells in a single row, 32x32 game pixels per icon, front view, centered, no text, thick dark outline, 3-tone shading,
the cells go from tier 1 (plain, cheap, brown cloth and leather) to tier 4 (ornate legendary with gold trim and a glowing gem),
the silhouette gets bigger and more complex each tier, tier 2 iron and silver with rivets, tier 3 bright steel with horns or spikes and a red gem,
{ITEMS}
```
| 종류 | `{ITEMS}` |
|---|---|
| helm | `cell 1 leather cap, cell 2 iron helm, cell 3 horned helm, cell 4 golden crown helm with a glowing orange gem` |
| armor | `cell 1 leather vest, cell 2 chainmail, cell 3 plate armor with shoulder spikes, cell 4 ornate legendary plate armor with a glowing orange core in the chest` |
| gloves | `cell 1 cloth gloves, cell 2 leather gauntlets, cell 3 steel gauntlets, cell 4 golden clawed gauntlets with a gem on the back of the hand` |
| boots | `cell 1 simple worn boots, cell 2 leather boots, cell 3 steel greaves, cell 4 winged golden boots` |
| ring | `cell 1 copper ring with a small stone, cell 2 silver ring with a blue gem, cell 3 gold ring with a red gem, cell 4 ornate gold ring with a glowing orange gem` |

### 4.2 전설 반짝임
```
{STYLE}
Using the attached tier 4 icon, draw the same icon with the same silhouette but with a different sparkle: the glowing gem or core turned white,
small white cross-shaped sparkles at the tips and edges, 1 cell, 32x32 game pixels
```
(종류마다 4등급 아이콘을 기준 이미지로 첨부해 5번 요청합니다.)

## 5. 후처리
1. 01~19번과 같은 절차입니다.
2. 같은 종류의 4등급이 **나란히 놓였을 때 크기/복잡도 순서**가 맞는지 확인합니다.
3. 종류 5개의 **기본 위치와 크기**(중심, 높이)를 맞춥니다. 슬롯 칸에서 들쭉날쭉하면 어색합니다.
4. 4등급과 `_glow`의 **외곽선이 같은지** 확인합니다.
5. 등급 색 테두리(회색, 파랑, 노랑, 주황)를 **코드로 입혀서** 아이콘 주색과 겹치지 않는지 봅니다. 3등급이 노랑 테두리인데 아이콘이 노랗다면 아이콘의 노란색을 줄입니다.
6. `art/atlas_src/equip/{ID}.png`로 저장합니다.

## 6. 코드 연결 (23번에서 수정)
| 위치 | 바꿀 내용 |
|---|---|
| `ui.gd` 장비 슬롯/카드 | 아이템 `kind`, `tier`로 `item_{kind}_{tier}` 아이콘 표시. `ring1`, `ring2`는 `ring` 아이콘 |
| 전설 | `tier == 4`이면 400ms마다 `_4` ↔ `_4_glow` 교체 |
| 테두리 | `Data.TIER_COLORS[tier-1]`로 `ui_slot`(21번) 프레임을 틴트 |
| 상자에서 얻을 때 | 아이콘이 위로 튀어오르는 연출(코드) |

## 7. 확정 체크리스트
- [ ] 5종류 × 4등급이 모두 있다
- [ ] 같은 종류에서 등급이 오를수록 실루엣이 커지고 화려해진다
- [ ] 4등급 5종에 `_glow` 프레임이 있고 실루엣이 같다
- [ ] 종류 5개의 크기와 중심이 맞는다
- [ ] 코드 테두리 색과 아이콘 주색이 충돌하지 않는다
- [ ] 반투명 픽셀이 없다
