# 53. 새 일반 몬스터 12종 (`mon_wraith` ~ `mon_demon_mage`)

상태: 적용됨(2026-12-09) / 셀 48×48 게임 픽셀 / 몬스터마다 9프레임(move 4, atk 2, die 3) / 시트 2장(장소 1~3, 장소 4~6)

## 1. 역할과 코드 사용처
- 몬스터 번호 17~28(`Data.MON_IDS`). 장소마다 두 종이 `Data.STAGES[*]["mons"]`에 들어간다. 행동은 `mobai.gd`.
- 그림이 오기 전에는 `Data.MON_SPRITE`의 기존 몬스터 그림에 `MON_TINT` 색을 입혀 `MON_SCALE` 크기로 그린다. 정식 그림(`<id>_move`)이 아틀라스에 생기면 `monsters.gd`가 자동으로 그것을 쓴다.
- 화면 높이는 `pack_atlas.py` `TARGET`이 맞춘다(새 시트 2장 모두 42px, 기존 `mon_extra`와 같음).
- `atk` 2프레임은 지금 코드에서 쓰지 않는다(원거리 몬스터 발사 자세용으로 미리 받아 둔다). `die` 3프레임은 처치 연출에 바로 쓴다.

## 2. 몬스터별 디자인
| 번호 | ID | 이름 | 장소 | 디자인 | 행동(mobai) |
|---|---|---|---|---|---|
| 17 | `mon_wraith` | 망령 | 1 던전 | 반투명 하늘색 유령, 찢어진 두건, 긴 손톱, 아래는 연기 꼬리 | 멀면 순간이동 |
| 18 | `mon_bone_guard` | 해골 방패병 | 1 던전 | 녹슨 원형 방패와 짧은 창을 든 해골, 투구 | 단단함(체력 높음) |
| 19 | `mon_maggot` | 구더기 떼 | 2 묘지 | 작은 흰 구더기 서너 마리가 뭉친 덩어리, 꿈틀 | 빠르고 약함, 무리 |
| 20 | `mon_pig_butcher` | 돼지 도살꾼 | 2 묘지 | 돼지 머리의 뚱뚱한 도살꾼, 피 묻은 앞치마, 작은 식칼 | 돌진 |
| 21 | `mon_toad` | 독두꺼비 | 3 늪 | 초록·보라 반점 두꺼비, 부푼 목주머니 | 독 침 발사 |
| 22 | `mon_spider` | 독거미 | 3 늪 | 검은 몸, 초록 독 무늬, 붉은 눈 | 거미줄 발사 |
| 23 | `mon_ice_wisp` | 얼음 정령 | 4 얼음 | 떠 있는 하늘색 얼음 결정 핵, 둘레의 눈 조각 | 느려지는 얼음 탄 |
| 24 | `mon_yeti` | 설인 | 4 얼음 | 흰 털의 큰 설인, 파란 얼굴, 큰 주먹 | 뛰어들어 내리치기 |
| 25 | `mon_salamander` | 불도마뱀 | 5 화산 | 주황 도마뱀, 등에 불꽃 갈기 | 불덩이 발사 |
| 26 | `mon_magma_slime` | 마그마 슬라임 | 5 화산 | 검은 껍질이 갈라진 주황 용암 슬라임 | 죽을 때 폭발 |
| 27 | `mon_hellhound` | 지옥견 | 6 지옥 | 검붉은 개, 불타는 갈기와 꼬리, 노란 눈 | 돌진 |
| 28 | `mon_demon_mage` | 악마 마법사 | 6 지옥 | 뿔 달린 작은 악마, 검은 로브, 손에 보라 불꽃 | 조준 탄 3발 |

## 3. 시트 구성 (두 장 같음)
- 1536×1024 정도, 마젠타 배경, 6줄 × 9칸(칸 약 170px), 셀 하나에 48×48 게임 픽셀. 줄 이름표·격자선·글자 없음.
- 줄마다 몬스터 하나: move 4칸 → atk 2칸 → die 3칸. 오른쪽을 본다. 같은 줄의 크기와 발 위치가 같다.

