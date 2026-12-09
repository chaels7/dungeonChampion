#!/bin/zsh
# 봇으로 15분 판을 직업마다 N번 병렬로 돌리고 결과를 요약한다. 저장 파일은 건드리지 않는다(디버그 인자 실행은 읽기 전용).
# usage: tools/balance_sim.sh [판 수=4] [출력 폴더=/tmp/balance]
# 봇은 사람보다 약하다(보석을 잘 못 줍고, 탄막은 멀리서 피한다). 결과는 직업/설정 간 상대 비교용이다.
N=${1:-4}
OUT=${2:-/tmp/balance}
ROOT="${0:A:h:h}"
mkdir -p "$OUT"; rm -f "$OUT"/*.log(N)
cd "$ROOT/godot" && godot --headless --import >/dev/null 2>&1
for r in $(seq 1 $N); do for ch in warrior mage elf paladin necromancer; do
  godot --headless --fixed-fps 60 --path . -- --bot --log --char=$ch --quit-after=1200 > "$OUT/${ch}_$r.log" 2>&1 &
done; done
wait
python3 "$ROOT/tools/balance_summary.py" "$OUT"
