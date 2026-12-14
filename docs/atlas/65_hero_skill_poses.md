# 65. 주인공 기술 고유 동작 (`hero_<직업>_<동작>`)

상태: 연결 완료(2026-12-14, 원본 `img6/`, 옷차림을 걷는 그림에 맞춰 다시 받음. 칸 선이 있는 시트는 전사뿐이라 전사만 `cells=True`) / 직업 아틀라스 / 직업마다 시트 1장(6줄 × 4칸), 주인공 시트와 같은 셀 크기

## 1. 역할과 코드 사용처
- 58번 기본 자세(cast, dash, power, guard) 4개만으로는 기술 12개가 다 비슷해 보인다. 기술마다 어울리는 동작 6개를 직업마다 더 넣는다.
- 기술 → 동작 표는 `actives.POSE_MAP`. 그림이 있으면 그 동작(`g.hero_play(동작, true)`), 없으면 58번 자세를 쓴다.
- 그림과 상관없이 코드 몸짓(`main.hero_kick`, `_kick_xf`)이 동작마다 몸을 다르게 움직인다(앞으로 찌르기, 뛰어 내려찍기, 커지며 포효, 공중제비 ...). 그림이 들어와도 그대로 겹쳐 쓴다.
- 기술 동작 동안(`main.pose_lock`) 자동 공격·피격 자세가 덮어쓰지 못한다.
- 칸 시간은 `main.HERO_MS`(4칸: 준비 → 동작 → 정점 → 마무리, 마지막 칸이 가장 길다).
- 전사는 기존 주인공 이름(`hero_lunge` 등), 나머지는 `hero_mage_blink` 식.

## 2. 프레임 목록 (줄마다 4칸)
| 직업 | 1줄 | 2줄 | 3줄 | 4줄 | 5줄 | 6줄 |
|---|---|---|---|---|---|---|
| 전사 | lunge: 방패 돌진(bash) | throw: 사슬 갈고리 던지기(hook) | chop: 두 손 내려찍기(rift, slam, execute, banner) | parry: 받아치기 자세(parry) | combo: 세 번 베기(combo) | roar: 포효(warcry, bloodlust, berserk) |
| 마법사 | blink: 빛으로 사라짐(blink) | slam: 지팡이로 바닥 찍기, 룬(firewall, pillar, prison) | barrier: 지팡이 가로로 막 펼치기(manashield) | point: 손바닥 내밀어 구체 쏘기(ball, missile) | zap: 두 손 번개(chain, overload) | sky: 지팡이를 하늘로(blizzard, gravity) |
| 엘프 | flip: 뒤 공중제비(vault, shadowroll) | wind: 바람 감고 도는 자세(windwalk, poisonarrow) | plant: 무릎 꿇고 땅에 손(bombtrap, vines, grove) | aim: 무릎 쏴 끝까지 당김(snipe, bigarrow, hawkeye) | volley: 하늘로 활 쏘기(arrowrain) | call: 손가락 휘파람·늑대 부르기(wolfking) |
| 성전사 | slam: 망치 바닥 내려찍기(nova, release, sanctum) | throw: 망치 던지기(hammerthrow, lightchain) | taunt: 방패를 망치로 두드림(taunt) | sky: 망치를 하늘로, 빛 기둥 부름(judgment, purge) | barrier: 방패 들고 빛나는 막(reflect, guardian) | pray: 무릎 꿇고 기도 → 일어섬(martyr) |
| 네크로맨서 | raise: 두 팔 들어 땅에서 불러냄(golem, bonewall, deadgate) | sweep: 낫 크게 휘두르기(scythe, harvest) | drain: 손 뻗어 영혼을 끌어당김(drain) | hurl: 뼈·독 구슬 던지기(bonevolley, plague) | curse: 손가락으로 저주, 해골 빛(curse, corpseboom) | roar: 리치 변신, 녹색 불꽃(lich) |

