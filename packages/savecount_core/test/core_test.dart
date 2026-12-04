import 'package:savecount_core/savecount_core.dart';
import 'package:test/test.dart';

Subscription sub({
  String id = 'x',
  String name = 'X',
  int price = 1000,
  String currency = 'EUR',
  BillingCycle cycle = BillingCycle.monthly,
  required Day anchor,
  bool trial = false,
  Day? trialEnd,
  bool canceled = false,
}) =>
    Subscription(
      id: id,
      name: name,
      priceMinor: price,
      currency: currency,
      cycle: cycle,
      anchor: anchor,
      isTrial: trial,
      trialEnd: trialEnd,
      canceled: canceled,
      createdAt: DateTime.utc(2026),
    );

void main() {
  group('Day', () {
    test('parse/format round trip and arithmetic across years', () {
      expect(Day.parse('2027-03-09').toString(), '2027-03-09');
      expect(const Day(2027, 12, 31).addDays(1), const Day(2028, 1, 1));
      expect(const Day(2028, 2, 28).addDays(1), const Day(2028, 2, 29));
      expect(const Day(2027, 1, 1).daysUntil(const Day(2027, 12, 31)), 364);
    });

    test('arithmetic ignores DST (UTC based)', () {
      // Europe switches clocks on 2027-03-28; a local DateTime would lose an hour.
      expect(const Day(2027, 3, 27).addDays(2), const Day(2027, 3, 29));
    });
  });

  group('billingDay', () {
    test('month-end anchor clamps and recovers', () {
      const a = Day(2027, 1, 31);
      expect(billingDay(a, BillingCycle.monthly, 1), const Day(2027, 2, 28));
      expect(billingDay(a, BillingCycle.monthly, 2), const Day(2027, 3, 31));
      expect(billingDay(a, BillingCycle.monthly, 3), const Day(2027, 4, 30));
    });

    test('leap years', () {
      expect(billingDay(const Day(2028, 1, 31), BillingCycle.monthly, 1), const Day(2028, 2, 29));
      expect(billingDay(const Day(2028, 2, 29), BillingCycle.yearly, 1), const Day(2029, 2, 28));
      expect(billingDay(const Day(2028, 2, 29), BillingCycle.yearly, 4), const Day(2032, 2, 29));
    });

    test('quarterly and weekly', () {
      expect(billingDay(const Day(2027, 11, 30), BillingCycle.quarterly, 1), const Day(2028, 2, 29));
      expect(billingDay(const Day(2027, 12, 30), BillingCycle.weekly, 1), const Day(2028, 1, 6));
    });
  });

  group('nextCharge', () {
    const today = Day(2027, 3, 15);

    test('anchor in the future is the next charge', () {
      expect(nextCharge(sub(anchor: const Day(2027, 4, 1)), today), const Day(2027, 4, 1));
    });

    test('anchor today counts as today', () {
      expect(nextCharge(sub(anchor: today), today), today);
    });

    test('monthly from the past', () {
      expect(nextCharge(sub(anchor: const Day(2025, 1, 31)), today), const Day(2027, 3, 31));
      expect(nextCharge(sub(anchor: const Day(2025, 1, 10)), today), const Day(2027, 4, 10));
    });

    test('weekly and yearly from far in the past', () {
      expect(nextCharge(sub(anchor: const Day(2020, 3, 16), cycle: BillingCycle.yearly), today),
          const Day(2027, 3, 16));
      final w = nextCharge(sub(anchor: const Day(2019, 1, 1), cycle: BillingCycle.weekly), today)!;
      expect(const Day(2019, 1, 1).daysUntil(w) % 7, 0);
      expect(w.isBefore(today), isFalse);
      expect(today.daysUntil(w), lessThan(7));
    });

    test('trial charges on its end day, then every cycle', () {
      final s = sub(anchor: const Day(2027, 3, 1), trial: true, trialEnd: const Day(2027, 3, 17));
      expect(nextCharge(s, today), const Day(2027, 3, 17));
      expect(nextCharge(s, const Day(2027, 3, 18)), const Day(2027, 4, 17));
    });

    test('canceled has none', () {
      expect(nextCharge(sub(anchor: today, canceled: true), today), isNull);
    });

    test('nextCharges lists consecutive charges', () {
      expect(nextCharges(sub(anchor: const Day(2027, 1, 31)), today, 3),
          const [Day(2027, 3, 31), Day(2027, 4, 30), Day(2027, 5, 31)]);
    });
  });

  group('money', () {
    test('monthly equivalent', () {
      expect(monthlyMinor(sub(anchor: const Day(2027, 1, 1), price: 1200, cycle: BillingCycle.yearly)), 100);
      expect(monthlyMinor(sub(anchor: const Day(2027, 1, 1), price: 300, cycle: BillingCycle.quarterly)), 100);
      // 999 × 52 / 12 = 4329.0
      expect(monthlyMinor(sub(anchor: const Day(2027, 1, 1), price: 999, cycle: BillingCycle.weekly)), 4329);
    });

    test('round half even', () {
      expect(roundHalfEven(30, 12), 2); // 2.5 → 2
      expect(roundHalfEven(42, 12), 4); // 3.5 → 4
      expect(roundHalfEven(31, 12), 3); // 2.58 → 3
      expect(roundHalfEven(-30, 12), -2);
    });

    test('totals per currency, canceled excluded, never mixed', () {
      final t = totalsByCurrency([
        sub(id: 'a', anchor: const Day(2027, 1, 1), price: 1000),
        sub(id: 'b', anchor: const Day(2027, 1, 1), price: 1200, cycle: BillingCycle.yearly),
        sub(id: 'c', anchor: const Day(2027, 1, 1), price: 500, currency: 'USD'),
        sub(id: 'd', anchor: const Day(2027, 1, 1), price: 9999, canceled: true),
      ]);
      expect(t.map((e) => e.currency), ['EUR', 'USD']);
      expect(t.first.monthlyMinor, 1100);
      expect(t.first.yearlyMinor, 13200);
      expect(t.first.count, 2);
      expect(t.last.monthlyMinor, 500);
    });

    test('format', () {
      expect(formatMoney(1299, 'EUR'), '€12.99');
      expect(formatMoney(123456789, 'USD'), r'$1,234,567.89');
      expect(formatMoney(1500, 'JPY'), '¥1,500');
      expect(formatMoney(5, 'GBP'), '£0.05');
      expect(formatMoney(-1299, 'EUR'), '-€12.99');
      expect(formatMoney(1299, 'CHF'), '12.99 CHF');
    });

    test('amount text round-trips through parse', () {
      expect(amountText(1299, 'EUR'), '12.99');
      expect(amountText(5, 'EUR'), '0.05');
      expect(amountText(1500, 'JPY'), '1500');
      expect(parseMoney(amountText(123456, 'USD'), 'USD'), 123456);
    });

    test('parse', () {
      expect(parseMoney('12.99', 'EUR'), 1299);
      expect(parseMoney('12,9', 'EUR'), 1290);
      expect(parseMoney(' 7 ', 'EUR'), 700);
      expect(parseMoney('1500', 'JPY'), 1500);
      expect(parseMoney('12.5', 'JPY'), isNull);
      expect(parseMoney('12.999', 'EUR'), isNull);
      expect(parseMoney('-1', 'EUR'), isNull);
      expect(parseMoney('abc', 'EUR'), isNull);
      expect(parseMoney('', 'EUR'), isNull);
    });
  });

  group('upcoming and sorting', () {
    const today = Day(2027, 3, 15);

    test('upcoming lists every charge in range, in order', () {
      final subs = [
        sub(id: 'w', name: 'Weekly', anchor: const Day(2027, 3, 16), cycle: BillingCycle.weekly),
        sub(id: 'm', name: 'Monthly', anchor: const Day(2027, 2, 20)),
        sub(id: 'c', name: 'Gone', anchor: today, canceled: true),
      ];
      final u = upcoming(subs, today, 30);
      expect(u.map((c) => '${c.day} ${c.subscription.name}'), [
        '2027-03-16 Weekly',
        '2027-03-20 Monthly',
        '2027-03-23 Weekly',
        '2027-03-30 Weekly',
        '2027-04-06 Weekly',
        '2027-04-13 Weekly',
      ]);
    });

    test('list order: soonest first, canceled last', () {
      final list = sortedForList([
        sub(id: '1', name: 'Later', anchor: const Day(2027, 3, 30)),
        sub(id: '2', name: 'Gone', anchor: today, canceled: true),
        sub(id: '3', name: 'Soon', anchor: const Day(2027, 3, 16)),
      ], today);
      expect(list.map((s) => s.name), ['Soon', 'Later', 'Gone']);
    });

    test('relative day labels', () {
      expect(relativeDay(today, today), 'today');
      expect(relativeDay(today, const Day(2027, 3, 16)), 'tomorrow');
      expect(relativeDay(today, const Day(2027, 3, 20)), 'in 5 days');
      expect(relativeDay(today, const Day(2027, 4, 15)), 'in 4 weeks');
    });
  });

  group('rows and seed', () {
    test('row round trip', () {
      final s = sub(anchor: const Day(2027, 1, 31), trial: true, trialEnd: const Day(2027, 2, 7));
      final back = Subscription.fromRow(s.toRow());
      expect(back.toRow(), s.toRow());
    });

    test('demo seed: 12 items, ids unique, totals stable', () {
      const today = Day(2027, 3, 15);
      final demo = SeedData.demo(today);
      expect(demo, hasLength(12));
      expect(demo.map((s) => s.id).toSet(), hasLength(12));
      final t = totalsByCurrency(demo);
      // Pinned so both apps can be checked against the same numbers.
      expect(t.map((e) => '${e.currency} ${formatMoney(e.monthlyMinor, e.currency)}'),
          ['EUR €117.99', r'USD $30.00']);
    });

    test('stress seed is deterministic', () {
      const today = Day(2027, 3, 15);
      final a = SeedData.stress(today, 1000);
      final b = SeedData.stress(today, 1000);
      expect(a, hasLength(1000));
      expect([for (final s in a) s.toRow()], [for (final s in b) s.toRow()]);
    });
  });
}
