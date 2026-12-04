import 'package:material_ui/material_ui.dart' show ChangeNotifier;
import 'package:savecount_core/savecount_core.dart';

import 'reminders.dart';

/// Two settings, as key/value strings.
abstract interface class SettingsStore {
  Future<String?> setting(String key);
  Future<void> setSetting(String key, String value);
}

/// The app's state. Screens read it with `.watch(context)` and call its
/// methods; only this class touches storage and notifications.
final class AppStore extends ChangeNotifier {
  AppStore(this._repo, this._settings, this._reminders);

  final SubscriptionRepository _repo;
  final SettingsStore _settings;
  final ReminderService _reminders;

  List<Subscription> _subs = const [];
  bool loaded = false;
  String defaultCurrency = 'EUR';
  int defaultRemindDays = 1;

  static Day get today => Day.of(DateTime.now());

  List<Subscription> get subscriptions => sortedForList(_subs, today);
  Subscription? byId(String id) {
    for (final s in _subs) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<Totals> get totals => totalsByCurrency(_subs);

  Future<void> load() async {
    defaultCurrency = await _settings.setting('currency') ?? 'EUR';
    defaultRemindDays = int.tryParse(await _settings.setting('remindDays') ?? '') ?? 1;
    _subs = await _repo.all();
    loaded = true;
    notifyListeners();
  }

  Future<void> save(Subscription s, {required bool remind}) async {
    await _repo.upsert(s);
    _subs = [..._subs.where((e) => e.id != s.id), s];
    notifyListeners();
    await _syncReminder(s, remind: remind);
  }

  Future<void> delete(Subscription s) async {
    await _repo.delete(s.id);
    _subs = _subs.where((e) => e.id != s.id).toList();
    notifyListeners();
    _reminders.cancel(_reminderId(s));
  }

  /// Puts back a just-deleted subscription (the undo of a swipe).
  Future<void> restore(Subscription s) => save(s, remind: false);

  Future<void> setCanceled(Subscription s, bool canceled) =>
      save(s.copyWith(canceled: canceled), remind: false);

  Future<void> loadDemo() async {
    await _repo.upsertAll(SeedData.demo(today));
    _subs = await _repo.all();
    notifyListeners();
  }

  Future<void> loadStress(int n) async {
    await _repo.upsertAll(SeedData.stress(today, n));
    _subs = await _repo.all();
    notifyListeners();
  }

  Future<void> deleteAll() async {
    await _repo.clear();
    _subs = const [];
    notifyListeners();
    _reminders.cancelAll();
  }

  Future<void> setDefaultCurrency(String c) async {
    defaultCurrency = c;
    notifyListeners();
    await _settings.setSetting('currency', c);
  }

  Future<void> setDefaultRemindDays(int d) async {
    defaultRemindDays = d;
    notifyListeners();
    await _settings.setSetting('remindDays', '$d');
  }

  // ── Reminders ────────────────────────────────────────────────────────

  static String _reminderId(Subscription s) => 'renewal-${s.id}';

  Future<bool> reminderScheduled(Subscription s) async {
    return (await _reminders.pendingIds()).contains(_reminderId(s));
  }

  /// One local notification at 9:00, [Subscription.remindDaysBefore] days
  /// before the next charge. Returns false when permission is refused.
  Future<bool> _syncReminder(Subscription s, {required bool remind}) async {
    _reminders.cancel(_reminderId(s));
    if (!remind || s.canceled) return true;
    final next = nextCharge(s, today);
    if (next == null) return true;
    final day = next.addDays(-s.remindDaysBefore).toLocal();
    final at = DateTime(day.year, day.month, day.day, 9);
    if (!at.isAfter(DateTime.now())) return true;
    if (!await _reminders.ensurePermission()) return false;
    final what = s.isTrial && s.trialEnd == next ? 'trial ends' : 'renews';
    _reminders.schedule(
      id: _reminderId(s),
      title: '${s.name} $what ${relativeDay(Day.of(at), next)}',
      body: '${formatMoney(s.priceMinor, s.currency)} on $next',
      payload: s.id,
      at: at,
    );
    return true;
  }

  Future<bool> setReminder(Subscription s, bool on) => _syncReminder(s, remind: on);
}
