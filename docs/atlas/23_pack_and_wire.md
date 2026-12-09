# 23. 패킹, 아틀라스 JSON, 코드 연결, 최종 검수

상태: spec / 모든 요소(01~22)의 이미지가 `art` 상태가 된 뒤 진행

이 문서는 **그림이 아니라 작업 절차**입니다. 01~22번 md에서 "23번에서 수정"이라고 적은 항목을 한곳에 모았습니다.
중간 점검은 요소 하나가 확정될 때마다 부분 패킹으로 해도 됩니다.

---

## 0. 실제로 쓰는 도구 (img/ 시트 반영본)
```
python3 tools/extract.py [시트키...]   # img/*.png → art/atlas_src/{시트}/{ID}.png, meta.json, _contact/ 미리보기
python3 tools/preview.py 시트키 [배율]  # /tmp/prev_시트키.png 로 그룹별 확인
python3 tools/pack_atlas.py           # → godot/assets/atlas.png(2048²), atlas.json, floor.png(128², 타일 a/b/c 혼합)
cd godot && godot --headless --import
```
- 시트별 자르기 규칙(행 구성, 축소 배율 f, 피벗, 색 수)은 `tools/extract.py` 맨 위 `SHEETS`에 있다. 새 시트를 받으면 여기에 한 줄 추가한다.
- 화면 크기는 `tools/pack_atlas.py`의 `TARGET`(캐릭터 기준 높이 px)과 `FX_WS`(이펙트 배율 2.0)로 정한다. 코드는 `AtlasData.world_size()`로 읽는다.
- `atlas.json` 추가 키: `ws`(월드 배율), `pv`(피벗), `anims`(접두어→프레임 수). 옛 ID(`hero_warrior_0`, `mon_goblin_0`, `d0` 등)는 별칭으로 남아 있다.
- 이전 아틀라스는 `art/backup/`에 있다.

### 0.1 직업별 아틀라스 (24~32번)
- `pack_atlas.py`가 `CLASS_OF_SHEET`에 적힌 시트를 직업별로 따로 묶어 `godot/assets/atlas_<직업>.png/.json`을 만든다. 그 직업의 그림이 하나도 없으면 파일을 만들지 않는다(이전 파일은 지운다).
- 공용 `atlas.json` 형식과 같다. 코드는 `AtlasData.load_class(id)`로 읽는다.
- 직업 아틀라스 그림은 직업 전용 MultiMesh(`skills.gd`의 `ground_c`, `air_c`)와 이펙트 묶음(`main.gd`의 `fx_cls_under`, `fx_cls_over`)으로 그린다. 한 MultiMesh는 텍스처 하나만 쓸 수 있기 때문이다.
- 새 직업 시트를 추가할 때: `extract.py` `SHEETS`에 시트 규칙, `pack_atlas.py` `CLASS_OF_SHEET`에 시트 → 직업 한 줄.

## 1. 입력 폴더 규칙
```
art/atlas_src/
  hero/            hero_idle_0.png ...
  mon_basic/       mon_goblin_move_0.png ...
  mon_extra/
  mon_elite/
  boss_skeleton_king/  boss_butcher/  boss_demon_lord/
  wpn_slash/  wpn_orbit/  wpn_arrow/  wpn_lightning/
  fx_hit/  fx_death/  pickups/  enemy_proj/  fx_boss/  fx_player/
  font/  icons/  equip/  ui/  props/
  tiles/           tile_floor_a.png  tile_floor_b.png  tile_floor_c.png
  anims.json       애니메이션 정의(3장)
  aliases.json     이행용 별칭(5장)
```
- 파일 한 장 = 프레임 하나. 파일명(확장자 제외) = 프레임 ID.
- 이미지는 **이미 목표 크기**(각 md의 셀 크기)이고 **완전 투명 배경**이어야 합니다.
- `tiles/`는 아틀라스에 넣지 않습니다.

## 2. 패킹 규칙
| 항목 | 값 |
|---|---|
| 출력 | `godot/assets/atlas.png` + `atlas.json` |
| 최대 크기 | 2048×2048. 넘으면 중단하고 보고 |
| 프레임 여백 | 2px |
| 가장자리 번짐(extrude) | 1px(프레임 가장자리 픽셀을 바깥 1px로 복사). **UI 9-slice와 큰 이펙트에 특히 필요** |
| 정렬 | 높이 순으로 큰 것부터 배치(shelf 방식). 같은 요소는 가까이 |
| 흰색 판 `#w` | 아래 대상 프레임마다 알파가 있는 픽셀을 흰색 `#ffffff`로 칠한 복사본을 만들고 `{ID}#w`로 저장 |

