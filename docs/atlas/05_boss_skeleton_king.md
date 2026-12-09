# 05. 보스 해골왕 (`boss_skeleton_king`)

상태: spec / 셀 64×64 / 29프레임 / 흰색 피격판 자동 생성 (총 58칸)

## 1. 역할과 코드 사용처
- 첫 번째 보스(180초). HP 1800. `boss.gd` 종류 0: **7초마다 해골 병사 14마리를 자기 주변 원형으로 소환**합니다. 소환 때 화면이 흔들립니다.
- 지금은 `mon_skeleton`을 4배로 키워서 보랏빛 틴트로 씁니다. 이 md의 그림이 확정되면 `boss_skeleton_king_0`이 아틀라스에 있으므로 코드가 자동으로 전용 그림을 씁니다.
- 보스는 화면에 한 마리뿐이라 **프레임을 아낌없이** 씁니다. 첫 몇 초 동안 플레이어가 보는 대상이므로 위압감이 중요합니다.

## 2. 프레임 목록
피벗은 셀 하단 중앙에서 4px 위(발바닥)입니다. 왕관, 칼, 망토가 셀 상단과 좌우 끝까지 갑니다.

| ID | 모션 | 개수 | 루프 |
|---|---|---|---|
| `boss_skeleton_king_idle_0..3` | 대기 | 4 | 예 |
| `boss_skeleton_king_walk_0..5` | 걷기 | 6 | 예 |
| `boss_skeleton_king_atk_0..4` | 대검 내려찍기(근접) | 5 | 아니오 |
| `boss_skeleton_king_skill_0..4` | 소환(칼을 땅에 꽂고 팔을 듦) | 5 | 아니오 |
| `boss_skeleton_king_hurt_0` | 피격 반응 | 1 | 아니오 |
| `boss_skeleton_king_die_0..7` | 사망 | 8 | 아니오 |
| **합계** | | **29** | |

별칭(이행용): `boss_skeleton_king_0 = walk_0`, `boss_skeleton_king_1 = walk_3`.

## 3. 디자인 고정 사항
- 거대한 해골 왕. 금이 간 황금 왕관(`#f8d040`, 금 `#c09020`), 너덜너덜한 보라 망토(`#5a3a8a`, 안쪽 `#3a2460`).
- **푸른 눈구멍**(`#40a0f0`, 가장 밝은 점). 눈빛은 한 프레임도 빠뜨리지 않습니다.
- 녹슨 대검: 날 길이 약 28px, 날 `#a0a8a0`, 녹 `#7a5028`. 오른손.
- 뼈 `#e8e0c8` / `#a89c80`, 갈비뼈가 크게 보임. 어깨 가시갑옷(`#6a7280`).
- 해골병사(02번)보다 **4배 크고** 세부가 많되, 외곽선과 색 규칙은 같습니다.
- 몸 높이 약 52px, 칼 포함 폭 약 56px.

## 4. 모션 설계

### 4.1 대기 (루프)
| 프레임 | 포즈 | ms |
|---|---|---|
| 0 | 대검을 땅에 짚고 서 있음. 망토 아래가 처짐 | 240 |
| 1 | 가슴이 1px 올라감, 눈구멍 빛이 강해짐 | 200 |
| 2 | 왕관이 1px 기울고 망토가 오른쪽으로 | 240 |
| 3 | 가슴이 내려감, 눈빛이 약해짐 | 200 |

### 4.2 걷기 (루프)
느리고 무겁게. 접지 때마다 몸이 2px 눌립니다.

| 프레임 | 포즈 | ms |
|---|---|---|
| 0 | 오른발 접지, 몸이 가장 낮음, 칼끝이 땅에 끌림 | 130 |
| 1 | 올라감, 망토가 뒤로 | 130 |
| 2 | 왼발 올림, 몸이 가장 높음 | 130 |
| 3 | 왼발 접지, 몸이 가장 낮음 | 130 |
| 4 | 올라감, 칼이 한 박자 늦게 앞으로 | 130 |
| 5 | 오른발 올림, 프레임 0으로 이어짐 | 130 |

