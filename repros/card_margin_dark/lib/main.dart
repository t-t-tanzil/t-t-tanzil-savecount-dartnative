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
