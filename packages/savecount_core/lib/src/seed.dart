import 'subscription.dart';

/// Demo data, relative to [today] so the app always looks alive.
abstract final class SeedData {
  static List<Subscription> demo(Day today) {
    final created = DateTime.utc(2026, 1, 1);
    Subscription s(
      String id,
      String name,
      int price,
      BillingCycle cycle,
      Day anchor,
      Category cat, {
      String currency = 'EUR',
      bool trial = false,
      Day? trialEnd,
      bool canceled = false,
      String? notes,
      int remind = 1,
    }) =>
        Subscription(
          id: 'demo-$id',
          name: name,
          priceMinor: price,
          currency: currency,
          cycle: cycle,
          anchor: anchor,
          isTrial: trial,
          trialEnd: trialEnd,
          category: cat,
          remindDaysBefore: remind,
          notes: notes,
          canceled: canceled,
          createdAt: created,
        );

    return [
      s('netflix', 'Netflix', 1299, BillingCycle.monthly, today.addDays(-27), Category.streaming),
      s('spotify', 'Spotify', 1099, BillingCycle.monthly, today.addDays(-10), Category.music),
      s('icloud', 'iCloud+', 299, BillingCycle.monthly, today.addDays(-2), Category.cloud),
      s('chatgpt', 'ChatGPT Plus', 2000, BillingCycle.monthly, today.addDays(-25), Category.software,
          currency: 'USD'),
      s('adobe', 'Adobe Lightroom', 1189, BillingCycle.monthly, today.addDays(-14), Category.software),
      s('gym', 'Gym membership', 2990, BillingCycle.monthly, today.addDays(-30), Category.fitness,
          remind: 3),
      s('trial', 'Disney+ trial', 999, BillingCycle.monthly, today.addDays(-5), Category.streaming,
          trial: true, trialEnd: today.addDays(2), notes: 'Cancel before it ends', remind: 1),
      s('domain', 'Domain renewal', 1500, BillingCycle.yearly, today.addDays(-340), Category.other,
          remind: 7),
      s('youtube', 'YouTube Premium', 1299, BillingCycle.monthly, today.addDays(-18), Category.streaming),
      s('news', 'The Economist', 7500, BillingCycle.quarterly, today.addDays(-60), Category.news),
      s('notion', 'Notion', 1000, BillingCycle.monthly, today.addDays(-3), Category.software,
          currency: 'USD'),
      s('hbo', 'Max', 999, BillingCycle.monthly, today.addDays(-40), Category.streaming,
          canceled: true),
    ];
  }

  /// [n] subscriptions, the same on every run (fixed seed), for the scroll
  /// benchmark.
  static List<Subscription> stress(Day today, int n) {
    final rnd = _Lcg(42);
    const names = [
      'Netflix', 'Spotify', 'iCloud+', 'Dropbox', 'Figma', 'GitHub', 'Notion', 'Slack',
      'Zoom', 'Duolingo', 'Headspace', 'Strava', 'Audible', 'Kindle', 'Patreon', 'Medium',
    ];
    const currencies = ['EUR', 'EUR', 'EUR', 'USD', 'GBP'];
    final created = DateTime.utc(2026, 1, 1);
    return List.generate(n, (i) {
      final cycle = BillingCycle.values[rnd.next(4)];
      final trial = rnd.next(10) == 0;
      return Subscription(
        id: 'stress-$i',
        name: '${names[rnd.next(names.length)]} #${i + 1}',
        priceMinor: 199 + rnd.next(4800),
        currency: currencies[rnd.next(currencies.length)],
        cycle: cycle,
        anchor: today.addDays(-rnd.next(400)),
        isTrial: trial,
        trialEnd: trial ? today.addDays(rnd.next(14)) : null,
        category: Category.values[rnd.next(Category.values.length)],
        remindDaysBefore: Subscription.reminderChoices[rnd.next(4)],
        canceled: rnd.next(12) == 0,
        createdAt: created,
      );
    });
  }
}

/// A tiny deterministic generator: dart:math's Random isn't guaranteed to
/// give the same sequence everywhere.
final class _Lcg {
  _Lcg(this._state);
  int _state;
  int next(int max) {
    _state = (_state * 1103515245 + 12345) & 0x7fffffff;
    return _state % max;
  }
}
