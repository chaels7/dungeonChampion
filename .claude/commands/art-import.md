---
description: img2/에 새로 들어온 생성 이미지를 게임에 반영
---
CLAUDE.md 7장 흐름을 따른다.
1. `img2/`에서 최근 파일을 찾고(수정 시각 순), 줄여서 내용을 본다. 같은 내용의 중복 파일(md5 같음)은 건너뛴다.
2. `art/generate/*.md`의 프롬프트와 비교해 어느 작업인지 짝짓는다. 애매하면 사용자에게 묻는다.
3. 작업 파일의 "저장할 파일" 경로로 복사한다(img2 원본은 그대로 둔다). 스토어/타이틀 그림은 `art/store_src/<이름>.png`로 복사 후 `python3 tools/prepare_store.py`.
4. `godot/assets/atlas*`를 백업하고 `python3 tools/extract.py <시트키>` → `_contact` 미리보기를 확인. ID 순서, 크기, 색을 확인하고 필요하면 `tools/extract.py` 규칙을 고친다.
5. `python3 tools/pack_atlas.py` → `cd godot && godot --headless --import`.
6. 코드에서 그 ID를 쓰는지 확인(`grep`). 안 쓰면 후보 목록(`SPRITES`, `fx_play`)에 정식 ID를 앞에 넣어 연결한다. 임시 그림 대비 크기를 비교해 배율을 맞춘다.
7. `python3 tools/make_gen_tasks.py`로 진행 상태 갱신, `/verify`.
$ARGUMENTS
