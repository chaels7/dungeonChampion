# 41. 새 스테이지 보스 3명 (`boss_spider_queen`, `boss_frost_lich`, `boss_flame_golem`)

상태: spec / 셀 64×64 / 보스마다 29프레임(idle 4, walk 6, atk 5, skill 5, hurt 1, die 8)

## 1. 역할과 코드 사용처
- 한 판 = 한 스테이지, 스테이지마다 보스 1명(`Data.STAGES`). 1 해골왕, 2 도살자, **3 거미 여왕, 4 서리 리치, 5 화염 골렘**, 6 마왕.
- 보스는 정식 그림을 `Data.BOSS_DRAW`(1.6배)로 크게 그린다. 지금 새 보스 3명은 다른 보스 그림에 색을 입힌 임시 그림(`Data.MON_SPRITE`).
- `boss.gd`가 부르는 자세: `_walk`(이동), `_atk`(기술 1·2 발사), `_skill`(소환, 바닥 공격 예고), `_hurt`, `_die`. 07번(마왕) 정의서와 같은 줄 구성과 박자를 따른다.
- 정식 그림이 들어오면 `boss.gd` `_pose`가 자동으로 그것을 쓴다(`atlas.has_anim(id + "_walk")`).

## 2. 보스별 디자인과 기술
| ID | 디자인 | 기술(그림 동작) |
|---|---|---|
| `boss_spider_queen` | 거대한 검은 거미 하반신 + 창백한 여왕 상반신, 붉은 눈 여덟 개, 등에 독 주머니(초록 `#7ad040`), 왕관 같은 뿔 | atk: 거미줄을 세 갈래로 뱉음 / skill: 배를 들어 새끼 거미를 쏟아냄, 독 웅덩이 |
| `boss_frost_lich` | 해진 하늘색 로브의 해골 마법사, 얼음 왕관, 지팡이 끝 푸른 수정, 발밑에 서리 안개 | atk: 지팡이를 휘둘러 얼음 고리를 퍼뜨림 / skill: 두 팔을 들어 눈보라를 부름 |
| `boss_flame_golem` | 검은 현무암 덩어리 몸, 틈새로 흐르는 용암(`#f08a28`), 머리 위 불꽃, 거대한 주먹 | atk: 몸을 열어 화염 고리를 뿜음 / skill: 주먹을 들어 땅을 내리쳐 운석을 부름, 분노 때 돌진 |

## 3. 프레임 목록 (보스마다 같음)
| 줄 | ID | 개수 | 루프 |
|---|---|---|---|
| 1 | `<보스>_idle_0..3` | 4 | 예 |
| 2 | `<보스>_walk_0..5` | 6 | 예 |
| 3 | `<보스>_atk_0..4` | 5 | 아니오 (프레임 2가 발사) |
| 4 | `<보스>_skill_0..4` | 5 | 아니오 (프레임 2가 소환/내리침) |
| 5 | `<보스>_hurt_0` | 1 | 아니오 |
| 6 | `<보스>_die_0..7` | 8 | 아니오 |

## 4. 생성 프롬프트 (보스마다 한 장)
```
{STYLE}
Spider Queen boss sprite sheet for a dark fantasy survivor game, 6 rows, image size 1536x1536, magenta background, 64x64 game pixels per cell, facing right, imposing boss silhouette filling the cell,
a giant black spider lower body with a pale queen torso, eight red eyes, a crown of horns, green venom sacs on the back,
row 1 idle 4 cells (legs shifting, venom sacs pulsing), row 2 walk 6 cells (legs scuttling), row 3 attack 5 cells (rears back and spits three strands of web, frame 3 is the spit),
row 4 skill 5 cells (raises the abdomen and pours out small spiders, green venom drips), row 5 hurt 1 cell, row 6 death 8 cells (legs curl, body collapses into a venom puddle)
```
```
{STYLE}
Frost Lich boss sprite sheet for a dark fantasy survivor game, 6 rows, image size 1536x1536, magenta background, 64x64 game pixels per cell, facing right, imposing boss silhouette filling the cell,
a floating skeletal mage in a tattered light blue robe, an ice crown, a staff topped with a blue crystal, frost mist at the feet, glowing cyan eye lights,
row 1 idle 4 cells (robe flowing, crystal pulsing), row 2 walk 6 cells (gliding, mist trailing), row 3 attack 5 cells (swings the staff and releases a ring of ice shards, frame 3 is the release),
row 4 skill 5 cells (raises both arms and summons a blizzard, snowflakes swirl), row 5 hurt 1 cell, row 6 death 8 cells (the ice crown cracks, the body shatters into ice shards and falls as a pile of frost)
```
```
{STYLE}
Flame Golem boss sprite sheet for a dark fantasy survivor game, 6 rows, image size 1536x1536, magenta background, 64x64 game pixels per cell, facing right, imposing boss silhouette filling the cell,
a massive golem of black basalt rocks with molten lava flowing through the cracks, a fire burning on top of the head, huge fists, glowing orange core in the chest,
row 1 idle 4 cells (lava pulsing, head fire flickering), row 2 walk 6 cells (heavy stomping steps), row 3 attack 5 cells (opens the chest and blasts a ring of fireballs, frame 3 is the blast),
row 4 skill 5 cells (raises both fists and slams the ground, meteors start to fall), row 5 hurt 1 cell, row 6 death 8 cells (cracks spread, lava bursts out, the rocks crumble into a cooling pile)
```

## 5. 시트 파일과 추출
- 저장: `img/보스 거미 여왕.png`, `img/보스 서리 리치.png`, `img/보스 화염 골렘.png`
- `tools/extract.py`에 `boss_butcher`와 같은 모양으로 `boss_spider_queen`, `boss_frost_lich`, `boss_flame_golem` 키를 추가한다(`labels=False`, rows는 위 표). 공용 아틀라스.

## 6. 확정 체크리스트
- [ ] 보스마다 29프레임이 표 순서대로 잘렸다
- [ ] 1.6배로 그렸을 때 화면에서 보스답게 크고 또렷하다
- [ ] atk, skill의 발사 프레임이 2번(0부터)에 있다
