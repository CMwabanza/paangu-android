#!/usr/bin/env bash
# Runs on GitHub's test phone: opens the app with and without internet, and keeps the error if it crashes.
set -u
APP=co.ke.paangu.app
mkdir -p test
adb install -r dist/Paangu.apk || exit 1
adb logcat -b crash -c

adb shell am start -W -n "$APP/.StartActivity"
sleep 30
adb exec-out screencap -p > test/1-open.png

adb shell am force-stop "$APP"
adb shell svc wifi disable
adb shell svc data disable
sleep 8
adb shell am start -W -n "$APP/.StartActivity"
sleep 6
adb exec-out screencap -p > test/2-no-internet.png

adb logcat -b crash -d > test/log.txt
if grep -q "$APP" test/log.txt; then cp test/log.txt test/crash.txt; fi
echo yes > test/opened.txt
