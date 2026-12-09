# 43. 방패 돌진 아이콘 (`skill_icon_bash`)

상태: spec / 셀 48×48 / 1프레임

## 1. 역할
- 전사의 Q 기술이 도약에서 **방패 돌진**(이동 방향으로 돌진해 적을 크게 밀쳐내고 기절)으로 바뀌었다. 37번 기술 아이콘과 같은 규칙(테두리, 둥근 판 없음, 40px에서 읽힘).
- `skill_icon_bash`가 공용 아틀라스에 들어오면 바로 쓰인다. 지금은 `icon_shield`에 색을 입힌 임시 그림.

## 2. 생성 프롬프트
```
{STYLE}
one square skill icon for a dark fantasy action game, 48x48 game pixels, magenta background, symbol only with no frame and no circle behind it,
warrior in red and orange: a knight charging forward behind a raised steel shield, speed lines behind, an orange impact burst in front of the shield,
same outline thickness as the attached skill icons
```

## 3. 받은 뒤
- 저장: `img/방패 돌진 아이콘.png`
- `tools/extract.py`에 `skill_bash` 키(`R(("skill_icon_bash", 1))`) 추가 → 패킹. 공용 아틀라스.
