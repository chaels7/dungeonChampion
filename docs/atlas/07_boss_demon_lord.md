# 07. 보스 마왕 (`boss_demon_lord`)

상태: spec / 셀 64×64 / 29프레임 / 흰색 피격판 자동 생성 (총 58칸)

## 1. 역할과 코드 사용처
- 최종 보스(720초). HP 12000. `boss.gd` 종류 2: **3.6초마다 방사형 화염탄 12발**(분노 시 2.8초, 18발), 분노(HP 50% 이하)에서는 1.4초마다 **조준탄 3발**을 더 쏩니다. 발사 때 화면이 흔들립니다.
- 분노 상태 연출이 중요합니다. 그림은 일반 상태 프레임으로 만들고, **분노 오라와 균열 빛은 이펙트**(`16_fx_boss.md`)가 얹습니다. 몸 그림을 분노용으로 따로 만들지 않습니다.
- 지금은 `mon_imp`를 5배로 키운 붉은 틴트입니다.

## 2. 프레임 목록
피벗은 셀 하단 중앙에서 4px 위입니다. 날개가 셀 좌우 끝까지 갑니다.

| ID | 모션 | 개수 | 루프 |
|---|---|---|---|
| `boss_demon_lord_idle_0..3` | 대기(날개 펄럭임) | 4 | 예 |
| `boss_demon_lord_walk_0..5` | 걷기(낮게 떠서 이동) | 6 | 예 |
| `boss_demon_lord_atk_0..4` | 불꽃 채찍(근접) | 5 | 아니오 |
| `boss_demon_lord_skill_0..4` | 화염 방사(날개를 펴고 사방 발사) | 5 | 아니오 |
| `boss_demon_lord_hurt_0` | 피격 반응 | 1 | 아니오 |
| `boss_demon_lord_die_0..7` | 사망 | 8 | 아니오 |
| **합계** | | **29** | |

별칭(이행용): `boss_demon_lord_0 = walk_0`, `boss_demon_lord_1 = walk_3`.

## 3. 디자인 고정 사항
- 거대한 뿔 달린 붉은 악마. 뿔은 위로 크게 휘어짐(`#2a1a1a` + 끝 `#f8d040`).
- 몸 `#a82020`, 음영 `#701414`. **균열에서 녹은 용암빛**(`#f08a28`, 밝은 점 `#f8e030`)이 가슴, 팔, 다리에 갈라진 선으로 흐름.
- 거대한 박쥐 날개: 날개막 `#5a1828`, 뼈대 `#2a1a1a`. 폭이 셀 전체(약 64px).
- 가시 돋은 검은 갑옷(`#3a2a3a`)이 어깨, 팔, 허리에.
- 오른손에 **불꽃 채찍**(끝이 `#f8d040`로 타오름). 노란 눈.
- 몸 높이 약 54px. 박쥐 날개를 펴면 폭 64px.

## 4. 모션 설계

### 4.1 대기 (루프)
| 프레임 | 포즈 | ms |
|---|---|---|
| 0 | 날개를 반쯤 접고 선 채 가슴의 균열이 밝아짐 | 220 |
| 1 | 날개가 위로 올라가며 몸이 1px 떠오름 | 180 |
| 2 | 날개가 최대로 펴짐, 균열이 가장 밝음 | 220 |
| 3 | 날개가 내려오며 몸이 내려옴 | 180 |

### 4.2 걷기 (루프)
걷는 대신 **낮게 떠서 미끄러지며** 날개를 크게 칩니다. 걸음마다 땅이 울리는 느낌은 없습니다.

| 프레임 | 포즈 | ms |
|---|---|---|
| 0 | 날개 위, 몸이 가장 낮음 | 130 |
| 1 | 날개 중간(내려가는 중), 몸이 올라감 | 130 |
| 2 | 날개 아래, 몸이 가장 높음 | 130 |
| 3 | 날개 중간(올라가는 중) | 130 |
| 4 | 날개 위, 채찍이 뒤로 한 박자 늦게 끌림 | 130 |
| 5 | 날개 중간, 프레임 0으로 이어짐 | 130 |

