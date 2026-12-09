# 효과음 제작 목록 (Adobe Firefly)
각 파일을 열어 프롬프트를 복사해 Firefly의 효과음 생성(Generate sound effects)에 붙여 넣는다. 번호 순서대로 만들면 우선순위가 높은 소리부터 채워진다.
| # | 소리 | 파일 접두어 | 우선순위 | 길이 | 저장 개수 |
|---|---|---|---|---|---|
| 01 | [살 베는 타격음](01_hit_flesh.md) | `sfx_hit_flesh` | P0 | 0.2초 | 4 |
| 02 | [타격 저음 레이어](02_hit_thump.md) | `sfx_hit_thump` | P0 | 0.25초 | 3 |
| 03 | [뼈 부서지는 타격음](03_hit_bone.md) | `sfx_hit_bone` | P0 | 0.2초 | 3 |
| 04 | [크리티컬 타격음](04_hit_crit.md) | `sfx_hit_crit` | P0 | 0.4초 | 1 |
| 05 | [휘두르는 소리](05_swing.md) | `sfx_swing` | P0 | 0.2초 | 3 |
| 06 | [화살 발사](06_arrow.md) | `sfx_arrow` | P0 | 0.25초 | 1 |
| 07 | [번개](07_lightning.md) | `sfx_lightning` | P0 | 0.4초 | 1 |
| 08 | [몬스터 처치](08_kill.md) | `sfx_kill` | P0 | 0.15초 | 2 |
| 09 | [주인공 피격](09_player_hurt.md) | `sfx_player_hurt` | P0 | 0.3초 | 2 |
| 10 | [사망](10_gameover.md) | `sfx_gameover` | P0 | 1.5초 | 1 |
| 11 | [경험치 획득](11_xp.md) | `sfx_xp` | P0 | 0.15초 | 1 |
| 12 | [레벨업](12_levelup.md) | `sfx_levelup` | P0 | 1초 | 1 |
| 13 | [무기 진화](13_evolve.md) | `sfx_evolve` | P1 | 1.5초 | 1 |
| 14 | [상자 열기](14_chest.md) | `sfx_chest` | P1 | 0.6초 | 1 |
| 15 | [보스 경고음](15_boss.md) | `sfx_boss` | P1 | 1.5초 | 1 |

## 작업 순서
1. 프롬프트를 복사해 Firefly에서 생성한다. 후보가 여러 개 나오면 들어 보고 고른다.
2. 다운로드한 파일을 Audacity 등으로 열어 앞뒤 무음을 자르고 최대 음량을 -1 dBFS 이하로 맞춘다.
3. 모노로 바꿔 Ogg **Vorbis**로 내보낸다. Opus는 Godot이 읽지 못한다.
4. `godot/assets/audio/`에 파일명대로 넣는다. 변형은 `_1`, `_2`처럼 숫자를 붙인다.
5. `cd godot && godot --headless --import` 를 실행하고 게임을 켜서 들어 본다.

## 결과가 마음에 안 들 때
| 증상 | 프롬프트에서 바꿀 것 |
|---|---|
| 소리가 뭉개지고 약하다 | `punchy`, `tight transient`, `dry` 를 넣고 `reverb`, `echo` 를 뺀다 |
| 타격이 가볍다 | `sfx_hit_thump`를 따로 만들어 겹친다 |
| 칼 소리가 아니라 둔기 같다 | `metallic`, `blade`, `steel` 을 추가한다 |
| 너무 현실적이고 심심하다 | `stylized`, `exaggerated`, `cinematic` 을 추가한다 |
| 꼬리가 길다 | 프롬프트의 길이를 줄이거나 Audacity에서 페이드아웃한다 |
| 음악이나 말소리가 섞인다 | `no music`, `no vocals` 를 맨 앞에 둔다 |

## 확인할 것
- Firefly의 효과음 기능은 길이를 프롬프트로 알려 주는 방식이라 결과 길이가 정확하지 않을 수 있다. 길면 Audacity에서 자른다.
- 상업 이용 가능 여부와 출력물 사용 조건은 Adobe의 현재 약관과 사용 중인 플랜을 확인한다.
