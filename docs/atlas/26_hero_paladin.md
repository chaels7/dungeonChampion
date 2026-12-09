# 26. 주인공 성전사 (`hero_paladin_*`)

상태: spec / 셀 24×24 / 31프레임 / 흰색 피격판(`#w`) 자동 생성 (총 62칸)
코드: 직업은 **구현됨**(`classes.gd`). 그림이 없어 지금은 전사 그림에 색을 입혀 쓴다. `hero_paladin_*`을 아틀라스에 넣으면 자동으로 바뀐다.

## 1. 역할
- 불굴의 수호자. 느리고 무겁지만 버티며 반격한다. 고유 시스템은 **신앙**(처치로 모으고, 큰 피해를 막는 데 쓴다).
- 기본 무기는 던지면 돌아오는 **신성 망치**. `atk`는 망치 던지기와 궁극기(신의 심판), `shoot`은 망치를 받는 동작으로 쓴다.
- 모션, 프레임 수, ms는 전사와 같다(코드 `HERO_MS` 공용).

## 2. 프레임 목록
| 모션 | ID | 개수 | 루프 | ms (코드 고정) |
|---|---|---|---|---|
| 대기 | `hero_paladin_idle_0..3` | 4 | 예 | 220, 180, 220, 180 |
| 걷기 | `hero_paladin_walk_0..5` | 6 | 예 | 90 × 6 |
| 던지기/궁극기 | `hero_paladin_atk_0..4` | 5 | 아니오 | 70, 80 hold, 40, 90 hold, 120 |
| 받기 | `hero_paladin_shoot_0..2` | 3 | 아니오 | 60, 60, 100 |
| 피격 | `hero_paladin_hurt_0..1` | 2 | 아니오 | 80 hold, 120 |
| 레벨업 | `hero_paladin_levelup_0..3` | 4 | 아니오 | 100, 90, 140 hold, 120 |
| 사망 | `hero_paladin_die_0..6` | 7 | 마지막 정지 | 90, 90, 110, 70, 70, 100, 정지 |

## 3. 디자인 고정 사항
**실루엣의 핵심**: 전사보다 **2px 넓은 어깨**와 등 뒤의 **둥근 방패**, 손에 든 **짧은 전투 망치**. 머리 위에 작은 후광.

| 부위 | 색 | 비고 |
|---|---|---|
| 판금 갑옷 | 흰 은 `#e8e0c8`, 음영 `#a89c80`, 테두리 금 `#f8d040` | 전사(파랑)와 정반대의 밝은 갑옷 |
| 투구 | `#e8e0c8`, 양옆 작은 날개 장식 `#f8d040` | 얼굴이 보이지 않는 통투구, 눈 틈만 한 줄 |
| 후광 | `#fff0a0` | 머리 위 4×1px 고리. 대기 때 1px 위아래로 떠다님 |
| 휘장(가슴과 앞치마) | 빨강 `#c02828`, 문양 금 `#f8d040` | **태양 문양**(실제 종교 상징은 쓰지 않는다) |
| 둥근 방패 | 금 `#f8d040` 테두리, 흰 면 `#e8e0c8`, 태양 문양 | 등 뒤에 멤. 피격과 사망 모션에서 앞으로 |
| 전투 망치 | 머리 은 `#c8d0d8`, 손잡이 `#6a4018`, 금 띠 | 한 손 망치. 머리는 4×3px |
| 장화 | `#a89c80` 판금 | |

- 외곽선 `#14101c` 1px, 오른쪽을 본다, 머리 크기는 전사와 같고 **몸이 2px 넓고 1px 낮게** 보여 묵직하다.
- 다른 직업과 구분: 유일한 흰-금 갑옷, 등 뒤 방패, 후광.

## 4. 모션 설계
### 4.1 대기 (루프)
| 0 | 망치를 어깨에 걸치고 정면을 봄 |
|---|---|
| 1 | 몸 1px 내려감, 후광이 1px 올라감 |
| 2 | 가장 낮음, 휘장 끝이 1px 흔들림 |
| 3 | 복귀, 후광이 원위치 |

### 4.2 걷기 (루프)
6프레임. **보폭이 짧고 무거운** 걸음. 접지 프레임에서 몸이 -1px 내려가며 세로 -1 가로 +1 스쿼시(무게감). 휘장이 1프레임 늦게 흔들린다. 몸을 앞으로 숙이지 않는다.