### 4.3 불꽃 채찍 (근접)
| 프레임 | 포즈 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | 채찍을 머리 위로 돌려 올림, 날개가 뒤로 | 예비 동작 | 170 |
| 1 | 채찍이 둥근 호로 말림, 몸이 젖혀짐, 눈이 밝아짐 | 홀드 | 200 hold |
| 2 | **임팩트**: 채찍이 앞으로 **긴 직선 스미어**, 끝에서 불꽃이 터짐, 몸이 +3px 돌진 | 스미어 | 50 |
| 3 | 채찍이 땅을 때리며 불꽃이 퍼짐, 날개가 크게 펴짐 | 임팩트 홀드 | 150 hold |
| 4 | 채찍을 감아들이며 날개를 접음 | 복귀 | 180 |

### 4.4 화염 방사 (`boss.gd` 종류 2의 방사형 발사)
| 프레임 | 포즈 | 타격감 장치 | ms |
|---|---|---|---|
| 0 | 몸을 웅크리며 날개를 모음, 가슴 균열이 빛남 | 예비 동작 | 200 |
| 1 | 가슴의 빛이 입으로 모임, 몸이 떨림 | 홀드. 플레이어에게 신호 | 220 hold |
| 2 | **발사**: 날개를 한 번에 최대로 펴고 양팔을 벌림, 몸 전체가 밝아짐, 가슴에서 빛이 방사 | 임팩트. **이 프레임에서 탄 12~18발 생성, 흔들림** | 80 hold |
| 3 | 날개가 펴진 채 몸이 뒤로 -2px(반동), 열기로 몸 주변이 일렁임 | 반동 | 160 hold |
| 4 | 날개를 천천히 접음 | 복귀 | 200 |

분노 상태에서는 발사 주기가 짧아지므로 코드가 `skill_0,1`의 시간을 줄여서 재생합니다. **그림은 바꾸지 않습니다.**

### 4.5 피격 반응
`boss_demon_lord_hurt_0`: 날개가 접히며 몸이 뒤로, 균열 빛이 깜빡 꺼짐. 0.5초에 한 번만 보여줍니다.

### 4.6 사망 (8프레임, 최종 보스라 가장 길고 화려)
| 프레임 | 포즈 | ms |
|---|---|---|
| 0 | 균열의 빛이 폭발적으로 밝아짐, 몸이 크게 젖혀짐 | 140 hold |
| 1 | 날개가 불길에 휩싸임 | 100 |
| 2 | 균열이 몸 전체로 퍼지며 빛이 새어 나옴 | 100 |
| 3 | 갑옷이 떨어져 나가고 몸이 무릎을 꿇음 | 100 |
| 4 | 날개가 찢어지며 재로 흩어짐 | 100 |
| 5 | 몸이 용암 덩어리처럼 부풀어 오름(최대 밝기) | 140 hold |
| 6 | 몸이 쪼그라들며 사방으로 불꽃 조각이 튐 | 90 |
| 7 | 정지: 식어가는 용암 자국과 부러진 뿔 하나 | 정지 |

코드는 프레임 5에서 `13_fx_death.md`의 **보스 폭발**을 시작합니다.

## 5. 생성 프롬프트
01~04번 확정 이미지를 스타일 기준으로, 05, 06번을 크기 기준으로 첨부합니다.

```
{BOSS} =
Demon Lord: a towering horned red demon with huge curved horns, huge bat wings spanning the whole cell,
molten orange cracks glowing on the chest, arms and legs, black spiked armor on shoulders and waist,
yellow glowing eyes, a flaming whip in the right hand, imposing silhouette, facing right
```

### 5.1 대기 (4셀)
```
{STYLE} {MOTION}
{BOSS}, idle animation, 4 cells in a single row, 64x64 game pixels per cell, loops seamlessly,
the wings half folded then rising to fully spread then lowering, the body floating up one pixel, the molten chest cracks pulsing brighter
```

