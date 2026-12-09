---
description: 전체 점검 (5직업 실행 오류, 화면, 장비 테스트, 성능)
---
CLAUDE.md 9장 체크리스트대로 점검한다.
1. 문법 확인: `godot --headless --path godot --quit-after 2 2>&1 | grep -iE 'script error|parse error'`
2. `grep -c '},,' godot/scripts/data.gd` 가 0인지 확인
3. `tools/verify.sh build/tmp/verify` 실행 (약 3분)
4. 스크린샷 5장과 menu.png를 한 장으로 줄여 붙여서 직접 본다. 이상한 크기, 잘린 그림, 겹친 글자를 찾는다.
5. 결과를 한국어로 짧게 보고하고 `build/tmp`는 지운다.
$ARGUMENTS
