# 38. 직업 무기 아이템 아이콘 (`witem_<무기 ID>`)

상태: spec / 셀 32×32 / 직업마다 11개, 모두 55개

## 1. 역할과 코드 사용처
- 무기고 화면(`main._open_weapons`, `ui.weapon_screen`)과 판 중 무기 획득 알림에 쓴다.
- 정식 아이콘 `witem_<무기 ID>`가 공용 아틀라스에 들어오면 자동으로 쓴다(`main._witem_icon`). 없으면 직업 기본 무기 아이콘에 등급 색을 입힌다.
- 등급(하, 중, 상, 레어, 유니크, 전설)이 그림만 봐도 보여야 한다. 등급이 오를수록 장식과 빛이 늘어난다. 테두리나 배경 판은 코드가 그리므로 넣지 않는다.

## 2. 등급별 그림 규칙
| 등급 | 그림 |
|---|---|
| 하 | plain rusty or worn, dull grey, no glow |
| 중 | clean steel, simple shape |
| 상 | polished with a green-tinted gem or trim |
| 레어 | ornate with blue gems and a faint blue glow |
| 유니크 | golden ornaments with a strong golden aura |
| 전설 | legendary, glowing orange-red flames or runes, most elaborate |

## 3. 프레임 목록 (직업마다 시트 하나, 3줄: 4 + 4 + 3)

### 전사 (`img/무기 아이템 전사.png`)
| 순서 | ID | 등급 | 이름 |
|---|---|---|---|
| 1 | `witem_w_war_1a` | 하 | 녹슨 장검 |
| 2 | `witem_w_war_1b` | 하 | 낡은 손도끼 |
| 3 | `witem_w_war_2a` | 중 | 병사의 브로드소드 |
| 4 | `witem_w_war_2b` | 중 | 벌목꾼의 도끼 |
| 5 | `witem_w_war_3a` | 상 | 기사의 바스타드 소드 |
| 6 | `witem_w_war_3b` | 상 | 피울음 도끼 |
| 7 | `witem_w_war_4a` | 레어 | 선조의 대검 |
| 8 | `witem_w_war_4b` | 레어 | 파멸인도자 |
| 9 | `witem_w_war_5a` | 유니크 | 서리울음 |
| 10 | `witem_w_war_5b` | 유니크 | 재의 인도자 |
| 11 | `witem_w_war_6` | 전설 | 파멸망치 |

### 마법사 (`img/무기 아이템 마법사.png`)
| 순서 | ID | 등급 | 이름 |
|---|---|---|---|
| 1 | `witem_w_mag_1a` | 하 | 떡갈나무 지팡이 |
| 2 | `witem_w_mag_1b` | 하 | 견습생의 완드 |
| 3 | `witem_w_mag_2a` | 중 | 마력 깃든 지팡이 |
| 4 | `witem_w_mag_2b` | 중 | 수정 구슬 |
| 5 | `witem_w_mag_3a` | 상 | 대마법사의 지팡이 |
| 6 | `witem_w_mag_3b` | 상 | 서리불꽃 완드 |
| 7 | `witem_w_mag_4a` | 레어 | 메디안의 지팡이 |
| 8 | `witem_w_mag_4b` | 레어 | 살가르의 눈 |
| 9 | `witem_w_mag_5a` | 유니크 | 아티에른 |
| 10 | `witem_w_mag_5b` | 유니크 | 오큘라 |
| 11 | `witem_w_mag_6` | 전설 | 아크몬의 홀 |

### 엘프 (`img/무기 아이템 엘프.png`)
| 순서 | ID | 등급 | 이름 |
|---|---|---|---|
| 1 | `witem_w_elf_1a` | 하 | 사냥꾼의 짧은 활 |
| 2 | `witem_w_elf_1b` | 하 | 단풍나무 활 |
| 3 | `witem_w_elf_2a` | 중 | 숲지기의 장궁 |
| 4 | `witem_w_elf_2b` | 중 | 쌍현 석궁 |
| 5 | `witem_w_elf_3a` | 상 | 은빛 바람의 활 |
| 6 | `witem_w_elf_3b` | 상 | 독수리 깃 장궁 |
| 7 | `witem_w_elf_4a` | 레어 | 바람길잡이의 활 |
| 8 | `witem_w_elf_4b` | 레어 | 로크델란 |
| 9 | `witem_w_elf_5a` | 유니크 | 질풍의 힘 |
| 10 | `witem_w_elf_5b` | 유니크 | 토리달린 |
| 11 | `witem_w_elf_6` | 전설 | 실바렌의 비탄 |

### 성전사 (`img/무기 아이템 성전사.png`)
| 순서 | ID | 등급 | 이름 |
|---|---|---|---|
| 1 | `witem_w_pal_1a` | 하 | 낡은 철퇴 |
| 2 | `witem_w_pal_1b` | 하 | 수습 기사의 망치 |
| 3 | `witem_w_pal_2a` | 중 | 성전사의 메이스 |
| 4 | `witem_w_pal_2b` | 중 | 축복받은 망치 |
| 5 | `witem_w_pal_3a` | 상 | 은빛 손의 망치 |
| 6 | `witem_w_pal_3b` | 상 | 빛의 심판봉 |
| 7 | `witem_w_pal_4a` | 레어 | 우테르의 망치 |
| 8 | `witem_w_pal_4b` | 레어 | 티로스의 손 |
| 9 | `witem_w_pal_5a` | 유니크 | 셰이퍼의 망치 |
| 10 | `witem_w_pal_5b` | 유니크 | 빛의 공의 |
| 11 | `witem_w_pal_6` | 전설 | 나아룬의 망치 |

