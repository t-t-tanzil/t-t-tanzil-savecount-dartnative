#!/usr/bin/env bash
# Scroll smoothness: 20 scripted flings through the 1,000-item list, then
# gfxinfo framestats. Load "1,000 items" in Settings first, open the list.
#
#   bench/android/run_scroll.sh dev.taqi.savecount_dn dn
set -euo pipefail
PKG=$1; LABEL=$2
W=$(adb shell wm size | sed -E 's/.* ([0-9]+)x([0-9]+).*/\1/' | tr -d '\r')
H=$(adb shell wm size | sed -E 's/.* ([0-9]+)x([0-9]+).*/\2/' | tr -d '\r')
X=$((W/2)); Y1=$((H*3/4)); Y2=$((H/4))
OUT="bench/raw/$(adb shell getprop ro.product.model | tr -d '\r ')_${LABEL}_scroll_$(date +%Y%m%d_%H%M%S).txt"
adb shell dumpsys gfxinfo "$PKG" reset > /dev/null
for i in $(seq 1 10); do adb shell input swipe $X $Y1 $X $Y2 120; sleep 0.6; done
for i in $(seq 1 10); do adb shell input swipe $X $Y2 $X $Y1 120; sleep 0.6; done
sleep 1
adb shell dumpsys gfxinfo "$PKG" > "$OUT"
grep -E "Total frames rendered|Janky frames|50th percentile|90th percentile|95th percentile|99th percentile" "$OUT"
adb shell dumpsys meminfo "$PKG" | grep -E "TOTAL PSS|TOTAL:" | head -2 | tee -a "$OUT"
echo "wrote $OUT"
