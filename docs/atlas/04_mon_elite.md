# 04. 엘리트 몬스터 11종 (`mon_*_elite`)

상태: spec / 셀 32×32 / 종당 6프레임 × 11종 = 66프레임 / 흰색 피격판 자동 생성 (총 132칸)

## 1. 역할과 코드 사용처
- 엘리트는 일반 몬스터의 강화판입니다. `monsters.gd`가 `elite == 1`이면 크기 `ELITE_SCALE`을 곱하고 **금색 틴트**(1.0, 0.85, 0.45)를 곱합니다. HP는 12배입니다.
- 지금은 일반 스프라이트를 확대해서 씁니다. 이 md의 그림은 **엘리트 전용 32×32**입니다.
- 엘리트 그림은 금색 장식이 **이미 들어 있으므로**, 틴트와 확대를 코드에서 끕니다(23번).
- 일반 몬스터(02, 03번)가 `art` 상태가 된 뒤에 만듭니다. **해당 일반 몬스터 이동 첫 프레임을 기준 이미지로 첨부**합니다.

## 2. 프레임 목록
| ID | 모션 | 개수 |
|---|---|---|
| `mon_{종}_elite_move_0..3` | 이동(루프) | 4 |
| `mon_{종}_elite_die_0..1` | 사망(1회) | 2 |

`{종}` = 02번 5종 + 03번 6종 = 11종. **합계 11 × 6 = 66프레임.**
피벗: 셀 하단 중앙에서 3px 위. 박쥐와 서큐버스는 셀 중앙.

## 3. 엘리트 공통 디자인
일반 몬스터와 **같은 비율과 같은 대표색**을 유지합니다. 그리고 다음 4가지를 더합니다.

| 요소 | 내용 |
|---|---|
| 크기 | 일반의 약 1.6배(16px → 약 26px) |
| 금장식 | 어깨, 머리, 허리에 금색 `#f8d040` 장식 3곳 이상 |
| 뾰족한 갑옷 | 어깨 가시, 팔 보호구 등 실루엣을 키우는 요소 |
| 발광 눈 | 눈이 흰색에 가깝게 밝고 크게 빛남. 코드의 발광 이펙트 없이도 읽혀야 함 |

대표색 비중은 일반과 같게(70% 이상) 유지합니다. 금색은 포인트로만 씁니다.

## 4. 모션 설계

### 4.1 이동 (루프, 프레임당 140ms)
엘리트는 일반보다 **무겁게** 움직입니다. 오르내림은 2px이고, 접지 프레임에서 몸이 가장 낮습니다.

| 프레임 | 공통 구성 |
|---|---|
| 0 | 접지, 몸이 가장 낮음(스쿼시), 금장식이 한 박자 늦게 아래로 흔들림 |
| 1 | 올라가는 중, 몸이 늘어남 |
| 2 | 반대 접지, 몸이 낮음 |
| 3 | 올라가는 중, 무기/팔을 크게 휘두름 |

종별 포인트(일반의 고유 동작을 확대한 것)
| 종 | 포인트 |
|---|---|
| goblin | 큰 도약, 단검이 대검처럼 큼, 접지 때 바닥에 먼지(그림에 포함하지 않고 코드 이펙트) |
| skeleton | 방패에 가시, 칼이 크고 발광, 턱이 크게 열림 |
| bat | 날개 폭이 셀 전체(32px)를 쓰고, 날개 끝에 금색 갈고리 |
| zombie | 몸이 넓고 한쪽 팔이 비대, 걸을 때 몸 전체가 흔들림 |
| imp | 큰 불꽃 손, 꼬리 끝이 불꽃 |
| ghoul | 팔 길이가 몸의 2배, 발톱이 금속 |
| wolf | 갈기가 곤두서고 눈이 빛남, 몸 길이가 셀 전체 |
| skeleton_archer | 활이 불꽃 장식, 화살통에 화살 다수 |
| fishman | 지느러미가 크게 펴짐, 창에 금장식 |
| succubus | 날개 4장 느낌으로 크게, 불꽃 같은 꼬리 |
| necromancer | 어깨에 해골, 지팡이 해골이 커짐, 로브 아래 영혼 불꽃 |

