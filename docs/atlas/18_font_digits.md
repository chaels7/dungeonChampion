# 18. 데미지 숫자 폰트 (`dn_*`, `dc_*`, `dh_*`, `dx_*`)

상태: spec / 셀 5×7 ~ 10×12 / 56프레임 / 폰트는 글리프 그림

## 1. 역할과 코드 사용처
- 적을 맞출 때 떠오르는 데미지 숫자입니다. 화면에 **동시에 최대 48개**(`MAX_NUMS`), 숫자 한 자리가 인스턴스 하나입니다.
- `fx.gd` `number()`와 `update()`: 숫자는 위로 떠오르며(속도 -95, 치명타 -150, 지수 감쇠 `exp(-3*dt)`), **생성 직후 0.1초 동안 1.5배에서 1배로 팝**합니다. 수명 0.55초(치명타 0.8초), 마지막 0.2초에 알파 페이드. 크기 `s`는 일반 3.0, 치명타 5.0. 한 글자 간격은 `4*s`. 지금 숫자는 `d0~d9`(5×7)이며 **흰색**으로 코드가 색을 입힙니다(치명타는 금색 `(1.0, 0.69, 0.125)`).
- 24개 이상일 때 일반 숫자의 60%를 생략합니다.
- 이 md는 폰트를 **4종 세트**로 늘립니다. 숫자 모양 자체가 일반/치명타/회복/대피해에서 다르게 읽히게 합니다.

## 2. 프레임 목록
글리프 14개 × 4세트 = 56프레임. 모든 글리프는 **흰색**(`#ffffff`)으로 만들고, 외곽선 `#14101c` 1px를 포함합니다. 색은 코드가 `modulate`로 입힙니다.

| 세트 | 접두 | 글리프 크기 | 용도 | 코드 색 |
|---|---|---|---|---|
| 일반 | `dn_` | 5×7 | 일반 데미지, 주인공이 받는 피해 | 흰색, 받는 피해는 붉은색 |
| 치명타 | `dc_` | 8×10 | 치명타 | 금색 |
| 회복 | `dh_` | 5×7 | 회복(`+`) | 초록 |
| 대피해 | `dx_` | 7×9 | **진화 무기** 일반 타격과 보스 피해 | 주황 |

각 세트의 글리프: `0`~`9`, `plus`, `minus`, `bang`(느낌표), `k`(천 단위). 예: `dn_0`, `dn_plus`, `dc_bang`, `dx_k`.
`bang`은 치명타 세트에서 숫자 뒤에 붙입니다(`123!`). `k`는 1000 이상에서 `1.2k` 대신 `1k`처럼 정수로 줄여 씁니다.

기존 `d0~d9`는 `dn_0~dn_9`의 별칭으로 둡니다.

## 3. 디자인 규칙
| 항목 | 일반 `dn_` | 치명타 `dc_` | 회복 `dh_` | 대피해 `dx_` |
|---|---|---|---|---|
| 획 굵기 | 1px, 3×5 글리프 + 외곽선 | 2px 굵은 획, 6×8 글리프 + 외곽선 | 1px | 2px, 5×7 글리프 + 외곽선 |
| 서체 | 깔끔한 아케이드 | **기울어진(이탤릭 1px 단위)** 굵은 서체 | 둥글게 | 뾰족하고 각진 서체 |
| 특징 | 가독성 최우선 | 각 숫자 윗부분에 흰색 하이라이트 1px, 외곽선이 두 겹 | 숫자 아래에 점 | 숫자 윗부분에 불꽃 모양 1px |
| 외곽선 | `#14101c` 1px | `#14101c` 1px + 바깥 `#701414` 1px | `#14101c` 1px | `#14101c` 1px |

**외곽선 바깥쪽 2번째 선**(치명타)은 코드의 색 입히기에 영향을 받지 않도록 **밝은 색을 쓰지 않습니다**(`#701414`는 금색 틴트를 곱해도 어둡습니다).
모든 글리프는 **셀의 같은 세로 위치**(위 기준선, 아래 기준선)에 맞춥니다.

## 4. 모션 (코드가 만드는 움직임)
숫자는 **그림이 아니라 움직임이 타격감**입니다. 폰트는 정적이고, 다음 모션을 코드가 줍니다. 구현은 23번에서 합니다.

| 종류 | 생성 | 이동 | 크기 | 수명 | 추가 |
|---|---|---|---|---|---|
| 일반 `dn_` | 1.3배 → 1.0배 (0.08초) | 위로 느리게 | 3.0 | 0.55초 | 좌우로 랜덤 ±9px 오프셋(지금) |
| 치명타 `dc_` | **2.0배 → 1.0배 (0.12초, 튕김)** | 위로 빠르게 + 좌우 흔들림(±2px, 25Hz) | 5.0 | 0.8초 | 숫자 뒤에 `fx_hit_crit`(12번) 얹음, 글자마다 0.02초 간격으로 한 글자씩 튀어나옴 |
| 회복 `dh_` | 0.6배 → 1.0배 (0.15초) | **위로 일정하게**(감쇠 없음) | 3.0 | 0.9초 | 주인공 위에서 `fx_heal`과 함께 |
| 대피해 `dx_` | 1.6배 → 1.0배 (0.1초) | 위로 + 약간 오른쪽 | 4.0 | 0.7초 | 숫자가 0.05초간 흰색으로 번쩍임(`#w`처럼 틴트를 흰색으로) |
| 받는 피해 | 1.0배 | **아래로** 떨어짐 | 3.5 | 0.6초 | 붉은색 `dn_` |

