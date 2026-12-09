# 24. 주인공 마법사 (`hero_mage_*`)

상태: spec / 셀 24×24 / 31프레임 / 흰색 피격판(`#w`) 자동 생성 (총 62칸)

## 1. 역할과 코드 사용처
- 캐릭터 선택에서 마법사를 고르면 `main.gd`가 `hero_base = "hero_mage"`로 그린다. 아틀라스에 `hero_mage_idle`이 있으면 **자동으로 이 그림을 쓰고**, 없으면 전사 그림에 보라색을 입혀 임시로 쓴다(`data.gd` `CHARACTERS`의 `tint`).
- 모션 종류, 프레임 수, 재생 시간(`main.gd` `HERO_MS`)은 전사(`01_hero.md`)와 **완전히 같아야** 한다. 코드는 직업마다 따로 타이밍을 갖지 않는다.
- 재생 시점: 대기/걷기는 자동, `atk`는 근접 무기 발동과 궁극기, `shoot`은 원거리 무기 발동, `hurt`/`levelup`/`die`는 해당 사건.

## 2. 프레임 목록
피벗은 셀 하단 중앙에서 2px 위(발바닥)입니다. 모든 프레임이 같은 위치에 서야 합니다.

| 모션 | ID | 개수 | 루프 | ms (코드 고정) |
|---|---|---|---|---|
| 대기 | `hero_mage_idle_0..3` | 4 | 예 | 220, 180, 220, 180 |
| 걷기 | `hero_mage_walk_0..5` | 6 | 예 | 90 × 6 |
| 근접/궁극기 | `hero_mage_atk_0..4` | 5 | 아니오 | 70, 80 hold, 40, 90 hold, 120 |
| 원거리 시전 | `hero_mage_shoot_0..2` | 3 | 아니오 | 60, 60, 100 |
| 피격 | `hero_mage_hurt_0..1` | 2 | 아니오 | 80 hold, 120 |
| 레벨업 | `hero_mage_levelup_0..3` | 4 | 아니오 | 100, 90, 140 hold, 120 |
| 사망 | `hero_mage_die_0..6` | 7 | 마지막 정지 | 90, 90, 110, 70, 70, 100, 정지 |
| **합계** | | **31** | | |

## 3. 디자인 고정 사항
**성격**: 원소를 다루는 젊은 학자. 몸은 약하지만 한 방이 크다. 화면에서 **"지팡이 끝의 원소 보석"**이 가장 먼저 눈에 띄어야 한다.

| 부위 | 색 | 비고 |
|---|---|---|
| 뾰족 모자 | `#3a3a9a`, 음영 `#24246a`, 띠 `#f8d040` | 끝이 뒤로 꺾인 큰 고깔. **실루엣의 핵심** |
| 로브 | `#3a3a9a`, 음영 `#24246a`, 가장자리 `#f8d040` | 발목까지, 걸을 때 밑단이 펄럭임 |
| 얼굴 | 피부 `#f0c8a0`, 눈 `#14101c` | 모자 챙 아래 반쯤 가려짐 |
| 지팡이 | 나무 `#6a4018`, 갈고리 머리 | **몸보다 2~3px 더 길다** |
| 원소 보석 | 불 `#f08a28`, 얼음 `#40c8f0`, 번개 `#f8e040` | 지팡이 머리 위에 떠 있는 세 개의 작은 보석(각 2×2px)이 천천히 돈다 |
| 신발 | `#4a3020` | |

- 외곽선 `#14101c` 1px, 오른쪽을 본다, 치비 비율(전사와 같은 머리 크기).
- 몸통 높이 약 14px(모자 끝 제외). **모자 끝까지 17px**까지 허용한다.
- 전사와 구분: 갑옷 없음, 망토 없음, 무기가 세로로 긴 지팡이. 실루엣이 "삼각형 모자 + 세로 막대".
- 적 `mon_necromancer`(보라 해골 마법사), 네크로맨서(27번)와 겹치지 않게 **파랑 + 금색**을 유지한다.

## 4. 모션 설계
위치 값은 도트 단위이고 + 방향이 오른쪽/위입니다. 타격감 규칙은 `00_INDEX.md` 2장.

### 4.1 대기 (루프)
| 프레임 | 포즈 |
|---|---|
| 0 | 기본 자세. 지팡이를 앞에 세워 쥠. 보석 3개가 지팡이 머리 주위 0°, 120°, 240° |
| 1 | 몸 1px 내려감. 모자 끝이 뒤로 1px 휨. 보석이 30° 회전 |
| 2 | 가장 낮음. 로브 밑단이 1px 퍼짐. 보석 60° |
| 3 | 1px 올라옴. 모자 끝 복귀. 보석 90° (프레임 0으로 이어짐) |

### 4.2 걷기 (루프)
전사와 같은 접지-내려감-통과 6프레임. 차이점: **로브 밑단이 몸보다 1프레임 늦게** 좌우로 흔들리고, 지팡이는 짚지 않고 들고 걷는다. 모자 끝은 2프레임 늦게 출렁인다.

