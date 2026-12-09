# 02. 기본 몬스터 5종 (`mon_goblin`, `mon_skeleton`, `mon_bat`, `mon_zombie`, `mon_imp`)

상태: spec / 셀 16×16 / 종당 7프레임 × 5종 = 35프레임 / 흰색 피격판 자동 생성 (총 70칸)

## 1. 역할과 코드 사용처
- 화면을 가장 많이 채우는 적입니다. 수천 마리가 겹치므로 **실루엣과 대표색**이 전부입니다.
- `monsters.gd`가 종당 2프레임(`{id}_0`, `{id}_1`)을 `anim` 값으로 번갈아 그립니다. `render()`는 `int(anim*2)&1`로 프레임을 고르고, `anim`은 `dt*1.6`씩 늘어납니다.
- 이 md는 이동을 4프레임으로, 사망을 3프레임으로 늘립니다. 사망 프레임은 지금 코드에 없는 기능이라 23번에서 "시체 연출 목록"을 추가합니다.
- 틴트: 일반 몬스터는 `MON_TINT`가 흰색이라 그림 색이 그대로 나옵니다.

## 2. 프레임 목록
피벗은 셀 하단 중앙에서 2px 위(발바닥)입니다. 박쥐만 셀 중앙입니다.

| ID | 모션 | 개수 |
|---|---|---|
| `mon_{종}_move_0..3` | 이동(루프) | 4 |
| `mon_{종}_die_0..2` | 사망(1회) | 3 |

`{종}` = `goblin`, `skeleton`, `bat`, `zombie`, `imp`. **합계 5종 × 7 = 35프레임.**

지금 코드는 `mon_goblin_0`, `mon_goblin_1`을 찾으므로, 이행 기간에 쓸 별칭을 둡니다: `mon_goblin_0 = move_0`, `mon_goblin_1 = move_2`.
지금 코드의 `y` 보정(`frame 0`이면 -2px)은 4프레임 이동 그림에 몸의 오르내림이 **이미 들어 있어서** 삭제합니다.

## 3. 디자인 고정 사항
`atlas.ts`의 임시 도트와 같은 몬스터입니다. 스타일은 01번(주인공)의 확정 이미지를 기준 이미지로 첨부합니다.

| 종 | 대표색 | 실루엣 키워드 | 외형 |
|---|---|---|---|
| goblin | 연두 `#58a040` | 작음, 큰 뾰족 귀, 가로로 넓은 머리 | 노란 눈, 갈색 옷, 작은 단검 |
| skeleton | 뼈 `#e8e0c8` | 사각 방패, 긴 칼 | 움푹한 눈, 갈색 둥근 방패, 녹슨 칼 |
| bat | 보라 `#8a52c0` | **좌우로 넓은 날개** | 빨간 눈, 몸은 작고 날개가 넓음 |
| zombie | 녹색 `#6a8a3a` | 앞으로 뻗은 두 팔, 두꺼운 몸 | 찢어진 보라 옷, 빨간 눈 |
| imp | 빨강 `#c02828` | 뿔 2개, 꼬리 | 금색 뿔, 노란 눈, 꼬리가 길게 말림 |

## 4. 모션 설계

이동 4프레임은 모두 **몸의 오르내림 1px + 종 고유 동작**이 있어야 합니다. 프레임 시간은 모두 120ms(`spd` 값으로 코드가 빠르기를 조절)입니다.

### 4.1 이동 (루프, 종마다 다름)

| 종 | 0 | 1 | 2 | 3 | 특징 |
|---|---|---|---|---|---|
| goblin | 웅크림(몸 -1) | 도약(몸 +1, 세로로 늘어남) | 공중, 단검을 앞으로 찌름 | 착지(스쿼시) | 총총 뛰는 걸음. 귀가 한 프레임 늦게 튐 |
| skeleton | 접지, 방패를 몸 앞에 | 한 발 올림, 턱이 열림 | 접지, 칼을 어깨로 듦 | 한 발 올림, 턱이 닫힘 | 뻣뻣한 행진. 턱이 딱딱거림 |
| bat | 날개 위(몸 -1) | 날개 중간 내려옴 | 날개 아래(몸 +1) | 날개 중간 올라옴 | 날개 폭이 프레임마다 크게 변함. 몸은 날개와 반대로 움직임 |
| zombie | 앞발 접지, 머리가 앞으로 처짐 | 몸이 앞으로 기울어짐(스트레치) | 뒷발을 끌며 접지 | 몸이 뒤로 일어남, 팔이 위로 | 질질 끄는 느린 걸음. 한 팔이 더 높음 |
| imp | 깡충(몸 +1), 꼬리가 아래로 | 정점, 꼬리가 위로 말림 | 착지(스쿼시) | 도약 준비, 꼬리가 앞으로 | 경쾌한 도약. 손끝에 작은 불꽃 점 |

### 4.2 사망 (1회)
지금은 파편과 연기만 있습니다. 시체 프레임 3장이 더해지면 처치가 더 읽힙니다. **이펙트(`13_fx_death.md`)가 위에 얹히므로 몸 그림은 간결하게** 합니다.

| 프레임 | 공통 의미 | ms |
|---|---|---|
| 0 | 충격: 몸이 크게 뒤로 젖혀지고 팔다리가 벌어짐. 흰색 프레임과 어울리게 가장 활짝 펴진 포즈 | 60 hold |
| 1 | 붕괴: 종별 방식으로 무너지는 중 | 80 |
| 2 | 잔해: 바닥에 낮게 깔린 잔해(높이 3~5px). 마지막에 서서히 사라짐 | 200 |