### 5.2 걷기 (6셀)
```
{STYLE} {MOTION}
{BOSS}, low hovering glide cycle, 6 cells in a single row, 64x64 game pixels per cell, loops seamlessly,
big wing beats: wings up with the body low, wings down with the body high, the whip trails behind one frame late
```

### 5.3 불꽃 채찍 (5셀)
```
{STYLE} {MOTION}
{BOSS}, flaming whip attack, 5 cells in a single row, 64x64 game pixels per cell,
cell 1 whirling the whip above the head with the wings pulled back, cell 2 the whip coiled in a round arc with brighter eyes,
cell 3 IMPACT: the whip is a long straight white-and-yellow motion-smear line ahead with fire bursting at the tip and the body lunging,
cell 4 the whip striking the ground with fire spreading and the wings fully spread, cell 5 reeling the whip in and folding the wings
```

### 5.4 화염 방사 (5셀)
```
{STYLE} {MOTION}
{BOSS}, radial fire burst attack, 5 cells in a single row, 64x64 game pixels per cell,
cell 1 crouching with the wings pulled in and the chest cracks glowing, cell 2 light gathering at the mouth with the body trembling,
cell 3 RELEASE: wings snapped fully open, both arms spread, the whole body glowing bright with light radiating from the chest,
cell 4 recoil: body pushed back two pixels with heat shimmer around, cell 5 slowly folding the wings
```

### 5.5 피격 (1셀)
```
{STYLE} {MOTION}
{BOSS}, hurt reaction single cell, 64x64 game pixels, wings folded, body thrown back, molten cracks flickering dark
```

### 5.6 사망 (8셀, 4셀씩 2줄)
```
{STYLE} {MOTION}
{BOSS}, death animation part 1 of 2, 4 cells in a single row, 64x64 game pixels per cell,
cell 1 molten cracks flaring explosively bright while the body is thrown back, cell 2 wings engulfed in flames,
cell 3 cracks spreading across the whole body with light leaking out, cell 4 armor falling off and the body kneeling
```
```
{STYLE} {MOTION}
{BOSS}, death animation part 2 of 2, 4 cells in a single row, 64x64 game pixels per cell,
cell 1 wings tearing apart and turning to ash, cell 2 the body swelling into a bright molten mass at maximum brightness,
cell 3 shrinking while fiery fragments fly outward, cell 4 still: a cooling lava stain and one broken horn on the ground
```

## 6. 후처리
05번 6장과 같습니다. 추가 사항:
1. 용암 균열은 `#f08a28`과 `#f8e030` 두 색만 씁니다. 번짐(빛 번짐)은 불투명한 도트 패턴으로 처리합니다.
2. 날개가 셀 좌우 끝에 닿으므로, 경계 1px을 비워도 날개 끝이 잘리면 안 됩니다. 잘리면 해당 프레임만 다시 요청합니다.
3. `art/atlas_src/boss_demon_lord/{ID}.png`로 저장합니다.

## 7. 코드 연결 (23번에서 수정)
| 위치 | 바꿀 내용 |
|---|---|
| `boss.gd` 종류 2 | 발사 직전 `skill_0,1` 재생 → `skill_2`에서 화염탄 생성과 `add_shake`. 지금은 타이머 만료 즉시 발사하므로 **예고 0.4초 추가** |
| 분노 | `hp < max_hp*0.5`일 때 `16_fx_boss`의 분노 오라 이펙트를 몸 뒤에 겹침 |
| 조준탄 | `skill_2`를 짧게(80ms) 재생, 방사형보다 작은 반동 |
| 사망 | 프레임 5에서 보스 폭발 이펙트 시작. 사망 후 승리 처리 |

## 8. 확정 체크리스트
- [ ] 29프레임이 모두 있다
- [ ] 화염 방사 프레임 2(발사)가 가장 밝고 날개가 최대로 펴진다
- [ ] 균열 빛이 모든 프레임에서 같은 위치에 흐른다
- [ ] 날개가 셀 밖으로 잘리지 않는다
- [ ] 05, 06번 보스와 실루엣이 다르다(날개)
- [ ] 사망 프레임 5가 가장 밝다
- [ ] 반투명 픽셀이 없고 32색 이하다
