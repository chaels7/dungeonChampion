#!/bin/zsh
# 스테이지 난이도 곡선: 스테이지마다 "그때 있을 법한 장비"(--loadout)로 5직업 × N판을 봇으로 돌린다.
# usage: tools/balance_stages.sh "1 3 6 7 9 12" [판 수=1] [출력 폴더=/tmp/balst]
# 스테이지 → 장비 단계: 1:0 2:1 3,4:2 5,6:3 7,8:4 9,10:5 11,12:6 13~36:7 (main.gd LOADOUTS)
STAGES=(${=1:-"1 3 6 7 9 12"})
N=${2:-1}
OUT=${3:-/tmp/balst}
ROOT="${0:A:h:h}"
mkdir -p "$OUT"; rm -f "$OUT"/*.log(N)
cd "$ROOT/godot" && godot --headless --import >/dev/null 2>&1
LO=(0 1 2 2 3 3 4 4 5 5 6 6 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7)
for s in $STAGES; do
  for r in $(seq 1 $N); do for ch in warrior mage elf paladin necromancer; do
    godot --headless --fixed-fps 60 --path . -- --bot --log --char=$ch --stage=$s --loadout=${LO[$s]} --quit-after=1200 > "$OUT/s${s}_${ch}_$r.log" 2>&1 &
  done; done
  wait
done
python3 "$ROOT/tools/balance_stages_summary.py" "$OUT"