`#w` 대상: `hero_*`, `mon_*`(일반, 엘리트), `boss_*`. 이펙트, UI, 아이콘은 제외.
JSON의 `x, y, w, h`는 **extrude 영역을 제외한 실제 프레임 영역**입니다. (지금 `atlas.gd`가 이 형식을 읽습니다.)

## 3. `atlas.json` 형식
현재 형식을 유지하고 **키를 추가**합니다. 기존 코드는 `w`, `h`, `frames`만 읽으므로 호환됩니다.
```json
{
  "w": 2048, "h": 2048,
  "frames": { "hero_idle_0": [x, y, 24, 24], "hero_idle_0#w": [x, y, 24, 24] },
  "anims": {
    "hero_walk":   { "frames": ["hero_walk_0", "hero_walk_1"], "ms": [90, 90], "loop": true },
    "hero_atk":    { "frames": ["hero_atk_0", "hero_atk_1"],   "ms": [70, 80], "loop": false, "hit": 2 },
    "fx_slash_arc":{ "frames": ["fx_slash_arc_0"],             "ms": [40],     "loop": false }
  },
  "pivot": { "hero_*": [12, 22], "mon_*": [8, 14], "fx_*": [-1, -1] },
  "nine": { "ui_card_0": [8, 8, 8, 8], "ui_hp_frame": [4, 4, 4, 4] }
}
```
- `anims`: 프레임 목록과 **프레임별 시간(ms)**. 각 md의 모션 설계표의 `ms` 열이 원본입니다. `loop`은 반복 여부, `hit`은 **임팩트(판정) 프레임 번호**입니다(01번 `atk` → 2 등).
- `pivot`: 피벗 픽셀 좌표(`-1`은 셀 중앙). 이름 패턴(`*`)으로 지정합니다.
- `nine`: 9-slice 마진 `[왼, 위, 오른, 아래]`. 21번 표의 값.
- `anims.json`은 손으로 쓰지 않고 **각 md의 표를 보고 한 번만** 만듭니다. 이후 ms 조정은 이 파일에서만 합니다.

## 4. 검수(패킹 때 자동으로 막을 것)
패킹 스크립트가 **실패로 처리**하는 조건입니다.
| 검사 | 기준 |
|---|---|
| 크기 | 프레임 크기가 각 md의 셀 크기와 같음 (`anims.json`의 기대 크기 표와 비교) |
| 반투명 | 알파가 0도 255도 아닌 픽셀이 있으면 실패. **예외**: `fx_shadow` |
| 색 수 | 프레임 묶음(요소)당 색 수가 상한(32, 엘리트 20 등) 이하 |
| 외곽선 | 캐릭터/아이콘/장비 프레임에서 가장 바깥 불투명 픽셀이 `#14101c`가 아니면 경고 |
| 중복 ID | 같은 ID가 두 번이면 실패 |
| 누락 | 각 md의 프레임 목록에 있는 ID가 없으면 목록으로 보고 |
| 면적 | 2048×2048 초과 시 실패 |
| 피벗 | 발바닥 정렬 대상(`hero_*`, `mon_*`)의 가장 아래 불투명 픽셀 y가 같은 모션 안에서 ±1px를 넘으면 경고 |

스크립트는 `tools/pack_atlas.py`(Python + Pillow)로 만듭니다. 이 md 확정 후 작성합니다.

## 5. 이행용 별칭 `aliases.json`
새 ID를 쓰되 **옛 코드가 깨지지 않게** 옛 ID를 같은 영역으로 연결합니다. 코드를 모두 바꾼 뒤 삭제합니다.
| 옛 ID | 새 ID |
|---|---|
| `hero_warrior_0`, `hero_warrior_1` | `hero_idle_0`, `hero_walk_0` |
| `mon_{종}_0`, `mon_{종}_1` | `mon_{종}_move_0`, `mon_{종}_move_2` |
| `boss_{id}_0`, `boss_{id}_1` | `boss_{id}_walk_0`, `boss_{id}_walk_3` |
| `pick_xp` | `pick_xp_s_0` |
| `d0`~`d9` | `dn_0`~`dn_9` |
| `fx_slash_arc` | `fx_slash_arc_0` |
| `proj_orbit_blade`, `proj_arrow` | `proj_orbit_blade_0`, `proj_arrow_0` |
| `fx_dot`, `fx_puff`, `fx_spark`, `fx_shadow` | 그대로(12번) |

