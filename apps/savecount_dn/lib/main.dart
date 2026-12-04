import 'package:dartnative/dartnative.dart';
import 'package:dartnative_notifications/dartnative_notifications.dart';

import 'dartnative_plugin_registrant.dart';
import 'data/sqlite_repository.dart';
import 'data/reminders.dart';
import 'data/store.dart';
import 'screens/detail_screen.dart';
import 'screens/edit_screen.dart';
import 'screens/home_shell.dart';
import 'ui/common.dart';

Future<void> main() async {
  DartNativePluginRegistrant.registerAll();
  registerRoutes({
    '/detail': (_) => const DetailScreen(),
    '/edit': (_) => const EditScreen(),
  });
  DartNativeNotifications.setup(onTap: (payload) {
    // A reminder opens the app; the list shows the subscription at the top.
  });
  final db = await SqliteRepository.open();
  store = AppStore(db, db, const NotificationReminders());
  runApp(const App(home: HomeShell()));
  // Data after the first frame: the header and tabs show at once.
  await store.load();
}
