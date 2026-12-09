#!/bin/zsh
# 연결된 Android 폰에 디버그 APK를 빌드/설치/실행한다. 화면 입력은 보내지 않는다.
# usage: tools/android_install.sh [--no-build] [--no-launch]
set -e
ROOT="${0:A:h:h}"
SDK="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
ADB="$SDK/platform-tools/adb"
PKG="dev.monsterhunter.test"   # export_presets.cfg의 package/unique_name (임시 ID)
APK="$ROOT/build/DungeonChampion-debug.apk"

if [[ "$1" != "--no-build" ]]; then
  (cd "$ROOT/godot" && godot --headless --import >/dev/null 2>&1; \
   godot --headless --export-debug "Android Debug" "$APK" 2>&1 | grep -E "ERROR|Signed|DONE" || true)
fi
"$ADB" start-server >/dev/null 2>&1
"$ADB" devices | grep -w device >/dev/null || { echo "연결된 기기가 없습니다 (USB 디버깅 허용 확인)"; exit 1; }
"$ADB" install -r "$APK"
[[ "$2" == "--no-launch" || "$1" == "--no-launch" ]] || "$ADB" shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
echo "설치 완료. 크래시 로그: $ADB logcat -s godot:V AndroidRuntime:E DEBUG:E"