| 종 | 1 (붕괴) | 2 (잔해) |
|---|---|---|
| goblin | 뒤로 넘어짐, 단검이 튕겨 나감 | 큰 귀가 위로 선 채 누운 몸 |
| skeleton | 뼈가 흩어짐, 머리뼈가 공중에 | 머리뼈와 갈비뼈 더미, 방패 조각 |
| bat | 날개가 접히며 낙하 | 구겨진 날개 한 덩이 |
| zombie | 앞으로 무너짐, 팔이 떨어져 나감 | 썩은 살덩이와 누더기 |
| imp | 불꽃이 터지며 몸이 쪼그라듦 | 그을린 재와 뿔 하나 |

## 5. 생성 프롬프트

종마다 **이동 줄(4셀)** 과 **사망 줄(3셀)** 을 따로 요청합니다. 첫 번째 종의 이동 줄은 01번 주인공 이미지를 기준 이미지로 첨부합니다.
`{STYLE}`, `{MOTION}`은 `00_INDEX.md` 1장입니다.

### 5.1 이동 줄 템플릿
```
{STYLE} {MOTION}
enemy walk animation, 4 cells in a single row, 16x16 game pixels per cell, loops seamlessly,
{MONSTER}, {MOVE_NOTES}
```

### 5.2 사망 줄 템플릿
```
{STYLE} {MOTION}
enemy death animation, 3 cells in a single row, 16x16 game pixels per cell,
cell 1 big impact pose with limbs flung out, cell 2 {COLLAPSE}, cell 3 {REMAINS} lying low on the ground,
{MONSTER}
```

### 5.3 종별 `{MONSTER}`, `{MOVE_NOTES}`, `{COLLAPSE}`, `{REMAINS}`

| 종 | MONSTER | MOVE_NOTES | COLLAPSE | REMAINS |
|---|---|---|---|---|
| goblin | `small fast goblin, bright green skin, huge pointed ears, yellow eyes, brown rags, tiny dagger in the right hand` | `hopping gait: crouch, leap stretched upward, mid-air dagger thrust, landing squash, ears bounce one frame late` | `falling backward, the dagger flying off` | `a flat green body with the ears pointing up` |
| skeleton | `skeleton soldier, bone white, hollow eye sockets, cracked round wooden shield on the left arm, rusty sword in the right hand` | `stiff marching gait, shield held in front, jaw opens and closes, sword lifted to the shoulder on the third cell` | `bones bursting apart, skull in the air` | `a low pile of ribs, a skull and shield fragments` |
| bat | `purple bat with very wide spread wings, tiny body, red eyes, small fangs` | `wing flap cycle: wings up, mid down, wings low, mid up, the body bobs opposite to the wings, wings change width strongly` | `wings folding while falling` | `a crumpled bundle of wings` |
| zombie | `slow bulky rotting zombie, green skin, torn purple clothes, red eyes, both arms stretched forward` | `shambling gait: head droops forward, body leans stretched forward, one foot drags, the body straightens with arms rising, one arm higher than the other` | `collapsing forward, one arm falling off` | `a heap of rotten flesh and rags` |
| imp | `small red demon imp, golden horns, yellow eyes, long curled tail, tiny flame at the fingertips` | `bouncy skipping gait: hop up with the tail drooping, apex with the tail curled up, landing squash, crouch with the tail forward` | `flames bursting and the body shrinking` | `a pile of scorched ash with one golden horn` |

## 6. 후처리
1. 줄을 셀 수로 균등 분할하고 마젠타를 투명으로 바꿉니다.
2. **발바닥(박쥐는 몸 중심)** 이 모든 프레임에서 같은 위치에 오도록 정렬합니다. 오르내림은 4.1 표의 값만 허용합니다.
3. nearest로 16×16까지 줄입니다. 16×16 안에서 몸이 닿는 경계는 가장자리 1px을 비웁니다. (스프라이트 간 번짐 방지)
4. 팔레트를 `ASSETS.md` 2장 색으로 고정하고 반투명 픽셀을 없앱니다.
5. 외곽선을 `#14101c` 1px로 통일합니다.
6. 5종을 **16px 크기로 나란히** 놓고 실루엣이 구분되는지 봅니다. 안 되면 색보다 **윤곽**(귀, 날개, 뿔)을 키웁니다.
7. `art/atlas_src/mon_basic/{ID}.png`로 저장합니다.

## 7. 코드 연결 (23번에서 수정)
| 위치 | 지금 | 바꿀 내용 |
|---|---|---|
| `monsters.gd` `_init` | 종당 2프레임 UV 테이블 | 종당 move 4 + die 3 프레임 테이블 |
| `monsters.gd` `render()` | `int(anim*2)&1`, `y - (0 또는 2)` | `int(anim*2)%4`, 몸 오르내림 보정 삭제 |
| `monsters.gd` `move()` | `anim += dt*1.6` | 프레임 시간 120ms 기준으로 재조정 |
| 사망 처리 | `compact()`가 바로 제거 | 시체 목록(위치, 종, 남은 시간)에 넣고 die_0~2를 재생. 상한 약 200개 |
| 흰색 판 | `#w` 2프레임 | `#w` 7프레임(die_0도 필수) |

## 8. 확정 체크리스트
- [ ] 5종 모두 이동 4프레임, 사망 3프레임이 있다
- [ ] 4.1 표의 오르내림과 고유 동작이 보인다
- [ ] 16px로 줄여 5종을 나란히 놓았을 때 실루엣이 구분된다
- [ ] 대표색이 겹치지 않는다 (연두, 뼈색, 보라, 녹색, 빨강)
- [ ] 박쥐 날개 폭이 프레임마다 크게 달라진다
- [ ] 사망 프레임 0이 가장 활짝 펴진 포즈다
- [ ] 반투명 픽셀이 없고 사용 색이 종당 16색 이하다
- [ ] 주인공(01)과 나란히 놓았을 때 스타일이 맞는다
