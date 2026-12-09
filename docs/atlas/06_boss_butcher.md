# 06. 보스 도살자 (`boss_butcher`)

상태: spec / 셀 64×64 / 29프레임 / 흰색 피격판 자동 생성 (총 58칸)

## 1. 역할과 코드 사용처
- 두 번째 보스(420초). HP 5000. `boss.gd` 종류 1: **예고 0.9초 → 돌진 0.7초(속도 680) → 4.5초 휴식**을 반복합니다. 예고 중에는 이동이 거의 멈추고(`spd 0.1`) 몸이 깜빡입니다.
- 예고와 돌진은 플레이어가 **피할 수 있어야** 하므로 예고 모션의 가독성이 가장 중요합니다.
- 지금은 `mon_zombie`를 4.5배로 키운 붉은 틴트입니다. 전용 그림이 생기면 코드가 자동으로 씁니다.

## 2. 프레임 목록
피벗은 셀 하단 중앙에서 4px 위입니다.

| ID | 모션 | 개수 | 루프 |
|---|---|---|---|
| `boss_butcher_idle_0..3` | 대기 | 4 | 예 |
| `boss_butcher_walk_0..5` | 걷기 | 6 | 예 |
| `boss_butcher_atk_0..4` | 식칼 가로 베기(근접) | 5 | 아니오 |
| `boss_butcher_skill_0..4` | 돌진(예고 2 + 돌진 2 + 급정지 1) | 5 | 아래 참고 |
| `boss_butcher_hurt_0` | 피격 반응 | 1 | 아니오 |
| `boss_butcher_die_0..7` | 사망 | 8 | 아니오 |
| **합계** | | **29** | |

별칭(이행용): `boss_butcher_0 = walk_0`, `boss_butcher_1 = walk_3`.

## 3. 디자인 고정 사항
독자 디자인입니다. 기존 게임의 특정 캐릭터를 그대로 복제하지 않습니다.
- 뚱뚱하고 거대한 언데드 괴물. 몸통이 폭 넓은 사다리꼴, 팔이 굵음.
- 피 묻은 가죽 앞치마(`#6a4a2a`, 피 `#a01818`), 맨 팔은 창백한 회녹색(`#8a9a7a`).
- 사슬과 갈고리가 어깨에 걸림(`#6a7280`).
- 거대한 **식칼**: 폭이 넓고 두꺼운 직사각 날, 날 끝 피 얼룩. 오른손.
- 작은 눈(분노한 빨간 점 2개 `#e03030`), 머리에 자루 같은 두건.
- 몸 높이 약 50px, 폭 약 52px. 해골왕보다 **옆으로 넓은** 실루엣.

## 4. 모션 설계

### 4.1 대기 (루프)
| 프레임 | 포즈 | ms |
|---|---|---|
| 0 | 식칼을 어깨에 걸치고 서 있음, 배가 출렁임 | 240 |
| 1 | 배가 1px 올라가고 빨간 눈이 번뜩 | 200 |
| 2 | 식칼을 살짝 흔듦, 사슬이 흔들림 | 240 |
| 3 | 배가 내려감 | 200 |

### 4.2 걷기 (루프)
뒤뚱거리는 무거운 걸음. 접지 때 몸이 3px 눌리고 사슬이 한 박자 늦게 흔들립니다.

| 프레임 | 포즈 | ms |
|---|---|---|
| 0 | 오른발 쿵, 몸이 가장 낮음, 배가 출렁 | 120 |
| 1 | 몸이 올라가며 왼쪽으로 기움 | 120 |
| 2 | 왼발이 앞으로, 식칼이 흔들림 | 120 |
| 3 | 왼발 쿵, 몸이 가장 낮음 | 120 |
| 4 | 몸이 올라가며 오른쪽으로 기움 | 120 |
| 5 | 오른발이 앞으로, 프레임 0으로 이어짐 | 120 |