## 6. 코드 변경 일람 (단계별)
각 단계가 끝나면 게임이 실행되고 화면 캡처(`--shot`)에서 확인합니다. **한 단계씩** 반영합니다.

### 단계 A. 기반
| 파일 | 변경 |
|---|---|
| `atlas.gd` | `anims`, `pivot`, `nine` 읽기. `anim(name)`, `frame_at(name, t)` 헬퍼. 별칭 로드 |
| 새 `anim.gd` | 애니메이션 상태(이름, 시작 시간)로 현재 프레임을 계산하는 정적 함수 |
| 새 `effects.gd` | **이펙트 큐**(최대 200개, `{id, pos, t, tint, scale}`) 업데이트와 MultiMesh 렌더. 12, 13, 16, 17번이 공유 |

### 단계 B. 주인공과 몬스터
| 파일 | 변경 | 출처 |
|---|---|---|
| `main.gd` `_render()` | 주인공 상태 머신(대기, 걷기, 베기, 사격, 피격, 레벨업, 사망), 피벗 보정 | 01 |
| `monsters.gd` | 종당 move 4 + die 3, 엘리트 테이블, 틴트와 y 보정 삭제, 시체 목록 | 02, 03, 04 |
| `data.gd` | 몬스터 6종 추가, `death_fx` 매핑 | 03, 13 |
| `boss.gd`, `monsters.gd` | 보스 상태별 프레임(`idle/walk/atk/skill/hurt/die`) | 05~07 |

### 단계 C. 무기와 이펙트
| 파일 | 변경 | 출처 |
|---|---|---|
| `weapons.gd` | 검격 애니메이션, 회전 검 프레임과 꼬리, 화살 프레임, 번개 스프라이트 | 08~11 |
| `fx.gd` | 타격 이펙트와 사망 이펙트를 큐에 추가, 숫자 4세트 | 12, 13, 18 |
| `eshots.gd` | 탄 종류와 프레임 | 15 |
| `boss.gd` | 예고선, 소환진, 경고, 분노 오라, 균열 | 16 |
| `main.gd` | 레벨업, 진화, 무적, 회복, 먼지 이펙트. 보석 3크기 | 14, 17 |

### 단계 D. UI와 월드
| 파일 | 변경 | 출처 |
|---|---|---|
| `ui.gd` | 카드, 바, 슬롯, 조이스틱, 버튼의 `NinePatchRect`/스프라이트 교체, 아이콘 | 19, 20, 21 |
| `data.gd` | 아이콘 ID, 장비 아이콘 | 19, 20 |
| `main.gd` `floor_spr` | 128×128 바닥, 정렬 단위 변경 | 22 |

## 7. 성능 예산 (모바일 기준 확인)
지금 `--stress=3000` 인자와 `--quit-after=N`(종료 시 성능 로그)으로 측정합니다. **단계 B 이후, 단계 C 이후, 단계 D 이후**에 각각 측정해 단계 A 전 수치와 비교합니다.
| 항목 | 기준 |
|---|---|
| 몬스터 4000마리 + 이펙트 200개 | 지금과 같은 프레임 시간(차이 10% 이내) |
| 아틀라스 | 한 장(2048×2048 이하), MultiMesh의 텍스처 한 장 공유 유지 |
| 이펙트 큐 | 가득 차면 새 이펙트를 **버림**(게임에 영향 없음) |
| 시체 | 200개 이하 |
| 메모리 | 아틀라스 2048×2048 RGBA = 약 16MB |

기준을 넘으면: 시체와 이펙트 상한을 낮추거나, 프레임 시간을 늘려 갱신 횟수를 줄입니다.

## 8. 최종 검수
- [ ] `tools/pack_atlas.py` 검사가 모두 통과한다
- [ ] 아틀라스가 2048×2048 이하다
- [ ] 01~22번의 확정 체크리스트가 모두 완료되었다
- [ ] 각 단계 후 `godot --path . -- --shot=/tmp/a.png --shot-after=8`로 캡처해 확인했다
- [ ] 디버그 인자(`--stress=3000`, `--auto`)로 실행해 문제가 없다
- [ ] 첫 3분, 해골왕, 도살자, 마왕(분노 포함), 진화 4종을 플레이로 확인했다
- [ ] 16px 크기에서 몬스터 11종이 구분된다
- [ ] 이펙트가 겹쳐도 가독성이 유지된다(특히 적 탄과 아군 이펙트)
- [ ] `docs/ASSETS.md`를 최종 ID, 크기, 프레임 수로 갱신했다
- [ ] 별칭(`aliases.json`)을 더 이상 쓰지 않으면 삭제했다
