import 'package:savecount_core/savecount_core.dart';
import 'package:savecount_flutter/data/reminders.dart';
import 'package:savecount_flutter/data/store.dart';

final class MemorySettings implements SettingsStore {
  final Map<String, String> values = {};
  @override
  Future<String?> setting(String key) async => values[key];
  @override
  Future<void> setSetting(String key, String value) async => values[key] = value;
}

final class FakeReminders implements ReminderService {
  final Map<String, DateTime> scheduled = {};
  bool permission = true;

  @override
  void schedule({required String id, required String title, required String body, required DateTime at, String? payload}) =>
      scheduled[id] = at;
  @override
  void cancel(String id) => scheduled.remove(id);
  @override
  void cancelAll() => scheduled.clear();
  @override
  Future<Set<String>> pendingIds() async => scheduled.keys.toSet();
  @override
  Future<bool> ensurePermission() async => permission;
}

AppStore makeStore() => AppStore(InMemoryRepository(), MemorySettings(), FakeReminders());