### 4.3 식칼 가로 베기 (근접)
| 프레임 | 포즈 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | 식칼을 뒤로 크게 돌려 뺌, 몸이 뒤로 | 예비 동작 | 180 |
| 1 | 몸을 비틀어 최대 장전, 눈이 번뜩 | 홀드 | 220 hold |
| 2 | **임팩트**: 식칼이 앞을 가로지르는 **긴 수평 스미어**, 몸이 앞으로 | 스미어 | 50 |
| 3 | 식칼이 반대편에 도달, 몸이 +4px 오버슈트, 배가 출렁 | 오버슈트 | 140 hold |
| 4 | 몸을 세우며 식칼을 어깨로 | 복귀 | 200 |

### 4.4 돌진 `boss_butcher_skill_0..4`
`boss.gd` 종류 1의 상태와 1:1로 맞춥니다.

| 프레임 | 코드 상태 | 포즈 | ms |
|---|---|---|---|
| 0 | 예고(0.9초 중 앞쪽) | 몸을 낮추고 식칼을 높이 듦, 어깨가 부풀며 **눈이 크게 붉게 빛남** | 450 (루프하지 않고 홀드) |
| 1 | 예고(뒤쪽) | 더 낮게 웅크림, 몸이 떨림(좌우 1px), 입에서 김이 나옴, 눈빛이 더 강함 | 450 hold |
| 2 | 돌진(루프 A) | 몸을 앞으로 완전히 기울임, 식칼을 앞으로 겨눔, 다리가 뒤로 길게 뻗음, 몸이 스트레치 | 100 (2↔3 반복) |
| 3 | 돌진(루프 B) | 반대 다리가 땅을 박참, 식칼이 위아래로 흔들림, 뒤쪽 속도선이 몸 뒤에 남음 | 100 |
| 4 | 돌진 종료 | 급정지: 발이 땅을 긁으며 몸이 뒤로 젖혀짐, 식칼이 앞으로 휘청 | 220 hold |

예고 프레임은 **붉은 눈과 낮은 자세**가 16px로 줄여도 보여야 합니다. 이 두 가지가 "곧 돌진한다"는 신호입니다.

### 4.5 피격 반응
`boss_butcher_hurt_0`: 배가 크게 출렁이며 몸이 뒤로, 눈이 감김. 0.5초에 한 번만 보여줍니다. 돌진 중에는 쓰지 않습니다.

### 4.6 사망 (8프레임)
| 프레임 | 포즈 | ms |
|---|---|---|
| 0 | 눈이 커지고 입이 벌어지며 몸이 뒤로 | 120 hold |
| 1 | 식칼을 떨어뜨림, 앞치마가 찢어짐 | 100 |
| 2 | 배가 터지듯 부풀고 어두운 피가 번짐 | 100 |
| 3 | 무릎이 꺾이며 몸이 아래로 | 100 |
| 4 | 무릎 꿇음, 사슬이 늘어짐 | 100 |
| 5 | 앞으로 쓰러지며 땅이 울림(몸 스쿼시) | 80 |
| 6 | 식칼이 튕겨 땅에 꽂힘, 갈고리가 굴러감 | 100 |
| 7 | 정지: 엎드린 거대한 몸, 옆에 식칼 | 정지 |

## 5. 생성 프롬프트
01~04번 확정 이미지를 스타일 기준으로, 05번 해골왕을 크기 기준으로 첨부합니다.

```
{BOSS} =
Butcher: a massive fat undead brute with a bloody leather apron, pale grey-green bare arms, chains and meat hooks over the shoulders,
a sack-like hood with tiny angry red eyes, a giant wide rectangular cleaver in the right hand with blood on the tip,
very wide trapezoid silhouette, original design, facing right
```

### 5.1 대기 (4셀)
```
{STYLE} {MOTION}
{BOSS}, idle animation, 4 cells in a single row, 64x64 game pixels per cell, loops seamlessly,
the cleaver resting on the shoulder, the belly jiggles, the chains swing, the red eyes flash once
```

### 5.2 걷기 (6셀)
```
{STYLE} {MOTION}
{BOSS}, heavy waddling walk cycle, 6 cells in a single row, 64x64 game pixels per cell, loops seamlessly,
the body squashes three pixels on every foot stomp, the belly jiggles, the chains swing one frame late, the body leans left and right
```

