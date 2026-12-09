# 03. 추가 몬스터 6종 (`mon_ghoul`, `mon_wolf`, `mon_skeleton_archer`, `mon_fishman`, `mon_succubus`, `mon_necromancer`)

상태: spec / 셀 16×16 / 48프레임 / 흰색 피격판 자동 생성 (총 96칸)

## 1. 역할과 코드 사용처
- 지금 코드(`data.gd`의 `MON_IDS`)에는 이 6종이 없습니다. 02번과 같은 방식으로 아틀라스에 넣고, `MON_IDS`에 추가하는 것은 23번에서 합니다.
- 우선순위가 P1~P2라서 02번의 스타일이 확정된 뒤에 생성합니다. **02번 이미지를 기준 이미지로 첨부**합니다.
- 원거리 3종(해골궁수, 어인, 강령사)은 공격 모션 2프레임이 더 있습니다. 공격 프레임은 "쏘기 직전 예고"를 읽게 하는 것이 목적입니다.

## 2. 프레임 목록
| ID | 모션 | 개수 |
|---|---|---|
| `mon_{종}_move_0..3` | 이동(루프) | 4 |
| `mon_{종}_die_0..2` | 사망(1회) | 3 |
| `mon_{종}_atk_0..1` | 공격(원거리 3종만) | 2 |

`{종}` = `ghoul`, `wolf`, `skeleton_archer`, `fishman`, `succubus`, `necromancer`.
**합계: 6종 × 7 = 42 + 원거리 3종 × 2 = 6 → 48프레임.**

피벗은 02번과 같습니다. 서큐버스는 박쥐처럼 셀 중앙입니다.

## 3. 디자인 고정 사항
| 종 | 대표색 | 실루엣 키워드 | 외형 |
|---|---|---|---|
| ghoul | 회청 `#7a8a9a` | 구부정함, **몸보다 긴 팔**, 발톱 | 창백한 피부, 튀어나온 갈비뼈, 노란 눈 |
| wolf | 회갈색 `#8a7a68` | **가로로 긴 몸**, 뾰족 귀, 꼬리 | 달리는 자세, 빛나는 노란 눈, 이빨 |
| skeleton_archer | 뼈 + 갈색 | 활이 큰 호를 그림 | 해골, 가죽 조각, 어깨에 화살통 |
| fishman | 청록 `#3a9a9a` | 머리 지느러미, 물갈퀴 손, 창 | 독자 디자인(기존 캐릭터와 닮지 않게), 비늘, 둥근 눈 |
| succubus | 자주 `#b0308a` | 박쥐 날개, 작은 뿔, 하트 꼬리 | 보라 몸, 자주 날개, 분홍 눈 |
| necromancer | 검보라 `#3a2a5a` | 후드, **해골 지팡이** | 후드 속 해골 얼굴, 초록 눈 불빛, 긴 로브 |

## 4. 모션 설계

모든 프레임은 120ms(원거리 공격은 아래 표)입니다.

### 4.1 이동 (루프)
| 종 | 0 | 1 | 2 | 3 | 특징 |
|---|---|---|---|---|---|
| ghoul | 네 발 접지, 몸이 낮음 | 긴 팔을 앞으로 던짐 | 팔 접지, 몸이 앞으로 쏠림 | 뒷발이 끌려옴 | 팔로 땅을 짚으며 달리는 걸음. 손톱이 땅에 긁힘 |
| wolf | 몸을 웅크림(몸이 가장 짧음) | 뒷다리로 박참(스트레치 시작) | 공중, 몸이 가장 길게 뻗음(네 발 모두 뜸) | 앞발 착지(스쿼시) | **질주 사이클**. 꼬리가 몸과 반대로 흔들림 |
| skeleton_archer | 접지, 활을 몸 옆에 | 한 발 올림 | 접지, 화살을 시위에 걸 준비 | 한 발 올림 | 뻣뻣한 걸음. 화살통이 흔들림 |
| fishman | 한 발 내밀며 몸이 한쪽으로 기움 | 몸이 반대로 기움, 창이 흔들림 | 뒤뚱 접지 | 몸이 곧게 | 뒤뚱거리는 오리걸음. 머리 지느러미가 늦게 따라옴 |
| succubus | 날개 위, 몸이 가장 낮음 | 날개 중간 | 날개 아래, 몸이 가장 높음 | 날개 중간 | 박쥐보다 느리고 우아함. 꼬리가 반대로 휨 |
| necromancer | 로브 자락이 왼쪽, 지팡이 앞 | 몸이 떠오름 | 자락이 오른쪽 | 몸이 내려옴 | 걷지 않고 미끄러짐. 로브 아래가 발 없이 흔들리고 지팡이 눈에서 불빛이 깜빡임 |

