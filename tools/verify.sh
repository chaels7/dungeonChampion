#!/bin/zsh
# 전체 점검: 5직업 짧은 실행(오류 수 + 스크린샷), 직업 선택 화면, 장비 로직 테스트, 3000마리 성능.
# usage: tools/verify.sh [출력 폴더=/tmp/mh_verify]   (약 3분, 창이 잠깐씩 뜬다)
# 결과: <출력>/<직업>.png, <직업>.log, menu.png, perf.txt 와 마지막 요약. 오류 수가 0이 아니면 종료 코드 1.
ROOT="${0:A:h:h}"
OUT="${1:-/tmp/mh_verify}"
mkdir -p "$OUT"
OUT="${OUT:A}"  # cd 뒤에도 쓰이게 절대 경로로
cd "$ROOT/godot" || exit 1
godot --headless --import >/dev/null 2>&1
fail=0
count_err() {  # 엔진 종료 때 나오는 리소스 누수 경고는 무시한다. 로그가 없으면 실패(99)
  [[ -s "$1" ]] || { echo 99; return; }
  grep -iE 'error|warning' "$1" | grep -vc 'resources still in use\|ObjectDB instances\|at: '
}
for c in warrior mage elf paladin necromancer; do
  godot --path . -- --auto --bot --log --god --evo --ult --char=$c --time=200 --quit-after=25 \
    --shot="$OUT/$c.png" --shot-after=20 > "$OUT/$c.log" 2>&1
  n=$(count_err "$OUT/$c.log"); echo "run $c: 오류 $n"; (( n > 0 )) && fail=1
done
godot --path . -- --menu=chars --shot="$OUT/menu.png" --shot-after=2 --quit-after=3 > "$OUT/menu.log" 2>&1
n=$(count_err "$OUT/menu.log"); echo "menu: 오류 $n"; (( n > 0 )) && fail=1
r=$(godot --headless --path . -s res://tests/test_gear.gd 2>&1 | grep RESULT)
echo "gear test: $r"; [[ "$r" == *"fails=0"* ]] || fail=1
r=$(godot --headless --path . -s res://tests/test_save_guard.gd 2>&1 | grep RESULT)
echo "save guard test: $r"; [[ "$r" == *"fails=0"* ]] || fail=1
: > "$OUT/perf.txt"
for c in warrior necromancer; do
  p=$(godot --path . -- --auto --bot --log --god --evo --ult --char=$c --stress=3000 --quit-after=25 2>&1 | grep PERF | tail -1)
  echo "perf $c: $p" | tee -a "$OUT/perf.txt"
done
echo "스크린샷: $OUT/*.png  (macOS에서 /tmp 대신 /private/tmp 에 보일 수 있음)"
(( fail == 0 )) && echo "VERIFY OK" || echo "VERIFY FAIL"
exit $fail