### 4.3 대검 내려찍기 (근접 공격 연출)
| 프레임 | 포즈 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | 칼을 머리 위로 들며 뒤로 크게 젖힘, 눈빛이 밝아짐 | 예비 동작 | 200 |
| 1 | 최대 젖힘, 왕관이 흔들림, 몸이 낮아짐 | 홀드(긴장), 플레이어가 피할 시간 | 240 hold |
| 2 | **임팩트**: 칼이 위에서 땅으로 번진 호(스미어), 몸이 앞으로 쏟아짐 | 스미어, 스트레치 | 50 |
| 3 | 칼이 땅에 박힘, 몸이 가장 낮음(스쿼시), 망토가 앞으로 쏠림 | 임팩트 홀드. 바닥 균열(`16_fx_boss`)이 동시에 | 160 hold |
| 4 | 칼을 뽑으며 몸을 세움 | 복귀 | 200 |

### 4.4 소환 (`boss.gd` 종류 0의 7초 스킬)
| 프레임 | 포즈 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | 칼을 높이 들어 하늘을 가리킴, 눈빛이 파랗게 커짐 | 예비 동작 | 160 |
| 1 | 칼을 땅에 꽂으며 몸이 낮아짐(스쿼시) | 임팩트, **이때 화면 흔들림과 소환진이 켜짐** | 80 hold |
| 2 | 양팔을 크게 벌림, 망토가 사방으로 부풀어 오름, 푸른 불꽃이 눈구멍에서 솟음 | 홀드. 해골병사 14마리가 이 프레임에서 나타남 | 300 hold |
| 3 | 팔을 천천히 내림, 불꽃이 줄어듦 | 안정 | 160 |
| 4 | 칼을 뽑고 자세 복귀 | 복귀 | 140 |

### 4.5 피격 반응
`boss_skeleton_king_hurt_0`: 왕관이 한쪽으로 기울고 몸이 뒤로 -2px, 눈빛이 한 줄로 가늘어짐. 코드가 흰색 프레임과 번갈아 쓰되 **연속 피격에는 쓰지 않고** 0.5초에 한 번만 보여줍니다.

### 4.6 사망 (8프레임)
| 프레임 | 포즈 | ms |
|---|---|---|
| 0 | 눈구멍 빛이 터지듯 밝아짐, 몸이 크게 젖혀짐 | 120 hold |
| 1 | 왕관이 머리에서 떠오름, 칼을 놓침 | 100 |
| 2 | 갈비뼈에 금이 가며 푸른 빛이 새어 나옴 | 100 |
| 3 | 몸이 무너지기 시작: 상체가 앞으로 쏠림 | 90 |
| 4 | 뼈가 사방으로 흩어짐, 왕관이 떨어짐 | 80 |
| 5 | 뼈 더미가 쌓임, 망토가 위로 덮임 | 90 |
| 6 | 왕관이 바닥에 튕김, 칼이 쓰러짐 | 120 |
| 7 | 정지: 뼈 더미 + 왕관 + 칼. 푸른 빛이 사라짐 | 정지 |

## 5. 생성 프롬프트
01~04번 확정 이미지를 스타일 기준 이미지로, **해골병사(02번)** 를 디자인 기준 이미지로 첨부합니다.
`{STYLE}`, `{MOTION}`은 `00_INDEX.md` 1장입니다. 보스는 한 줄 4~6셀로 모션 6줄을 생성합니다.

```
{BOSS} =
Skeleton King: a giant skeleton in a cracked golden crown and a tattered purple royal cape,
glowing blue eye sockets, spiked steel shoulder armor, huge rusty greatsword in the right hand,
large visible ribcage, imposing silhouette, facing right
```

### 5.1 대기 (4셀)
```
{STYLE} {MOTION}
{BOSS}, idle animation, 4 cells in a single row, 64x64 game pixels per cell, loops seamlessly,
the greatsword planted in the ground, chest rises one pixel, eye socket glow pulses, crown tilts slightly, cape sways
```

### 5.2 걷기 (6셀)
```
{STYLE} {MOTION}
{BOSS}, heavy walk cycle, 6 cells in a single row, 64x64 game pixels per cell, loops seamlessly,
slow and powerful stomp, body squashes two pixels on each foot contact, the sword tip drags along the ground and swings forward one frame late,
cape flows backward
```

### 5.3 내려찍기 (5셀)
```
{STYLE} {MOTION}
{BOSS}, overhead greatsword slam attack, 5 cells in a single row, 64x64 game pixels per cell,
cell 1 raising the sword overhead while leaning far back with brighter eye glow, cell 2 maximum tension with the crown wobbling,
cell 3 IMPACT: the sword is a long white-and-grey motion-smear arc from above to the ground, body stretched forward,
cell 4 the sword buried in the ground with the body squashed low and the cape thrown forward, cell 5 pulling the sword out and straightening
```

