import 'package:dartnative/dartnative.dart';

import '../ui/common.dart';
import 'settings_screen.dart';
import 'subscriptions_screen.dart';
import 'upcoming_screen.dart';

/// Three tabs on the platform's own tab bar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  static const _titles = ['Savecount', 'Upcoming', 'Settings'];

  void _add() {
    selectedId = null;
    Navigator.pushNamed(context, '/edit');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_tab]),
        actions: [
          if (_tab == 0)
            IconButton(
              icon: const Icon(CupertinoIcons.plus),
              tooltip: 'Add subscription',
              onPressed: _add,
            ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: const [SubscriptionsScreen(), UpcomingScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(label: 'Subscriptions', icon: Icon(CupertinoIcons.creditcard)),
          BottomNavigationBarItem(label: 'Upcoming', icon: Icon(CupertinoIcons.calendar)),
          BottomNavigationBarItem(label: 'Settings', icon: Icon(CupertinoIcons.gear)),
        ],
      ),
    );
  }
}
