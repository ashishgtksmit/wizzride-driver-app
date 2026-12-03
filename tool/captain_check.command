#!/bin/bash
# Double-click once and leave this window open. It runs the Captain app checks (analyze + tests),
# then waits for Claude's signals:
#   tool/.retest -> re-run analyze + tests (log: tool/captain_check.log)
#   tool/.e2e    -> run the end-to-end test on an iPhone simulator against the live server,
#                   screenshots in tool/shots/ (log: tool/e2e.log)
#   tool/otp.txt -> the SMS code for the end-to-end login (copied to /tmp for the simulator)
# Close this window to stop.
cd "$(dirname "$0")/.." || exit 1
export PATH="$HOME/flutter/bin:$PATH"
LOG=tool/captain_check.log
check() {
  {
    echo "== $(date)"; flutter --version | head -1
    echo "== pub get"; flutter pub get >/dev/null && echo ok
    echo "== analyze"; flutter analyze lib/captain lib/main_captain.dart test/captain_test.dart integration_test test_driver
    echo "== test"; flutter test test/captain_test.dart
    echo "== exit $?"
  } > "$LOG" 2>&1
  echo "checks done $(date +%T): $(tail -1 "$LOG")"
}
e2e() {
  rm -rf tool/shots /tmp/captain_otp.txt tool/otp.txt
  SIM=$(xcrun simctl list devices available | grep -m1 'iPhone' | grep -oE '[0-9A-F-]{36}')
  xcrun simctl boot "$SIM" 2>/dev/null
  echo "e2e started $(date +%T) on $SIM"
  { flutter drive --driver=test_driver/integration_test.dart --target=integration_test/captain_e2e_test.dart -d "$SIM"; echo "== exit $?"; } > tool/e2e.log 2>&1 &
  E2E=$!
  while kill -0 $E2E 2>/dev/null; do
    [ -f tool/otp.txt ] && mv tool/otp.txt /tmp/captain_otp.txt
    sleep 2
  done
  echo "e2e done $(date +%T): $(tail -1 tool/e2e.log)"
}
check
echo "Waiting for Claude (leave this window open)..."
while sleep 3; do
  if [ -f tool/.retest ]; then rm -f tool/.retest; check; fi
  if [ -f tool/.e2e ]; then rm -f tool/.e2e; e2e; fi
done