## 3. 생성 프롬프트 (직업마다 한 장, `img/기준 <직업> 대기.png`(대기 그림 8배)와 주인공 시트를 첨부)
- 2026-12-14 첫 시트는 옷차림이 걷는 그림과 달랐다(58번 기술 자세 그림을 따라 그림). 그래서 HERO LOOK에 옷차림을 직접 적고 58번 그림은 첨부하지 않는다.
```
{STYLE}
skill motion sprite sheet for the attached hero (WARRIOR KNIGHT), HERO LOOK (must match the attached idle sprite exactly, do not redesign): small chibi knight, round steel-grey helmet with a dark visor slit and the face visible below it, a single dark red plume on top of the helmet, steel-blue armor, a long dark blue cape, brown boots, a short silver sword in the right hand, NO shield, NO red cape, NO gold trim, match the exact art style, scale, outline thickness and chibi proportions of the attached reference sheet, same cell size, magenta background, 6 rows of 4 cells, no labels, no text, facing right, each row reads as wind-up, action, peak, recover,
row 1 shoulder charge: crouches low, then a hard forward lunge leading with the shoulder and the sword, dust at the feet,
row 2 chain hook throw: arm pulled back, then hurls a chain hook forward, arm fully extended, then yanks it back,
row 3 overhead chop: jumps with the sword raised over the head in both hands, then slams it down to the ground, knees bent on landing,
row 4 parry: sword angled up across the body, leaning back, a white spark where the blade blocks,
row 5 three-hit combo: quick horizontal slash, backhand slash, then a forward thrust, motion lines,
row 6 war cry: chest out, head thrown back, mouth open roaring, fists clenched, red rage glow around the body
```
```
{STYLE}
skill motion sprite sheet for the attached hero (MAGE), HERO LOOK (must match the attached idle sprite exactly, do not redesign): small chibi boy mage with short brown hair, a tall floppy deep blue pointed wizard hat with a gold band, a deep blue robe with gold trim and an orange sash, a curly brown wooden staff with a blue gem and small floating orange, blue and yellow orbs, NO hood, NO purple robe, match the exact art style, scale, outline thickness and chibi proportions of the attached reference sheet, same cell size, magenta background, 6 rows of 4 cells, no labels, no text, facing right, each row reads as wind-up, action, peak, recover,
row 1 blink: body turns into blue light particles and vanishes, then reappears in a flash,
row 2 ground slam: raises the staff, then strikes its tip into the ground, a glowing rune circle under the feet,
row 3 barrier: holds the staff horizontally in front with both hands, a translucent blue barrier opening,
row 4 orb throw: pulls one palm back charging a fire orb, then pushes the palm forward releasing it,
row 5 lightning: both hands thrust forward, crackling yellow lightning between the fingers, robe blown back,
row 6 sky call: lifts the staff straight up to the sky with both hands, looking up, ice and violet light spiralling above
```
```
{STYLE}
skill motion sprite sheet for the attached hero (ELF RANGER), HERO LOOK (must match the attached idle sprite exactly, do not redesign): small chibi elf girl with long pointed ears, blonde hair in a high ponytail, a green hood down on the shoulders, a green tunic and green cloak, brown belt and boots, a quiver on the back, a curved wooden longbow, match the exact art style, scale, outline thickness and chibi proportions of the attached reference sheet, same cell size, magenta background, 6 rows of 4 cells, no labels, no text, facing right, each row reads as wind-up, action, peak, recover,
row 1 back flip: crouches, then flips backward in the air, lands lightly in a crouch,
row 2 wind stance: spins on one foot with green wind wrapping around the body, cloak swirling,
row 3 plant: kneels on one knee and presses a palm to the ground, green leaves and sparks rising,
row 4 aimed shot: kneels on one knee and draws the bow to full, holds, then releases with a strong recoil,
row 5 sky volley: leans back and draws the bow pointing high into the sky, releases upward,
row 6 call: two fingers in the mouth whistling, the other arm raised, a faint wolf-shaped green glow behind
```
```
{STYLE}
skill motion sprite sheet for the attached hero (PALADIN), HERO LOOK (must match the attached idle sprite exactly, do not redesign): small stocky chibi paladin in bulky white-gold full plate armor, a closed great helm with a narrow visor and small white wings on the sides, a floating golden halo above the head, a big grey stone warhammer, a small red square shield with a gold sun emblem, NO blue cape, NO large cross shield, match the exact art style, scale, outline thickness and chibi proportions of the attached reference sheet, same cell size, magenta background, 6 rows of 4 cells, no labels, no text, facing right, each row reads as wind-up, action, peak, recover,
row 1 hammer slam: raises the hammer high with both hands, then smashes it into the ground, golden shockwave at the feet,
row 2 hammer throw: winds the hammer back over the shoulder, then hurls it forward, arm extended,
row 3 taunt: bangs the hammer on the shield, shouting, chin up, challenging,
row 4 sky judgment: points the hammer straight up to the sky, golden light pouring down on the head,
row 5 holy barrier: shield raised high in front, braced, glowing golden barrier around the shield,
row 6 prayer: kneels with head bowed and hands on the hammer handle, then rises with a halo of light
```
```
{STYLE}
skill motion sprite sheet for the attached hero (NECROMANCER), HERO LOOK (must match the attached idle sprite exactly, do not redesign): small chibi necromancer fully hidden in a ragged dark grey-black hooded cloak, the face is a black void with two glowing green eyes, tattered cloak hem, a bone staff topped with a skull wreathed in green flame, a small floating bone nearby, NO visible face, NO purple robe, match the exact art style, scale, outline thickness and chibi proportions of the attached reference sheet, same cell size, magenta background, 6 rows of 4 cells, no labels, no text, facing right, each row reads as wind-up, action, peak, recover,
row 1 raise dead: both arms lifted with palms up, green soul fire rising from the ground in front,
row 2 scythe sweep: pulls a spectral scythe back, then a wide horizontal sweep, a green crescent trail,
row 3 drain: one hand stretched forward with clawed fingers, green wisps being pulled into the palm, leaning back,
row 4 hurl: winds back and throws a bone shard or poison orb forward, robe flaring,
row 5 curse: points one finger forward, a glowing green skull sigil appears at the fingertip, eyes glowing,
row 6 lich form: arms spread wide, floating up slightly, body wreathed in tall green flames, skull face glowing
```

## 4. 시트 파일과 추출
- 저장: `img/전사 기술 동작.png`, `img/마법사 기술 동작.png`, `img/엘프 기술 동작.png`, `img/성전사 기술 동작.png`, `img/네크로맨서 기술 동작.png`
- `tools/extract.py` 키 `move_<직업>`(6줄 같은 간격, `_fx`, `f` 4.5는 58번과 같음). 받은 뒤 `_contact` 미리보기로 줄 경계를 확인하고, 어긋나면 58번처럼 `cuts`를 잰 값으로 바꾼다.
- 그 뒤 `python3 tools/pack_atlas.py` → `cd godot && godot --headless --import`. 코드는 고칠 필요 없다(`POSE_MAP`이 이름으로 찾는다).

## 5. 확정 체크리스트
- [ ] 주인공 시트와 크기·외곽선·비율이 같다(나란히 놓고 비교)
- [ ] 줄마다 동작이 걷기·기본 자세와 확실히 다르다
- [ ] 마지막 칸이 마무리 자세(다음에 걷기로 자연스럽게 돌아간다)
