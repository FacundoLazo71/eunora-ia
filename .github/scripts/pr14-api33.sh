#!/usr/bin/env bash
set -euo pipefail

out=build/pr14-api33
mkdir -p "$out" "$out/classes" "$out/dex"
sha256sum apks/*.apk > "$out/apk-sha256.txt"
adb install -r apks/app-debug.apk
adb install -r apks/app-debug-androidTest.apk

# Compile a small SDK observer, not the app or its test APK. No additional libraries.
sdk_jar="$ANDROID_HOME/platforms/android-33/android.jar"
dexer=$(find "$ANDROID_HOME/build-tools" -name d8 -type f | sort -V | tail -n 1)
javac --release 8 -cp "$sdk_jar" -d "$out/classes" .github/scripts/UsageEventsProbe.java
"$dexer" --min-api 24 --lib "$sdk_jar" --output "$out/dex" "$out/classes/probe/UsageEventsProbe.class"
jar cf "$out/probe.jar" -C "$out/dex" classes.dex
adb shell run-as com.example.eunora mkdir -p files
adb shell "run-as com.example.eunora sh -c 'cat > files/pr14-probe.jar'" < "$out/probe.jar"
apk_path=$(adb shell pm path com.example.eunora | tr -d '\r' | sed -n 's/^package://p' | head -n 1)

adb logcat -c
test_begin=$(adb shell date +%s%3N | tr -d '\r')
set +e
adb shell am instrument -w -e class \
  'com.example.eunora.usage.UsageCaptureAndroidTest#actualAppTransitionsProduceLocalCategoryDurations' \
  com.example.eunora.test/androidx.test.runner.AndroidJUnitRunner | tee "$out/instrumentation.log"
instrument_status=${PIPESTATUS[0]}
set -e
test_end=$(adb shell date +%s%3N | tr -d '\r')
printf 'test_begin=%s\ntest_end=%s\n' "$test_begin" "$test_end" > "$out/intervals.txt"
adb logcat -d -b events -b system -b main > "$out/logcat.txt"
adb shell dumpsys usagestats -c > "$out/sdk-events.txt"
adb shell dumpsys activity activities > "$out/activities.txt"
adb shell dumpsys window > "$out/windows.txt"
adb shell appops get com.example.eunora GET_USAGE_STATS > "$out/appops-after-test.txt"

# Re-query the EXACT failed interval at measured delays; never widen it into history.
range=$(sed -nE 's/.*range ([0-9]+)\.\.([0-9]+),.*/\1 \2/p' "$out/instrumentation.log" | head -n 1)
if [[ -n "$range" ]]; then
  read -r query_begin query_end <<< "$range"
else
  # Passing APKs do not print their internal interval. This bracket contains only this test.
  query_begin=$test_begin
  query_end=$test_end
fi
printf 'query_begin=%s\nquery_end=%s\n' "$query_begin" "$query_end" >> "$out/intervals.txt"
adb shell appops set com.example.eunora GET_USAGE_STATS allow
probe_failed=0
previous_delay=0
for delay in 0 10 30; do
  sleep "$((delay - previous_delay))"
  adb shell "run-as com.example.eunora sh -c 'CLASSPATH=files/pr14-probe.jar:$apk_path app_process /system/bin probe.UsageEventsProbe $query_begin $query_end'" \
    > "$out/probe-${delay}s.txt" 2>&1 || probe_failed=1
  previous_delay=$delay
done
adb shell appops set com.example.eunora GET_USAGE_STATS ignore
adb shell dumpsys usagestats -c > "$out/sdk-events-after-probes.txt"

# A diagnostic result cannot turn a failed or empty instrumentation run into success.
test "$instrument_status" -eq 0
grep -Eq 'OK \(1 test\)' "$out/instrumentation.log"
! grep -Eq 'FAILURES|INSTRUMENTATION_FAILED|Process crashed|shortMsg=' "$out/instrumentation.log"
test "$probe_failed" -eq 0
