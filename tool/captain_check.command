#!/bin/bash
# Double-click once. It checks the new Captain app (analyze + tests), runs it on an iPhone simulator,
# and keeps watching: Claude drops tool/.retest to re-run the checks, tool/.restart to reload the app.
# Results go to tool/captain_check.log. Close this window to stop.
cd "$(dirname "$0")/.." || exit 1
export PATH="$HOME/flutter/bin:$PATH"
LOG=tool/captain_check.log
PID=tool/.flutter_run.pid
check() {
  {
    echo "== $(date)"; flutter --version | head -1
    echo "== pub get"; flutter pub get >/dev/null && echo ok
    echo "== analyze"; flutter analyze lib/captain lib/main_captain.dart test/captain_test.dart
    echo "== test"; flutter test test/captain_test.dart
    echo "== exit $?"
  } > "$LOG" 2>&1
}
check
rm -f tool/.retest tool/.restart "$PID"
( while sleep 3; do
    if [ -f tool/.retest ]; then rm -f tool/.retest; check; fi
    if [ -f tool/.restart ] && [ -f "$PID" ]; then rm -f tool/.restart; kill -USR2 "$(cat "$PID")"; echo "== hot restart $(date)" >> tool/run.log; fi
  done ) &
WATCH=$!
trap 'kill $WATCH 2>/dev/null' EXIT
SIM=$(xcrun simctl list devices available | grep -m1 'iPhone' | grep -oE '[0-9A-F-]{36}')
xcrun simctl boot "$SIM" 2>/dev/null; open "$(xcode-select -p)/Applications/Simulator.app"
flutter run -t lib/main_captain.dart -d "$SIM" --pid-file "$PID" -v > tool/run.log 2>&1  # verbose log so Claude can see where a build stops
