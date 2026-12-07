# Doc issues found while building

Each one: where, what happened, what fixed it, and how sure I am.
Confirm on a device before reporting upstream.

## 1. Plugin template teaches `NewStringUTF` for Dart strings [Not reproduced on Android 16: do not report as a crash]

- **Tested 2026-12-07:** fresh `dn create --template=plugin` (DartNative 1.10.1), the README's
  `textLength` added exactly as written, debug build on an Android 16 emulator (Google Play image).
  `textLength('a')` = 1, `textLength('😀')` = 2 (correct), no JNI abort, no CheckJNI warning in logcat.
  Modern ART accepts standard UTF-8 here. Older Android versions are untested. At most this is a
  portability note for old API levels, not a bug report.

- **Where:** the README that `dn create --template=plugin` writes, "Add a
  function", the `textLength` example (`env->NewStringUTF(text)`).
- **Problem:** Dart's `toNativeUtf8()` gives standard UTF-8. JNI's
  `NewStringUTF` takes *modified* UTF-8, where characters outside the BMP
  (emoji) are invalid. With CheckJNI on (every debuggable build), ART aborts
  with "input is not valid Modified UTF-8"; release builds may convert or
  mangle it depending on the Android version.
- **Repro to run:** the template's `textLength` with `'😀'` in a debug build
  on an Android phone.
- **Fix used in dn_calendar:** pass the bytes as a `jbyteArray` and decode
  with `String(bytes, Charsets.UTF_8)` in Kotlin.

## 2. `compileSdkVersion 35` in the plugin guide vs SDK 36 everywhere else [Certain]

- **Where:** `docs/plugin_development.md` §10 A4 shows `compileSdkVersion 35`;
  `getting_started.md` says `dn` requires SDK 36, and the plugin template
  generates `compileSdkVersion 36`.

## 3. A `pubspec_overrides.yaml` path to a plugin fails to resolve [Certain]

- **What happened:** an app with `dn_calendar` as a git dependency plus a
  `pubspec_overrides.yaml` pointing it at a local path fails `dn pub get`
  ("dn_calendar from path depends on dartnative any which doesn't exist").
  The same path written directly in `pubspec.yaml` resolves. `dn`'s retry
  for "git- or path-sourced package" seems not to cover overrides.
- **Workaround:** a direct `path:` dependency.

## 4. The plugin guide doesn't mention the plugin template [Certain]

- `docs/plugin_development.md` §13 says to scaffold the example with
  `dn create`, but never mentions `dn create --template=plugin`, which writes
  the whole plugin (pubspec block, podspec, Gradle, CMake, JNI bridge,
  example) correctly. It would save new plugin authors the copy-paste.

## 5. Android: a `Card`'s margin is lost after a live light→dark switch [Confirmed on emulator, Android only]

- **Found 2026-12-07**, DartNative 1.10.1, Android 16 emulator (TaqLens_Pixel), debug build of `savecount_dn`.
- **Repro:** open the Subscriptions list in light mode (header is a `Card` with
  `margin: EdgeInsets.fromLTRB(16, 12, 16, 8)` as the first row of a `ListView.builder`), then
  `adb shell cmd uimode night yes`. The card redraws dark but sits at x=0 and ~12dp higher: the left
  and top margins are gone, the right margin doubles. It stays that way (not a transition frame).
- **Not affected:** a cold start in dark mode (margins correct), and iOS (simulator, live switch is
  correct).
- **Likely cause (unverified):** the margin is applied as native layout params on the item view, and
  the re-bind after the uiMode configuration change does not re-apply them.
- **Minimal repro (done):** `repros/card_margin_dark/` (one `ListView.builder` of four `Card`s with a
  margin). Reproduced: all four cards lose left and top margins after the live switch. The same cards
  in a `Column` are unchanged, so it is tied to `ListView.builder` row re-binding.
  Screenshots: `media/bugs/repro-*.png`. Ready to report.
- **Also happens without dark mode:** in Savecount, swipe-deleting a row (light mode) made the header
  card lose the same margins. So the trigger is a list re-bind, not the theme change itself.

## 6. Android: a `SnackBarAction` label is not shown [Confirmed on emulator; behaviour is documented]

- DartNative's `SnackBar` docs say it becomes a native toast, that the action label is shown in the
  toast text, and that `onPressed` is not wired yet. On Android 16 the toast shows only the content
  text: the label ("Undo") is missing, so the docs' first half doesn't match.
- Effect on apps: swipe-to-delete with Undo can't work on DartNative yet. Savecount's delete works,
  undo doesn't (the Flutter app is unaffected).
