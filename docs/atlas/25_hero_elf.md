# 25. 주인공 엘프 (`hero_elf_*`)

상태: spec / 셀 24×24 / 31프레임 / 흰색 피격판(`#w`) 자동 생성 (총 62칸)

## 1. 역할과 코드 사용처
- 캐릭터 선택에서 엘프를 고르면 `hero_base = "hero_elf"`. 아틀라스에 `hero_elf_idle`이 있으면 자동 사용, 없으면 전사 그림에 초록색을 입혀 임시로 쓴다.
- 모션, 프레임 수, ms는 전사(`01_hero.md`)와 같다(코드 `HERO_MS` 공용).
- 엘프의 기본 무기가 활(관통 화살)이라 **`shoot`이 가장 자주 재생**된다. 사격 모션의 완성도를 가장 높게 잡는다.

## 2. 프레임 목록
| 모션 | ID | 개수 | 루프 | ms (코드 고정) |
|---|---|---|---|---|
| 대기 | `hero_elf_idle_0..3` | 4 | 예 | 220, 180, 220, 180 |
| 걷기 | `hero_elf_walk_0..5` | 6 | 예 | 90 × 6 |
| 근접/궁극기 | `hero_elf_atk_0..4` | 5 | 아니오 | 70, 80 hold, 40, 90 hold, 120 |
| 사격 | `hero_elf_shoot_0..2` | 3 | 아니오 | 60, 60, 100 |
| 피격 | `hero_elf_hurt_0..1` | 2 | 아니오 | 80 hold, 120 |
| 레벨업 | `hero_elf_levelup_0..3` | 4 | 아니오 | 100, 90, 140 hold, 120 |
| 사망 | `hero_elf_die_0..6` | 7 | 마지막 정지 | 90, 90, 110, 70, 70, 100, 정지 |

## 3. 디자인 고정 사항
**성격**: 멈추지 않는 숲의 사냥꾼. 가볍고 빠르다. **"긴 활과 뾰족한 귀"**가 실루엣의 핵심.

| 부위 | 색 | 비고 |
|---|---|---|
| 후드와 짧은 망토 | `#3e7a3a`, 음영 `#24502a` | 후드는 뒤로 넘겨 귀가 보인다. 망토는 허리까지만(전사보다 짧다) |
| 머리카락 | `#e8e0a0` | 한 갈래로 묶어 뒤로 흩날림(2차 동작용) |
| 귀 | 피부 `#f0c8a0` | 머리 옆으로 2px 길게 뻗음 |
| 가죽 조끼, 바지 | `#8a5a2a`, 음영 `#5e3c1c` | |
| 장궁 | 나무 `#a87838`, 시위 `#e8e0c8` | **몸 높이와 같은 길이**. 왼손에 듦 |
| 화살통 | `#5e3c1c`, 깃 `#c02828` | 등 뒤, 빨간 깃 3개가 보인다 |
| 장화 | `#4a3020` | 가볍고 날렵한 형태 |

- 외곽선 `#14101c` 1px, 오른쪽을 본다, 전사와 같은 머리 크기. 몸은 전사보다 **1px 가늘다**.
- 전사와 구분: 투구 대신 머리카락과 귀, 갑옷 대신 가죽, 무기가 활.

## 4. 모션 설계
### 4.1 대기 (루프)
| 0 | 활을 아래로 든 채 섬. 귀 끝이 살짝 위로 |
|---|---|
| 1 | 몸 1px 내려감, 머리카락이 1px 흔들림 |
| 2 | 가장 낮음, 귀 끝이 1px 까딱(살아 있는 느낌) |
| 3 | 복귀 |

### 4.2 걷기 (루프)
6프레임. 전사보다 **보폭이 크고 상체를 2px 숙인** 달리기. 머리카락과 망토가 1프레임 늦게 뒤로 흩날린다. 통과 프레임에서 몸이 1px 떠서 경쾌하게 보인다.

