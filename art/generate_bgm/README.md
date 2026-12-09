# 배경음악 작업 (곡 하나 = 파일 하나)

`python3 tools/make_bgm_tasks.py`가 `docs/BGM_STAGE_PROMPTS.md`에서 만든다. 상태는 `godot/assets/audio/`에 파일이 있는지로 정한다.
게임은 `bgm_stage_N` → `bgm_place_<장소>` → `bgm_dungeon` 순서로 찾으니 한 곡씩 넣어도 된다.
각 파일은 **통째로 복사해 붙이면 되는 내용**만 있다(위: 곡 정의, 마지막 줄: Style 프롬프트). Instrumental을 켠다.
받은 곡은 작업 파일 이름의 `bgm_...` 부분 + `.mp3`로 `godot/assets/audio/`에 넣고 `cd godot && godot --headless --import`. 소리 크기는 `bgm_dungeon.mp3`와 비슷하게(최대 -1 dBFS).
급하면 1~6번(1장)을 먼저 만들고, 같은 곡을 `bgm_place_1~6`으로도 복사하면 2~4장도 장소마다 다른 곡이 된다.

| 작업 | 곡 | 상태 |
|---|---|---|
| [01_bgm_stage_1.md](01_bgm_stage_1.md) | 1스테이지 버려진 지하묘지 | 대기 |
| [02_bgm_stage_2.md](02_bgm_stage_2.md) | 2스테이지 피의 도살장 | 대기 |
| [03_bgm_stage_3.md](03_bgm_stage_3.md) | 3스테이지 독거미 늪 | 대기 |
| [04_bgm_stage_4.md](04_bgm_stage_4.md) | 4스테이지 얼어붙은 성채 | 대기 |
| [05_bgm_stage_5.md](05_bgm_stage_5.md) | 5스테이지 용암 협곡 | 대기 |
| [06_bgm_stage_6.md](06_bgm_stage_6.md) | 6스테이지 마왕의 옥좌 | 대기 |
| [07_bgm_stage_7.md](07_bgm_stage_7.md) | 7스테이지 악몽: 버려진 지하묘지 | 대기 |
| [08_bgm_stage_8.md](08_bgm_stage_8.md) | 8스테이지 악몽: 피의 도살장 | 대기 |
| [09_bgm_stage_9.md](09_bgm_stage_9.md) | 9스테이지 악몽: 독거미 늪 | 대기 |
| [10_bgm_stage_10.md](10_bgm_stage_10.md) | 10스테이지 악몽: 얼어붙은 성채 | 대기 |
| [11_bgm_stage_11.md](11_bgm_stage_11.md) | 11스테이지 악몽: 용암 협곡 | 대기 |
| [12_bgm_stage_12.md](12_bgm_stage_12.md) | 12스테이지 악몽: 마왕의 옥좌 | 대기 |
| [13_bgm_stage_13.md](13_bgm_stage_13.md) | 13스테이지 지옥: 불타는 지하묘지 | 대기 |
| [14_bgm_stage_14.md](14_bgm_stage_14.md) | 14스테이지 지옥: 피의 도살장 | 대기 |
| [15_bgm_stage_15.md](15_bgm_stage_15.md) | 15스테이지 지옥: 독거미 늪 | 대기 |
| [16_bgm_stage_16.md](16_bgm_stage_16.md) | 16스테이지 지옥: 얼어붙은 성채 | 대기 |
| [17_bgm_stage_17.md](17_bgm_stage_17.md) | 17스테이지 지옥: 용암 협곡 | 대기 |
| [18_bgm_stage_18.md](18_bgm_stage_18.md) | 18스테이지 지옥: 마왕의 옥좌 | 대기 |
| [19_bgm_stage_19.md](19_bgm_stage_19.md) | 19스테이지 심연: 버려진 지하묘지 | 대기 |
| [20_bgm_stage_20.md](20_bgm_stage_20.md) | 20스테이지 심연: 피의 도살장 | 대기 |
| [21_bgm_stage_21.md](21_bgm_stage_21.md) | 21스테이지 심연: 독거미 늪 | 대기 |
| [22_bgm_stage_22.md](22_bgm_stage_22.md) | 22스테이지 심연: 얼어붙은 성채 | 대기 |
| [23_bgm_stage_23.md](23_bgm_stage_23.md) | 23스테이지 심연: 용암 협곡 | 대기 |
| [24_bgm_stage_24.md](24_bgm_stage_24.md) | 24스테이지 심연: 마왕의 옥좌 | 대기 |
| [25_bgm_boss_0.md](25_bgm_boss_0.md) | 보스 해골왕 | 대기 |
| [26_bgm_boss_1.md](26_bgm_boss_1.md) | 보스 도살자 | 대기 |
| [27_bgm_boss_2.md](27_bgm_boss_2.md) | 보스 거미 여왕 | 대기 |
| [28_bgm_boss_3.md](28_bgm_boss_3.md) | 보스 서리 리치 | 대기 |
| [29_bgm_boss_4.md](29_bgm_boss_4.md) | 보스 화염 골렘 | 대기 |
| [30_bgm_boss_5.md](30_bgm_boss_5.md) | 보스 마왕 | 대기 |
| [31_jingle_clear.md](31_jingle_clear.md) | 짧은 곡: 스테이지 클리어 | 완료 (파일 있음) |
| [32_jingle_gameover.md](32_jingle_gameover.md) | 짧은 곡: 게임 오버 | 대기 |