## 5. 생성 프롬프트
작은 폰트는 AI가 정확히 못 그리므로 **프롬프트는 기준 이미지를 만드는 용도**이고, 실제 글리프는 도트 에디터에서 직접 그리거나 다음 순서로 후처리합니다.

### 5.1 순서
1. 4세트의 서체 느낌을 AI로 먼저 뽑습니다(아래 프롬프트).
2. 마음에 드는 세트를 기준으로, **글리프를 도트 에디터에서 목표 크기로 직접 다시 그립니다.** (14글리프 × 4세트이므로 작업량은 작습니다.)
3. 모든 글리프의 폭이 같은 고정폭(5px, 8px, 5px, 7px)인지 확인합니다.

### 5.2 일반 세트
```
{STYLE}
a bitmap number font, characters 0 1 2 3 4 5 6 7 8 9 + - ! k in one row, 14 cells, chunky arcade style,
white glyphs 3 pixels wide and 5 pixels tall with a 1 pixel dark outline, each glyph in a 5x7 game pixel cell, identical baseline
```

### 5.3 치명타 세트
```
{STYLE}
a bitmap number font for critical hits, characters 0 1 2 3 4 5 6 7 8 9 + - ! k in one row, 14 cells, bold slanted arcade style,
white glyphs 6 pixels wide and 8 pixels tall with thick 2 pixel strokes, a white highlight at the top of each digit,
a 1 pixel dark outline plus a second dark red #701414 outer outline, each glyph in an 8x10 game pixel cell, identical baseline
```

### 5.4 회복 세트
```
{STYLE}
a bitmap number font for healing, characters 0 1 2 3 4 5 6 7 8 9 + - ! k in one row, 14 cells, rounded friendly style,
white glyphs 3 pixels wide and 5 pixels tall with a 1 pixel dark outline, a tiny dot below each digit, each glyph in a 5x7 game pixel cell
```

### 5.5 대피해 세트
```
{STYLE}
a bitmap number font for heavy damage, characters 0 1 2 3 4 5 6 7 8 9 + - ! k in one row, 14 cells, sharp angular aggressive style,
white glyphs 5 pixels wide and 7 pixels tall with thick 2 pixel strokes and a small flame-shaped notch at the top of each digit, 1 pixel dark outline, each glyph in a 7x9 game pixel cell
```

## 6. 후처리
1. 글리프를 직접 그리므로 `art/atlas_src/font/{ID}.png`에 **글리프당 한 장**으로 저장합니다.
2. 모든 글리프는 **불투명 흰색 + 불투명 외곽선**입니다. 반투명 금지.
3. 폭 규칙: `dn_`와 `dh_` 5px, `dc_` 8px, `dx_` 7px 고정. 숫자 `1`도 같은 폭의 셀에 중앙 정렬합니다.
4. 코드가 글자 간격을 `4*s`(일반)로 잡으므로 **글리프 간 시각적 간격이 1px**이 되게 셀 안에서 정렬합니다.
5. 확인: 어두운 바닥, 밝은 몬스터 위(뼈색), 금색 틴트와 붉은색 틴트에서 각각 읽히는지 봅니다.

## 7. 코드 연결 (23번에서 수정)
| 위치 | 지금 | 바꿀 내용 |
|---|---|---|
| `fx.gd` `_init` | `uv_digit` 10개 | 세트 4 × 글리프 14의 UV 테이블 |
| `fx.gd` `number()` | `(x, y, v, crit)` | `(x, y, v, kind)`로 확장: `normal`, `crit`, `heal`, `big`, `hurt` |
| `fx.gd` `update()` | 팝 `1.5 - t*5` | 4.의 표대로 종류별 곡선(튕김, 흔들림, 글자 순차 등장) |
| 글자 간격 | `4*s` | 세트별 폭을 반영 |
| 받는 피해 | 없음 | `main.gd`에서 주인공이 맞을 때 `hurt` 숫자 |
| 1000 이상 | 정수 그대로 | `k` 사용 (`1.2k`보다 `1k`로 간단히) |

## 8. 확정 체크리스트
- [ ] 4세트 모두 14글리프가 있다
- [ ] 모든 글리프가 흰색이고 외곽선이 `#14101c` 1px이다
- [ ] 치명타 세트가 일반과 **한눈에** 다르다 (굵기, 기울기, 바깥 외곽선)
- [ ] 같은 세트 안에서 기준선과 폭이 같다
- [ ] 5px 크기에서도 숫자 `0`과 `8`, `3`과 `5`가 구분된다
- [ ] 금색, 붉은색, 초록색 틴트에서 모두 읽힌다
