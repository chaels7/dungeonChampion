# 기술 연출 계획: 그림, 상태 효과, 효과음

> 상태: 구현됨(2026-12-09). 상태 이상 `monsters.status`, 오라·지역·소환 그림 `actives.draw`, 효과음 `tools/make_sfx_skills.py`(38개, `sfx_sk_rain`·`sfx_sk_trap`은 원본이 없어 대체 소리).

기술 목록은 `docs/plans/2026-12-09-class-skills-list.md`(직업마다 12개, 모두 60개 + 진화 60 + 궁극기 진화 5). 이 문서는 기술을 썼을 때 **보이는 것과 들리는 것**을 정한다.

## 1. 기술 ID (그림·소리 파일 이름에 쓴다)
| 직업 | Q (후보 1~4) | E (후보 1~4) | R (후보 1~4) |
|---|---|---|---|
| 전사 | bash, hook, rift, parry | whirl, slam, bloodlust, combo | warcry, berserk, execute, banner |
| 마법사 | blink, firewall, manashield, iceslide | ball, chain, pillar, missile | prison, blizzard, overload, gravity |
| 엘프 | vault, windwalk, bombtrap, shadowroll | snipe, arrowrain, poisonarrow, bigarrow | vines, wolfking, hawkeye, grove |
| 성전사 | nova, holydash, lightchain, hammerthrow | taunt, judgment, reflect, purge | release, guardian, sanctum, martyr |
| 네크로맨서 | harvest, corpseboom, bonewall, corpsestep | plague, bonevolley, drain, curse | golem, scythe, lich, deadgate |

## 2. 보이는 것
| 종류 | 무엇 | 그림 (정의서) | 코드 |
|---|---|---|---|
| 상태 이상(몬스터) | 기절(머리 위 도는 별), 얼음(얼음 덩어리에 갇힘), 화상, 독, 출혈, 둔화(얼음 족쇄), 묶임(덩굴), 공포(보라 해골), 저주 표식, 방어 깨짐 | 55번 시트 A | 몬스터 SoA에 `stun_t`, `status` 비트 추가. 몬스터 위에 겹쳐 그림(MultiMesh 한 장). 기절 중에는 멈추고 좌우로 흔들림, 얼음 중에는 하늘색 + 정지 |
| 이동 | 점멸(사라짐·나타남), 질주 속도선, 돌진 시작 폭발, 구르기 잔상 | 55번 시트 B | 주인공 잔상은 코드(주인공 그림을 반투명으로 3장 남김) |
| 타격 | 관통 궤적(꿰뚫는 빛줄기), 관통 출구 파편, 밀쳐내기 충격(먼지 고리), 땅 가르기 충격선 | 55번 시트 B | 관통 무기·기술은 맞을 때마다 출구 파편, 밀쳐낼 때 먼지 고리 |
| 오라(주인공) | 분노 불꽃, 광전사 핏빛, 회복(초록 십자 상승), 보호막 방울, 힘 상승 금빛 폭발, 마나 방패 육각, 바람, 리치 어둠, 저주 보라, 반사 거울 | 56번 | 버프가 켜진 동안 주인공 뒤·앞에 겹쳐 그림. 체력이 찰 때는 회복 오라 + 초록 숫자 |
| 직업 기술 효과 | 새 기술 9개 + 궁극기 진화 1개의 고유 효과(사슬, 불벽, 연쇄 번개, 불기둥, 눈보라, 중력 구체, 덫, 거대 화살, 나무 정령, 빛 사슬, 빛기둥, 망치, 뼈 벽, 낫, 저주, 유령 문 등) | 57번(직업마다 한 장) | 직업 아틀라스 |
| 주인공 자세 | 시전(손을 들어 기술을 씀), 돌진, 힘 모으기, 방어 | 58번(직업마다 한 장) | 기술을 쓸 때 0.3~0.6초 자세를 바꾼다 |
| 기술 아이콘 | 새 기술 45개 + 진화 궁극기 5개 | 59번 | 버튼, 카드 |
| 기술 카드 장면 | 기술 60개마다 쓰는 장면 그림 | 60번(직업마다 한 장, 12칸) | 고르기·진화 카드의 큰 그림. 아틀라스가 아니라 `godot/assets/skillart/<id>.png` |

- 몬스터마다 따로 "기절한 그림"을 그리지는 않는다(35종 × 상태 10종이 된다). 공용 상태 효과를 위에 겹치고, 코드로 흔들림·색·멈춤을 준다.
- 화면 흔들림 규칙은 그대로(정예·보스 치명타, 대규모 학살만).

## 3. 들리는 것 (효과음)
원본: Sonniss GDC 2026 묶음 1편(`~/IdeaProjects/Sonniss.com-GDC2026-GameAudioBundle1of5`) + 2편(`~/Downloads/...2of5.zip`, 170개, 풀어서 쓴다). `tools/make_sfx_skills.py`에 이름을 더한다(`sfx_sk_<id>`, `sfx_st_<상태>`, `sfx_mv_<이동>`, `sfx_au_<오라>`, `sfx_evo`).

