# 스테이지 배경음악 프롬프트 (24곡 + 보스 6곡)

스테이지마다 다른 전투 곡. AI 음악 도구(Suno, Udio 등)의 **Style / Prompt 칸에 영어 프롬프트를 그대로** 넣고, **Instrumental(가사 없음)**을 켠다.
Suno는 "Exclude styles"에 `vocals, lyrics, singing, rap, EDM drop`을 넣는다.

## 받으면 할 일
- 파일 이름 그대로 `godot/assets/audio/`에 넣고 `cd godot && godot --headless --import`. 코드는 손대지 않는다.
- 게임은 `bgm_stage_<번호>`를 먼저 찾고, 없으면 장소 공용 `bgm_place_<1~6>`, 그것도 없으면 지금 전투 곡(`bgm_dungeon`)을 튼다(`main.stage_bgm()`). 그래서 **한 곡씩 넣어도 된다.** 24곡이 부담되면 장소마다 1곡(`bgm_place_1~6`, 1장 프롬프트 사용)만 먼저 넣어도 장소마다 다른 곡이 된다.
- 형식: mp3 또는 ogg(Vorbis), 스테레오, 2~3분. 끝 4.5초 전에 같은 곡을 처음부터 크로스페이드로 다시 트니 끝이 페이드아웃이어도 된다.
- 소리 크기를 지금 곡(`bgm_dungeon.mp3`)과 비슷하게 맞춘다(최대 -1 dBFS).
- 상업 이용: 유료 플랜에서 만든 곡만 출시에 쓴다. 생성 기록을 보관한다.

## 곡 설계
같은 장소는 **같은 악기 색(모티프)**을 4장 내내 유지하고, 장이 올라갈수록 분위기를 바꾼다. 그러면 "같은 곳인데 더 무서워졌다"가 귀로 들린다.

| 장소 | 악기 색(모든 장 공통) |
|---|---|
| 1 지하묘지 | 파이프 오르간, 뼈 타악기(목금·마림바), 낮은 남성 합창 허밍 |
| 2 도살장 | 쇠 부딪는 산업 타악기, 쇠사슬, 타이코, 거친 금관 |
| 3 독거미 늪 | 덜시머·칼림바 뜯는 소리, 낮은 베이스 클라리넷, 곤충 같은 현 콜레뇨, 디저리두 지속음 |
| 4 얼어붙은 성채 | 첼레스타, 글래스 하모니카, 얼음 같은 고음 현, 여성 합창 "아" |
| 5 용암 협곡 | 거대한 타이코, 두둑(duduk), 낮은 금관, 땅울림 |
| 6 마왕의 옥좌 | 풀 오케스트라 + 합창 + 파이프 오르간, 웅장한 단조 |

| 장 | 분위기 변화 |
|---|---|
| 1장 던전 | 다크 판타지 오케스트라, 모험, 100~120 BPM |
| 2장 악몽 | 같은 모티프를 비틀어서: 음이 어긋난 오르골, 거꾸로 재생한 질감, 속삭이는 효과(가사 없음), 115~130 BPM |
| 3장 지옥 | 헤비메탈 기타 + 투베이스 드럼 + 오케스트라, 불타는 느낌, 135~150 BPM |
| 4장 심연 | 다크 신스 + 깊은 서브베이스 + 오케스트라, 텅 빈 공간감, 가장 웅장, 140~160 BPM |

