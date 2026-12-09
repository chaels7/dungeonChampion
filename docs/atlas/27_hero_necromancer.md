# 27. 주인공 네크로맨서 (`hero_necromancer_*`)

상태: spec / 셀 24×24 / 31프레임 / 흰색 피격판(`#w`) 자동 생성 (총 62칸)
코드: 직업은 **구현됨**(`classes.gd`). 그림이 없어 지금은 전사 그림에 색을 입혀 쓴다. `hero_necromancer_*`를 아틀라스에 넣으면 자동으로 바뀐다.

## 1. 역할
- 군단을 부리는 사령술사. 혼자는 약하고, 시체로 해골을 일으키거나 터뜨린다.
- 기본 무기는 직선으로 관통하는 **뼈 창**. `atk`는 해골 소환과 궁극기(사령의 군단), `shoot`은 뼈 창 발사.
- 모션, 프레임 수, ms는 전사와 같다(코드 `HERO_MS` 공용).

## 2. 프레임 목록
| 모션 | ID | 개수 | 루프 | ms (코드 고정) |
|---|---|---|---|---|
| 대기 | `hero_necromancer_idle_0..3` | 4 | 예 | 220, 180, 220, 180 |
| 걷기 | `hero_necromancer_walk_0..5` | 6 | 예 | 90 × 6 |
| 소환/궁극기 | `hero_necromancer_atk_0..4` | 5 | 아니오 | 70, 80 hold, 40, 90 hold, 120 |
| 뼈 창 발사 | `hero_necromancer_shoot_0..2` | 3 | 아니오 | 60, 60, 100 |
| 피격 | `hero_necromancer_hurt_0..1` | 2 | 아니오 | 80 hold, 120 |
| 레벨업 | `hero_necromancer_levelup_0..3` | 4 | 아니오 | 100, 90, 140 hold, 120 |
| 사망 | `hero_necromancer_die_0..6` | 7 | 마지막 정지 | 90, 90, 110, 70, 70, 100, 정지 |

## 3. 디자인 고정 사항
**실루엣의 핵심**: 몸 전체를 덮는 **너덜너덜한 긴 로브**, 구부정한 자세, **해골 지팡이 끝의 초록 영혼불**.

| 부위 | 색 | 비고 |
|---|---|---|
| 후드 로브 | 검은 녹색 `#1e2a22`, 음영 `#121a16`, 밑단 너덜 | 밑단이 3갈래로 찢겨 걸을 때 따로 흔들림 |
| 얼굴 | 창백 `#c8d0c0`, 눈 영혼불 `#80f070` | 후드 그림자 속 두 점의 초록 눈. **사람이다**(해골 아님) |
| 어깨 | 뼈 견갑 `#e8e0c8`, 음영 `#a89c80` | 작은 갈비뼈 모양 장식 |
| 지팡이 | 뼈 `#e8e0c8`, 끝에 작은 해골 | 해골 눈과 머리 위에 초록 불꽃 `#80f070`, 심지 `#c8ffb0` |
| 떠다니는 뼈 조각 | `#e8e0c8` | 몸 주위에 1×2px 조각 2개가 떠다님(대기, 걷기) |
| 손 | 창백한 긴 손가락 `#c8d0c0` | |

- 외곽선 `#14101c` 1px, 오른쪽을 본다, 머리 크기는 전사와 같고 **등을 1px 구부린** 자세.
- 적 `mon_necromancer`(**보라색 해골** 마법사)와 반드시 구분: 영웅은 **사람 얼굴, 검은 녹색 로브, 초록 영혼불**. 보라색을 쓰지 않는다.
- 마법사(파랑+금)와도 구분: 모자 없음, 후드, 지팡이 끝이 해골.

## 4. 모션 설계
### 4.1 대기 (루프)
| 0 | 구부정하게 서서 지팡이를 짚음, 영혼불이 위로 1px |
|---|---|
| 1 | 몸 1px 내려감, 뼈 조각이 1px 올라감(몸과 반대로 움직여 떠 보이게) |
| 2 | 가장 낮음, 로브 밑단 3갈래가 다르게 흔들림, 영혼불이 왼쪽으로 휨 |
| 3 | 복귀 |

### 4.2 걷기 (루프)
6프레임. **미끄러지듯** 걷는다: 발이 로브에 가려 거의 보이지 않고, 몸 높이 변화가 0~1px로 작다. 로브 밑단 3갈래가 1~2프레임씩 늦게 흔들린다. 지팡이는 짚지 않는다.

