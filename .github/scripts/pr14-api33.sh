#!/usr/bin/env bash
set -euo pipefail
out=build/pr14-api33
mkdir -p "$out"
adb install -r build/app/outputs/apk/debug/app-debug.apk
adb install -r build/app/outputs/apk/androidTest/debug/app-debug-androidTest.apk
failed=0
for attempt in 1 2 3; do
  adb logcat -c
  set +e
  adb shell am instrument -r -w -e diagnostic_run "$attempt" -e class \
    'com.example.eunora.usage.UsageCaptureAndroidTest#actualAppTransitionsProduceLocalCategoryDurations' \
    com.example.eunora.test/androidx.test.runner.AndroidJUnitRunner | tee "$out/instrumentation-$attempt.log"
  status=${PIPESTATUS[0]}
  set -e
  adb exec-out run-as com.example.eunora cat "cache/usage-$attempt.jsonl" > "$out/usage-$attempt.jsonl" || failed=1
  test -s "$out/usage-$attempt.jsonl" || failed=1
  adb logcat -d -s TestRunner UsageStatsService AppOps ActivityTaskManager > "$out/logcat-$attempt.txt"
  if [[ "$status" -ne 0 ]] || ! grep -Eq 'OK \(1 test\)' "$out/instrumentation-$attempt.log" \
    || grep -Eq 'FAILURES|INSTRUMENTATION_FAILED|Process crashed|shortMsg=' "$out/instrumentation-$attempt.log"; then
    failed=1
  fi
done
# All three must pass. Later passes never conceal an earlier failure.
exit "$failed"
