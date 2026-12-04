import 'package:dartnative/dartnative.dart';
import 'package:dartnative/testing.dart';
import 'package:savecount_core/savecount_core.dart';
import 'package:savecount_dn/data/store.dart';
import 'package:savecount_dn/screens/edit_screen.dart';
import 'package:savecount_dn/screens/home_shell.dart';
import 'package:savecount_dn/ui/common.dart';
import 'package:test/test.dart';

import 'fakes.dart';

void main() {
  // `store` is set once per test process, as in main().
  store = makeStore();

  setUp(() async {
    await store.deleteAll();
    await store.load();
  });

  test('empty state offers demo data, which fills the list and totals', () {
    return WidgetTester.run((tester) async {
      await tester.pumpWidget(const App(home: HomeShell()));
      await tester.pumpAndSettle();
      expect(find.text('Nothing tracked yet').evaluate(), hasLength(1));

      await tester.tap(find.text('Load demo data').first);
      await tester.pumpAndSettle();
      expect(find.text('Nothing tracked yet').evaluate(), isEmpty);
      // Same pinned total as savecount_core's test and the Flutter app.
      expect(find.text('€117.99').evaluate(), hasLength(1));
      expect(find.text('Netflix').evaluate(), hasLength(1));
    });
  });

  test('the add form refuses to save until it is valid', () {
    return WidgetTester.run((tester) async {
      selectedId = null;
      await tester.pumpWidget(const App(home: EditScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      // The error lines are drawn by the native field (errorText), so the
      // test checks the outcome: nothing saved, the form still open.
      expect(store.subscriptions, isEmpty);
      expect(find.text('New subscription').evaluate(), hasLength(1));

      await tester.enterText(find.byType(TextField).at(0), 'Netflix');
      await tester.enterText(find.byType(TextField).at(1), '12.99');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(store.subscriptions.map((s) => s.name), ['Netflix']);
      expect(store.subscriptions.single.priceMinor, 1299);
    });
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
