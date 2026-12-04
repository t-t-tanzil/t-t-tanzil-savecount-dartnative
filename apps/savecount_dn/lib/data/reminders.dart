import 'package:dartnative_notifications/dartnative_notifications.dart';

/// What the store needs from local notifications. Tests use a fake.
abstract interface class ReminderService {
  void schedule({required String id, required String title, required String body, required DateTime at, String? payload});
  void cancel(String id);
  void cancelAll();
  Future<Set<String>> pendingIds();
  Future<bool> ensurePermission();
}

final class NotificationReminders implements ReminderService {
  const NotificationReminders();

  @override
  void schedule({required String id, required String title, required String body, required DateTime at, String? payload}) =>
      DartNativeNotifications.show(id: id, title: title, body: body, payload: payload ?? '', at: at);

  @override
  void cancel(String id) => DartNativeNotifications.cancel(id);

  @override
  void cancelAll() => DartNativeNotifications.cancelAll();

  @override
  Future<Set<String>> pendingIds() async =>
      {for (final n in await DartNativeNotifications.pending()) n.id};

  @override
  Future<bool> ensurePermission() async =>
      await DartNativeNotifications.permissionStatus() == NotificationPermission.granted ||
      await DartNativeNotifications.requestPermission();
}