### 네크로맨서 (`img/무기 아이템 네크로맨서.png`)
| 순서 | ID | 등급 | 이름 |
|---|---|---|---|
| 1 | `witem_w_nec_1a` | 하 | 뼈 단검 |
| 2 | `witem_w_nec_1b` | 하 | 녹슨 낫 |
| 3 | `witem_w_nec_2a` | 중 | 사령술사의 지팡이 |
| 4 | `witem_w_nec_2b` | 중 | 망자의 낫 |
| 5 | `witem_w_nec_3a` | 상 | 죽음의 속삭임 |
| 6 | `witem_w_nec_3b` | 상 | 영혼 수확자의 낫 |
| 7 | `witem_w_nec_4a` | 레어 | 켈투잔의 홀 |
| 8 | `witem_w_nec_4b` | 레어 | 트랑가울의 손 |
| 9 | `witem_w_nec_5a` | 유니크 | 라스마르의 낫 |
| 10 | `witem_w_nec_5b` | 유니크 | 흑요 해골 홀 |
| 11 | `witem_w_nec_6` | 전설 | 망령왕의 대낫 |

## 4. 생성 프롬프트 (직업마다 한 장)

### 전사
```
{STYLE}
eleven warrior weapon item icons for a dark fantasy RPG inventory, swords, axes and greatswords; steel, iron and red-orange accents,
image size 1536x1024, magenta background, 32x32 game pixels per icon, 3 rows (4, 4, 3 icons) with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right, symbol only with no frame and no background plate,
the icons go from weakest to strongest in reading order and look clearly better each step:
icons 1-2 common (rusty, worn, dull grey), icons 3-4 fine (clean steel), icons 5-6 superior (polished, small green gem),
icons 7-8 rare (ornate, blue gems, faint blue glow), icons 9-10 unique (gold ornaments, strong golden aura),
icon 11 legendary (most elaborate, glowing orange-red runes and flames)
```

### 마법사
```
{STYLE}
eleven mage weapon item icons for a dark fantasy RPG inventory, staves, wands and orbs on staffs; blue, violet-free light blue and gold accents,
image size 1536x1024, magenta background, 32x32 game pixels per icon, 3 rows (4, 4, 3 icons) with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right, symbol only with no frame and no background plate,
the icons go from weakest to strongest in reading order and look clearly better each step:
icons 1-2 common (rusty, worn, dull grey), icons 3-4 fine (clean steel), icons 5-6 superior (polished, small green gem),
icons 7-8 rare (ornate, blue gems, faint blue glow), icons 9-10 unique (gold ornaments, strong golden aura),
icon 11 legendary (most elaborate, glowing orange-red runes and flames)
```

### 엘프
```
{STYLE}
eleven elf weapon item icons for a dark fantasy RPG inventory, bows and longbows; wood, leaf green and silver accents,
image size 1536x1024, magenta background, 32x32 game pixels per icon, 3 rows (4, 4, 3 icons) with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right, symbol only with no frame and no background plate,
the icons go from weakest to strongest in reading order and look clearly better each step:
icons 1-2 common (rusty, worn, dull grey), icons 3-4 fine (clean steel), icons 5-6 superior (polished, small green gem),
icons 7-8 rare (ornate, blue gems, faint blue glow), icons 9-10 unique (gold ornaments, strong golden aura),
icon 11 legendary (most elaborate, glowing orange-red runes and flames)
```

### 성전사
```
{STYLE}
eleven paladin weapon item icons for a dark fantasy RPG inventory, maces, warhammers and holy hammers; silver and gold, white glow,
image size 1536x1024, magenta background, 32x32 game pixels per icon, 3 rows (4, 4, 3 icons) with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right, symbol only with no frame and no background plate,
the icons go from weakest to strongest in reading order and look clearly better each step:
icons 1-2 common (rusty, worn, dull grey), icons 3-4 fine (clean steel), icons 5-6 superior (polished, small green gem),
icons 7-8 rare (ornate, blue gems, faint blue glow), icons 9-10 unique (gold ornaments, strong golden aura),
icon 11 legendary (most elaborate, glowing orange-red runes and flames)
```

### 네크로맨서
```
{STYLE}
eleven necromancer weapon item icons for a dark fantasy RPG inventory, scythes, bone staves and skull scepters; bone, black and sickly green (no purple),
image size 1536x1024, magenta background, 32x32 game pixels per icon, 3 rows (4, 4, 3 icons) with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right, symbol only with no frame and no background plate,
the icons go from weakest to strongest in reading order and look clearly better each step:
icons 1-2 common (rusty, worn, dull grey), icons 3-4 fine (clean steel), icons 5-6 superior (polished, small green gem),
icons 7-8 rare (ornate, blue gems, faint blue glow), icons 9-10 unique (gold ornaments, strong golden aura),
icon 11 legendary (most elaborate, glowing orange-red runes and flames)
```

## 5. 시트 파일과 추출
- 저장: `img/무기 아이템 전사.png`, `img/무기 아이템 마법사.png`, `img/무기 아이템 엘프.png`, `img/무기 아이템 성전사.png`, `img/무기 아이템 네크로맨서.png`
- `tools/extract.py`에 시트 키 `witem_<직업>`을 추가한다(받은 시트를 보고 `f`, `rows`를 맞춘다). ID 순서는 위 표 순서.
- 공용 아틀라스에 넣는다(무기고 화면은 직업 아틀라스를 불러오기 전에도 보인다).

## 6. 확정 체크리스트
- [ ] 55개가 모두 잘렸고 순서가 표와 같다
- [ ] 등급 차이가 32px에서 한눈에 보인다
- [ ] 아이콘 뒤에 판이나 테두리가 없다
