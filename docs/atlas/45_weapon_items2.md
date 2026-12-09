# 45. 직업 무기 아이템 아이콘 2 (새 종류, `witem_<무기 ID>`)

상태: spec / 셀 32×32 / 직업마다 11개, 모두 55개 (38번에 이어지는 두 번째 묶음)

## 1. 역할과 코드 사용처
- 무기 종류가 직업마다 4개로 늘어나 무기가 직업마다 22개가 됐다(`Data.WTYPES`, `Data.WEAPON_ITEMS`). 38번이 첫 11개, 이 문서가 나머지 11개다.
- 정식 아이콘이 없으면 직업 기본 무기 아이콘에 등급 색을 입혀 쓴다(`main._witem_icon`). 그림은 받은 대로 바로 바뀐다.
- 등급 그림 규칙은 38번 2장과 같다.

## 2. 시트 (직업마다 한 장, 3줄: 4, 4, 3)

### 전사 (`img/무기 아이템2 전사.png`)
| 순서 | ID | 종류 | 등급 | 이름 |
|---|---|---|---|---|
| 1 | `witem_w_war_1c` | spear | 하 | 훈련용 창 |
| 2 | `witem_w_war_1d` | greatsword | 하 | 무딘 대검 |
| 3 | `witem_w_war_2c` | spear | 중 | 경비병의 창 |
| 4 | `witem_w_war_2d` | greatsword | 중 | 용병의 양손검 |
| 5 | `witem_w_war_3c` | spear | 상 | 근위대 미늘창 |
| 6 | `witem_w_war_3d` | greatsword | 상 | 처형인의 대검 |
| 7 | `witem_w_war_4c` | spear | 레어 | 천둥 창 |
| 8 | `witem_w_war_4d` | sword | 레어 | 그림자 송곳니 |
| 9 | `witem_w_war_5c` | spear | 유니크 | 용사냥꾼의 창 |
| 10 | `witem_w_war_5d` | greatsword | 유니크 | 거인살해자 |
| 11 | `witem_w_war_6b` | spear | 전설 | 영겁의 창 |

### 마법사 (`img/무기 아이템2 마법사.png`)
| 순서 | ID | 종류 | 등급 | 이름 |
|---|---|---|---|---|
| 1 | `witem_w_mag_1c` | orb | 하 | 금 간 수정 구슬 |
| 2 | `witem_w_mag_1d` | tome | 하 | 낡은 주문서 |
| 3 | `witem_w_mag_2c` | wand | 중 | 불씨 완드 |
| 4 | `witem_w_mag_2d` | tome | 중 | 견습 마법사의 마도서 |
| 5 | `witem_w_mag_3c` | orb | 상 | 예언자의 구슬 |
| 6 | `witem_w_mag_3d` | tome | 상 | 불꽃의 서 |
| 7 | `witem_w_mag_4c` | wand | 레어 | 폭풍술사의 완드 |
| 8 | `witem_w_mag_4d` | tome | 레어 | 금지된 마도서 |
| 9 | `witem_w_mag_5c` | wand | 유니크 | 유성의 완드 |
| 10 | `witem_w_mag_5d` | tome | 유니크 | 솔로몬의 열쇠 |
| 11 | `witem_w_mag_6b` | tome | 전설 | 영원의 서 |

### 엘프 (`img/무기 아이템2 엘프.png`)
| 순서 | ID | 종류 | 등급 | 이름 |
|---|---|---|---|---|
| 1 | `witem_w_elf_1c` | crossbow | 하 | 녹슨 석궁 |
| 2 | `witem_w_elf_1d` | twinblade | 하 | 정찰병의 쌍검 |
| 3 | `witem_w_elf_2c` | shortbow | 중 | 버드나무 단궁 |
| 4 | `witem_w_elf_2d` | twinblade | 중 | 순찰대의 쌍검 |
| 5 | `witem_w_elf_3c` | crossbow | 상 | 연발 석궁 |
| 6 | `witem_w_elf_3d` | twinblade | 상 | 달그림자 쌍검 |
| 7 | `witem_w_elf_4c` | crossbow | 레어 | 무쇠심장 석궁 |
| 8 | `witem_w_elf_4d` | twinblade | 레어 | 가시 덩굴 쌍검 |
| 9 | `witem_w_elf_5c` | crossbow | 유니크 | 용뼈 석궁 |
| 10 | `witem_w_elf_5d` | twinblade | 유니크 | 쌍월검 |
| 11 | `witem_w_elf_6b` | twinblade | 전설 | 세계수의 쌍검 |

