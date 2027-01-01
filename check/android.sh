#!/usr/bin/env bash
cd check; mkdir -p ../shots; RC=0; adb install -r ../app.apk; adb logcat -c
t(){ echo "== $1"; maestro test $1.yaml || { RC=1; echo "FAIL $1"; adb exec-out screencap -p > ../shots/zz-$1.png; }; }
adb push passport-specimen.jpg /sdcard/Pictures/specimen.jpg; adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Pictures/specimen.jpg; adb shell content call --uri content://media --method scan_volume --arg external_primary; sleep 3
t passport-android
# fingerprint: PIN, then enrol through the system settings
adb shell locksettings set-pin 1111; adb shell am start -a android.settings.FINGERPRINT_ENROLL; sleep 4
tap(){ adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1; B=$(adb shell cat /sdcard/u.xml | tr '>' '\n' | grep -iE "text=\"($1)\"" | head -1 | grep -oE 'bounds="\[[0-9]+,[0-9]+\]\[[0-9]+,[0-9]+\]"' | grep -oE '[0-9]+' | tr '\n' ' '); [ -n "$B" ] && { set -- $B; adb shell input tap $((($1+$3)/2)) $((($2+$4)/2)); sleep 2; }; }
adb shell input text 1111; adb shell input keyevent 66; sleep 3
for i in 1 2 3 4; do adb shell input swipe 500 1800 500 400 200; tap 'More|MORE|I AGREE|I agree|Agree|NEXT|Next|START|Start'; done
adb exec-out screencap -p > ../shots/f0-enrol.png
for i in $(seq 1 14); do adb emu finger touch 1; sleep 0.6; adb emu finger remove; sleep 0.6; done; adb exec-out screencap -p > ../shots/f1-enrolled.png; tap 'DONE|Done'; adb shell input keyevent 3
finger(){ ( while true; do adb emu finger touch $1; sleep 0.5; adb emu finger remove; sleep 2; done ) >/dev/null 2>&1 & FP=$!; }
finger 1; t lock-on; kill $FP
finger 2; t lock-closed; kill $FP
sleep 32 # Android pauses the sensor after several wrong touches
finger 1; t lock-open; kill $FP
t mic
find ~/.maestro/tests . -name '*.png' -exec cp -n {} ../shots/ \;; adb logcat -d -b crash > ../shots/crash.txt; exit $RC
