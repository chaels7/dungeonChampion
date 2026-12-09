# 능력치 + 직업 장비 구현 계획

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**목표:** 능력치 6개(힘, 민첩, 마력, 체력, 항마력, 행운)와 직업 전용 장비 8칸을 넣고, 기존 장비 체계를 id 아이템 하나로 통일한다.

**구조:**
- 모든 장비를 id 아이템으로 만든다. `Data.unique(id)`가 생성형 카탈로그(`Data.gitem`)까지 찾는다.
- `Save.gear`/`gear_u`는 "지금 직업의 장착"으로 두고, 직업마다 따로 보관(`gearsets`)해 직업을 바꿀 때 교체한다.
- 능력치 합계는 `_recalc`에서만 계산한다. 프레임마다 드는 비용은 없다.

**기술:** Godot 4.7 GDScript. 테스트 `res://tests/test_gear.gd`(RESULT fails=0).

설계: `docs/plans/2026-12-08-stats-gear-design.md`

---

### 작업 1: 능력치 정의와 계산 (data.gd)

- `CORE_STATS = ["str","dex","int","vit","res","luk"]`, `STAT_NAMES`(힘, 민첩, 마력, 체력, 항마력, 행운)를 넣는다.
- `CLASS_STATS[직업] = {base, grow, mastery, primary}`를 넣는다.
  - `base`: Lv1 기본치
  - `grow`: 판 중 레벨당 증가
  - `mastery`: 숙련 레벨당 증가
  - `primary`: 공격력에 쓰는 능력치와 비율
- `static func class_stats(cls, run_lv, mastery_lv) -> Dictionary`를 만든다.
- `static func stat_effects(st, cls) -> Dictionary`가 아래 값을 돌려준다.
  - 공격력 배율: 주 능력치 - 기본치, 1점당 +1%
  - 체력: 힘 ×1 + 체력 ×3
  - 이동 +민첩 0.3%(상한 40%), 치명타 +민첩 0.15%, 무기 쿨타임 -민첩 0.2%(상한 40%)
  - 기술 쿨타임 -마력 0.25%(상한 40%), 범위 +마력 0.3%, 자원 획득 +마력 0.5%
  - 회복 +체력 0.02/초
  - 보스·바닥 피해 -항마력 0.6%(상한 60%)
  - 행운 +1
- 테스트:
  - 전사 Lv1 숙련 1이면 공격력 배율이 1.0이다.
  - Lv50이면 1보다 크다.
  - 항마력 200이면 피해 감소가 0.6에서 멈춘다.

### 작업 2: 장비 카탈로그 (data.gd)

- 칸과 부위를 늘린다.
  - `SLOTS = [helm, armor, gloves, boots, offhand, ring1, ring2, neck]`
  - `SLOT_KIND`에 offhand, neck 추가
  - `KINDS`, `KIND_LABEL` 갱신
- `CLASS_GEAR[직업][부위]`: 기본형 3종, 각 `[명사, 능력치 비중 {str:..}, 보조 옵션 {crit:..}]`.
- `COMMON_GEAR[ring|neck]`: 4종.
- `GEAR_AFFIXES`: 10종 `[id, 접두어, 색, 더하는 능력치]`.
- `static func gitem(id)`: id 형식은 `g_<cls|any>_<부위>_<종 0~2|0~3>_<등급 1~5>[~접두어]`.
  - 결과: `{id, cls, kind, tier, pre, noun, st, color}`
  - 능력치 = 비중 × 등급 배율(1, 2, 3.5, 5.5, 8) × 6
- `static func roll_gear(cls, tier, luck) -> String`: 지금 직업 부위 70%, 공용 30%. 접두어는 25% × 행운 배율.
- 세트 장비를 직업 전용으로 만든다: `u_<기존>@<직업>`.
  - 반지 부위 → 보조 칸
  - 이름 = 세트 접두어 + 그 직업 명사
  - 능력치 = 기존 보조 옵션 + 주 능력치(등급 4 기준)
- `unique(id)`가 아래 순서로 찾는다.
  - 기존 캐시
  - `gitem`
  - `@` 세트 생성
- `can_wear(id, cls)`: `cls == "any"` 또는 같은 직업.
- 이름 장비(`named_gear`)를 없앤다. `roll_named`는 `roll_gear`로 바꾼다.
- `gear_stats(gear, gu)`: 칸의 아이템 능력치 + 세트 효과만 더한다(등급만으로 붙던 기본 효과는 뺀다). 핵심 능력치는 `r["core"]`에 넣는다.
- 테스트: 생성 수, 직업 제한, 이름, 등급별 능력치 증가.

### 작업 3: 저장 (save.gd)

- 직업별 장착 보관 `gearsets = {cls: {gear, gear_u}}`와 `use_class(cls)`를 만든다.
  - `sel_char`가 바뀌는 곳(`select_char`, `create_hero`, 메인 직업 선택)에서 부른다.
- `equip_unique(id)`가 직업 제한을 확인한다. 반지는 반지1/반지2, 목걸이는 목걸이 칸에 넣는다.
- 합성 `combine_gear(id)`: 같은 id 3개 → 등급 + 1 id(접두어 유지). 세트·신화는 합성할 수 없다.
- 변환(VERSION 5):
  - `bag`의 "부위:등급"은 지금 직업(반지는 공용) 기본형 0번으로 바꾼다.
  - `ubag`의 n_*는 같은 부위·등급에 접두어(효과 비슷한 것)를 붙여 바꾼다.
  - 기존 u_*는 `@sel_char`로 바꾼다.
  - 장착(`gear`/`gear_u`)도 같은 방법으로 바꾼다.
- 판매, 융합, 상점이 새 id를 쓰게 한다. 판매값 = `GEAR_VALUE[등급]` × (접두어 1.3).
- 테스트: 예전 저장을 넣고 결과 확인, 직업 바꾸면 장착이 따로인지 확인.

### 작업 4: 게임 (main.gd)

- `_recalc`: 직업 능력치(레벨, 숙련도) + 장비 핵심 능력치 → `stat_effects`를 기존 변수에 곱하고 더한다.
  - 기존 숙련도 공격력 +1%는 없앤다(능력치가 대신한다).
- 레벨업할 때마다 `_recalc`를 부른다(이미 부르는지 확인).
- 상자 드롭: `_drop_chest`는 `roll_gear`로 id를 만들고, `_give_unique` 흐름으로 줍는다.
- 판 중 획득 `run_uloot`를 하나로 합친다.
- 장비 화면, 대장간, 상점 장비 탭, 판매 목록, 디버그(`--uniques`, `--loadout`)를 새 체계로 바꾼다.
- 진화 조건(`kind`)은 그대로 쓴다.
- 스테이지 화면 세트 목록은 지금 직업 것으로 보여 준다.
- `_look`: 몸·머리 아이템 색을 쓴다.

### 작업 5: 화면 (ui.gd)

- 장비 화면: 칸 8개와 능력치 6개 합계 패널.
- 캐릭터 상세: 기본 능력치와 성장 성향.
- 일시정지: 능력치 줄.

### 작업 6: 번역

- `tools/i18n_build.py`를 돌리고 en/ja/zh_CN을 채운다.

### 작업 7: 검증

- `test_gear.gd` 전부 통과
- `tools/verify.sh`
- `balance_stages.sh "1 6 12 18 24" 1`
- APK
