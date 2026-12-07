import 'package:material_ui/material_ui.dart';
import 'package:savecount_core/savecount_core.dart';

import '../data/store.dart';
import '../ui/common.dart';
import '../ui/store_scope.dart';

/// Printed once per launch when the list's first rows are on screen. The
/// benchmark reads it from the device log (bench/README.md).
bool _listReadyLogged = false;

class SubscriptionsScreen extends StatelessWidget {
  const SubscriptionsScreen({super.key});

  void _open(BuildContext context, Subscription s) {
    selectedId = s.id;
    Navigator.pushNamed(context, '/detail');
  }

  Future<void> _delete(BuildContext context, Subscription s) async {
    // Take the messenger first: the dismissed row's context is gone after the delete.
    final messenger = ScaffoldMessenger.of(context);
    await store.delete(s);
    messenger.showSnackBar(
      SnackBar(
        content: Text('${s.name} deleted'),
        action: SnackBarAction(label: 'Undo', onPressed: () => store.restore(s)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    store.watch(context);
    final today = AppStore.today;
    final subs = store.subscriptions;

    if (!store.loaded) return const Center(child: CircularProgressIndicator());
    if (subs.isEmpty) return const _EmptyState();

    if (!_listReadyLogged) {
      _listReadyLogged = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // ignore: avoid_print
        print('SAVECOUNT list_ready ${DateTime.now().millisecondsSinceEpoch}');
      });
    }

    return ListView.builder(
      itemCount: subs.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) return _TotalsHeader(totals: store.totals);
        final s = subs[i - 1];
        return Dismissible(
          key: ValueKey(s.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: const Color(0xFFD32F2F),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Text('Delete', style: TextStyle(color: Color(0xFFFFFFFF))),
          ),
          onDismissed: (_) => _delete(context, s),
          child: SubscriptionRow(sub: s, today: today, onTap: () => _open(context, s)),
        );
      },
    );
  }
}

class _TotalsHeader extends StatelessWidget {
  const _TotalsHeader({required this.totals});

  final List<Totals> totals;

  @override
  Widget build(BuildContext context) {
    final main = totals.isEmpty ? null : totals.first;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('This month', style: TextStyle(fontSize: 13)),
            const SizedBox(height: 4),
            Text(
              main == null ? '—' : formatMoney(main.monthlyMinor, main.currency),
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
            ),
            if (main != null)
              Text('${formatMoney(main.yearlyMinor, main.currency)} per year · '
                  '${main.count} active'),
            for (final t in totals.skip(1))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('+ ${formatMoney(t.monthlyMinor, t.currency)} / month in ${t.currency}'),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Nothing tracked yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add the subscriptions and free trials you pay for, and '
              'Savecount reminds you before each charge.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                selectedId = null;
                Navigator.pushNamed(context, '/edit');
              },
              child: const Text('Add your first subscription'),
            ),
            const SizedBox(height: 8),
            TextButton(onPressed: store.loadDemo, child: const Text('Load demo data')),
          ],
        ),
      ),
    );
  }
}
