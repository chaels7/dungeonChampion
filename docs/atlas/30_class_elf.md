# 30. 엘프 기술 (가시 덫, 늑대 소환, 화살 폭풍, 집중)

상태: spec / 셀 8~48 / 약 40프레임

## 1. 역할과 코드 사용처
| 기술 | 코드 | 지금 쓰는 임시 그림 | 바꿀 ID |
|---|---|---|---|
| 가시 덫 | `skills.gd` `_place_trap`, `render`(바닥 MM) | 마법진 `fx_summon_rune`에 초록 | `skill_trap`, `skill_trap_evo`, `fx_trap_snap` |
| 늑대 소환 | `skills.gd` `_update_wolves` | **적 늑대** `mon_wolf_move`에 연두색 | `ally_wolf_run`, `ally_wolf_bite` |
| 화살 폭풍(궁극기) | `skills.gd` `_update_ult`("storm") | `proj_arrow`를 90° 회전 | `ult_arrow_rain`, `fx_arrow_rain_hit` |
| 집중(고유 시스템, 구현됨, 임시 그림) | 멈추면 쌓이고, 가득 차면 강한 관통 사격 | 없음 | `fx_focus_ready`, `proj_focus_arrow`, `fx_focus_hit`, `fx_momentum` |

## 2. 프레임 목록
| ID | 셀 | 프레임 | ms | 루프 | 피벗 | 설명 |
|---|---|---|---|---|---|---|
| `skill_trap_0..1` | 24×16 | 2 | 300 | 예 | 발바닥 | 바닥의 가시 덫(벌린 이빨), 1프레임은 이빨 끝이 초록으로 반짝 |
| `skill_trap_evo_0..2` | 32×20 | 3 | 200 | 예 | 발바닥 | 독가시 덫밭: 초록 가시 덤불이 맥동 |
| `fx_trap_snap_0..3` | 32×32 | 4 | 45 | 아니오 | 중앙 | 덫이 닫히는 순간: 이빨이 맞물리며 초록 가시가 튐 |
| `ally_wolf_run_0..3` | 24×16 | 4 | 80 | 예 | 발바닥 | **아군 영혼 늑대**: 반투명해 보이는 연녹색-흰색, 눈이 하늘색 |
| `ally_wolf_bite_0..2` | 24×16 | 3 | 60 | 아니오 | 발바닥 | 앞으로 뛰어들며 무는 동작 |
| `ult_arrow_rain_0..2` | 8×24 | 3 | - | - | 중앙 | 위에서 아래로 떨어지는 빛나는 화살 3종(변형) |
| `fx_arrow_rain_hit_0..3` | 24×16 | 4 | 40 | 아니오 | 발바닥 | 땅에 꽂히며 흙이 튐 |
| `fx_focus_ready_0..3` | 24×24 | 4 | 90 | 예 | 발바닥 | 집중 가득: 발밑에 좁아지는 사냥꾼 조준 고리 + 눈 위 반짝임 |
| `proj_focus_arrow_0..2` | 32×8 | 3 | 40 | 예 | 중앙 | 집중 사격: 흰-하늘색 빛 화살과 긴 잔상 |
| `fx_focus_hit_0..4` | 48×32 | 5 | 40 | 아니오 | 중앙 | 집중 사격 관통: 화살 방향으로 길게 찢어지는 섬광 |
| `fx_momentum_0..2` | 24×12 | 3 | 60 | 예 | 발바닥 | 오래 달릴 때 발 뒤에 남는 바람 선 |

## 3. 디자인 메모
- **아군과 적을 반드시 구분**한다. 아군 늑대는 영혼 같은 연녹색-흰색(`#c8ffd0`, `#80d090`, 외곽 `#2a5a3a`)에 하늘색 눈. 적 늑대(회갈색, 빨간 눈)와 나란히 놓아 구분되어야 한다.
- 덫은 바닥 그림이라 몬스터 아래에 그려진다. **몬스터 발밑을 가리지 않게 낮고 납작하게**(높이 8px 이하) 그린다.
- 엘프 색: 숲 초록 `#3e7a3a`, 하늘 `#80c8f0`, 흰 빛 `#ffffff`. 집중 관련 그림은 하늘색 계열로 통일해 "멈춰서 조준 중"을 보여 준다.

## 4. 생성 프롬프트
```
{STYLE}
elf skill sprite sheet, 4 rows, image size 1536x1024,
row 1: a flat steel bear trap with open teeth lying on the ground, 3/4 top-down view, 2 cells 24x24 (second cell teeth tips glow green), then a pulsing patch of poison green thorns 3 cells 32x20,
row 2: a friendly ghostly spirit wolf, pale mint green and white with light blue eyes, running cycle 4 cells 24x16, then a lunging bite 3 cells,
row 3: three variations of a glowing arrow falling straight down, 8x24 each,
row 4 (no outline, effect style): a bear trap snapping shut with green thorn shards 4 cells 32x32, arrow hitting the ground with dirt 4 cells 24x16
```
```
{FX_STYLE}
hunter focus effect sheet, 3 rows, image size 1536x1024, light blue and white palette,
row 1: a narrowing aiming ring under the feet with a small sparkle above, looping 4 cells 24x24,
row 2: a piercing light arrow with a long trail 3 cells 32x8, then a long tearing piercing flash in the arrow direction 5 cells 48x32,
row 3: short wind lines behind running feet 3 cells 24x12
```

## 5. 시트 파일과 추출
- 저장: `img/엘프 기술 스프라이트 시트.png`, `img/엘프 집중 이펙트 시트.png`
```python
"cls_elf": dict(cells=True, file="엘프 기술", f=5, K=0.54, labels=False, pv="b", colors=40, rgap=12, rows=[
    R(("skill_trap", 2), ("skill_trap_evo", 3)), R(("ally_wolf_run", 4), ("ally_wolf_bite", 3)),
    R(("ult_arrow_rain", 3), pv="c"), R(("fx_trap_snap", 4), ("fx_arrow_rain_hit", 4), pv="c")]),
"cls_elf_focus": dict(cells=True, file="엘프 집중", f=5, K=0.54, labels=False, pv="c", colors=24, rgap=12, rows=[
    R(("fx_focus_ready", 4), pv="b"), R(("proj_focus_arrow", 3), ("fx_focus_hit", 5)), R(("fx_momentum", 3), pv="b")]),
```
- `ally_*`는 아군이라 흰색 피격판(`#w`)이 필요 없다. `pack_atlas.py`의 `#w` 대상(`hero_`, `mon_`, `boss_`)에 들어가지 않으므로 그대로 둔다.

## 6. 코드 연결 (그림이 들어온 뒤)
- `skills.gd` `_init`: `wolf_uvs`를 `mon_wolf_move` → `ally_wolf_run`, 물 때(`_update_wolves`의 bite) `ally_wolf_bite` 재생. 색 `WOLF_TINT`는 흰색으로.
- 덫: `uv_rune` → `skill_trap`(진화 `skill_trap_evo`), 터질 때 `fx_trap_snap`.
- 화살 폭풍: `render`의 `proj_arrow` 회전 → `ult_arrow_rain` 무작위 변형, 착탄 `fx_arrow_hit` → `fx_arrow_rain_hit`.
- 집중 그림은 고유 시스템 구현 때 연결.

## 7. 확정 체크리스트
- [ ] 아군 늑대와 적 늑대가 한눈에 구분된다
- [ ] 덫 높이가 8px 이하라 몬스터 발을 가리지 않는다
- [ ] 떨어지는 화살 3종이 같은 크기
