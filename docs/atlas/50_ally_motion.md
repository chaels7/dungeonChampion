# 50. 동료 움직임: 영혼 늑대, 해골 (`ally_wolf_*`, `ally_skeleton_*`)

상태: spec / 늑대 시트 1장(엘프 아틀라스) + 해골 시트 1장(네크로맨서 아틀라스)

## 1. 역할과 코드 사용처
- 2026-12 동료 움직임을 실제 늑대·해골처럼 바꿨다(`skills.gd` `_update_wolves`, `classes.gd` `_update_minions`). 지금 그림(달리기 4, 물기 3 / 걷기 4, 베기 3)으로도 동작하지만, 아래 그림이 있으면 자동으로 바꿔 쓴다(`SPRITES`의 `wolf*`, `skel*` 후보).
- 늑대: 따라갈 때 주인공 뒤에서 **종종걸음**(trot), 사냥감을 보면 무리가 양옆으로 갈라져 **전력 질주**(gallop), 가까우면 **몸을 낮췄다가 뛰어올라**(leap) 착지하며 문다(bite). 멈추면 **앉아서 숨 쉬고**(idle), 오래 쉬면 가끔 **하늘을 보고 운다**(howl).
- 해골: 땅에서 일어나고(rise, 기존), **비틀거리며 걷는다**(shamble: 한쪽 다리를 끌고 상체가 흔들림), 서 있으면 **덜그럭거리며 흔들린다**(idle), 수명이 다하면 **뼈가 무너져 흩어진다**(die). 군주도 같다.
- 다리 그림은 이동 거리에 맞춰 넘긴다(걸음 하나 = 프레임 하나). 프레임 수는 아래 표 그대로 지켜야 발이 미끄러져 보이지 않는다.

## 2. 프레임 목록
| ID | 셀 | 프레임 | 그림 |
|---|---|---|---|
| `ally_wolf_trot_0..5` | 24×16 | 6 | 영혼 늑대 종종걸음: 머리를 낮게, 대각선 다리가 함께 움직임 |
| `ally_wolf_gallop_0..5` | 24×16 | 6 | 전력 질주: 몸이 늘었다 줄었다(앞다리 뻗기 → 모으기), 귀를 뒤로 |
| `ally_wolf_idle_0..3` | 24×16 | 4 | 앉아 쉬기: 숨 쉬며 가슴이 오르내리고 귀를 쫑긋, 꼬리를 흔듦 |
| `ally_wolf_leap_0..3` | 24×16 | 4 | 도약: 웅크림 → 뛰어오름(몸을 쭉 폄) → 공중(앞발 벌림, 입 벌림) → 착지 |
| `ally_wolf_howl_0..3` | 24×16 | 4 | 앉아서 고개를 들고 우는 동작, 입김 같은 연녹색 빛 |
| `ally_skeleton_shamble_0..5` | 16×16 | 6 | 아군 해골 비틀걸음: 한쪽 다리를 끌고 어깨가 기우뚱, 턱이 덜컥 |
| `ally_skeleton_idle_0..3` | 16×16 | 4 | 서서 흔들림: 머리가 살짝 기울고 턱이 딱딱 |
| `ally_skeleton_die_0..4` | 16×24 | 5 | 무너짐: 무릎이 꺾임 → 뼈가 흩어짐 → 초록 불이 꺼짐 |
| `ally_skeleton_lord_shamble_0..5` | 24×24 | 6 | 해골 군주 비틀걸음(큰 낫을 끌며) |
| `ally_skeleton_lord_idle_0..3` | 24×24 | 4 | 군주 서서 흔들림, 왕관의 초록 불이 일렁임 |
| `ally_skeleton_lord_die_0..4` | 24×24 | 5 | 군주 무너짐, 낫이 바닥에 떨어짐 |

## 3. 생성 프롬프트
### 늑대 (엘프)
```
{STYLE}
{MOTION}
friendly ghostly spirit wolf animation sheet, pale mint green and white with light blue eyes, same wolf as the attached elf skill sheet, side view facing right, 5 rows, image size 1536x1024, magenta background,
row 1: a relaxed trot cycle with the head low, diagonal legs moving together, 6 cells 24x16,
row 2: a full speed gallop cycle, body stretching and gathering, ears back, 6 cells 24x16,
row 3: sitting and resting, chest breathing, ear twitch, tail wag, 4 cells 24x16,
row 4: a pounce: crouch low, spring up stretched out, airborne with front paws spread and jaws open, landing, 4 cells 24x16,
row 5: sitting and howling with the head raised to the sky, a faint mint glow from the mouth, 4 cells 24x16
```

### 해골 (네크로맨서)
```
{STYLE}
{MOTION}
friendly undead skeleton animation sheet, green soul fire in the eyes and rib cage, same skeletons as the attached necromancer sheet, side view facing right, 2 rows, image size 1536x1024, magenta background,
row 1: a small skeleton warrior with a rusty sword: a shambling walk dragging one leg with the shoulders rocking and the jaw rattling 6 cells 16x16, standing idle swaying with the head tilting 4 cells 16x16, collapsing into a pile of bones as the green fire fades 5 cells 16x24,
row 2: a skeleton lord with a bone crown and a large scythe: a heavy shambling walk dragging the scythe 6 cells 24x24, standing idle with the crown fire flickering 4 cells 24x24, collapsing with the scythe falling to the ground 5 cells 24x24
```

## 4. 시트 파일과 추출
- 저장: `img/늑대 움직임 시트.png`(엘프 아틀라스), `img/해골 움직임 시트.png`(네크로맨서 아틀라스)
```python
"ally_wolf_motion": dict(cells=True, file="늑대 움직임", f=5, K=0.54, labels=False, pv="b", colors=40, rgap=12, rows=[
    R(("ally_wolf_trot", 6)), R(("ally_wolf_gallop", 6)), R(("ally_wolf_idle", 4)), R(("ally_wolf_leap", 4)), R(("ally_wolf_howl", 4))]),
"ally_skel_motion": dict(cells=True, file="해골 움직임", f=5, K=0.54, labels=False, pv="b", colors=40, rgap=12, rows=[
    R(("ally_skeleton_shamble", 6), ("ally_skeleton_idle", 4), ("ally_skeleton_die", 5)),
    R(("ally_skeleton_lord_shamble", 6), ("ally_skeleton_lord_idle", 4), ("ally_skeleton_lord_die", 5))]),
```
- `tools/pack_atlas.py` `CLASS_OF_SHEET`: `ally_wolf_motion` → elf, `ally_skel_motion` → necromancer.

## 5. 확정 체크리스트
- [ ] 기존 늑대·해골과 색, 크기, 외곽선이 같다
- [ ] 걷기·달리기 프레임이 6장이고 마지막 장이 첫 장으로 자연스럽게 이어진다
- [ ] 늑대 도약 4장이 웅크림 → 뜀 → 공중 → 착지 순서다