### 4.2 공격 (원거리 3종, 1회)
| 종 | 프레임 0 (예고, ms) | 프레임 1 (발사, ms) |
|---|---|---|
| skeleton_archer | 활을 최대로 당김, 몸이 뒤로 -1px (160) | 시위를 놓음, 화살이 사라지고 활이 앞으로 휘청 (100) |
| fishman | 창을 뒤로 당김, 몸을 낮춤 (160) | 창이 앞으로 길게 뻗음, 몸이 +2px 돌진 (100) |
| necromancer | 지팡이를 높이 듦, 눈 불빛이 크게 켜짐 (200) | 지팡이를 앞으로 내리침, 불빛이 앞으로 쏘아짐 (100) |

예고 프레임은 **플레이어가 피할 수 있게** 길게(160~200ms) 보여줍니다. 이것이 이 모션의 가장 큰 목적입니다.

### 4.3 사망 (1회)
| 종 | 0 (충격, 60ms hold) | 1 (붕괴, 80ms) | 2 (잔해, 200ms) |
|---|---|---|---|
| ghoul | 팔이 위로 활짝 | 앞으로 엎어지며 팔이 늘어짐 | 긴 팔이 몸 앞으로 뻗은 채 누움 |
| wolf | 몸이 뒤집히며 공중 | 옆으로 구르며 떨어짐 | 옆으로 누운 몸, 혀가 나옴 |
| skeleton_archer | 활이 튕겨 나가고 뼈가 벌어짐 | 뼈가 흩어짐 | 뼈 더미와 부러진 활 |
| fishman | 창을 놓침, 비늘이 튐 | 뒤로 쓰러지며 지느러미가 펴짐 | 창과 비늘 몇 장이 있는 몸 |
| succubus | 날개가 활짝 펴짐 | 날개가 찢어지며 낙하 | 찢어진 날개와 그을린 자국(분홍 연기) |
| necromancer | 로브가 부풀며 지팡이가 위로 | 로브가 가라앉으며 해골 얼굴이 드러남 | 빈 로브와 부러진 지팡이, 초록 불빛이 꺼짐 |

## 5. 생성 프롬프트
02번과 같은 템플릿을 씁니다. 원거리 3종은 **공격 줄(2셀)** 을 추가로 요청합니다.

### 5.1 이동 줄 / 사망 줄 템플릿
```
{STYLE} {MOTION}
enemy walk animation, 4 cells in a single row, 16x16 game pixels per cell, loops seamlessly,
{MONSTER}, {MOVE_NOTES}
```
```
{STYLE} {MOTION}
enemy death animation, 3 cells in a single row, 16x16 game pixels per cell,
cell 1 big impact pose with limbs flung out, cell 2 {COLLAPSE}, cell 3 {REMAINS} lying low on the ground,
{MONSTER}
```

### 5.2 공격 줄 템플릿
```
{STYLE} {MOTION}
enemy ranged attack animation, 2 cells in a single row, 16x16 game pixels per cell,
cell 1 long readable wind-up telegraph pose: {WINDUP}, cell 2 release: {RELEASE},
{MONSTER}
```

