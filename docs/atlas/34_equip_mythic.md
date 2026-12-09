# 34. 신화 등급 장비 (`item_{종류}_5`)

상태: spec / 셀 32×32 / 10프레임

## 1. 역할과 코드 사용처
- 대장간에서 전설 장비 3개를 합성하면 나오는 5등급(신화). 상자에서는 나오지 않는다.
- `ui.gd` `item_icon()`은 `item_{종류}_5`가 있으면 **자동으로 그것을 쓴다**. 없으면 전설의 빛나는 판(`item_{종류}_4_glow`)을 대신 쓴다(지금 상태).
- 쓰는 곳: 장비 화면, 대장간, HUD 장비칸. 등급 테두리 색은 코드가 칠한다(신화 `#ff4d80`).

## 2. 프레임 목록
| ID | 셀 | 설명 |
|---|---|---|
| `item_helm_5` | 32×32 | 용왕의 투구: 용 뿔과 비늘, 이마에 붉은 보석 |
| `item_armor_5` | 32×32 | 신화의 갑주: 어깨에 날개 장식, 가슴에 빛나는 핵 |
| `item_gloves_5` | 32×32 | 파멸의 손아귀: 검붉은 발톱 건틀릿, 손등에 금이 간 보석 |
| `item_boots_5` | 32×32 | 질풍신의 장화: 발목에 빛나는 날개 한 쌍, 바람 띠 |
| `item_ring_5` | 32×32 | 태초의 반지: 금 고리에 무지갯빛 보석, 고리 주위에 작은 별 |
| `item_{종류}_5_glow` | 32×32 | 위 5종의 반짝임 판(2프레임째). 보석과 금속 가장자리에 흰 반짝임 3~4점 |

## 3. 디자인 규칙 (20번 등급 규칙의 연장)
- 형태는 20번의 같은 종류 4등급(전설)을 **바탕으로** 한 단계 더 화려하게: 장식이 1~2개 늘고, 금속이 금에서 **검붉은 금 + 무지갯빛 보석**으로 바뀐다.
- 신화 대표색: 진홍 `#ff4d80`, 어두운 진홍 `#a02050`, 금 `#f8d040`, 보석 무지개(빨강 `#ff5050` → 노랑 `#f8e040` → 하늘 `#40c8f0`).
- 전설(주황 `#f08a28` 계열)과 나란히 놓고 **색만 봐도 구분**되어야 한다.
- 반짝임 판은 20번 3.2처럼 400ms 간격으로 원본과 번갈아 쓴다(코드 연결 시).

## 4. 생성 프롬프트
20번 전설 아이콘 줄을 기준 이미지로 첨부한다.
```
{STYLE}
mythic tier RPG equipment icons, one row of 5 icons and a second row of the same 5 icons with sparkle highlights, image size 1536x1024,
32x32 game pixels per icon, front view, centered, more ornate than the attached legendary tier,
crimson and dark gold metal with rainbow gems:
a dragon horn helm with scales and a red forehead gem, a winged plate chest armor with a glowing core,
crimson clawed gauntlets with a cracked gem, boots with a pair of glowing ankle wings, a gold ring with a rainbow gem and tiny stars
```

## 5. 시트 파일과 추출
- 저장: `img/신화 장비 아이콘.png`
```python
"equip_mythic": dict(cells=True, file="신화 장비", f=5, K=0.54, labels=False, pv="c", colors=64, rows=[
    R(ids=[f"item_{k}_5" for k in ("helm", "armor", "gloves", "boots", "ring")], groups=[("x", 5)]),
    R(ids=[f"item_{k}_5_glow" for k in ("helm", "armor", "gloves", "boots", "ring")], groups=[("x", 5)])]),
```

## 6. 코드 연결
- 아이콘: 자동. 반짝임 판을 쓰려면 `ui.gd` `item_icon()`에 시간에 따라 `_5`/`_5_glow`를 번갈아 고르는 줄을 추가한다(장비 화면은 정지 화면이라 선택 사항).

## 7. 확정 체크리스트
- [ ] 5종 모두 32×32, 20번 아이콘과 같은 외곽선과 시점
- [ ] 전설과 나란히 놓고 한눈에 더 높은 등급으로 보인다
