# Draft: GitHub issue for DartNative/dartnative

**Title:** Android: Card margin lost on ListView.builder rows after a re-bind (dark mode switch, item delete)

**Environment:** DartNative 1.10.1 (stable, framework 346b2749a0f), Android 16 emulator
(sdk_gphone64_arm64), debug and release builds. iOS is not affected.

**What happens**
Cards inside a `ListView.builder` lose their left and top margin after the rows are re-bound, and
stay that way. The right margin doubles (the card shifts to x = 0). Two triggers I've seen:

1. A live light → dark switch while the screen is open (`adb shell cmd uimode night yes`).
2. Deleting another item from the list (swipe to dismiss), in light mode.

A cold start (in light or dark mode) lays the cards out correctly. The same cards in a `Column`
keep their margins across the switch.

**Repro (full app)**

```dart
import 'package:dartnative/dartnative.dart';

import 'dartnative_plugin_registrant.dart';

// Repro: a Card's margin is lost after a live light -> dark switch (Android).
// 1. Run in light mode. 2. `adb shell cmd uimode night yes`.
// Expected: both cards keep a 16 dp margin. Bug: the ListView.builder card
// moves to x = 0 and up ~12 dp.
void main() {
  DartNativePluginRegistrant.registerAll();
  runApp(const App(home: ReproScreen()));
}

class ReproScreen extends StatelessWidget {
  const ReproScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Card margin repro')),
      body: ListView.builder(
        itemCount: 4,
        itemBuilder: (context, i) => Card(
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Card $i: margin 16 / 12 / 16 / 8'),
          ),
        ),
      ),
    );
  }
}
```

1. `dn create` a new app, replace `lib/main.dart` with the above, `dn run` on Android.
2. With the screen open in light mode, run `adb shell cmd uimode night yes`.

**Expected:** each card keeps `EdgeInsets.fromLTRB(16, 12, 16, 8)`.
**Actual:** every card moves to x = 0 and about 12 dp up. Screenshots attached
(before / after the switch, and the `Column` control case).

**Guess (not verified):** the margin is applied as layout params on the recycled item view and isn't
re-applied when the row is re-bound.

Happy to test a fix.

---
Attach: media/bugs/repro-listview-light.png, media/bugs/repro-listview-after-live-dark.png,
media/bugs/repro-column-light.png, media/bugs/repro-column-after-live-dark.png
