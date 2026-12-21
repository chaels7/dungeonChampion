---
description: APK를 만들어 연결된 Android 폰에 설치
---
사용자가 설치를 요청했을 때만 실행한다. 폰에 화면 입력(adb shell input)은 절대 보내지 않는다.
1. `adb devices -l`로 기기 확인. 없으면 USB 디버깅 허용을 안내하고 멈춘다.
2. `tools/android_install.sh` (APK 새로 빌드 + `adb install -r` + 실행). 저장 데이터는 유지된다.
3. `adb shell pidof com.woonaji.dungeonchampion`로 실행 확인, `adb logcat -d -s godot:V AndroidRuntime:E DEBUG:E`에서 오류를 찾는다.
4. 화면이 잠겨 있으면 그렇다고 알리고 잠금을 풀어 달라고 한다(입력을 보내지 않는다).
