# 48. 직업 장비 아이콘 (`gear_<직업>_<부위>_<종>`)

상태: spec / 셀 32×32 / 직업마다 29개 정지 아이콘(부위 5 × 5종 + 직업 장신구 4), 시트 5장

## 1. 역할과 코드 사용처
- 장비는 직업 전용이다(`Data.CLASS_GEAR`): 부위 5개(투구, 갑옷, 장갑, 장화, 보조) × 기본형 5종 + 직업 전용 반지 2종·목걸이 2종. 공용 반지·목걸이는 49번.
- 등급(5단계)과 접두어는 그림을 바꾸지 않고 테두리 색과 아이콘 색으로 구분한다.
- 정식 아이콘 `gear_<직업>_<부위>_<종(0~4)>`, `gear_<직업>_ring_<0~1>`, `gear_<직업>_neck_<0~1>`이 아틀라스에 있으면 `ui.gicon`이 바로 쓴다. 없으면 공용 등급 아이콘(`item_<부위>_<등급>`, 보조는 직업 무기 아이콘)을 쓴다.
- 직업 세트 장비(`u_*@직업`)는 그 직업의 0번 기본형 아이콘에 세트 색 + 분홍 테두리를 쓴다.
- 시트: 줄 1~5 = 기본형(종 0~4), 칸 = 부위(투구, 갑옷, 장갑, 장화, 보조). 줄 6 = 직업 반지 0, 반지 1, 목걸이 0, 목걸이 1. 같은 직업은 한 색 테마.

## 2. 프레임 목록

### 전사 (`gear_warrior_*`, 색: steel grey, dark iron, crimson accents)
| 종 | 투구 | 갑옷 | 장갑 | 장화 | 보조 |
|---|---|---|---|---|---|
| 0 | 철 투구 | 판금 갑옷 | 건틀릿 | 철 장화 | 철 방패 |
| 1 | 뿔 투구 | 사슬 갑옷 | 가죽 손목대 | 돌격 장화 | 가시 방패 |
| 2 | 기사의 면갑 | 전쟁 갑주 | 강철 주먹 | 강철 각반 | 탑 방패 |
| 3 | 대장 투구 | 가죽 흉갑 | 검투사 장갑 | 전투 장화 | 버클러 |
| 4 | 광전사 두건 | 용비늘 갑옷 | 피 묻은 장갑 | 질풍 장화 | 용 문양 방패 |
| 장신구 | 반지0 전사의 인장 | 반지1 투사의 반지 | 목걸이0 전쟁 훈장 | 목걸이1 늑대 이빨 목걸이 | (빈 칸) |

### 마법사 (`gear_mage_*`, 색: deep blue, violet, starry gold accents)
| 종 | 투구 | 갑옷 | 장갑 | 장화 | 보조 |
|---|---|---|---|---|---|
| 0 | 마법사 모자 | 로브 | 비단 장갑 | 마법 신발 | 마력 구슬 |
| 1 | 별빛 고깔 | 비단 법의 | 룬 장갑 | 순간이동 신발 | 수정 구슬 |
| 2 | 현자의 관 | 마력 망토 | 마력 손싸개 | 별 걸음 | 원소 오브 |
| 3 | 대마법사 두건 | 대마법사의 옷 | 불꽃 장갑 | 구름 신발 | 마도서 |
| 4 | 불꽃 왕관 | 얼음 비단 옷 | 별빛 장갑 | 룬 장화 | 번개 구슬 |
| 장신구 | 반지0 마력 반지 | 반지1 원소 반지 | 목걸이0 마나 수정 목걸이 | 목걸이1 별의 펜던트 | (빈 칸) |

### 엘프 (`gear_elf_*`, 색: forest green, leather brown, leaf gold accents)
| 종 | 투구 | 갑옷 | 장갑 | 장화 | 보조 |
|---|---|---|---|---|---|
| 0 | 두건 | 가죽 갑옷 | 궁수 장갑 | 숲 장화 | 화살통 |
| 1 | 사냥꾼 모자 | 숲의 망토 | 사냥 손목대 | 사슴 가죽 신 | 독 화살통 |
| 2 | 잎사귀 관 | 비늘 조끼 | 바람 장갑 | 바람 걸음 | 정령 화살통 |
| 3 | 바람 두건 | 엘프 사슬옷 | 독사 장갑 | 그림자 장화 | 번개 화살통 |
| 4 | 달빛 관 | 달빛 로브 | 매 장갑 | 나무뿌리 신 | 사냥꾼 화살통 |
| 장신구 | 반지0 궁수의 반지 | 반지1 숲의 반지 | 목걸이0 나뭇잎 목걸이 | 목걸이1 정령석 목걸이 | (빈 칸) |

