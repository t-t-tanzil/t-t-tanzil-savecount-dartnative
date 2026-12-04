# Decisions

- **App ids**: `dev.taqi.savecount_dn` and `dev.taqi.savecount_flutter`, so
  both install side by side on one phone for the video and the benchmarks.
- **Same screen code.** The Flutter app's screens are the DartNative app's
  files with the import swapped, plus these differences:
  - `store.watch(context)`: built into DartNative; in Flutter a 10-line
    `InheritedNotifier` (`lib/ui/store_scope.dart`).
  - `showAlert`: DartNative's native alert; Flutter uses `showDialog` with
    an `AlertDialog` behind the same function (`lib/ui/dialogs.dart`).
  - Icons: `CupertinoIcons` in DartNative (drawn as SF Symbols on iPhone),
    Material `Icons` in Flutter.
  - Routes: `registerRoutes` in DartNative, `MaterialApp.routes` in Flutter.
  - Storage: `dartnative_sqlite` vs `sqflite`, same schema and queries.
  - Reminders: `dartnative_notifications` vs `flutter_local_notifications`
    (+ `timezone`, `flutter_timezone`); Android `inexactAllowWhileIdle` in
    Flutter, the DartNative plugin's default in DartNative.
  - Add to Calendar: `dn_calendar` vs `add_2_calendar` (same system editors;
    `add_2_calendar` only reports whether the editor opened).
- **Quarterly subscriptions** go into the calendar as a single event: neither
  plugin has an "every 3 months" rule in this version.
- **Benchmark list**: `ListView.builder` in both apps. On DartNative it is
  already backed by the platform list (see the `dart-native` skill), so no
  `FastList` variant.
- **Notification icon** (DartNative Android): a generated white card
  silhouette, as the notifications plugin's README asks.
