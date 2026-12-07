# Results (2026-12-07)

Savecount built twice from the same shared core: DartNative (DN) and Flutter. Release builds,
same demo data. Median and p90; raw files in `bench/raw/`.

**Summary:** on a real iPhone, DartNative reaches the foreground faster (105 ms vs 125 ms) and is
smaller (6.0 MB vs 7.0 MB zipped). On the Android emulator, Flutter is ahead on launch, memory and
size. The Android numbers come from an emulator, so treat them as direction only.

## iPhone 14 Pro, iOS 27.2.1 (real device)

| Metric | DartNative | Flutter |
|---|---|---|
| Launch → "Foreground - Active" (Instruments App Launch), n=10 | **104.9 ms** (p90 131.6) | 125.2 ms (p90 165.5) |
| App size, release `.app` | **14.4 MB** | 17.0 MB |
| App size, zipped (IPA-style) | **6.0 MB** | 7.0 MB |
| Scroll hitches, memory | not measured | not measured |

## Android 16 emulator (sdk_gphone64_arm64, Pixel profile, 1080×2424)

| Metric | DartNative | Flutter |
|---|---|---|
| Cold launch → first frame (`am start -W`), n=20 | 1,220 ms (p90 1,497) | **979 ms** (p90 1,353) |
| Cold launch → list on screen (`SAVECOUNT list_ready`), n=20 | 1,987 ms (p90 2,450) | **1,374 ms** (p90 1,829) |
| Memory after scrolling 1,000 items (total PSS), n=5 | 172.9 MB | **94.8 MB** |
| arm64 download size (arm64 libs + rest of APK) | 33.8 MB | **17.9 MB** |
| Scroll smoothness | not compared (see below) | |

## Environment

| | |
|---|---|
| DartNative | 1.10.1 (framework 346b2749a0f) |
| Flutter | 3.50.2 (Dart 3.14.2) |
| Xcode / macOS | 27.2 (27B52) / 27.2.1 |
| Android | emulator, Android 16, Google Play image, apps compiled with `speed-profile` |
| Commit | see `git log` for this file |

## What could mislead

- **iOS launch is "to foreground", not "to list".** Release builds don't print the `list_ready`
  marker to the device console, and DartNative loads data after its first frame. So the iPhone
  numbers measure app start, not rows on screen.
- **Only 10 iPhone runs per app** (method says 20). The first run of each was discarded.
- **Emulator ≠ phone.** The emulator's GPU is emulated, so Android timing and frame data don't
  predict a real phone. Frame stats aren't compared at all: `gfxinfo` can't see Flutter's frames
  (Flutter draws to its own surface), so the numbers wouldn't be like for like.
- **Android launch includes adb overhead** (start time is read over adb just before `am start`).
  It's the same for both apps.
- **Android size is from universal APKs**, split by ABI by hand (compressed sizes of `lib/arm64-v8a`
  plus everything outside `lib/`), not `bundletool get-size`. The DN APK also bundles `libflutter.so`
  (7.3 MB) next to `libdartnative_android.so` (17.9 MB). Both are stripped.
- The DN list is the platform's own list view (RecyclerView / UICollectionView); Flutter paints its
  own. That is the point of the comparison, but it's worth saying.

## How to rerun

```
bench/android/run_launch.sh dev.taqi.savecount_dn dn
bench/android/run_launch.sh dev.taqi.savecount_flutter flutter
bench/android/run_scroll.sh dev.taqi.savecount_dn dn        # after Settings → Load 1,000 items
bench/android/run_scroll.sh dev.taqi.savecount_flutter flutter
```

iPhone launch: `xcrun xctrace record --template 'App Launch' --device <udid> --time-limit 6s --launch -- <bundle id>`,
then read the `life-cycle-period` table: first period start → "Foreground - Active".