### 5.3 종별 값
| 종 | MONSTER | MOVE_NOTES | COLLAPSE | REMAINS |
|---|---|---|---|---|
| ghoul | `hunched grey-blue ghoul, pale skin, visible ribs, very long arms longer than the body with sharp claws, yellow eyes` | `knuckle-walking lope: four limbs low, arms thrown forward, arms touch the ground with the body pitched forward, hind feet dragged` | `falling forward with the long arms limp` | `a body lying with the long arms stretched out in front` |
| wolf | `grey-brown wolf running, long horizontal body, pointed ears, glowing yellow eyes, bared teeth, bushy tail` | `gallop cycle: gathered compact crouch, hind-leg push-off starting to stretch, fully stretched airborne with all four legs off the ground, front-paw landing squash, tail swings opposite to the body` | `flipping over in the air then rolling sideways` | `a wolf lying on its side with the tongue out` |
| skeleton_archer | `skeleton archer, bone white, leather scraps, quiver on the back, holding a large curved bow` | `stiff marching gait with the bow at the side, the quiver swaying, nocking an arrow on the third cell` | `bones bursting apart, the bow flying off` | `a pile of bones and a broken bow` |
| fishman | `teal fish-man, original design not copying any known character, scales, fin crest on the head, webbed hands, round eyes, holding a short spear` | `waddling gait: leaning to one side, leaning to the other, wobbling contact, upright, the head fin follows one frame late` | `the spear dropped, falling backward with fins splayed` | `a body with the spear and a few scales on the ground` |
| succubus | `winged female demon in magenta and purple, small horns, bat wings, heart-shaped tail tip, pink glowing eyes` | `graceful flapping flight: wings up with the body low, mid, wings down with the body high, mid, tail curls opposite` | `wings torn and falling` | `torn wings and pink smoke` |
| necromancer | `hooded skeletal sorcerer in a dark violet long robe, skull staff, green glowing eyes under the hood` | `gliding instead of walking: robe hem swaying left, floating up, hem swaying right, sinking, the green light of the staff eyes flickers` | `the robe puffing up then collapsing, revealing the skull face` | `an empty robe, a broken staff, the green light gone` |

공격 값
| 종 | WINDUP | RELEASE |
|---|---|---|
| skeleton_archer | `bow drawn fully back, body leaning back one pixel, arrow nocked` | `string released, the bow springs forward, no arrow visible` |
| fishman | `spear pulled far back, body crouched low` | `spear thrust far forward, body lunging two pixels ahead` |
| necromancer | `staff raised high, eyes of the skull glowing large and green` | `staff slammed forward, a green glow shooting ahead` |

## 6. 후처리
02번 6장과 같습니다. 추가 사항:
1. 늑대는 몸이 가로로 길어 16px 셀에서 **좌우 가장자리까지** 씁니다. 그래도 경계 1px은 비웁니다.
2. 공격 프레임은 이동 프레임과 **발바닥 위치가 같아야** 전환 때 튀지 않습니다.
3. `art/atlas_src/mon_extra/{ID}.png`로 저장합니다.

## 7. 코드 연결 (23번에서 수정)
| 위치 | 바꿀 내용 |
|---|---|
| `data.gd` | `MON_IDS`, `MON_SPEED`, `MON_HP`, `MON_DMG`, `MON_R`, `MON_XP`, `MON_MINT`, `MON_WEIGHT`, `MON_BONE`에 6종 추가. 수치는 별도로 정함 |
| 원거리 3종 | 일정 거리에서 멈추고 `atk_0`(예고) → `atk_1`(발사) 후 투사체(`15_enemy_proj.md`) 생성하는 AI 추가 |
| 늑대 | 이동 속도가 빨라서 프레임 시간을 80ms로 줄이는 종별 설정 |

## 8. 확정 체크리스트
- [ ] 6종 모두 이동 4, 사망 3프레임이 있고 원거리 3종은 공격 2프레임이 있다
- [ ] 늑대의 3번째 프레임이 가장 길게 뻗는다
- [ ] 원거리 공격 예고 프레임을 16px에서도 알아볼 수 있다
- [ ] 02번 5종과 합친 11종이 16px에서 서로 구분된다
- [ ] 어인이 알려진 캐릭터와 닮지 않았다
- [ ] 반투명 픽셀이 없고 종당 16색 이하다