### 성전사 (`img/무기 아이템2 성전사.png`)
| 순서 | ID | 종류 | 등급 | 이름 |
|---|---|---|---|---|
| 1 | `witem_w_pal_1c` | lance | 하 | 수습 성창 |
| 2 | `witem_w_pal_1d` | sceptre | 하 | 나무 성홀 |
| 3 | `witem_w_pal_2c` | lance | 중 | 순례자의 성창 |
| 4 | `witem_w_pal_2d` | sceptre | 중 | 사제의 성홀 |
| 5 | `witem_w_pal_3c` | lance | 상 | 여명의 성창 |
| 6 | `witem_w_pal_3d` | mace | 상 | 정화의 철퇴 |
| 7 | `witem_w_pal_4c` | lance | 레어 | 수호자의 성창 |
| 8 | `witem_w_pal_4d` | sceptre | 레어 | 대주교의 성홀 |
| 9 | `witem_w_pal_5c` | lance | 유니크 | 심판의 성창 |
| 10 | `witem_w_pal_5d` | sceptre | 유니크 | 왕의 성홀 |
| 11 | `witem_w_pal_6b` | lance | 전설 | 여명의 인도자 |

### 네크로맨서 (`img/무기 아이템2 네크로맨서.png`)
| 순서 | ID | 종류 | 등급 | 이름 |
|---|---|---|---|---|
| 1 | `witem_w_nec_1c` | skullstaff | 하 | 금 간 해골 홀 |
| 2 | `witem_w_nec_1d` | grimoire | 하 | 찢어진 사령서 |
| 3 | `witem_w_nec_2c` | dagger | 중 | 독니 단검 |
| 4 | `witem_w_nec_2d` | grimoire | 중 | 무덤지기의 사령서 |
| 5 | `witem_w_nec_3c` | skullstaff | 상 | 역병 해골 홀 |
| 6 | `witem_w_nec_3d` | grimoire | 상 | 저주받은 사령서 |
| 7 | `witem_w_nec_4c` | scythe | 레어 | 피에 굶주린 낫 |
| 8 | `witem_w_nec_4d` | grimoire | 레어 | 망령의 사령서 |
| 9 | `witem_w_nec_5c` | dagger | 유니크 | 독사의 송곳니 |
| 10 | `witem_w_nec_5d` | grimoire | 유니크 | 죽음의 서 |
| 11 | `witem_w_nec_6b` | grimoire | 전설 | 리치왕의 사령서 |

## 3. 생성 프롬프트 (직업마다 한 장)

### 전사
```
{STYLE}
eleven warrior weapon item icons for a dark fantasy RPG inventory; steel, iron and red-orange accents,
image size 1536x1024, magenta background, 32x32 game pixels per icon, 3 rows (4, 4, 3 icons) with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right, symbol only with no frame and no background plate,
icon 1 a spear, icon 2 a two-handed greatsword, icon 3 a spear, icon 4 a two-handed greatsword, icon 5 a spear, icon 6 a two-handed greatsword, icon 7 a spear, icon 8 a sword, icon 9 a spear, icon 10 a two-handed greatsword, icon 11 a spear,
the icons go from weakest to strongest in reading order and look clearly better each step:
icons 1-2 common (rusty, worn, dull grey), icons 3-4 fine (clean steel), icons 5-6 superior (polished, small green gem),
icons 7-8 rare (ornate, blue gems, faint blue glow), icons 9-10 unique (gold ornaments, strong golden aura),
icon 11 legendary (most elaborate, glowing orange-red runes and flames)
```

### 마법사
```
{STYLE}
eleven mage weapon item icons for a dark fantasy RPG inventory; wood, crystal blue and gold, arcane purple-blue glow,
image size 1536x1024, magenta background, 32x32 game pixels per icon, 3 rows (4, 4, 3 icons) with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right, symbol only with no frame and no background plate,
icon 1 a crystal orb on a small stand, icon 2 a spellbook, icon 3 a short wand, icon 4 a spellbook, icon 5 a crystal orb on a small stand, icon 6 a spellbook, icon 7 a short wand, icon 8 a spellbook, icon 9 a short wand, icon 10 a spellbook, icon 11 a spellbook,
the icons go from weakest to strongest in reading order and look clearly better each step:
icons 1-2 common (rusty, worn, dull grey), icons 3-4 fine (clean steel), icons 5-6 superior (polished, small green gem),
icons 7-8 rare (ornate, blue gems, faint blue glow), icons 9-10 unique (gold ornaments, strong golden aura),
icon 11 legendary (most elaborate, glowing orange-red runes and flames)
```