## 4. 생성 프롬프트
```
{STYLE}
monster sprite sheet for a dark fantasy survivor game, magenta #FF00FF background, 6 rows and 9 columns, 48x48 game pixels per cell, no labels, no grid lines, no text,
each row is one monster facing right: 4 move cells, then 2 attack cells, then 3 death cells, same size and same feet height within a row, crisp 1 pixel black outline, flat shading, no blur,
row 1 Wraith: a translucent light blue ghost with a torn hood, long claws and a smoky tail instead of legs (move: floating sway; attack: claws forward; death: fades into wisps),
row 2 Bone Guard: a skeleton soldier with a rusty round shield, a short spear and a dented helmet (move: marching with the shield up; attack: spear thrust; death: bones fall apart, shield drops),
row 3 Maggot Swarm: a clump of three or four fat white maggots wriggling together (move: squirming; attack: rearing up; death: squashed into goo),
row 4 Pig Butcher: a fat pig-headed butcher with a bloody apron and a small cleaver (move: running waddle; attack: cleaver chop; death: falls on its back),
row 5 Poison Toad: a green toad with purple spots and an inflated throat sac (move: hopping; attack: spits a green poison glob; death: bursts into green slime),
row 6 Venom Spider: a black spider with green venom markings and red eyes (move: scuttling; attack: spits a web strand; death: legs curl up)
```
```
{STYLE}
monster sprite sheet for a dark fantasy survivor game, magenta #FF00FF background, 6 rows and 9 columns, 48x48 game pixels per cell, no labels, no grid lines, no text,
each row is one monster facing right: 4 move cells, then 2 attack cells, then 3 death cells, same size and same feet height within a row, crisp 1 pixel black outline, flat shading, no blur,
row 1 Ice Wisp: a floating pale blue ice crystal core with orbiting snow shards (move: bobbing and spinning; attack: crystal flashes and fires a shard; death: shatters into ice dust),
row 2 Yeti: a big white-furred yeti with a blue face and huge fists (move: lumbering; attack: leaps and smashes both fists; death: topples into the snow),
row 3 Salamander: an orange lizard with a flaming mane along its back (move: crawling quickly; attack: opens the mouth and spits a fireball; death: the flames go out, turns grey),
row 4 Magma Slime: an orange lava slime with a cracked black crust (move: bouncing; attack: swelling and glowing; death: bursts into a splash of lava),
row 5 Hellhound: a dark red hound with a burning mane and tail and yellow eyes (move: running; attack: lunging bite; death: collapses and burns to ash),
row 6 Demon Mage: a small horned demon in a black robe holding purple fire in its hands (move: hovering walk; attack: thrusts both hands forward with purple fire; death: dissolves into purple smoke)
```

## 5. 시트 파일과 추출
- 저장: `img/새 몬스터 시트 A.png`(장소 1~3), `img/새 몬스터 시트 B.png`(장소 4~6)
- `tools/extract.py` 키 `mon_v3a`, `mon_v3b`(`cells=True`, 줄마다 move 4, atk 2, die 3). 망령·얼음 정령은 떠 있어 기준점이 중앙(`pv="c"`).
- `pack_atlas.py` `TARGET`: `mon_v3a` → `mon_wraith_move` 42px, `mon_v3b` → `mon_ice_wisp_move` 42px. 너무 크거나 작은 몬스터(구더기, 설인)는 `Data.MON_SCALE`가 아니라 그림 자체 크기로 차이가 난다(같은 시트 안 상대 크기 유지).

## 6. 확정 체크리스트
- [ ] 12종 × 9프레임이 줄 순서대로 잘렸다(줄이 밀리지 않았다)
- [ ] 장소 1~6 스테이지에서 기존 몬스터와 섞여도 한눈에 구분된다
- [ ] 임시 색 입힌 그림 대신 정식 그림이 나온다(`--stage=N`)
