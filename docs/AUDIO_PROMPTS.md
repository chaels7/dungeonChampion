# 오디오 제작 가이드와 프롬프트
파일 이름과 규격은 `ASSETS.md` 5장, 넣을 위치는 `godot/assets/audio/`. 이 문서는 AI 도구나 에셋에서 소리를 만들 때 쓰는 참고용이다.
**상업 이용 조건 확인**: AI 음악/효과음 서비스는 유료 플랜에서만 상업 이용을 허용하는 경우가 많다. 출시 전에 약관을 확인하고, 생성 기록과 플랜 영수증을 보관한다.
## BGM (오케스트라, 다크 판타지, 보컬 없음)
스테이지마다 다른 전투 곡 24개와 보스 6명 곡은 `BGM_STAGE_PROMPTS.md`.
| 파일 | 프롬프트 |
|---|---|
| `bgm_title.ogg` | `ominous cinematic orchestral theme, solo cello, distant choir pads, slow build, dark fantasy, 70 BPM, no vocals` |
| `bgm_dungeon.ogg` | `dark fantasy orchestral, low strings ostinato, brooding brass, taiko drums, tense and driving, 100 BPM, seamless loop, no vocals` |
| `bgm_boss_0.ogg` (해골왕) | `undead king boss battle, dark orchestral, bone-rattling percussion, eerie choir, minor key, 130 BPM, no vocals` |
| `bgm_boss_1.ogg` (도살자) | `brutal heavy orchestral boss fight, pounding war drums, aggressive low brass, distorted strings, 140 BPM, no vocals` |
| `bgm_boss_2.ogg` (마왕) | `epic final boss, dark orchestra with choir, pipe organ, fast strings, massive percussion, 150 BPM, climactic, no vocals` |
루프가 끊기지 않게 하려면 곡의 시작과 끝이 같은 마디 경계에서 맞아야 한다. Audacity에서 마디 단위로 잘라 확인한다.
## 효과음 (짧고 단단하게)
타격음은 **3겹**으로 설계한다. 게임은 `sfx_hit_flesh`(어택+바디)와 `sfx_hit_thump`(저음)를 동시에 재생해 겹친다.
| 파일 | 프롬프트 |
|---|---|
| `sfx_hit_flesh_N` | `sword slash hitting flesh, short punchy impact, dry, no reverb, 0.2 seconds` (변형 3~4개) |
| `sfx_hit_thump_N` | `deep low punch thump, sub bass impact, short, 0.25 seconds` (변형 2~3개) |
| `sfx_hit_bone_N` | `bone crack and shatter, crisp, short, 0.2 seconds` |
| `sfx_hit_crit` | `heavy critical sword strike, metallic ring with deep boom, 0.4 seconds` |
| `sfx_swing_N` | `fast sword whoosh, short air swipe, 0.2 seconds` |
| `sfx_arrow` | `bow release and arrow whistle, short, 0.25 seconds` |
| `sfx_lightning` | `electric lightning zap crack, sharp, 0.4 seconds` |
| `sfx_kill` | `short monster death pop, dull crunch, 0.15 seconds` |
| `sfx_player_hurt` | `male grunt of pain with impact, short, 0.3 seconds` |
| `sfx_gameover` | `dark descending tone with low rumble, defeat, 1.5 seconds` |
| `sfx_levelup` | `short heroic orchestral fanfare sting, brass and bells, 1 second` |
| `sfx_evolve` | `magical power-up transformation, rising shimmer into heavy boom, 1.5 seconds` |
| `sfx_chest` | `treasure chest opening, wooden creak and magical chime, 0.6 seconds` |
| `sfx_xp` | `small bright gem pickup chime, very short, 0.15 seconds` |
| `sfx_boss` | `ominous low roar and drone hit, boss warning, 1.5 seconds` |
## 만들기 전에 알아둘 것
- 소리를 평준화하되 최대치는 -1 dBFS 이하로 맞춘다. 게임이 SFX 버스에 컴프레서와 리미터를 걸지만, 파일 크기 차이가 크면 믹스가 흐트러진다.
- 같은 소리가 초당 수십 번 재생된다. 꼬리가 긴 소리는 뭉개지므로 타격음은 0.2초 안쪽으로 자른다.
- Ogg 내보내기 시 **Vorbis**를 고른다(Opus는 Godot에서 읽지 못한다). Audacity는 기본이 Vorbis다.
- 무료 에셋 출처: Sonniss GDC 번들, Kenney(CC0), OpenGameArt, freesound(CC0만). CC-BY는 크레딧을 표기한다.
