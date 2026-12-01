#!/bin/sh
# 빌드 → 에뮬레이터 설치 → 앱 실행 → 스크린샷 저장
# 사용법: sh scripts/preview.sh [저장할 파일 이름]   (기본: preview.png)
set -e
cd "$(dirname "$0")/.."

export JAVA_HOME="${JAVA_HOME_17:-$(/usr/libexec/java_home -v 17)}"
OUT="previews/${1:-preview.png}"
mkdir -p previews

EMU=$(adb devices | grep '^emulator-' | cut -f1 | head -1)
if [ -z "$EMU" ]; then
  echo "에뮬레이터가 꺼져 있습니다. Android 에뮬레이터를 먼저 켜 주세요." >&2
  exit 1
fi

sh ./gradlew :app:assembleDebug -q --console=plain
adb -s "$EMU" install -r app/build/outputs/apk/debug/app-debug.apk >/dev/null
adb -s "$EMU" shell am start -S -n yetzio.yetcalc/.HomeActivity >/dev/null
sleep 3
adb -s "$EMU" exec-out screencap -p > "$OUT"
echo "스크린샷: $OUT"
