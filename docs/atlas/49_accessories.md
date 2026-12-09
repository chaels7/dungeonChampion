# 49. 공용 장신구 아이콘 (`gear_any_ring_<종>`, `gear_any_neck_<종>`)

상태: spec / 셀 32×32 / 반지 4 + 목걸이 4 = 8개 정지 아이콘

## 1. 역할과 코드 사용처
- 반지(2칸)와 목걸이(1칸)는 모든 직업이 낀다(`Data.COMMON_GEAR`). 지금은 목걸이도 반지 그림에 색을 입혀 쓴다.
- 정식 아이콘이 있으면 `ui.gicon`이 바로 쓴다.

## 2. 프레임 목록 (2줄)
| 줄 | 0 | 1 | 2 | 3 |
|---|---|---|---|---|
| 반지 `gear_any_ring_*` | 힘의 반지(붉은 보석, 굵은 쇠) | 민첩의 반지(초록 보석, 가는 은) | 지혜의 반지(파란 보석, 금) | 행운의 반지(클로버 모양 초록 금) |
| 목걸이 `gear_any_neck_*` | 수호 목걸이(은 방패 펜던트) | 생명 목걸이(붉은 하트 보석) | 마력 목걸이(보라 수정) | 사냥꾼 목걸이(짐승 이빨과 깃털) |

## 3. 생성 프롬프트
```
{STYLE}
jewelry equipment icons for a dark fantasy survivor game, 2 rows x 4 columns, image size 1536x1024, magenta background,
32x32 game pixels per cell, one item per cell, bold readable silhouette at 32px, strong dark outline,
row 1 rings: a thick iron ring with a red ruby, a thin silver ring with a green emerald, a gold ring with a blue sapphire, a green-gold ring shaped like a four-leaf clover,
row 2 necklaces: a silver chain with a small shield pendant, a gold chain with a red heart gem, a dark chain with a violet crystal, a leather cord with beast fangs and a feather
```

## 4. 시트 파일과 추출
- 저장: `img/공용 장신구.png`
- `tools/extract.py` 시트 키 `accessories` (공용 아틀라스).

## 5. 확정 체크리스트
- [ ] 반지 4개, 목걸이 4개 순서가 표와 같다
- [ ] 목걸이가 반지와 한눈에 구분된다
