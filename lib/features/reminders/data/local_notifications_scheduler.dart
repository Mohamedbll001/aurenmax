import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../application/notification_scheduler.dart';
import '../domain/reminder_models.dart';

/// The only file that talks to flutter_local_notifications.
/// Every call is guarded: in tests (no plugin) or on errors it does nothing
/// and returns "not allowed" instead of crashing the app.
class LocalNotificationsScheduler implements NotificationScheduler {
  LocalNotificationsScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _init;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'Gentle daily reminders from AurenMax',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: 'ic_stat_notify',
    ),
  );

  Future<void> _ensureInit() => _init ??= _initialize();

  Future<void> _initialize() async {
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      debugPrint('AurenMax: could not read the time zone ($e)');
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/launcher_icon'),
      ),
    );
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<T> _guard<T>(Future<T> Function() body, T fallback) async {
    try {
      await _ensureInit();
      return await body();
    } catch (e) {
      debugPrint('AurenMax notifications: $e');
      return fallback;
    }
  }

  @override
  Future<bool> notificationsAllowed() => _guard(
    () async => await _android?.areNotificationsEnabled() ?? false,
    false,
  );

  @override
  Future<bool> requestPermission() => _guard(
    () async => await _android?.requestNotificationsPermission() ?? false,
    false,
  );

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) => _guard(() async {
    // "Today or tomorrow" follows the phone's own clock. The timezone package
    // ships its own tz database, which can differ from the phone's one.
    final next = nextDailyInstant(DateTime.now(), ClockTime(hour, minute));
    // Android turns these wall clock fields into the real instant.
    final when = tz.TZDateTime(
      tz.local,
      next.year,
      next.month,
      next.day,
      hour,
      minute,
    );
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: when,
      notificationDetails: _details,
      // Inexact: no special "exact alarm" permission is needed.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }, null);

  @override
  Future<void> cancel(int id) => _guard(() => _plugin.cancel(id: id), null);
}