### 4.3 소환/궁극기 `atk` (1회)
지팡이를 땅에 꽂아 해골을 불러내는 동작. **프레임 2가 임팩트**.
| 프레임 | 포즈 | 타격감 장치 |
|---|---|---|
| 0 | 지팡이를 높이 들고 몸을 젖힘, 영혼불이 커짐 | 예비 동작 |
| 1 | 최대 높이, 해골 눈이 흰색으로 번쩍 | 홀드 |
| 2 | **꽂음**: 지팡이가 땅에 박힘, 바닥에 초록 점광 3×1, 지팡이 궤적 스미어, 몸 +1px 앞으로 | 스미어 |
| 3 | 로브가 바깥으로 부풀어 오름(바람이 솟는 느낌) | 2차 동작 |
| 4 | 지팡이를 뽑아 들고 자세 정리 | 안정 |

### 4.4 뼈 창 발사 `shoot` (1회)
| 0 | 빈손을 뒤로 당기고 손끝에 뼈 조각이 모임 |
|---|---|
| 1 | **발사**: 손바닥을 앞으로, 손앞에 흰 점광 2×2, 몸 -1px 반동, 로브가 앞으로 |
| 2 | 손을 거둠 |

### 4.5 피격
| 0 | 몸이 왼쪽 -2px, 후드가 뒤로 벗겨질 듯 젖혀짐, 영혼불이 꺼질 듯 작아짐 |
|---|---|
| 1 | 로브로 몸을 감싸며 움츠림 |

### 4.6 레벨업
| 0 | 웅크림, 지팡이를 가슴에 |
|---|---|
| 1 | 몸이 +3px 떠오름(뛰지 않고 **떠오른다**) |
| 2 | 공중에서 양팔을 벌림, 영혼불과 눈이 크게 빛남, 뼈 조각 4개가 주위를 돎 (hold) |
| 3 | 천천히 내려앉음, 로브 밑단이 마지막으로 내려감 |

### 4.7 사망
| 0 | 충격, 뒤로 -3px |
|---|---|
| 1 | 영혼불이 꺼짐, 지팡이 해골이 떨어짐 |
| 2 | 무릎 꿇음 |
| 3 | 로브가 무너지듯 내려앉기 시작 |
| 4 | 로브만 바닥에 쌓인 모양(몸이 사라짐) |
| 5 | 로브 위로 작은 초록 영혼 점 하나가 떠오름 |
| 6 | 정지: 빈 로브와 해골 지팡이만 남음 |

## 5. 생성 프롬프트
전사 시트를 기준 이미지로 첨부하고 스타일 일치 문구를 붙인다.

```
{HERO_NECRO} =
one human necromancer, chibi proportions with a big head, slightly hunched posture,
a long tattered black-green hooded robe covering the whole body with a hem torn into three strips,
pale face hidden in the hood shadow with two glowing green eyes, small bone shoulder pauldrons,
a bone staff topped with a small skull burning with green soul fire, two tiny bone fragments floating around the body,
no purple colors, not a skeleton, facing right
```

### 5.1 전체 시트
```
{STYLE} {MOTION}
{HERO_NECRO}, character animation sprite sheet with 7 labeled rows, 24x24 game pixels per cell, image size 1659x948,
row 1 idle 4 cells (soul fire flickers, bone fragments float opposite to the body), row 2 glide walk 6 cells (feet hidden, robe strips trail),
row 3 summon 5 cells (raise staff, cell 3 staff stabbed into the ground with a green flash and smear),
row 4 cast 3 cells (palm thrust launching a bone shard), row 5 hurt 2 cells,
row 6 level up 4 cells (levitates with arms spread, four bone fragments orbit), row 7 death 7 cells (robe collapses empty, a green soul rises, last cell only robe and staff)
```

## 6. 시트 파일과 추출
- 저장: `img/픽셀 네크로맨서 애니메이션 스프라이트 시트.png`
```python
"hero_necromancer": dict(file="픽셀 네크로맨서", f=3, K=0.54, labels=True, pv="b", colors=40, rows=[
    R(("hero_necromancer_idle", 4)), R(("hero_necromancer_walk", 6)), R(("hero_necromancer_atk", 5)),
    R(("hero_necromancer_shoot", 3)), R(("hero_necromancer_hurt", 2)), R(("hero_necromancer_levelup", 4)),
    R(("hero_necromancer_die", 7))]),
```

## 7. 확정 체크리스트
- [ ] 7줄 31칸
- [ ] 사람 얼굴(해골 아님), 보라색 없음 — 적 강령사와 나란히 놓고 구분된다
- [ ] 걷기에서 발이 거의 보이지 않고 미끄러지듯 움직인다
- [ ] 사망 마지막 프레임은 빈 로브와 지팡이