### 성전사 (`gear_paladin_*`, 색: white, silver, holy gold, sky blue accents)
| 종 | 투구 | 갑옷 | 장갑 | 장화 | 보조 |
|---|---|---|---|---|---|
| 0 | 성기사 투구 | 성갑 | 성스러운 손목 | 순례자 장화 | 성서 |
| 1 | 후광 투구 | 축복받은 사슬갑옷 | 기도 장갑 | 성전 각반 | 성방패 |
| 2 | 십자군 면갑 | 순례자 법의 | 심판의 건틀릿 | 은빛 장화 | 성유물함 |
| 3 | 천사 날개 투구 | 성스러운 갑옷 | 축복 건틀릿 | 천사 장화 | 빛의 방패 |
| 4 | 심판관 투구 | 빛의 판금 | 빛의 손목 | 심판 각반 | 기도서 |
| 장신구 | 반지0 성스러운 반지 | 반지1 맹세의 반지 | 목걸이0 성스러운 목걸이 | 목걸이1 십자가 목걸이 | (빈 칸) |

### 네크로맨서 (`gear_necromancer_*`, 색: black, bone white, sickly green, purple accents)
| 종 | 투구 | 갑옷 | 장갑 | 장화 | 보조 |
|---|---|---|---|---|---|
| 0 | 해골 두건 | 망자의 로브 | 뼈 손아귀 | 그림자 신발 | 해골 부적 |
| 1 | 망령 가면 | 수의 | 시체 장갑 | 무덤 장화 | 영혼 단지 |
| 2 | 뼈 왕관 | 뼈 흉갑 | 저주 손싸개 | 영혼 걸음 | 저주 인형 |
| 3 | 사신 두건 | 역병 로브 | 영혼 장갑 | 해골 장화 | 사령서 |
| 4 | 역병 가면 | 어둠 망토 | 사신의 손 | 안개 걸음 | 뼈 지팡이 부적 |
| 장신구 | 반지0 해골 반지 | 반지1 영혼 반지 | 목걸이0 뼈 목걸이 | 목걸이1 망령 펜던트 | (빈 칸) |

## 3. 생성 프롬프트 (직업마다 한 장)

### 전사
```
{STYLE}
warrior class equipment icons for a dark fantasy survivor game, 6 rows x 5 columns, image size 1024x1536, magenta background,
32x32 game pixels per cell, one item per cell, front view icon, bold readable silhouette at 32px, strong dark outline,
columns from left to right: helmet, body armor, gloves, boots, off-hand item; shared color theme: steel grey, dark iron, crimson accents,
row 1: a plain round iron helmet with a nose guard, a heavy steel plate breastplate, heavy steel gauntlets, iron-plated boots, a round iron shield with a boss,
row 2: an iron helmet with two curved horns, a chainmail shirt with leather trim, brown leather bracers with buckles, leather boots with steel shin plates, a dark shield covered in spikes,
row 3: a closed knight helm with a slit visor and a red plume, a spiked dark war harness with crimson cloth, spiked steel knuckle gauntlets, tall steel greaves, a tall rectangular tower shield with a crimson stripe,
row 4: a captain helm with a gold crest, a brown leather cuirass, gladiator gloves with arm straps, sturdy brown battle boots, a small round wooden buckler,
row 5: a red berserker hood with a bone mask, green dragonscale armor, leather gloves stained with blood, light boots with wind streaks, a kite shield with a red dragon crest,
row 6 (only 4 items, last cell empty): a heavy iron signet ring with a sword mark, a bronze fighter ring, a war medal on a red ribbon, a necklace of wolf fangs
```

### 마법사
```
{STYLE}
mage class equipment icons for a dark fantasy survivor game, 6 rows x 5 columns, image size 1024x1536, magenta background,
32x32 game pixels per cell, one item per cell, front view icon, bold readable silhouette at 32px, strong dark outline,
columns from left to right: helmet, body armor, gloves, boots, off-hand item; shared color theme: deep blue, violet, starry gold accents,
row 1: a tall pointed blue wizard hat with a wide brim, a simple blue mage robe with a rope belt, thin white silk gloves, soft blue cloth shoes with curled toes, a glowing blue mana orb on a small stand,
row 2: a violet pointed cone hat sprinkled with gold stars, an elegant violet silk vestment with gold trim, dark gloves with glowing orange runes, shoes leaving a violet teleport sparkle, a clear crystal ball with a gold clover glint,
row 3: a thin gold circlet with a blue gem, a dark cloak with glowing blue rune lines, hand wraps crackling with blue mana, dark boots with a gold star buckle, an orb swirling with fire, ice and lightning,
row 4: a deep purple archmage hood with gold runes, a long archmage coat with a high collar and stars, red gloves wrapped in small flames, white shoes on a small cloud, a thick open spellbook with floating letters,
row 5: a crown of living flames, a pale icy silk robe with frost patterns, dark blue gloves with tiny star sparkles, boots engraved with glowing runes, an orb crackling with yellow lightning,
row 6 (only 4 items, last cell empty): a silver ring with a glowing blue mana gem, a ring with three tiny elemental gems, a necklace with a blue mana crystal, a gold star pendant
```

