# 61. 직업 무기 아이템 아이콘 3 (추가 종류, `witem_<무기 ID>`)

상태: spec / 셀 32×32 / 직업마다 20개, 모두 100개 (38·45번에 이어지는 세 번째 묶음)

## 1. 역할과 코드 사용처
- 2026-12-09에 무기 종류가 직업마다 8개로 늘었다(`Data.CLASS_WTYPES`). 추가 4종 × 등급 5(하~유니크) = 직업마다 20개.
- 이름은 등급 말(`Data.WGRADE_PRE`: 낡은, 튼튼한, 정예, 명장의, 영웅의) + 종류 이름이다.
- 정식 아이콘이 없으면 비슷한 종류 그림에 종류 색을 입혀 쓴다(`Data.WTYPES[종류].icon`, `Data.wicon_base`, `main._witem_icon`). 받으면 바로 바뀐다.
- 등급 그림 규칙은 38번 2장과 같다(하: 녹슨 회색, 중: 깨끗한 강철, 상: 초록 보석, 레어: 파란 보석과 빛, 유니크: 금 장식과 금빛).

## 2. 시트 (직업마다 한 장, 4줄 × 5칸: 줄마다 종류 하나, 왼쪽에서 오른쪽으로 하 → 유니크)

### 전사 (`img/무기 아이템3 전사.png`)
| 줄 | 종류 | 이름 | ID (하 → 유니크) |
|---|---|---|---|
| 1 | katana | 태도 | `witem_w_war_1e`, `witem_w_war_2e`, `witem_w_war_3e`, `witem_w_war_4e`, `witem_w_war_5e` |
| 2 | flail | 도리깨 | `witem_w_war_1f`, `witem_w_war_2f`, `witem_w_war_3f`, `witem_w_war_4f`, `witem_w_war_5f` |
| 3 | halberd | 미늘도끼 | `witem_w_war_1g`, `witem_w_war_2g`, `witem_w_war_3g`, `witem_w_war_4g`, `witem_w_war_5g` |
| 4 | gauntlet | 건틀릿 | `witem_w_war_1h`, `witem_w_war_2h`, `witem_w_war_3h`, `witem_w_war_4h`, `witem_w_war_5h` |

### 마법사 (`img/무기 아이템3 마법사.png`)
| 줄 | 종류 | 이름 | ID (하 → 유니크) |
|---|---|---|---|
| 1 | rod | 뇌전봉 | `witem_w_mag_1e`, `witem_w_mag_2e`, `witem_w_mag_3e`, `witem_w_mag_4e`, `witem_w_mag_5e` |
| 2 | crystal | 얼음 수정 | `witem_w_mag_1f`, `witem_w_mag_2f`, `witem_w_mag_3f`, `witem_w_mag_4f`, `witem_w_mag_5f` |
| 3 | lantern | 불꽃 등불 | `witem_w_mag_1g`, `witem_w_mag_2g`, `witem_w_mag_3g`, `witem_w_mag_4g`, `witem_w_mag_5g` |
| 4 | scroll | 마법 두루마리 | `witem_w_mag_1h`, `witem_w_mag_2h`, `witem_w_mag_3h`, `witem_w_mag_4h`, `witem_w_mag_5h` |

### 엘프 (`img/무기 아이템3 엘프.png`)
| 줄 | 종류 | 이름 | ID (하 → 유니크) |
|---|---|---|---|
| 1 | recurve | 곡궁 | `witem_w_elf_1e`, `witem_w_elf_2e`, `witem_w_elf_3e`, `witem_w_elf_4e`, `witem_w_elf_5e` |
| 2 | javelin | 투창 | `witem_w_elf_1f`, `witem_w_elf_2f`, `witem_w_elf_3f`, `witem_w_elf_4f`, `witem_w_elf_5f` |
| 3 | blowgun | 독침 대롱 | `witem_w_elf_1g`, `witem_w_elf_2g`, `witem_w_elf_3g`, `witem_w_elf_4g`, `witem_w_elf_5g` |
| 4 | chakram | 차크람 | `witem_w_elf_1h`, `witem_w_elf_2h`, `witem_w_elf_3h`, `witem_w_elf_4h`, `witem_w_elf_5h` |

### 성전사 (`img/무기 아이템3 성전사.png`)
| 줄 | 종류 | 이름 | ID (하 → 유니크) |
|---|---|---|---|
| 1 | morningstar | 모닝스타 | `witem_w_pal_1e`, `witem_w_pal_2e`, `witem_w_pal_3e`, `witem_w_pal_4e`, `witem_w_pal_5e` |
| 2 | towershield | 대방패 | `witem_w_pal_1f`, `witem_w_pal_2f`, `witem_w_pal_3f`, `witem_w_pal_4f`, `witem_w_pal_5f` |
| 3 | censer | 향로 | `witem_w_pal_1g`, `witem_w_pal_2g`, `witem_w_pal_3g`, `witem_w_pal_4g`, `witem_w_pal_5g` |
| 4 | holysword | 성검 | `witem_w_pal_1h`, `witem_w_pal_2h`, `witem_w_pal_3h`, `witem_w_pal_4h`, `witem_w_pal_5h` |