### 4.3 근접/궁극기 `atk` (1회)
궁극기(화살 폭풍) 발동 때도 재생된다. 하늘로 화살을 쏘아 올리는 동작으로 그린다.
| 프레임 | 포즈 | 타격감 장치 |
|---|---|---|
| 0 | 한쪽 무릎을 굽히고 활을 위로 겨눔 | 예비 동작 |
| 1 | 시위를 최대로 당김, 화살촉에 흰 점광 | 홀드 |
| 2 | **발사**: 화살이 위로 스미어(세로 긴 선), 몸이 -1px 반동, 머리카락이 위로 | 스미어 |
| 3 | 활을 든 채 몸이 펴짐 | 오버슈트 |
| 4 | 복귀 | 안정 |

### 4.4 사격 `shoot` (1회, 가장 자주 보임)
| 프레임 | 포즈 | 타격감 장치 |
|---|---|---|
| 0 | 활을 앞으로 들고 시위를 귀까지 당김, 몸 -1px 뒤로 | 예비 동작 |
| 1 | **발사**: 시위가 앞으로 튕김(시위가 활 안쪽으로 휜 모양), 활 앞에 흰 점광 2×2, 몸 반동 -1px | 반동 |
| 2 | 시위가 떨리며 원위치, 손을 화살통으로 | 2차 동작 |

### 4.5 피격
| 0 | 몸이 왼쪽 -2px, 귀가 뒤로 젖혀짐, 눈 감음 |
|---|---|
| 1 | 한 손으로 땅을 짚고 바로 일어남(빠른 회복 느낌) |

### 4.6 레벨업
| 0 | 웅크림 |
|---|---|
| 1 | 공중제비 시작, +4px |
| 2 | 정점에서 활을 높이 들어 올림, 머리카락이 위로 퍼짐 (hold) |
| 3 | 한 발로 가볍게 착지 |

### 4.7 사망
| 0 | 뒤로 젖혀짐, 활이 손에서 빠짐 |
|---|---|
| 1 | 무릎이 꺾임, 화살통에서 화살 2개가 튀어나옴 |
| 2 | 무릎 꿇음, 고개 숙임 |
| 3 | 옆으로 쓰러지는 중 |
| 4 | 땅에 닿음(스쿼시) |
| 5 | 머리카락이 마지막으로 내려앉음 |
| 6 | 정지: 옆으로 누움, 부러진 활이 옆에 |

## 5. 생성 프롬프트
전사 시트를 기준 이미지로 첨부하고 스타일 일치 문구를 붙인다.

```
{HERO_ELF} =
one slender elf ranger, chibi proportions with a big head, long pointed ears sticking out sideways,
pale blond hair tied in a ponytail, green hood pulled back and a short green cape reaching the waist,
brown leather vest and pants, a wooden longbow as tall as the body held in the left hand,
a quiver with red-fletched arrows on the back, light brown boots, facing right
```

### 5.1 전체 시트
```
{STYLE} {MOTION}
{HERO_ELF}, character animation sprite sheet with 7 labeled rows, 24x24 game pixels per cell, image size 1659x948,
row 1 idle 4 cells, row 2 run 6 cells (long strides, leaning forward), row 3 attack 5 cells (kneel and shoot an arrow straight up, cell 3 smear),
row 4 shoot 3 cells (draw bowstring to the ear, release with string snap and a small flash, recover),
row 5 hurt 2 cells, row 6 level up 4 cells (somersault, bow raised at the top), row 7 death 7 cells (falls sideways, broken bow, last cell still)
```

## 6. 시트 파일과 추출
- 저장: `img/픽셀 엘프 애니메이션 스프라이트 시트.png`
```python
"hero_elf": dict(file="픽셀 엘프", f=3, K=0.54, labels=True, pv="b", colors=40, rows=[
    R(("hero_elf_idle", 4)), R(("hero_elf_walk", 6)), R(("hero_elf_atk", 5)), R(("hero_elf_shoot", 3)),
    R(("hero_elf_hurt", 2)), R(("hero_elf_levelup", 4)), R(("hero_elf_die", 7))]),
```

## 7. 확정 체크리스트
- [ ] 7줄 31칸
- [ ] 전사보다 1px 가늘고 키는 같다
- [ ] 사격 프레임 1에서 시위가 튕긴 모양이 보인다
- [ ] 활이 모든 프레임에서 같은 길이
- [ ] 16px로 줄여도 귀와 활이 보인다