### 4.2 사망 (1회)
엘리트 처치는 **크게** 보여야 합니다. 몸 프레임 2장 + `13_fx_death.md`의 엘리트 폭발 이펙트가 합쳐집니다.

| 프레임 | 구성 | ms |
|---|---|---|
| 0 | 갑옷이 벌어지며 금장식이 튕겨 나감, 몸이 크게 젖혀짐 | 80 hold |
| 1 | 몸이 쪼그라들며 금장식 조각과 대표색 잔해가 흩어짐. 가운데 밝은 코어 | 160 |

## 5. 생성 프롬프트
일반 몬스터 이동 첫 프레임을 기준 이미지로 첨부하고, 종마다 이동 줄(4셀)과 사망 줄(2셀)을 요청합니다.

### 5.1 이동 줄
```
{STYLE} {MOTION}
Using the attached sprite as the base design, draw its ELITE version walk animation, 4 cells in a single row,
32x32 game pixels per cell, loops seamlessly, about 1.6 times bigger, same proportions and same dominant color,
added gold trim #f8d040 on shoulders, head and belt, spiked armor pieces, brightly glowing near-white eyes,
heavy gait: lower squash on contact frames, gold trim lags one frame behind the body, {ELITE_NOTES}
```

### 5.2 사망 줄
```
{STYLE} {MOTION}
Using the attached sprite as the base design, ELITE death animation, 2 cells in a single row, 32x32 game pixels per cell,
cell 1 armor bursting apart with gold trim pieces flying outward, body thrown far back,
cell 2 the body shrinking with fragments of the dominant color and gold scattered around a bright core
```

### 5.3 종별 `{ELITE_NOTES}`
| 종 | 값 |
|---|---|
| goblin | `huge leaps, dagger enlarged like a short sword, ears with gold rings` |
| skeleton | `spiked shield, large glowing sword, jaw wide open` |
| bat | `wings spanning the whole cell with gold hooks at the tips` |
| zombie | `one oversized arm, broad body swaying, iron collar` |
| imp | `big flaming hands, tail tip on fire, golden horns enlarged` |
| ghoul | `arms twice as long as the body, metal claws` |
| wolf | `bristling mane, body spanning the whole cell width, glowing eyes` |
| skeleton_archer | `flame-trimmed bow, quiver full of arrows, gold shoulder plate` |
| fishman | `fully spread fins, gold-trimmed spear` |
| succubus | `four-wing silhouette, flame-like tail, gold circlet` |
| necromancer | `skulls on the shoulders, enlarged skull staff, soul flames under the robe` |

## 6. 후처리
1. 01~03번과 같은 절차를 따릅니다. 목표 크기는 32×32입니다.
2. 금색은 `#f8d040` 하나로 통일하고 음영은 `#c09020` 한 단계만 씁니다. 금색이 섞이는 면적이 대표색보다 커지면 다시 요청합니다.
3. 16px 일반 몬스터와 **한 화면에 놓아** 크기와 가독성을 비교합니다.
4. `art/atlas_src/mon_elite/{ID}.png`로 저장합니다.

## 7. 코드 연결 (23번에서 수정)
| 위치 | 바꿀 내용 |
|---|---|
| `monsters.gd` `render()` | `elite == 1`이면 엘리트 프레임 테이블을 사용. `ELITE_SCALE` 곱과 금색 틴트 삭제 |
| `monsters.gd` `spawn()` | `rad[i]`를 엘리트 스프라이트 크기에 맞게 유지(반지름은 지금처럼 `ELITE_SCALE` 곱) |
| 사망 | 엘리트는 `die_0..1` + 엘리트 폭발 이펙트를 시체 목록에 추가 |
| UV 테이블 | 종 11 × (일반 7 + 엘리트 6)을 한 테이블에 모음 |

## 8. 확정 체크리스트
- [ ] 11종 모두 이동 4, 사망 2프레임이 있다
- [ ] 일반 몬스터와 나란히 두면 **한눈에 엘리트로 읽힌다**
- [ ] 대표색 비중이 일반과 같고 금색은 포인트에 그친다
- [ ] 눈이 밝게 빛난다
- [ ] 접지 프레임에서 몸이 가장 낮다
- [ ] 반투명 픽셀이 없고 종당 20색 이하다
