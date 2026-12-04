import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// What the store needs from local notifications. Tests use a fake.
abstract interface class ReminderService {
  void schedule({required String id, required String title, required String body, required DateTime at, String? payload});
  void cancel(String id);
  void cancelAll();
  Future<Set<String>> pendingIds();
  Future<bool> ensurePermission();
}

/// flutter_local_notifications needs int ids; the payload keeps the string.
final class NotificationReminders implements ReminderService {
  NotificationReminders._();

  final _plugin = FlutterLocalNotificationsPlugin();

  static Future<NotificationReminders> init() async {
    tzdata.initializeTimeZones();
    final local = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(local.identifier));
    final r = NotificationReminders._();
    await r._plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    return r;
  }

  static int _intId(String id) => id.hashCode & 0x7fffffff;

  @override
  void schedule({required String id, required String title, required String body, required DateTime at, String? payload}) {
    _plugin.zonedSchedule(
      id: _intId(id),
      title: title,
      body: body,
      payload: id,
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails('renewals', 'Renewal reminders'),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  void cancel(String id) => _plugin.cancel(id: _intId(id));

  @override
  void cancelAll() => _plugin.cancelAll();

  @override
  Future<Set<String>> pendingIds() async =>
      {for (final n in await _plugin.pendingNotificationRequests()) if (n.payload != null) n.payload!};

  @override
  Future<bool> ensurePermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    }
    return false;
  }
}
