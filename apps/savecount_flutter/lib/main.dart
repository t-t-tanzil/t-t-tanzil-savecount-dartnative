import 'package:material_ui/material_ui.dart';

import 'data/reminders.dart';
import 'data/sqlite_repository.dart';
import 'data/store.dart';
import 'screens/detail_screen.dart';
import 'screens/edit_screen.dart';
import 'screens/home_shell.dart';
import 'ui/common.dart';
import 'ui/store_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await SqliteRepository.open();
  store = AppStore(db, db, await NotificationReminders.init());
  runApp(const SavecountApp());
  // Data after the first frame: the header and tabs show at once.
  await store.load();
}

class SavecountApp extends StatelessWidget {
  const SavecountApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Savecount',
        theme: ThemeData(useMaterial3: true, brightness: Brightness.light),
        darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
        builder: (context, child) => StoreScope(store: store, child: child!),
        home: const HomeShell(),
        routes: {
          '/detail': (_) => const DetailScreen(),
          '/edit': (_) => const EditScreen(),
        },
      );
}
