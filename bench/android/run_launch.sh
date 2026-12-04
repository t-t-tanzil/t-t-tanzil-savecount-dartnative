#!/usr/bin/env bash
# Cold launch, 20 runs (the first is discarded), for one installed app.
# Prints TotalTime (first frame, from `am start -W`) and the time to the
# `SAVECOUNT list_ready` log line (rows on screen), both in ms.
#
#   bench/android/run_launch.sh dev.taqi.savecount_dn  dn
#   bench/android/run_launch.sh dev.taqi.savecount_flutter flutter
#
# Before: release build installed, demo data loaded once in the app,
# airplane mode on, phone rebooted and cool. See specs/benchmark-method.md.
set -euo pipefail
PKG=$1; LABEL=$2; RUNS=${RUNS:-21}
OUT="bench/raw/$(adb shell getprop ro.product.model | tr -d '\r ' )_${LABEL}_launch_$(date +%Y%m%d).csv"
ACTIVITY=$(adb shell cmd package resolve-activity --brief "$PKG" | tail -1 | tr -d '\r')
echo "run,first_frame_ms,list_ready_ms" > "$OUT"
for i in $(seq 1 "$RUNS"); do
  adb shell am force-stop "$PKG"; sleep 2
  adb logcat -c
  START_MS=$(adb shell 'echo $(($(date +%s%N)/1000000))' | tr -d '\r')
  TOTAL=$(adb shell am start -W -S -n "$ACTIVITY" | awk '/TotalTime/ {print $2}' | tr -d '\r')
  READY=""
  for _ in $(seq 1 50); do
    LINE=$(adb logcat -d | grep -m1 'SAVECOUNT list_ready' || true)
    if [[ -n "$LINE" ]]; then READY=$(sed -E 's/.*list_ready ([0-9]+).*/\1/' <<<"$LINE"); break; fi
    sleep 0.2
  done
  LIST=$([[ -n "$READY" ]] && echo $((READY - START_MS)) || echo "")
  [[ $i -gt 1 ]] && echo "$((i-1)),$TOTAL,$LIST" >> "$OUT"
  echo "run $i: first frame ${TOTAL} ms, list ${LIST} ms"
done
echo "wrote $OUT"
python3 bench/summarize.py "$OUT"
