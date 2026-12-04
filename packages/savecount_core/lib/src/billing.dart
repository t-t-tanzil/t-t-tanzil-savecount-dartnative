import 'subscription.dart';

int _daysInMonth(int year, int month) => DateTime.utc(year, month + 1, 0).day;

/// The [n]th billing day after [anchor], keeping the anchor's day of month
/// and falling back to the month's last day (Jan 31 → Feb 28/29 → Mar 31).
Day billingDay(Day anchor, BillingCycle cycle, int n) {
  switch (cycle) {
    case BillingCycle.weekly:
      return anchor.addDays(7 * n);
    case BillingCycle.monthly:
    case BillingCycle.quarterly:
    case BillingCycle.yearly:
      final months = n *
          switch (cycle) {
            BillingCycle.monthly => 1,
            BillingCycle.quarterly => 3,
            _ => 12,
          };
      final total = anchor.year * 12 + (anchor.month - 1) + months;
      final y = total ~/ 12;
      final m = total % 12 + 1;
      final d = anchor.day.clamp(1, _daysInMonth(y, m));
      return Day(y, m, d);
  }
}

/// The day paid billing repeats from: the trial's end for a trial (the
/// first paid charge), otherwise the anchor.
Day billingAnchor(Subscription s) =>
    s.isTrial && s.trialEnd != null ? s.trialEnd! : s.anchor;

/// The next charge on or after [today], or null for a canceled
/// subscription. For a trial that is the day it ends, then every cycle after.
Day? nextCharge(Subscription s, Day today) {
  if (s.canceled) return null;
  return nextBillingOnOrAfter(billingAnchor(s), s.cycle, today);
}

Day nextBillingOnOrAfter(Day anchor, BillingCycle cycle, Day today) {
  if (!anchor.isBefore(today)) return anchor;
  // Jump close, then step: cheap for anchors years in the past.
  final approxDays = anchor.daysUntil(today);
  final periodDays = switch (cycle) {
    BillingCycle.weekly => 7,
    BillingCycle.monthly => 28,
    BillingCycle.quarterly => 89,
    BillingCycle.yearly => 365,
  };
  var n = (approxDays ~/ periodDays) - 2;
  if (n < 0) n = 0;
  var d = billingDay(anchor, cycle, n);
  while (d.isBefore(today)) {
    n++;
    d = billingDay(anchor, cycle, n);
  }
  return d;
}

/// The next [count] charges from [today].
List<Day> nextCharges(Subscription s, Day today, int count) {
  final first = nextCharge(s, today);
  if (first == null) return const [];
  final out = <Day>[first];
  var from = first.addDays(1);
  while (out.length < count) {
    final d = nextBillingOnOrAfter(billingAnchor(s), s.cycle, from);
    out.add(d);
    from = d.addDays(1);
  }
  return out;
}

/// What a subscription costs per month, in minor units, as an exact
/// fraction-free number scaled by 12 (so weekly ×52 stays exact).
/// Use [monthlyMinor] for display.
int yearlyMinor(Subscription s) => switch (s.cycle) {
      BillingCycle.weekly => s.priceMinor * 52,
      BillingCycle.monthly => s.priceMinor * 12,
      BillingCycle.quarterly => s.priceMinor * 4,
      BillingCycle.yearly => s.priceMinor,
    };

/// Monthly equivalent in minor units, rounded half to even.
int monthlyMinor(Subscription s) => roundHalfEven(yearlyMinor(s), 12);

int roundHalfEven(int numerator, int denominator) {
  final q = numerator ~/ denominator;
  final r = numerator.remainder(denominator) * 2;
  if (r.abs() < denominator) return q;
  if (r.abs() > denominator) return q + numerator.sign;
  return q.isEven ? q : q + numerator.sign;
}

/// Totals for one currency, across subscriptions that aren't canceled.
final class Totals {
  const Totals(this.currency, this.monthlyMinor, this.yearlyMinor, this.count);
  final String currency;
  final int monthlyMinor;
  final int yearlyMinor;
  final int count;
}

/// One [Totals] per currency, the largest monthly spend first. Amounts in
/// different currencies are never added together: there is no FX here.
List<Totals> totalsByCurrency(Iterable<Subscription> subs) {
  final yearly = <String, int>{};
  final count = <String, int>{};
  for (final s in subs) {
    if (s.canceled) continue;
    yearly[s.currency] = (yearly[s.currency] ?? 0) + yearlyMinor(s);
    count[s.currency] = (count[s.currency] ?? 0) + 1;
  }
  final out = [
    for (final c in yearly.keys)
      Totals(c, roundHalfEven(yearly[c]!, 12), yearly[c]!, count[c]!),
  ]..sort((a, b) => b.monthlyMinor.compareTo(a.monthlyMinor));
  return out;
}

/// One charge on a day.
final class Charge {
  const Charge(this.day, this.subscription);
  final Day day;
  final Subscription subscription;
}

/// Every charge from [from] for [days] days (inclusive of [from]), by date
/// then name.
List<Charge> upcoming(Iterable<Subscription> subs, Day from, int days) {
  final last = from.addDays(days - 1);
  final out = <Charge>[];
  for (final s in subs) {
    var d = nextCharge(s, from);
    while (d != null && !d.isAfter(last)) {
      out.add(Charge(d, s));
      d = nextBillingOnOrAfter(billingAnchor(s), s.cycle, d.addDays(1));
    }
  }
  out.sort((a, b) {
    final c = a.day.compareTo(b.day);
    return c != 0 ? c : a.subscription.name.compareTo(b.subscription.name);
  });
  return out;
}

/// Subscriptions in list order: by next charge, canceled ones last by name.
List<Subscription> sortedForList(Iterable<Subscription> subs, Day today) {
  final list = subs.toList();
  list.sort((a, b) {
    final da = nextCharge(a, today);
    final db = nextCharge(b, today);
    if (da == null && db == null) return a.name.compareTo(b.name);
    if (da == null) return 1;
    if (db == null) return -1;
    final c = da.compareTo(db);
    return c != 0 ? c : a.name.compareTo(b.name);
  });
  return list;
}

/// "today", "tomorrow", "in 3 days", "in 5 weeks".
String relativeDay(Day today, Day day) {
  final n = today.daysUntil(day);
  if (n < 0) return n == -1 ? 'yesterday' : '${-n} days ago';
  if (n == 0) return 'today';
  if (n == 1) return 'tomorrow';
  if (n < 14) return 'in $n days';
  if (n < 60) return 'in ${n ~/ 7} weeks';
  return 'in ${n ~/ 30} months';
}