### 네크로맨서 (`img/무기 아이템3 네크로맨서.png`)
| 줄 | 종류 | 이름 | ID (하 → 유니크) |
|---|---|---|---|
| 1 | bonewand | 뼈 완드 | `witem_w_nec_1e`, `witem_w_nec_2e`, `witem_w_nec_3e`, `witem_w_nec_4e`, `witem_w_nec_5e` |
| 2 | soulchain | 영혼 사슬 | `witem_w_nec_1f`, `witem_w_nec_2f`, `witem_w_nec_3f`, `witem_w_nec_4f`, `witem_w_nec_5f` |
| 3 | urn | 유골함 | `witem_w_nec_1g`, `witem_w_nec_2g`, `witem_w_nec_3g`, `witem_w_nec_4g`, `witem_w_nec_5g` |
| 4 | doll | 저주 인형 | `witem_w_nec_1h`, `witem_w_nec_2h`, `witem_w_nec_3h`, `witem_w_nec_4h`, `witem_w_nec_5h` |

## 3. 생성 프롬프트 (직업마다 한 장)

### 전사
```
{STYLE}
twenty warrior weapon item icons for a dark fantasy RPG inventory; steel, iron and red-orange accents,
image size 1536x1024, magenta background, 32x32 game pixels per icon, 4 rows of 5 icons with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right (round items upright), symbol only with no frame and no background plate,
every row is one weapon type: row 1 a slender curved single-edged katana, row 2 a flail: short handle, chain and spiked iron ball, row 3 a halberd: long pole with an axe blade and spike, row 4 a single armored fist gauntlet,
in every row the 5 icons go from weakest to strongest left to right and look clearly better each step:
icon 1 common (rusty, worn, dull grey), icon 2 fine (clean steel), icon 3 superior (polished, small green gem),
icon 4 rare (ornate, blue gems, faint blue glow), icon 5 unique (gold ornaments, strong golden aura)
```

### 마법사
```
{STYLE}
twenty mage weapon item icons for a dark fantasy RPG inventory; wood, crystal blue and gold, arcane purple-blue glow,
image size 1536x1024, magenta background, 32x32 game pixels per icon, 4 rows of 5 icons with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right (round items upright), symbol only with no frame and no background plate,
every row is one weapon type: row 1 a short metal rod crackling with yellow lightning, row 2 a floating pale-blue ice crystal shard, row 3 a hanging lantern with a fire inside, row 4 a rolled magic scroll with a wax seal,
in every row the 5 icons go from weakest to strongest left to right and look clearly better each step:
icon 1 common (rusty, worn, dull grey), icon 2 fine (clean steel), icon 3 superior (polished, small green gem),
icon 4 rare (ornate, blue gems, faint blue glow), icon 5 unique (gold ornaments, strong golden aura)
```

### 엘프
```
{STYLE}
twenty elf weapon item icons for a dark fantasy RPG inventory; wood, leaf green and silver,
image size 1536x1024, magenta background, 32x32 game pixels per icon, 4 rows of 5 icons with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right (round items upright), symbol only with no frame and no background plate,
every row is one weapon type: row 1 a recurve bow with curled tips, row 2 a light throwing javelin, row 3 a thin blowgun tube with a green poison dart, row 4 a round bladed throwing ring (chakram),
in every row the 5 icons go from weakest to strongest left to right and look clearly better each step:
icon 1 common (rusty, worn, dull grey), icon 2 fine (clean steel), icon 3 superior (polished, small green gem),
icon 4 rare (ornate, blue gems, faint blue glow), icon 5 unique (gold ornaments, strong golden aura)
```

### 성전사
```
{STYLE}
twenty paladin weapon item icons for a dark fantasy RPG inventory; silver, white and gold, holy light,
image size 1536x1024, magenta background, 32x32 game pixels per icon, 4 rows of 5 icons with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right (round items upright), symbol only with no frame and no background plate,
every row is one weapon type: row 1 a morning star: spiked ball on a handle, row 2 a tall tower shield with a holy emblem, row 3 a swinging holy censer on a chain with smoke, row 4 a holy longsword with a cross guard,
in every row the 5 icons go from weakest to strongest left to right and look clearly better each step:
icon 1 common (rusty, worn, dull grey), icon 2 fine (clean steel), icon 3 superior (polished, small green gem),
icon 4 rare (ornate, blue gems, faint blue glow), icon 5 unique (gold ornaments, strong golden aura)
```

### 네크로맨서
```
{STYLE}
twenty necromancer weapon item icons for a dark fantasy RPG inventory; bone, black iron, sickly green and purple,
image size 1536x1024, magenta background, 32x32 game pixels per icon, 4 rows of 5 icons with wide magenta gaps,
each weapon drawn diagonally from bottom-left to top-right (round items upright), symbol only with no frame and no background plate,
every row is one weapon type: row 1 a short wand made of bone, row 2 a coiled chain glowing with pale-blue souls, row 3 a small funeral urn with a skull lid, row 4 a stitched voodoo curse doll with pins,
in every row the 5 icons go from weakest to strongest left to right and look clearly better each step:
icon 1 common (rusty, worn, dull grey), icon 2 fine (clean steel), icon 3 superior (polished, small green gem),
icon 4 rare (ornate, blue gems, faint blue glow), icon 5 unique (gold ornaments, strong golden aura)
```

## 4. 추출
- 시트 키 `witem3_<직업>` (`tools/extract.py`), 줄마다 5칸. 받은 뒤 `_contact/witem3_<직업>.png`에서 순서를 눈으로 확인한다.
