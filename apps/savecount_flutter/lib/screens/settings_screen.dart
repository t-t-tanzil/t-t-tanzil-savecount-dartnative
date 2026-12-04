import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:savecount_core/savecount_core.dart';

import '../ui/common.dart';
import '../ui/store_scope.dart';
import '../ui/dialogs.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _deleteAll(BuildContext context) async {
    final choice = await showAlert(
      context: context,
      title: 'Delete all data?',
      message: 'Every subscription and reminder on this phone is removed.',
      actions: const ['Cancel', 'Delete all'],
    );
    if (choice == 1) await store.deleteAll();
  }

  @override
  Widget build(BuildContext context) {
    store.watch(context);
    return ListView(
      children: [
        ListTile(
          title: const Text('Default currency'),
          trailing: DropdownButton<String>(
            value: store.defaultCurrency,
            items: [
              for (final c in supportedCurrencies) DropdownMenuItem(value: c, child: Text(c)),
            ],
            onChanged: (c) {
              if (c != null) store.setDefaultCurrency(c);
            },
          ),
        ),
        ListTile(
          title: const Text('Default reminder'),
          trailing: DropdownButton<int>(
            value: store.defaultRemindDays,
            items: [
              for (final d in Subscription.reminderChoices)
                DropdownMenuItem(value: d, child: Text(reminderLabel(d))),
            ],
            onChanged: (d) {
              if (d != null) store.setDefaultRemindDays(d);
            },
          ),
        ),
        const Divider(),
        ListTile(title: const Text('Load demo data'), onTap: store.loadDemo),
        ListTile(
          title: const Text('Load 1,000 items (benchmark)'),
          onTap: () => store.loadStress(1000),
        ),
        ListTile(
          title: const Text('Delete all data', style: TextStyle(color: Color(0xFFD32F2F))),
          onTap: () => _deleteAll(context),
        ),
        const Divider(),
        const ListTile(
          title: Text('About'),
          subtitle: Text('A local-only demo of Savecount, built with Flutter as the baseline for the DartNative version. '
              'No account, no sync, no tracking.'),
        ),
        ListTile(
          title: const Text('Source code'),
          subtitle: const Text('github.com/t-t-tanzil/t-t-tanzil-savecount-dartnative'),
          onTap: () => launchUrl(Uri.parse('https://github.com/t-t-tanzil/t-t-tanzil-savecount-dartnative')),
        ),
        ListTile(
          title: const Text('dn_calendar plugin'),
          subtitle: const Text('github.com/t-t-tanzil/t-t-tanzil-dn_calendar'),
          onTap: () => launchUrl(Uri.parse('https://github.com/t-t-tanzil/t-t-tanzil-dn_calendar')),
        ),
      ],
    );
  }
}
