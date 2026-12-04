# Spec: benchmark method (Savecount DN vs Flutter)

Copy the standard of `ref/dartnative/benchmarks/` (read `scrollable/METHODOLOGY.md` and `frameworks_comparison/README.md` first). The DartNative team struck their own numbers when a marker fired at the wrong moment. Match that honesty: it's the most persuasive thing you can show them.

## Fixed conditions

- **Phones**: 1 iPhone (record model, iOS version, ProMotion on/off) + 1 mid-range Android (record model, Android version, refresh rate). Battery > 50%, Low Power / battery saver off, airplane mode on, same brightness, phone cool (not straight after charging).
- **Builds**: release only. DN: `dn run --release` / `dn build ios` / `dn build apk`. Flutter: `flutter build ... --release`. Record `dn --version`, `flutter --version`, Xcode version, git commit of each app.
- **Android compile state**: after install, launch once, then `adb shell cmd package compile -m speed-profile -f <package>` for **both** apps (DartNative's own method).
- **Data**: same seed. Launch and size tests use `SeedData.demo()`. Scroll and memory use `SeedData.stress(1000)`.
- Close all other apps. Reboot the phone before each batch.

## Metrics

| # | Metric | How | Runs |
|---|---|---|---|
| 1 | Cold launch → first frame | Android: `adb shell am start -W -S -n <pkg>/<activity>` → `TotalTime`. iOS: Instruments "App Launch" template, or `xcrun xctrace record --template 'App Launch'`. | 20 per app per phone, first run discarded |
| 2 | Cold launch → list content | Time from process start to `SAVECOUNT list_ready` log line. Android: logcat timestamps vs `am start` begin. iOS: device syslog (`idevicesyslog` or `xcrun devicectl`) vs process launch timestamp. **Then check 3 screen recordings frame by frame** that the line matches the frame where rows appear. If it doesn't for one app, report the frame time and say so. | 20 |
| 3 | Scroll smoothness | 1,000 items. Android: `dumpsys gfxinfo <pkg> reset`, 20 scripted flings (`adb shell input swipe` with fixed coordinates/duration in a script in `bench/android/`), then `dumpsys gfxinfo <pkg> framestats` → janky %, p50/p90/p99 frame time. iOS: Instruments "Animation Hitches" during the same manual or UI-test fling pattern → hitch time ratio (ms/s). | 5 sessions |
| 4 | Memory | After metric 3: Android `dumpsys meminfo <pkg>` total PSS; iOS Xcode memory report / `footprint`. | 5 |
| 5 | App size | iOS: App Store–style thinned size via `xcodebuild -exportArchive` with app-thinning report, or at least the release `.app` size + compressed IPA. Android: release AAB → `bundletool get-size total` for one device spec; also universal APK size. | 1 |
| 6 | Text input feel (qualitative) | Video only: typing in Add, cursor/selection handles, autocorrect, keyboard dismiss. No number. | — |

Report **median and p90**, never the mean alone, never the best run.

## Output

```
bench/
  android/  run_launch.sh  run_scroll.sh  parse_gfxinfo.py
  ios/      README.md (exact Instruments steps)  parse_*.py
  raw/      <phone>_<app>_<metric>_<date>.csv
  RESULTS.md
```

`RESULTS.md`: a table per phone, environment block (devices, OS, versions, commits, date), "what could mislead" section (e.g. DN list uses UICollectionView/RecyclerView, Flutter paints its own; the marker check result; any app-code differences between the two), and "how to rerun" in under 10 commands.

## Side-by-side video (`media/side-by-side.mp4`, ≤ 60 s)

Same phone, DN left / Flutter right, same seed data:
1. Cold launch (both from the home screen, tapped as simultaneously as possible, or recorded separately and aligned on the tap frame, which you state).
2. Fling through 1,000 items.
3. Open Add, type a name with an autocorrect, open the date picker.
4. Detail → Add to Calendar (DN shows the system editor).
5. Dark mode toggle.

Record: Android `scrcpy --no-audio --record=x.mp4`; iPhone QuickTime screen recording over USB. Combine: `ffmpeg -i dn.mp4 -i fl.mp4 -filter_complex hstack=inputs=2 out.mp4` (scale to the same height first). Add small labels "DartNative" / "Flutter". No music, no speed-ups unless labelled.

## Honesty rules

- If Flutter wins a metric, it's in the table and in the summary sentence.
- No cherry-picked runs, no reruns "until it looks right". If a run is invalid (notification popped up, thermal), log why in `raw/` and rerun **that run only**.
- Don't claim anything about DartNative internals you didn't measure.
