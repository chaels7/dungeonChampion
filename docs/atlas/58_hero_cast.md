# 58. 주인공 기술 자세 (`hero_<직업>_cast`, `_dash`, `_power`, `_guard`)

상태: spec / 직업 아틀라스 / 직업마다 시트 1장(4줄), 주인공 시트와 같은 셀 크기

## 1. 역할과 코드 사용처
- 지금은 기술을 써도 주인공이 걷기·공격 자세 그대로다. 기술을 쓰는 순간 0.3~0.6초 자세를 바꿔 "기술을 쓴다"는 느낌을 준다.
- cast: 손·무기를 들어 기술을 씀(대부분의 기술), dash: 돌진·점멸·구르기, power: 힘을 모아 오라가 켜짐(함성, 광전사, 변신), guard: 방어 자세(반격, 도발, 보호막).
- 전사는 기존 주인공 이름(`hero_cast` 등), 나머지는 `hero_mage_cast` 식. 그림이 없으면 지금 자세를 쓴다.

## 2. 프레임 목록 (직업마다 같음)
| 줄 | ID | 프레임 | 그림 |
|---|---|---|---|
| 1 | `<주인공>_cast_0..3` | 4 | 무기·손을 높이 들었다가 앞으로 내뻗으며 직업 색 빛이 번쩍 |
| 2 | `<주인공>_dash_0..2` | 3 | 몸을 숙이고 앞으로 쭉 뻗은 돌진 자세, 뒤로 휘날리는 망토 |
| 3 | `<주인공>_power_0..3` | 4 | 두 발을 벌리고 버티며 고개를 들고 힘을 모음, 몸 둘레 직업 색 빛 |
| 4 | `<주인공>_guard_0..1` | 2 | 무기·방패를 앞으로 들어 막는 자세 |

## 3. 생성 프롬프트 (직업마다 한 장, 해당 주인공 시트를 첨부)
```
{STYLE}
skill pose sprite sheet for the attached hero (WARRIOR KNIGHT), match the exact art style, scale, outline thickness and chibi proportions of the attached reference sheet, same cell size, magenta background, 4 rows, no labels, no text, facing right,
row 1 cast 4 cells: raises the sword high then thrusts it forward with a red-orange flash,
row 2 dash 3 cells: low forward lunge with the shield in front, cape flying back,
row 3 power up 4 cells: wide stance, head raised, roaring, red aura glow around the body,
row 4 guard 2 cells: shield raised in front, braced
```
```
{STYLE}
skill pose sprite sheet for the attached hero (MAGE), match the exact art style, scale, outline thickness and chibi proportions of the attached reference sheet, same cell size, magenta background, 4 rows, no labels, no text, facing right,
row 1 cast 4 cells: raises the staff then points it forward with a blue-yellow magic flash,
row 2 dash 3 cells: leaning forward gliding, robe flowing back, sparkles at the feet,
row 3 power up 4 cells: floating slightly, arms spread, fire ice and lightning glowing around,
row 4 guard 2 cells: staff held horizontally in front with a blue barrier glint
```
```
{STYLE}
skill pose sprite sheet for the attached hero (ELF RANGER), match the exact art style, scale, outline thickness and chibi proportions of the attached reference sheet, same cell size, magenta background, 4 rows, no labels, no text, facing right,
row 1 cast 4 cells: draws the bow fully and releases with a green-gold flash,
row 2 dash 3 cells: a quick low sprint, hair and cloak streaming back,
row 3 power up 4 cells: kneels then rises with green wind swirling, eyes glowing,
row 4 guard 2 cells: crouched evasive stance with the bow raised
```
```
{STYLE}
skill pose sprite sheet for the attached hero (PALADIN), match the exact art style, scale, outline thickness and chibi proportions of the attached reference sheet, same cell size, magenta background, 4 rows, no labels, no text, facing right,
row 1 cast 4 cells: raises the hammer to the sky then brings it forward with a golden flash,
row 2 dash 3 cells: shoulder charge forward behind the shield, cape flying,
row 3 power up 4 cells: kneels in prayer then stands with golden light around the body,
row 4 guard 2 cells: large shield raised in front, braced and glowing
```
```
{STYLE}
skill pose sprite sheet for the attached hero (NECROMANCER), match the exact art style, scale, outline thickness and chibi proportions of the attached reference sheet, same cell size, magenta background, 4 rows, no labels, no text, facing right,
row 1 cast 4 cells: raises the skull staff then thrusts it forward with a sickly green flash,
row 2 dash 3 cells: dissolving forward in green smoke, robe streaming back,
row 3 power up 4 cells: arms raised, green soul flames swirling around, eyes glowing,
row 4 guard 2 cells: bone shield of floating bones in front
```

## 4. 시트 파일과 추출
- 저장: `img/전사 기술 자세.png`, `img/마법사 기술 자세.png`, `img/엘프 기술 자세.png`, `img/성전사 기술 자세.png`, `img/네크로맨서 기술 자세.png`
- `tools/extract.py` 키 `pose_<직업>`(받은 뒤 추가, 주인공 시트와 같은 `f`), `TARGET`은 주인공과 같은 높이 50px.

## 5. 확정 체크리스트
- [ ] 주인공 시트와 크기·외곽선·비율이 같다(나란히 놓고 비교)
- [ ] 자세가 걷기 자세와 확실히 다르다