### 5.3 가로 베기 (5셀)
```
{STYLE} {MOTION}
{BOSS}, horizontal cleaver slash, 5 cells in a single row, 64x64 game pixels per cell,
cell 1 winding the cleaver far back, cell 2 twisted maximum tension with flashing eyes,
cell 3 IMPACT: the cleaver is a long horizontal white-and-grey motion smear across the whole cell, body stretched forward,
cell 4 overshoot with the cleaver on the far side and the belly jiggling, cell 5 straightening and resting the cleaver on the shoulder
```

### 5.4 돌진 (5셀)
```
{STYLE} {MOTION}
{BOSS}, charging attack animation, 5 cells in a single row, 64x64 game pixels per cell,
cell 1 telegraph: crouched low with the cleaver raised high, shoulders swollen, eyes glowing large and bright red,
cell 2 telegraph: even lower and trembling, steam from the mouth, eyes glowing brighter,
cell 3 charge frame A: body leaning fully forward, cleaver pointed ahead, legs stretched far behind, stretched body, speed lines behind,
cell 4 charge frame B: opposite leg kicking off the ground, cleaver bobbing, speed lines behind,
cell 5 skidding stop: feet scraping, body leaning back, cleaver staggering forward
```

### 5.5 피격 (1셀)
```
{STYLE} {MOTION}
{BOSS}, hurt reaction single cell, 64x64 game pixels, belly jiggling wildly, body thrown back, eyes shut
```

### 5.6 사망 (8셀, 4셀씩 2줄)
```
{STYLE} {MOTION}
{BOSS}, death animation part 1 of 2, 4 cells in a single row, 64x64 game pixels per cell,
cell 1 eyes huge and mouth open with the body thrown back, cell 2 dropping the cleaver while the apron tears,
cell 3 the belly bulging with dark blood, cell 4 the knees buckling and the body sinking
```
```
{STYLE} {MOTION}
{BOSS}, death animation part 2 of 2, 4 cells in a single row, 64x64 game pixels per cell,
cell 1 kneeling with the chains hanging limp, cell 2 falling forward with the body squashed against the ground,
cell 3 the cleaver bouncing and stuck in the ground while a hook rolls away, cell 4 still: a huge body lying face down with the cleaver beside it
```

## 6. 후처리
05번 6장과 같습니다. 추가 사항:
1. 돌진 프레임의 **속도선**(몸 뒤 선)은 불투명한 밝은 회색 도트로, 몸에서 떨어지지 않게 합니다.
2. 예고 프레임의 붉은 눈은 `#ff3030`, 그 외 프레임의 눈은 `#e03030`으로 구분해 예고 가독성을 높입니다.
3. `art/atlas_src/boss_butcher/{ID}.png`로 저장합니다.

## 7. 코드 연결 (23번에서 수정)
| 위치 | 바꿀 내용 |
|---|---|
| `boss.gd` 종류 1 `state 1` | 예고(0.9초) 동안 `skill_0` → 절반 지나 `skill_1`. 지금의 깜빡임(`flash 0.06`)을 유지해 흰색 `#w`와 번갈아 보이게 함 |
| `boss.gd` 종류 1 `state 2` | 돌진 중 `skill_2`, `skill_3`을 100ms 주기로 반복 |
| 돌진 종료 | `skill_4` 220ms 후 `walk` 복귀 |
| 돌진 이펙트 | `16_fx_boss.md`의 돌진 예고선(`fx_telegraph_dash`)과 속도선 이펙트 |
| `atk_*` | 지금 코드에는 근접 공격이 없음. 05번과 같이 별도 결정 |

## 8. 확정 체크리스트
- [ ] 29프레임이 모두 있다
- [ ] 예고 프레임(skill_0, 1)이 16px에서도 "곧 돌진"으로 읽힌다
- [ ] 돌진 두 프레임이 루프로 부드럽게 이어진다
- [ ] 가로 베기 임팩트 프레임이 셀 전체를 가로지른다
- [ ] 해골왕(05)과 다른 실루엣이다(옆으로 넓음)
- [ ] 독자 디자인이다
- [ ] 반투명 픽셀이 없고 32색 이하다
