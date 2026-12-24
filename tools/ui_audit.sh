#!/bin/zsh
# 화면 넘침 점검: 모든 메뉴·판 중 화면을 해상도마다 찍고 --ui-audit로 화면 밖 UI를 찾는다.
# 사용: EXTRA="--lang=en" tools/ui_audit.sh <출력 폴더> 1280x720 1600x720 1024x768  →  줄마다 UIAUDIT bad=N (0이면 정상)
cd "$(dirname "$0")/.."
OUT=$1; shift
LIST=(
"title|--shot-after=2" "chars|--menu=chars --shot-after=2" "stages|--menu=stages --shot-after=2" "weapons|--menu=weapons --shot-after=2"
"spirits|--menu=spirits --shot-after=2" "settings|--menu=settings --shot-after=2" "gear|--menu=gear --shot-after=2" "forge|--menu=forge --shot-after=2"
"daily|--menu=daily --shot-after=2" "items|--menu=items --shot-after=2" "gshop|--menu=gshop --shot-after=2" "wshop|--menu=wshop --shot-after=2"
"sell|--menu=sell --shot-after=2" "fuse|--menu=fuse --shot-after=2" "fusefull|--menu=fusefull --shot-after=2" "fuseanim|--menu=fuseanim --shot-after=3"
"create|--menu=create --shot-after=2" "shop|--shop --shot-after=2" "goldshop|--shop --shop-tab=5 --iap-mock --shot-after=2" "ach|--ach --shot-after=2"
"attend|--attend=6 --shot-after=2" "hud|--auto --god --shot-after=4" "stat|--auto --god --statview --shot-after=4" "bag|--auto --god --bagview --shot-after=4"
"meet|--auto --god --meet --shot-after=6" "skillcard|--auto --god --lv=8 --shot-after=4" "epic|--auto --god --epic --shot-after=5"
"codex|--menu=codex --shot-after=2" "challenge|--menu=challenge --shot-after=2" "cards|--menu=cards --shot-after=2"
"dead|--auto --die-at=120 --shot-after=9" "spirittired|--auto --god --spirit-tired --shot-after=4" "altar|--auto --god --altar --shot-after=4"
)
run() { local res=$1 k=${2%%|*} a=${2#*|}; godot --path godot --resolution $res -- ${=a} $EXTRA --ui-audit --shot=$PWD/$OUT/${k}_$res.png --quit-after=40 2>&1 | grep -E 'UIOVER|UIAUDIT' | sed "s/^/$k $res: /" > $OUT/${k}_$res.log; }
for res in "$@"; do
  for e in $LIST; do
    run $res "$e" &
    while [ $(jobs -r | wc -l) -ge 4 ]; do sleep 1; done
  done
done
wait
cat $OUT/*.log
