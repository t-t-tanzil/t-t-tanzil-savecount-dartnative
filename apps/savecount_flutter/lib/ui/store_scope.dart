import 'package:material_ui/material_ui.dart';

import '../data/store.dart';

/// Flutter has no `.watch(context)`: this InheritedNotifier gives the same
/// rebuild-on-change the DartNative app gets from its built-in extension,
/// so the screens' code stays the same in both apps.
class StoreScope extends InheritedNotifier<AppStore> {
  const StoreScope({super.key, required AppStore store, required super.child})
      : super(notifier: store);
}

extension WatchStore on AppStore {
  /// Rebuilds the calling widget when the store changes.
  void watch(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>();
}
