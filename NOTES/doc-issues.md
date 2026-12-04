# Doc issues found while building

Each one: where, what happened, what fixed it, and how sure I am.
Confirm on a device before reporting upstream.

## 1. Plugin template teaches `NewStringUTF` for Dart strings [Likely, needs a device repro]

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