## 1장 던전
| 파일 | 스테이지 | 프롬프트 |
|---|---|---|
| `bgm_stage_1.mp3` | 버려진 지하묘지 | `dark fantasy orchestral battle music, catacomb crypt atmosphere, pipe organ riffs, bone xylophone and marimba percussion, low male choir humming, driving low strings ostinato, D minor, 110 BPM, adventurous and spooky, instrumental, seamless loop` |
| `bgm_stage_2.mp3` | 피의 도살장 | `dark orchestral battle music, grim slaughterhouse, metallic industrial clanks and rattling chains as percussion, heavy taiko drums, harsh staccato brass, tense cellos, E minor, 115 BPM, brutal and gritty, instrumental, seamless loop` |
| `bgm_stage_3.mp3` | 독거미 늪 | `dark fantasy swamp battle music, plucked hammered dulcimer and kalimba, creeping col legno strings like insects, bass clarinet, didgeridoo drone, hand drums, murky and humid, C minor, 105 BPM, eerie groove, instrumental, seamless loop` |
| `bgm_stage_4.mp3` | 얼어붙은 성채 | `cold fantasy orchestral battle music, frozen citadel, celesta and glass harmonica melody, icy tremolo high strings, ethereal female choir aah, crisp snare, F minor, 112 BPM, sparkling and lonely, instrumental, seamless loop` |
| `bgm_stage_5.mp3` | 용암 협곡 | `epic fantasy battle music, volcanic lava canyon, huge taiko and war drums, duduk melody, roaring low brass, rumbling timpani, heat and danger, A minor, 118 BPM, instrumental, seamless loop` |
| `bgm_stage_6.mp3` | 마왕의 옥좌 | `epic dark orchestral battle music, demon king throne room, full orchestra with grand pipe organ and powerful choir chords, heroic brass countermelody, fast strings, B minor, 120 BPM, majestic and threatening, instrumental, seamless loop` |

## 2장 악몽
| 파일 | 스테이지 | 프롬프트 |
|---|---|---|
| `bgm_stage_7.mp3` | 악몽: 버려진 지하묘지 | `nightmare dark fantasy battle music, haunted crypt, detuned pipe organ, broken music box melody, bone percussion, reversed cymbal swells, ghostly whisper textures without words, D minor, 120 BPM, unsettling and creepy, instrumental, seamless loop` |
| `bgm_stage_8.mp3` | 악몽: 피의 도살장 | `nightmare horror battle music, blood slaughterhouse, distorted industrial metal clangs, dragging chains, pounding taiko, screeching dissonant violins, pitch-bent brass, E minor, 125 BPM, frantic and sickening, instrumental, seamless loop` |
| `bgm_stage_9.mp3` | 악몽: 독거미 늪 | `nightmare swamp horror battle music, out-of-tune dulcimer, skittering spider-like pizzicato and col legno, wet bass clarinet, deep didgeridoo drone, warped tape textures, C minor, 118 BPM, crawling and claustrophobic, instrumental, seamless loop` |
| `bgm_stage_10.mp3` | 악몽: 얼어붙은 성채 | `nightmare winter battle music, eternal frozen castle, eerie celesta and detuned music box, cracking ice percussion, cold whispering choir pads without words, icy string clusters, F minor, 122 BPM, haunting, instrumental, seamless loop` |
| `bgm_stage_11.mp3` | 악몽: 용암 협곡 | `nightmare volcanic battle music, collapsing lava canyon, distorted war drums, wailing duduk, crumbling rock impacts, dissonant low brass, rising tension, A minor, 128 BPM, chaotic and dangerous, instrumental, seamless loop` |
| `bgm_stage_12.mp3` | 악몽: 마왕의 옥좌 | `nightmare epic orchestral battle music, demon king reborn, warped pipe organ, dark choir chords, dissonant orchestra hits, reversed textures, relentless strings, B minor, 130 BPM, dread and grandeur, instrumental, seamless loop` |

