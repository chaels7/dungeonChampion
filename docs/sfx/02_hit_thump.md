# 타격 저음 레이어 (`sfx_hit_thump`)
우선순위 P0 · 길이 0.25초 · 저장 개수 3개

## 프롬프트 (그대로 복사)
```
Deep low punch thump, short sub bass impact, tight and dry, no reverb, no music, single hit, 0.25 seconds, game sound effect.
```

## 저장
- 파일명: `sfx_hit_thump_1 ~ sfx_hit_thump_3.ogg` (Ogg Vorbis, 모노)
- 위치: `godot/assets/audio/`

## 메모
`sfx_hit_flesh`와 동시에 재생되는 저음 층. 2~3개를 `sfx_hit_thump_1~3`로 저장한다. 소리가 너무 길면 0.25초에서 잘라 페이드아웃한다.
- Firefly에서 후보가 여러 개 나오면 어택이 또렷하고 꼬리가 짧은 것을 고른다.
- 마음에 안 들면 같은 프롬프트로 다시 생성하거나 `docs/sfx/00_INDEX.md`의 조정 표를 본다.