### 4.3 던지기/궁극기 `atk` (1회)
신성 망치를 앞으로 던지는 동작. **프레임 2가 임팩트(손에서 떠나는 순간)**.
| 프레임 | 포즈 | 타격감 장치 |
|---|---|---|
| 0 | 망치를 머리 뒤로 크게 젖힘, 왼발을 앞으로 | 예비 동작 |
| 1 | 최대 젖힘, 망치 머리에 흰 점광 | 홀드 |
| 2 | **던짐**: 팔이 앞으로 뻗은 스미어, 손은 비어 있다, 몸 +2px 앞으로 | 스미어 |
| 3 | 던진 손이 아래로 내려감, 휘장이 앞으로 쏠림 | 오버슈트 |
| 4 | 빈손으로 자세 정리 | 안정 |

### 4.4 받기 `shoot` (1회)
돌아온 망치를 받는 동작.
| 0 | 오른손을 앞으로 벌림 |
|---|---|
| 1 | 망치를 받음: 손이 -1px 뒤로 밀림, 망치 머리에 흰 점광 |
| 2 | 망치를 어깨로 올림 |

### 4.5 피격
| 0 | 등 뒤 방패를 앞으로 돌려 막는 자세, 몸은 -1px만 밀림(단단함) |
|---|---|
| 1 | 방패를 내리고 자세를 다시 잡음 |

### 4.6 레벨업
| 0 | 한쪽 무릎을 꿇고 망치를 바닥에 세움 |
|---|---|
| 1 | 일어서며 망치를 위로 |
| 2 | 망치를 높이 치켜듦, 후광이 2배로 커짐 (hold) |
| 3 | 무거운 착지 스쿼시 |

### 4.7 사망
| 0 | 충격으로 뒤로 -2px(가벼운 직업보다 덜 밀림) |
|---|---|
| 1 | 망치를 짚고 버팀 |
| 2 | 무릎 꿇음, 고개 숙임, 후광이 흐려짐 |
| 3 | 방패가 등에서 떨어져 앞에 섬 |
| 4 | 앞으로 쓰러져 방패 위에 엎어짐(스쿼시) |
| 5 | 후광이 사라짐 |
| 6 | 정지 |

## 5. 생성 프롬프트
전사 시트를 기준 이미지로 첨부하고 스타일 일치 문구를 붙인다.

```
{HERO_PALADIN} =
one holy paladin, chibi proportions with a big head, bulky white-silver plate armor with gold trim, shoulders slightly wider than a normal knight,
closed great helm with small gold wing ornaments, a tiny glowing halo floating above the head,
red tabard with a gold sun emblem (no religious cross), a round gold-rimmed shield with a sun emblem worn on the back,
a short silver war hammer held in the right hand, armored boots, facing right
```

### 5.1 전체 시트
```
{STYLE} {MOTION}
{HERO_PALADIN}, character animation sprite sheet with 7 labeled rows, 24x24 game pixels per cell, image size 1659x948,
row 1 idle 4 cells (hammer resting on the shoulder, halo bobbing), row 2 heavy walk 6 cells (short heavy steps, squash on contact),
row 3 throw 5 cells (wind up behind the head, cell 3 the empty hand thrown forward with a smear arc),
row 4 catch 3 cells (catch the returning hammer), row 5 hurt 2 cells (swing the shield to the front),
row 6 level up 4 cells (kneel, rise, raise the hammer high, halo grows), row 7 death 7 cells (kneels on the hammer, falls onto the shield, halo fades)
```

## 6. 시트 파일과 추출
- 저장: `img/픽셀 성전사 애니메이션 스프라이트 시트.png`
```python
"hero_paladin": dict(file="픽셀 성전사", f=3, K=0.54, labels=True, pv="b", colors=40, rows=[
    R(("hero_paladin_idle", 4)), R(("hero_paladin_walk", 6)), R(("hero_paladin_atk", 5)), R(("hero_paladin_shoot", 3)),
    R(("hero_paladin_hurt", 2)), R(("hero_paladin_levelup", 4)), R(("hero_paladin_die", 7))]),
```

## 7. 확정 체크리스트
- [ ] 7줄 31칸
- [ ] 어깨가 전사보다 2px 넓다
- [ ] 던지기 프레임 2~4에서 손이 비어 있고, 받기에서 망치가 돌아온다
- [ ] 후광이 대기 4프레임에서 움직인다
- [ ] 종교 십자가 등 실제 상징이 없다(태양 문양만)