### 엘프
```
{STYLE}
eleven elf weapon item icons for a dark fantasy RPG inventory; wood, leaf green and silver,
image size 1536x1024, magenta background, 32x32 game pixels per icon, 3 rows (4, 4, 3 icons) with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right, symbol only with no frame and no background plate,
icon 1 a crossbow, icon 2 a pair of crossed short blades, icon 3 a short bow, icon 4 a pair of crossed short blades, icon 5 a crossbow, icon 6 a pair of crossed short blades, icon 7 a crossbow, icon 8 a pair of crossed short blades, icon 9 a crossbow, icon 10 a pair of crossed short blades, icon 11 a pair of crossed short blades,
the icons go from weakest to strongest in reading order and look clearly better each step:
icons 1-2 common (rusty, worn, dull grey), icons 3-4 fine (clean steel), icons 5-6 superior (polished, small green gem),
icons 7-8 rare (ornate, blue gems, faint blue glow), icons 9-10 unique (gold ornaments, strong golden aura),
icon 11 legendary (most elaborate, glowing orange-red runes and flames)
```

### 성전사
```
{STYLE}
eleven paladin weapon item icons for a dark fantasy RPG inventory; silver, white and gold, holy light,
image size 1536x1024, magenta background, 32x32 game pixels per icon, 3 rows (4, 4, 3 icons) with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right, symbol only with no frame and no background plate,
icon 1 a holy lance, icon 2 a golden sceptre, icon 3 a holy lance, icon 4 a golden sceptre, icon 5 a holy lance, icon 6 a spiked mace, icon 7 a holy lance, icon 8 a golden sceptre, icon 9 a holy lance, icon 10 a golden sceptre, icon 11 a holy lance,
the icons go from weakest to strongest in reading order and look clearly better each step:
icons 1-2 common (rusty, worn, dull grey), icons 3-4 fine (clean steel), icons 5-6 superior (polished, small green gem),
icons 7-8 rare (ornate, blue gems, faint blue glow), icons 9-10 unique (gold ornaments, strong golden aura),
icon 11 legendary (most elaborate, glowing orange-red runes and flames)
```

### 네크로맨서
```
{STYLE}
eleven necromancer weapon item icons for a dark fantasy RPG inventory; bone, black and sickly green (no purple),
image size 1536x1024, magenta background, 32x32 game pixels per icon, 3 rows (4, 4, 3 icons) with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right, symbol only with no frame and no background plate,
icon 1 a skull-topped staff, icon 2 a necromancer grimoire with a skull on the cover, icon 3 a curved dagger, icon 4 a necromancer grimoire with a skull on the cover, icon 5 a skull-topped staff, icon 6 a necromancer grimoire with a skull on the cover, icon 7 a scythe, icon 8 a necromancer grimoire with a skull on the cover, icon 9 a curved dagger, icon 10 a necromancer grimoire with a skull on the cover, icon 11 a necromancer grimoire with a skull on the cover,
the icons go from weakest to strongest in reading order and look clearly better each step:
icons 1-2 common (rusty, worn, dull grey), icons 3-4 fine (clean steel), icons 5-6 superior (polished, small green gem),
icons 7-8 rare (ornate, blue gems, faint blue glow), icons 9-10 unique (gold ornaments, strong golden aura),
icon 11 legendary (most elaborate, glowing orange-red runes and flames)
```

## 4. 시트 파일과 추출
- 저장: `img/무기 아이템2 <직업>.png`
- `tools/extract.py` 시트 키 `witem2_<직업>` (이미 있음). 받은 시트를 보고 `f`를 맞춘다. 공용 아틀라스.

## 5. 확정 체크리스트
- [ ] 55개가 모두 잘렸고 순서가 표와 같다
- [ ] 종류(검/창/대검 등)가 32px에서 구별된다
- [ ] 아이콘 뒤에 판이나 테두리가 없다