## 3장 지옥
| 파일 | 스테이지 | 프롬프트 |
|---|---|---|
| `bgm_stage_13.mp3` | 지옥: 불타는 지하묘지 | `symphonic metal battle music, burning crypt in hell, heavy distorted guitar riffs, double kick drums, pipe organ, bone percussion, low choir, D minor, 140 BPM, infernal and aggressive, instrumental, seamless loop` |
| `bgm_stage_14.mp3` | 지옥: 피의 도살장 | `industrial symphonic metal battle music, hellish slaughterhouse, chugging downtuned guitars, metal clanks and chains, blast beats, savage brass stabs, E minor, 145 BPM, brutal and furious, instrumental, seamless loop` |
| `bgm_stage_15.mp3` | 지옥: 독거미 늪 | `dark folk metal battle music, boiling poison swamp, distorted guitars with hammered dulcimer melody, tribal drums, didgeridoo drone, icy string stabs, C minor, 138 BPM, toxic and wild, instrumental, seamless loop` |
| `bgm_stage_16.mp3` | 지옥: 얼어붙은 성채 | `symphonic metal battle music, fire and ice citadel, tremolo guitars, celesta melody over heavy riffs, female choir aah, fast double kick, F minor, 142 BPM, cold fury, instrumental, seamless loop` |
| `bgm_stage_17.mp3` | 지옥: 용암 협곡 | `epic symphonic metal battle music, lava chasing you, massive taiko and double kick, duduk lead, heavy guitars, roaring brass, A minor, 150 BPM, urgent, never stop running, instrumental, seamless loop` |
| `bgm_stage_18.mp3` | 지옥: 마왕의 옥좌 | `epic symphonic metal battle music, hell throne, full orchestra and choir with heavy guitars, pipe organ, blast beats, heroic brass, B minor, 148 BPM, apocalyptic and majestic, instrumental, seamless loop` |

## 4장 심연
| 파일 | 스테이지 | 프롬프트 |
|---|---|---|
| `bgm_stage_19.mp3` | 심연: 버려진 지하묘지 | `dark synth orchestral battle music, abyss crypt where no light reaches, deep sub bass pulses, pipe organ, bone percussion, vast empty reverb, low choir, D minor, 140 BPM, dark and immense, instrumental, seamless loop` |
| `bgm_stage_20.mp3` | 심연: 피의 도살장 | `dark industrial synth battle music, endless hunger, metallic clanks, distorted sub bass, pounding taiko, grinding synth arpeggios, harsh brass, E minor, 148 BPM, relentless, instrumental, seamless loop` |
| `bgm_stage_21.mp3` | 심연: 독거미 늪 | `dark synth orchestral battle music, abyss swamp under falling meteors, dulcimer motif over pulsing sub bass, skittering strings, didgeridoo drone, distant impacts, C minor, 145 BPM, ominous and hypnotic, instrumental, seamless loop` |
| `bgm_stage_22.mp3` | 심연: 얼어붙은 성채 | `dark ambient orchestral battle music, castle where time froze, celesta and glass harmonica, slowed ticking clock percussion, deep sub bass, ethereal choir, F minor, 140 BPM, frozen and vast, instrumental, seamless loop` |
| `bgm_stage_23.mp3` | 심연: 용암 협곡 | `dark synth orchestral battle music, black fire of the abyss, huge taiko and sub bass drops, distorted duduk, low brass swells, rumbling earth, A minor, 152 BPM, menacing, instrumental, seamless loop` |
| `bgm_stage_24.mp3` | 심연: 마왕의 옥좌 | `ultimate epic dark orchestral battle music, the true demon king at the end of everything, full orchestra, massive choir, pipe organ, dark synth bass, heavy percussion, B minor, 155 BPM, climactic and overwhelming, instrumental, seamless loop` |

## 보스 (보스마다, 모든 장 공통)
지금은 보스 6명이 한 곡(`bgm_boss.mp3`)을 같이 쓴다. 넣으면 그 보스부터 바뀐다(`bgm_boss_<번호>`, `boss.gd`).

