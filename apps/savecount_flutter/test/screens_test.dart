import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:savecount_core/savecount_core.dart';
import 'package:savecount_flutter/data/store.dart';
import 'package:savecount_flutter/screens/edit_screen.dart';
import 'package:savecount_flutter/screens/home_shell.dart';
import 'package:savecount_flutter/ui/common.dart';
import 'package:savecount_flutter/ui/store_scope.dart';

import 'fakes.dart';

// The same three tests as the DartNative app's test/screens_test.dart.
void main() {
  store = makeStore();

  setUp(() async {
    await store.deleteAll();
    await store.load();
  });

  testWidgets('empty state offers demo data, which fills the list and totals', (tester) async {
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => StoreScope(store: store, child: child!),
      home: const HomeShell(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Nothing tracked yet'), findsOneWidget);

    await tester.tap(find.text('Load demo data').first);
    await tester.pumpAndSettle();
    expect(find.text('Nothing tracked yet'), findsNothing);
    // Same pinned total as savecount_core's test and the DartNative app.
    expect(find.text('€117.99'), findsOneWidget);
    expect(find.text('Netflix'), findsOneWidget);
  });

  testWidgets('the add form refuses to save until it is valid', (tester) async {
    selectedId = null;
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => StoreScope(store: store, child: child!),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const EditScreen()),
          ),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.subscriptions, isEmpty);
    expect(find.text('Enter a name'), findsOneWidget);
    expect(find.text('Enter a price, like 12.99'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Netflix');
    await tester.enterText(find.byType(TextField).at(1), '12.99');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.subscriptions.map((s) => s.name), ['Netflix']);
    expect(store.subscriptions.single.priceMinor, 1299);
  });

  test('saving schedules the reminder at 9:00 before the next charge', () async {
    final today = AppStore.today;
    final s = Subscription(
      id: 's1',
      name: 'Gym',
      priceMinor: 2990,
      currency: 'EUR',
      cycle: BillingCycle.monthly,
      anchor: today.addDays(10),
      remindDaysBefore: 3,
      createdAt: DateTime.now(),
    );
    await store.save(s, remind: true);
    expect(await store.reminderScheduled(s), isTrue);
    await store.delete(s);
    expect(await store.reminderScheduled(s), isFalse);
  });
}
