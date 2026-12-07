# Repro: Card margin lost after a live light → dark switch (Android)

DartNative 1.10.1, Android 16 emulator, debug build.

1. `dn build apk --debug` and install.
2. Open the app in light mode.
3. `adb shell cmd uimode night yes`

**Expected:** every card keeps `EdgeInsets.fromLTRB(16, 12, 16, 8)`.
**Actual:** every card in the `ListView.builder` moves to x = 0 and about 12 dp up (left and top
margins dropped, right margin doubled). It stays that way.

- The same cards in a `Column` keep their margins across the switch.
- A cold start in dark mode is correct. iOS is correct.

Screenshots: `media/bugs/repro-*.png` in this repo.