| 키 | 쓰는 곳 | 원본(파일 이름 앞부분) |
|---|---|---|
| `sfx_st_stun` | 기절 시작 | Cartoon Confused Dizzy |
| `sfx_st_freeze` | 얼림 | ICEBrk_Skill Freeze Whoosh Break Impact |
| `sfx_st_shatter` | 얼음 깨짐 | ice, crack, ice block snapping |
| `sfx_st_burn` | 화상 | FIREWhsh_Whoosh Fire Deep Growl |
| `sfx_st_poison` | 독 | Cartoon Bubbles Short |
| `sfx_st_curse` | 저주 | magic, action gesture, evil presence |
| `sfx_st_root` | 묶임 | Woosh Debris |
| `sfx_mv_blink` | 점멸, 순간이동 | magic, energy flow, astral travel |
| `sfx_mv_dash` | 질주, 돌진 | WINDDsgn_Wind, Rush, Whoosh |
| `sfx_mv_roll` | 구르기 | Cartoon Pull Swoosh Readout |
| `sfx_hit_pierce` | 관통 | GLASMvmt_Whoosh Glass Crystal Fragments |
| `sfx_hit_knock` | 밀쳐내기 | FGHTImpt_Combat Punch Impact |
| `sfx_hit_heavy` | 내리치기, 땅 가르기 | EffectiveTrailer_Booms (011) |
| `sfx_au_rage` | 분노·광전사 오라 | CREAHmn_Designed Orc Male Attack Long Heavy Hit Charged Up |
| `sfx_au_heal` | 회복 | MAGAngl_Magic Light Spell Enchantment Potion Effect |
| `sfx_au_power` | 힘 상승, 깃발 | DSGNStngr_Power Up Bright Positive |
| `sfx_au_shield` | 보호막, 마나 방패, 반사 | WEAPArmr_Metal Shield Spin |
| `sfx_sk_hook` | 사슬 갈고리 | WEAPWhip_WHIP Snap Crack |
| `sfx_sk_combo` | 연속 베기 | METLFric_SWING SCRAPE Swift Melee Weapon Swing |
| `sfx_sk_chain` | 연쇄 번개 | ELECMisc_Impact Electric Tonal |
| `sfx_sk_firewall` | 불벽, 불기둥 | FIRECrkl_Fire Crackling |
| `sfx_sk_blizzard` | 눈보라 | WINDDsgn_EXT, Eye Of The Storm |
| `sfx_sk_gravity` | 중력 구체 | magic, drone, tension, spellbound |
| `sfx_sk_missile` | 비전 미사일 | GAMEMisc_Magic Creation |
| `sfx_sk_wolfking` | 늑대 왕 | CREABeast_Creature Werewolf Growl |
| `sfx_sk_grove` | 정령의 숲 | WOODImpt_Wooden Hit, Dark, Heavy Hit |
| `sfx_sk_judgment` | 천벌, 빛기둥 | Impact Hit Rapid Chord Reverb |
| `sfx_sk_hammer` | 망치 투척 | METLImpt_METAL SWING HIT |
| `sfx_sk_bonewall` | 뼈 벽 | WEAPBlnt_Spear And Stick Impact |
| `sfx_sk_deadgate` | 망자의 문, 유령 | DSGNEthr_Jumpscare Vocal Aggressive Whisper |
| `sfx_sk_scythe` | 죽음의 낫 | DSGNStngr_Action Deploy Units Sword Slice |
| `sfx_sk_lich` | 리치 변신 | Transition Braam Slow Dark Creepy |
| `sfx_evo` | 진화 카드 | Impact Hit Rapid Chord Reverb + Power Up |
| `sfx_card_open` / `sfx_card_pick` | 기술 카드 열기·고르기 | GAMEMisc_Source Card Tarot Deck / GAMECas_Dealing |

- 기존 기술 15개의 소리(`sfx_sk_bash` 등)는 그대로 쓴다. 소리가 없는 새 기술은 비슷한 기존 소리를 대체 키로 쓴다(`sfx.skill(키, 대체 키)`).
- 상태 효과 소리는 1초에 한 번만 난다(수백 마리가 동시에 얼어도 소리는 하나).

## 4. 순서
1. 그림 생성 작업(정의서 55~60, 작업 46~64)을 먼저 만든다 → 사용자가 생성하는 동안
2. 코드: 기술 카드(고르기·진화) → 상태 효과 시스템(기절·얼음 등) → 새 기술 45개 + 진화 → 궁극기 진화 → 오라·이동·관통 연출 → 효과음
3. 그림이 오기 전에는 지금 있는 효과에 색을 입혀 쓴다(후보 목록 규칙). 그림이 오면 자동으로 바뀐다.
4. 봇 밸런스 측정, 문서 갱신, APK.