### 엘프
```
{STYLE}
elf class equipment icons for a dark fantasy survivor game, 6 rows x 5 columns, image size 1024x1536, magenta background,
32x32 game pixels per cell, one item per cell, front view icon, bold readable silhouette at 32px, strong dark outline,
columns from left to right: helmet, body armor, gloves, boots, off-hand item; shared color theme: forest green, leather brown, leaf gold accents,
row 1: a green ranger hood, brown leather armor with straps, archer gloves with a finger tab, soft green forest boots, a leather quiver full of arrows,
row 2: a brown hunter cap with a feather, a mossy green forest cloak, leather hunting bracers with a knife strap, light deerskin shoes, a dark quiver with dripping green poison arrows,
row 3: a crown woven from golden leaves, a green scale vest, pale green gloves with swirling wind marks, boots with leaf wings at the ankles, a white quiver with glowing spirit arrows,
row 4: a pale green hood with wind swirls, fine silver elven chainmail, dark green gloves with snake scales, black soft boots trailing shadow, a quiver of arrows sparking with lightning,
row 5: a silver moon circlet, a pale blue moonlight robe, brown gloves with falcon feathers, shoes wrapped in tree roots and moss, a large hunter quiver with red fletching,
row 6 (only 4 items, last cell empty): a green ring with an arrow emblem, a wooden ring wrapped in leaves, a necklace of green leaves, a necklace with a glowing spirit stone
```

### 성전사
```
{STYLE}
paladin class equipment icons for a dark fantasy survivor game, 6 rows x 5 columns, image size 1024x1536, magenta background,
32x32 game pixels per cell, one item per cell, front view icon, bold readable silhouette at 32px, strong dark outline,
columns from left to right: helmet, body armor, gloves, boots, off-hand item; shared color theme: white, silver, holy gold, sky blue accents,
row 1: a silver paladin helm with a gold cross, shining silver holy plate with a gold sun, silver bracers with gold trim, simple brown pilgrim boots, a thick holy book with a gold cross,
row 2: a white helm with a floating golden halo, blessed chainmail with a white tabard, white gloves with prayer beads, silver crusade greaves, a white kite shield with a gold cross,
row 3: a closed crusader great helm with a cross visor, a cream pilgrim vestment with a blue stole, gold gauntlets glowing with holy light, shining silver boots with small wings, a small gold reliquary box glowing softly,
row 4: a silver helm with white angel wings, sacred white and gold armor glowing softly, silver gauntlets with a blessing rune, white boots with tiny angel wings, a round gold shield radiating light,
row 5: a heavy gold judicator helm, gold plate armor radiating light, white bracers emitting light rays, heavy gold judgment greaves, a small blue prayer book with a ribbon,
row 6 (only 4 items, last cell empty): a silver ring with a white holy gem, a gold oath ring with a cross, a sacred necklace with a glowing white gem, a silver cross necklace
```

### 네크로맨서
```
{STYLE}
necromancer class equipment icons for a dark fantasy survivor game, 6 rows x 5 columns, image size 1024x1536, magenta background,
32x32 game pixels per cell, one item per cell, front view icon, bold readable silhouette at 32px, strong dark outline,
columns from left to right: helmet, body armor, gloves, boots, off-hand item; shared color theme: black, bone white, sickly green, purple accents,
row 1: a black hood with a skull clasp, a tattered black robe, skeletal bone gauntlets, black shoes trailing shadow smoke, a skull fetish hung on a cord,
row 2: a pale ghost mask with green eye glow, a grey burial shroud wrapped with chains, pale stitched corpse gloves, muddy grave boots with bone spurs, a clay jar leaking green soul mist,
row 3: a crown made of bones, a breastplate made of ribs and bones, black hand wraps with purple curse runes, ghostly green boots, a stitched voodoo doll with pins,
row 4: a black reaper hood with a dark face, a green-stained plague robe, ghostly green gloves, boots decorated with small skulls, a black necromantic tome with a skull cover,
row 5: a bird-beaked plague mask, a black cloak dissolving into shadow, black clawed reaper hands, grey boots fading into mist, a short bone wand charm with a green gem,
row 6 (only 4 items, last cell empty): a bone ring with a tiny skull, a ring with a swirling green soul gem, a necklace of small bones, a purple wraith pendant with ghost mist
```

## 4. 시트 파일과 추출
- 저장: `img/직업 장비 <직업>.png` (전사, 마법사, 엘프, 성전사, 네크로맨서)
- `tools/extract.py` 시트 키 `cgear_<직업>` (공용 아틀라스: 장비 화면·상점이 다른 직업 장비도 보여 주기 때문).

## 5. 확정 체크리스트
- [ ] 칸 순서가 투구, 갑옷, 장갑, 장화, 보조이고 줄이 종 0~4 순서다
- [ ] 6번째 줄이 반지 2, 목걸이 2다
- [ ] 32px에서 부위가 바로 구분된다
- [ ] 직업마다 색 테마가 다르다
