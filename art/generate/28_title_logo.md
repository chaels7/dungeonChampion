# 28. title_logo

- 상태: 완료 (파일 있음)
- 정의서: [`docs/atlas/36_store_title.md`](../../docs/atlas/36_store_title.md) — 디자인 고정 사항, 프레임 표, 확정 체크리스트
- 저장할 파일: `art/store_src/title_logo.png`
- 첨부할 기준 이미지: 없음
- 메모: 게임 이름이 '던전 챔피언(DUNGEON CHAMPION)'으로 바뀌어 다시 만든다. 넣은 뒤 prepare_store.py로 타이틀, 스플래시에 합성

## 프롬프트 (그대로 복사)

```
pixel art, 16-bit dark fantasy dungeon game key art, strict pixel grid where every game pixel is a solid square block,
crisp hard edges, no anti-aliasing, no blur, no gradients, limited palette of at most 32 colors,
1 pixel dark outline color #14101c around characters, light from torches, no watermark, no signature, single illustration (not a sprite sheet)
game logo text "DUNGEON CHAMPION" in thick chunky pixel letters, 960x320, transparent background,
gold #f8d040 letters, dark red #801818 drop shadow, black #14101c outline, a steel sword passing diagonally behind the letters
```

## 받은 뒤
1. 정해진 크기로 `art/store_src/title_logo.png` 에 저장한다(아틀라스에 넣지 않는 단독 이미지).
2. 연결 방법은 `docs/atlas/36_store_title.md` 참고.
