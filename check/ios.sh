#!/usr/bin/env bash
# $1 = simulator id, runs in mobile/check
ID=$1; export MAESTRO_DRIVER_STARTUP_TIMEOUT=240000; mkdir -p ../shots; RC=0
t(){ echo "== $1"; maestro --device $ID test $1.yaml || { echo "RETRY $1"; sleep 5; maestro --device $ID test $1.yaml; } || { RC=1; echo "FAIL $1"; xcrun simctl io $ID screenshot ../shots/zz-$1.png; }; }
face(){ ( while true; do xcrun simctl spawn $ID notifyutil -p com.apple.BiometricKit_Sim.pearl.$1; sleep 2; done ) >/dev/null 2>&1 & FP=$!; }
xcrun simctl addmedia $ID passport-specimen.jpg
xcrun simctl spawn $ID notifyutil -s com.apple.BiometricKit.enrollmentChanged 1; xcrun simctl spawn $ID notifyutil -p com.apple.BiometricKit.enrollmentChanged
[ -f SKIP_PASSPORT ] || t passport-ios   # old build has no passport fields
face match; t lock-on; kill $FP
face nomatch; t lock-closed; kill $FP
face match; t lock-open; kill $FP
t mic
find ~/.maestro/tests . -name '*.png' -exec cp -n {} ../shots/ \;; exit $RC