### 4.3 근접/궁극기 `atk` (1회)
지팡이로 땅을 내리찍어 원소를 폭발시키는 동작. **프레임 2가 임팩트**.
| 프레임 | 포즈 | 타격감 장치 |
|---|---|---|
| 0 | 지팡이를 머리 위로 들어 올리며 몸을 뒤로 젖힘. 보석이 지팡이 머리로 모여듦 | 예비 동작 |
| 1 | 최대 젖힘. 보석 3개가 겹쳐 흰색 점광(3×3px) | 홀드 |
| 2 | **임팩트**: 지팡이 끝이 앞 바닥을 찍음, 지팡이 궤적 스미어, 몸 +2px 앞으로, 바닥에 흰 점광 | 스미어, 스트레치 |
| 3 | 반동: 모자가 앞으로 쏠림, 로브가 뒤로 휘날림 | 오버슈트 |
| 4 | 복귀: 지팡이를 세우고 보석이 다시 흩어짐 | 안정 |

### 4.4 원거리 시전 `shoot` (1회)
| 프레임 | 포즈 | 타격감 장치 |
|---|---|---|
| 0 | 왼손을 앞으로 뻗고 지팡이를 뒤로 당김 | 예비 동작 |
| 1 | **발사**: 손바닥 앞에 원소색 점광(2×2px, 색은 아무거나 하나), 몸 -1px 반동, 모자 끝이 앞으로 | 반동 |
| 2 | 손을 내리고 자세 정리 | 안정 |

### 4.5 피격 (1회)
| 0 | 몸이 왼쪽 -2px, 모자가 눈을 덮을 만큼 앞으로 눌림, 지팡이를 놓칠 듯 흔들림 |
|---|---|
| 1 | 모자를 한 손으로 잡아 올리며 한 발 뒤로 |

### 4.6 레벨업 (1회)
| 0 | 웅크림, 지팡이를 아래로 |
|---|---|
| 1 | 도약 +4px, 지팡이를 위로, 보석이 크게 퍼짐 |
| 2 | 정점: 지팡이를 높이 치켜듦, 보석 3개가 지팡이 위에서 삼각형으로 빛남 (hold) |
| 3 | 착지 스쿼시, 모자가 한 박자 늦게 내려앉음 |

### 4.7 사망 (마지막 정지)
| 0 | 큰 충격: 뒤로 -3px, 모자가 머리에서 뜸 |
|---|---|
| 1 | 비틀거림, 보석 3개가 빛을 잃고 떨어지기 시작 |
| 2 | 무릎 꿇음, 지팡이에 기대 버팀 |
| 3 | 지팡이가 미끄러지며 앞으로 쓰러짐 |
| 4 | 땅에 닿음(스쿼시), 모자가 튕겨 오름 |
| 5 | 모자가 몸 옆에 떨어짐 |
| 6 | 정지: 엎드림, 꺼진 보석 3개가 바닥에 흩어짐 |

## 5. 생성 프롬프트
`{STYLE}`, `{MOTION}`은 `00_INDEX.md` 1장. **전사 시트(`img/픽셀 기사 애니메이션 스프라이트 시트.png`)를 기준 이미지로 첨부**하고 `match the exact art style, scale, outline thickness and chibi proportions of the reference knight`를 붙인다.

```
{HERO_MAGE} =
one young elemental mage, chibi proportions with a big head, tall pointed wizard hat bent backward at the tip,
deep blue robe with gold trim reaching the ankles, no armor, no cape,
long wooden hooked staff taller than the body held in the right hand,
three tiny floating gems (orange fire, cyan ice, yellow lightning) circling above the staff head,
brown shoes, facing right
```

### 5.1 전체 시트 (한 장에 7줄, 기존 기사 시트와 같은 배치)
```
{STYLE} {MOTION}
{HERO_MAGE}, character animation sprite sheet with 7 labeled rows, 24x24 game pixels per cell, image size 1659x948,
row 1 idle 4 cells, row 2 walk 6 cells, row 3 attack 5 cells (staff slam on the ground, cell 3 is the impact with a smear arc),
row 4 cast 3 cells (left palm thrust with a small glowing dot), row 5 hurt 2 cells, row 6 level up 4 cells (jump with staff raised, gems form a triangle),
row 7 death 7 cells (falls forward, hat pops off, gems scatter on the floor, last cell lying still)
```
한 줄씩 다시 뽑을 때는 `01_hero.md` 5.1~5.7의 모션 문장을 쓰고 `{HERO}`를 `{HERO_MAGE}`로, 검 동작을 위 4장의 지팡이 동작으로 바꾼다.

## 6. 시트 파일과 추출
- 저장: `img/픽셀 마법사 애니메이션 스프라이트 시트.png`
- `tools/extract.py` `SHEETS`에 추가:
```python
"hero_mage": dict(file="픽셀 마법사", f=3, K=0.54, labels=True, pv="b", colors=40, rows=[
    R(("hero_mage_idle", 4)), R(("hero_mage_walk", 6)), R(("hero_mage_atk", 5)), R(("hero_mage_shoot", 3)),
    R(("hero_mage_hurt", 2)), R(("hero_mage_levelup", 4)), R(("hero_mage_die", 7))]),
```
- `tools/pack_atlas.py`의 `#w` 대상 접두어 `hero_`에 이미 포함된다.

## 7. 확정 체크리스트
- [ ] 7줄 31칸, 셀 수가 표와 같다
- [ ] 전사와 같은 크기(대기 프레임 몸 높이 ±1px)로 보인다. 모자 끝은 3px까지 더 높아도 된다
- [ ] 모든 프레임의 발바닥 높이가 같다(±1px)
- [ ] 보석 3색이 대기 프레임에서 회전한다
- [ ] 16px로 줄여도 "고깔 모자 + 긴 지팡이" 실루엣이 전사, 엘프와 구분된다
- [ ] 적 강령사(보라 해골)와 색이 겹치지 않는다