### 5.4 소환 (5셀)
```
{STYLE} {MOTION}
{BOSS}, summoning animation, 5 cells in a single row, 64x64 game pixels per cell,
cell 1 raising the sword to the sky with large glowing blue eyes, cell 2 stabbing the sword into the ground with the body squashed,
cell 3 both arms spread wide with the cape billowing in all directions and blue flames rising from the eye sockets,
cell 4 slowly lowering the arms as the flames shrink, cell 5 pulling the sword out and returning to a stance
```

### 5.5 피격 (1셀)
```
{STYLE} {MOTION}
{BOSS}, hurt reaction single cell, 64x64 game pixels, the crown tilted, body thrown back two pixels, glow narrowed to thin lines
```

### 5.6 사망 (8셀, 4셀씩 2줄로 요청)
```
{STYLE} {MOTION}
{BOSS}, death animation part 1 of 2, 4 cells in a single row, 64x64 game pixels per cell,
cell 1 eye glow bursting bright and body thrown back, cell 2 the crown floating up and the sword dropped,
cell 3 cracks in the ribcage with blue light leaking out, cell 4 the upper body starting to collapse forward
```
```
{STYLE} {MOTION}
{BOSS}, death animation part 2 of 2, 4 cells in a single row, 64x64 game pixels per cell,
cell 1 bones scattering outward and the crown falling, cell 2 a heap of bones with the cape draped over it,
cell 3 the crown bouncing on the ground and the sword toppling, cell 4 still: bone pile, crown and sword, the blue glow gone
```

## 6. 후처리
1. 줄을 셀 수로 균등 분할하고 마젠타를 투명으로 바꿉니다.
2. 발바닥 정렬. 걷기 6프레임의 접지 위치는 같아야 하고, 몸이 눌리는 만큼(2px)만 달라집니다.
3. 소환과 내려찍기에서 **칼 끝이 셀 밖으로 나가지 않는지** 확인합니다. 나가면 해당 프레임을 다시 요청합니다.
4. nearest로 64×64까지 줄입니다.
5. 푸른 눈빛은 불투명한 도트로, 소환 불꽃도 불투명 도트로 처리합니다.
6. 팔레트는 이 md 3장의 색을 쓰고 보스당 32색 이하로 맞춥니다.
7. `art/atlas_src/boss_skeleton_king/{ID}.png`로 저장합니다.

## 7. 코드 연결 (23번에서 수정)
| 위치 | 바꿀 내용 |
|---|---|
| `monsters.gd` | 보스 종류별 상태(대기/걷기/공격/스킬/피격/사망)에 따른 프레임 선택. 지금은 걷기 2프레임만 |
| `boss.gd` 종류 0 | 7초 타이머 대신 `skill_0` 시작 → `skill_1`(임팩트)에서 흔들림 → `skill_2`에서 소환 |
| `boss.gd` | 플레이어가 가까우면 `atk_0..4` 근접 공격(판정은 `atk_2`) 추가. **지금 코드에는 없는 기능**이라 필요하면 별도 결정 |
| 사망 | 보스 HP 0 때 `die_0..7` 재생 후 제거 (약 1초). 이때 `13_fx_death.md`의 보스 폭발과 겹침 |
| `data.gd` | `MON_SPRITE`, `MON_SCALE`의 임시 값은 전용 그림이 생기면 자동으로 무시됨. `MON_TINT`는 흰색으로 변경 |

## 8. 확정 체크리스트
- [ ] 29프레임이 모두 있다
- [ ] 푸른 눈빛이 모든 프레임에 있다 (사망 마지막 프레임 제외)
- [ ] 내려찍기 프레임 2(임팩트)가 가장 밝고 길다
- [ ] 소환 프레임 2의 두 팔 벌림이 한눈에 읽힌다
- [ ] 걷기 6프레임에서 접지 시 몸이 눌린다
- [ ] 칼과 망토가 셀 밖으로 잘리지 않는다
- [ ] 해골병사(02번)와 같은 뼈색과 외곽선 규칙이다
- [ ] 반투명 픽셀이 없고 32색 이하다