| 파일 | 보스 | 프롬프트 |
|---|---|---|
| `bgm_boss_0.mp3` | 해골왕 | `undead king boss battle, dark orchestral, pipe organ, rattling bone percussion, menacing low choir, fast strings, D minor, 140 BPM, grand and creepy, instrumental, seamless loop` |
| `bgm_boss_1.mp3` | 도살자 | `brutal boss battle, heavy orchestral with metal clangs, pounding war drums, aggressive low brass, screeching strings, E minor, 145 BPM, savage, instrumental, seamless loop` |
| `bgm_boss_2.mp3` | 거미 여왕 | `spider queen boss battle, dark orchestral, skittering pizzicato, hammered dulcimer ostinato, eerie female choir, tribal drums, C minor, 140 BPM, venomous and tense, instrumental, seamless loop` |
| `bgm_boss_3.mp3` | 서리 리치 | `frost lich boss battle, icy orchestral, celesta and glass harmonica, choir, howling wind, fast tremolo strings, timpani, F minor, 142 BPM, cold and overwhelming, instrumental, seamless loop` |
| `bgm_boss_4.mp3` | 화염 골렘 | `fire golem boss battle, massive taiko and timpani, heavy brass, stomping rhythm, duduk wail, rumbling earthquakes, A minor, 138 BPM, colossal, instrumental, seamless loop` |
| `bgm_boss_5.mp3` | 마왕 | `epic final boss battle, demon king, full orchestra, huge choir, pipe organ, heavy guitars, massive percussion, B minor, 155 BPM, climactic, instrumental, seamless loop` |

## 짧은 곡: 클리어, 게임 오버 (한 번만 재생, 반복 없음)
클리어 세리머니(`main._start_celebration`)와 죽음 연출(`main._start_dying`)이 시작될 때 지금 전투 곡을 낮추고(약 -18 dB로 0.4초 만에) 이 곡을 한 번 튼다. 곡이 끝나면 클리어/게임 오버 화면의 곡으로 넘어간다.
- 길이: **클리어 6~9초, 게임 오버 5~8초.** Suno·Udio는 짧게 안 만들어 주니 30초 이상 나오면 앞부분만 잘라 쓴다(끝 0.5초 페이드아웃).
- 반복하지 않으니 `seamless loop`를 넣지 않는다. 끝은 긴 화음이 울리다 사라지게.
- 두 곡 모두 1장 지하묘지 곡(D 단조, 파이프 오르간)과 같은 색을 써서 게임 곡처럼 들리게 한다. 클리어는 같은 으뜸음의 장조(D 장조)로 밝게.
- 넣을 곳: `godot/assets/audio/jingle_clear.mp3`, `jingle_gameover.mp3`. 소리 크기는 전투 곡보다 조금 크게(최대 -1 dBFS).
- Suno "Exclude styles": `vocals, lyrics, singing, rap, EDM drop, loop, fade in`.
- 코드: `Bgm.jingle("clear"|"gameover")`. 파일이 없으면 예전처럼 음악만 끈다. 다음 곡을 틀면 짧은 곡은 0.5초에 줄어들며 멈춘다.
- 받은 곡: `jingle_clear.mp3` = `snd/Herald_of_the_Throne.mp3`(63초)의 54.08초~63초(마지막 두 마디 + 끝 화음, 8.9초). 자르기: `ffmpeg -ss 54.08 -to 63.0 -i snd/Herald_of_the_Throne.mp3 -af "afade=t=in:d=0.03,afade=t=out:st=8.4:d=0.5,loudnorm=I=-11:TP=-1.0:LRA=7" -b:a 192k godot/assets/audio/jingle_clear.mp3`. 게임 오버 곡은 아직 없다.

| 파일 | 쓰는 곳 | 프롬프트 |
|---|---|---|
| `jingle_clear.mp3` | 스테이지 클리어 | `short victory fanfare jingle, dark fantasy orchestral game, triumphant brass fanfare with timpani roll and cymbal crash, pipe organ and full choir chord, rising strings, D major, 120 BPM, heroic and rewarding, 8 seconds, ends on one long sustained major chord that rings out, instrumental, no loop` |
| `jingle_gameover.mp3` | 게임 오버 | `short game over jingle, dark fantasy orchestral game, slow descending cello and low strings, single deep tolling church bell, soft pipe organ chord, low male choir hum, D minor, 60 BPM, somber, defeated and quiet, 6 seconds, ends on a long dark minor chord fading into silence, instrumental, no loop` |
