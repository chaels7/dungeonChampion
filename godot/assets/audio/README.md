# 오디오 에셋 폴더
이 폴더에 파일을 넣으면 게임이 자동으로 읽는다. 코드 수정은 필요 없다. 파일이 없는 소리는 코드로 합성한 임시음이 나온다.
- 형식: `.ogg`(Vorbis), `.wav`, `.mp3`. **Ogg는 반드시 Vorbis 코덱**이어야 한다(Opus는 Godot이 읽지 못함).
- 효과음은 모노 권장, BGM은 스테레오.
- 같은 이름에 `_1`, `_2`...를 붙이면 변형으로 보고 랜덤 재생한다. 예: `sfx_hit_flesh_1.ogg`, `sfx_hit_flesh_2.ogg`
- 파일을 넣은 뒤 `godot --headless --import` 를 한 번 실행하거나 에디터를 열면 등록된다.
- 이름 목록은 `docs/ASSETS.md` 5장.
## 현재 효과음 (`sfx_*.wav`)
실제 녹음 소리다. **Sonniss GDC 2026 무료 묶음**(로열티 프리, 상업 사용 가능, 출처 표기 불필요)에서 `python3 tools/make_sfx_real.py <묶음 폴더>...` 로 잘라 만들었다. 어떤 원본의 어느 부분을 쓰는지는 스크립트의 `PICK` 표에 있다. 원본 묶음은 저장소에 넣지 않는다.
- `xp`(경험치 보석), 버튼(`ui_*`), 융합(`fuse_*`)은 `tools/make_sfx_ui.py <묶음 1편 폴더> <묶음 2편 zip>`이 실제 녹음으로 만든다(원본은 스크립트의 `REAL` 표). 예전 합성음은 `build/sfx_synth_bak/`에 있다.
- 직업 무기, 기술, 궁극기용 이름: `heavy`(도끼, 망치, 회오리), `slam`(도약 착지, 골렘), `boom`(대지 분쇄, 보스 처치), `explode`(메테오 착지, 시체 폭발), `fire`, `ice`, `magic`, `holy`, `dark`, `roar`(함성, 도발, 분노), `wind`(도약, 화살 폭풍), `snipe`(저격), `ult`(궁극기 공통 저음). 파일이 없으면 `sfx.gd`의 `FALLBACK` 소리를 쓴다.
- **기술마다 다른 소리**: `python3 tools/make_sfx_skills.py <묶음 1편 폴더> <묶음 2편 압축을 푼 폴더>`가 45개를 새 이름으로 만든다(기존 공용 소리는 건드리지 않음). `sfx_sk_<기술>`(직업 기술 15), `sfx_ult_<궁극기>`(5), `sfx_wt_<무기 종류>`(무기 기술 20), `sfx_full_<자원>`(자원 가득 5). 코드는 `sfx.skill(키, 대체 키)`/`ult_skill`로 부르고, 파일이 없으면 대체 키(기존 공용 소리)를 쓴다. 원본은 스크립트의 `PICK` 표.
- 궁극기를 쓰면 배경음악이 1.6초 동안 9dB 줄어든다(`Sfx.duck_bgm`, BGM 버스 1번 효과).

## 현재 배경음악 (원본: 저장소 루트 `snd/`)
| 파일 | 원본 | 쓰는 곳 |
|---|---|---|
| `bgm_title.mp3` | Lament_for_a_Ruined_Throne | 메인 화면, 출정(캐릭터/정령 선택) |
| `bgm_shop.mp3` | Crown_of_Fallen_Kings | 강화 상점, 장비·대장간, 캐릭터·정령 관리, 업적 (조용한 곡) |
| `bgm_dungeon.mp3` | Steel_Against_The_Dark | 전투(던전 진행) |
| `bgm_boss.mp3` | Judgment_at_the_Spire | 보스전 3종 공통 (보스별 곡은 `bgm_boss_0/1/2`로 넣으면 우선) |

스테이지 곡: `bgm_stage_<1~24>` → 없으면 `bgm_place_<1~6>` → 없으면 `bgm_dungeon`(`main.stage_bgm()`). 프롬프트는 `docs/BGM_STAGE_PROMPTS.md`.

곡을 바꾸려면 같은 이름으로 파일을 덮어쓰면 된다. 곡 끝 4.5초 전에 같은 곡을 처음부터 크로스페이드로 다시 튼다.
