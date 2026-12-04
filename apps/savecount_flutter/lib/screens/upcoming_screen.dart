import 'package:material_ui/material_ui.dart';
import 'package:savecount_core/savecount_core.dart';

import '../data/store.dart';
import '../ui/common.dart';
import '../ui/store_scope.dart';

const _monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String shortDate(Day d) => '${_monthNames[d.month - 1]} ${d.day}';

/// The next 30 days of charges, grouped by week.
class UpcomingScreen extends StatelessWidget {
  const UpcomingScreen({super.key});

  static String group(Day today, Day d) {
    final n = today.daysUntil(d);
    final daysLeftThisWeek = 7 - today.toLocal().weekday; // weeks start Monday
    if (n <= daysLeftThisWeek) return 'This week';
    if (n <= daysLeftThisWeek + 7) return 'Next week';
    return 'Later';
  }

  @override
  Widget build(BuildContext context) {
    store.watch(context);
    final today = AppStore.today;
    final charges = upcoming(store.subscriptions, today, 30);
    if (charges.isEmpty) {
      return const Center(child: Text('No charges in the next 30 days'));
    }

    final due = <String, int>{};
    for (final c in charges) {
      due[c.subscription.currency] = (due[c.subscription.currency] ?? 0) + c.subscription.priceMinor;
    }

    final children = <Widget>[];
    String? current;
    for (final c in charges) {
      final g = group(today, c.day);
      if (g != current) {
        current = g;
        children.add(Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
          child: Text(g, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ));
      }
      children.add(ListTile(
        leading: SizedBox(width: 56, child: Text(shortDate(c.day))),
        title: Text(c.subscription.name),
        subtitle: c.subscription.isTrial && c.subscription.trialEnd == c.day
            ? const Text('Trial ends')
            : null,
        trailing: Text(formatMoney(c.subscription.priceMinor, c.subscription.currency)),
        onTap: () {
          selectedId = c.subscription.id;
          Navigator.pushNamed(context, '/detail');
        },
      ));
    }
    children.add(Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        'Due in 30 days: ${due.entries.map((e) => formatMoney(e.value, e.key)).join(' + ')}',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ));
    return ListView(children: children);
  }
}
