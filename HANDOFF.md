# What's done and what needs Taqi

## Done in the cloud (2026-12-04)

| | Status |
|---|---|
| `dn_calendar` plugin: Dart API, iOS Swift, Android Kotlin + C++, example app | Written. Dart tests pass (16). Android compiles into the example APK. **iOS not compiled yet** (needs a Mac). |
| `savecount_core` | 24 tests pass |
| Savecount DartNative app | Analyzer clean, 3 widget tests pass, Android release APK builds |
| Savecount Flutter app | Analyzer clean, 3 widget tests pass, Android release APK builds |
| Bench scripts (Android) and iOS steps | Written, **not run**: need real phones |

Nothing has run on a phone yet. Treat every behaviour claim in the plugin
README as unverified until the checklist below passes.

## Your steps

### 1. On the Mac (about 30 min)

```bash
git clone https://github.com/t-t-tanzil/t-t-tanzil-dn_calendar dn_calendar
git clone https://github.com/t-t-tanzil/t-t-tanzil-savecount-dartnative savecount
cd dn_calendar/example && dn pub get && dn run      # iOS simulator first
```

The Swift was written without a Mac, so check that it compiles first. Then the same on your iPhone (Xcode: open
`ios/Runner.xcworkspace`, Signing & Capabilities, pick your team).

### 2. Device checklist

Go through `specs/device-test-checklist.md` with the plugin example on the
iPhone and the Android phone. The Android builds in the project's `builds/`
folder install with `adb install <file>.apk`.

The two things most likely to be wrong, check them first:
- iOS 17+: does the editor open with no calendar permission?
- All-day events: correct date with the phone set to UTC+6 and to UTC-5?

### 3. Doc issue 1 (`NOTES/doc-issues.md`)

Before reporting it: in a fresh `dn create --template=plugin` project, add the
README's `textLength` example, call it with `'😀'` in a debug build on
Android. If it aborts with "not valid Modified UTF-8", it's a real bug in
their template, and a good, concrete first contact with the team.

### 4. Benchmarks and video

`specs/benchmark-method.md`, `bench/android/*.sh`, `bench/ios/README.md`.
Release builds, both phones. Note: the APKs in `builds/` are universal APKs
(every CPU type inside), so their file size is not the app-size metric; use
`bundletool get-size` on an AAB as the method says.

### 5. Publish the plugin

1. Optional: rename the repo `t-t-tanzil-dn_calendar` → `dn_calendar` on
   GitHub (Settings → rename; old links redirect), then
   `git remote set-url origin https://github.com/t-t-tanzil/dn_calendar`.
2. Get a publish token on dartpub.dev, `dn config --publish-token dnp_...`.
3. `cd dn_calendar && dn publish`. The name `dn_calendar` was free on
   2026-12-04.
4. Then switch the Savecount DartNative app from the git dependency to
   `dn_calendar: ^0.1.0`.

### 6. Regenerate your DartNative license key

It was pasted into a chat. dartpub.dev → Framework panel → regenerate, then
`dn config --license-key <new key>`.
