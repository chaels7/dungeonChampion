# 60. 기술 카드 장면 그림 (`godot/assets/skillart/<id>.png`)

상태: spec / 아틀라스가 아닌 낱장 그림 / 직업마다 시트 1장(4칸 × 3줄 = 기술 12개)

## 1. 역할과 코드 사용처
- 레벨이 올라 기술 칸이 열리면 카드 3장이 나온다. 카드마다 이 장면 그림 + 아이콘 + 이름 + 설명 + 쿨타임 + 진화 미리보기를 보여 준다.
- 진화 카드는 같은 장면 그림에 금색 테두리와 빛 효과를 코드로 입힌다.
- 줄 = 칸(Q, E, R), 칸 = 후보 1~4 순서(`docs/plans/2026-12-09-skill-fx-sound-plan.md` 1장 표와 같은 순서).
- 그림이 없으면 카드에 아이콘을 크게 그린다.

## 2. 공통 규칙
- 1536×1024, 4칸 × 3줄, 칸마다 같은 크기의 장면(배경 있음). 칸 사이는 **8px 순검정 줄**(자르기용). 글자, 테두리 장식 없음.
- 각 장면: 어두운 던전 바닥 위에서 그 직업 주인공(첨부 시트와 같은 모습)이 기술을 쓰는 순간, 몬스터 몇 마리가 맞는 모습. 기술 효과가 장면의 주인공이 되게 크게.

## 3. 생성 프롬프트 (직업마다 한 장)
```
{STYLE}
skill card illustration sheet, image size 1536x1024, a grid of 4 columns and 3 rows of equal scene panels separated by 8 pixel pure black gutters, no text, no frames, no borders inside panels,
each panel is a small pixel art action scene on a dark dungeon floor showing the attached WARRIOR KNIGHT hero using one skill against a few monsters, the skill effect large and clear,
row 1: shield charge knocking monsters back / throwing a chain hook pulling an elite monster / splitting the ground with a straight shockwave / blocking with the shield and counter slashing,
row 2: spinning blade whirlwind / slamming the ground in a big circular shockwave / drinking red blood streams from monsters with a red aura / three quick forward slashes,
row 3: a battle cry with a red shock ring / berserk with a blood red aura / a giant blade executing a weakened monster / a red war banner planted with a glowing area
```
```
{STYLE}
skill card illustration sheet, image size 1536x1024, a grid of 4 columns and 3 rows of equal scene panels separated by 8 pixel pure black gutters, no text, no frames, no borders inside panels,
each panel is a small pixel art action scene on a dark dungeon floor showing the attached MAGE hero using one skill against a few monsters, the skill effect large and clear,
row 1: blinking away in lightning / a wall of fire behind the mage / a blue hexagon mana shield blocking hits / sliding on an ice path,
row 2: a crackling lightning ball / chain lightning jumping between monsters / fire pillars erupting / homing purple arcane missiles,
row 3: monsters frozen in ice prisons / a huge blizzard / an orb of three elements overloading / a dark gravity sphere pulling monsters in
```
```
{STYLE}
skill card illustration sheet, image size 1536x1024, a grid of 4 columns and 3 rows of equal scene panels separated by 8 pixel pure black gutters, no text, no frames, no borders inside panels,
each panel is a small pixel art action scene on a dark dungeon floor showing the attached ELF RANGER hero using one skill against a few monsters, the skill effect large and clear,
row 1: leaping back shooting a fan of arrows / running fast with wind blades / monsters stepping on exploding traps / rolling away leaving a shadow decoy,
row 2: a piercing snipe shot through a big monster / arrows raining from the sky / poison arrows with green mist / one giant glowing arrow piercing a line of monsters,
row 3: thorny vines binding monsters / a giant spirit wolf fighting beside the elf / a glowing hawk eye with arrows all critical / tree spirits whipping monsters with vines
```
```
{STYLE}
skill card illustration sheet, image size 1536x1024, a grid of 4 columns and 3 rows of equal scene panels separated by 8 pixel pure black gutters, no text, no frames, no borders inside panels,
each panel is a small pixel art action scene on a dark dungeon floor showing the attached PALADIN hero using one skill against a few monsters, the skill effect large and clear,
row 1: a burst of holy light healing / charging forward leaving a trail of light / golden chains binding monsters / throwing a glowing hammer into the ground,
row 2: pulling monsters close with a taunt behind a shield / pillars of light falling on monsters / a mirror shield reflecting attacks / a dome of holy light burning monsters,
row 3: a huge wave of faith light / a guardian angel spreading wings behind the paladin / a large golden sanctuary glyph slowing monsters / a pillar of blood and light empowering the paladin
```
```
{STYLE}
skill card illustration sheet, image size 1536x1024, a grid of 4 columns and 3 rows of equal scene panels separated by 8 pixel pure black gutters, no text, no frames, no borders inside panels,
each panel is a small pixel art action scene on a dark dungeon floor showing the attached NECROMANCER hero using one skill against a few monsters, the skill effect large and clear,
row 1: green souls pulled out of corpses / corpses exploding in green gore / a wall of bones blocking monsters / teleporting through green smoke onto a corpse,
row 2: a toxic green plague cloud / bone spears flying in all directions / a red life drain beam from a big monster / purple curse marks over monsters,
row 3: a giant bone golem smashing / a huge scythe sweeping monsters / transforming into a lich with green flames / a ghostly gate releasing ghosts onto monsters
```

## 4. 시트 파일과 자르기
- 저장: `img/전사 기술 카드.png`, `img/마법사 기술 카드.png`, `img/엘프 기술 카드.png`, `img/성전사 기술 카드.png`, `img/네크로맨서 기술 카드.png`
- 검정 줄로 12칸을 잘라 `godot/assets/skillart/<id>.png`(약 256×160, `Image.BOX`로 줄임)로 저장한다. 아틀라스에 넣지 않는다(카드를 열 때만 불러온다).

## 5. 확정 체크리스트
- [ ] 12칸이 기술 순서대로다
- [ ] 카드 크기(약 260px 폭)에서 무슨 기술인지 알아볼 수 있다
