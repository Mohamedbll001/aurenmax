import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../../l10n/app_localizations.dart';
import '../../../l10n/app_localizations_en.dart';
import '../application/notification_scheduler.dart';
import '../domain/reminder_models.dart';

/// The only file that talks to flutter_local_notifications.
/// Every call is guarded: in tests (no plugin) or on errors it does nothing
/// and returns "not allowed" instead of crashing the app.
class LocalNotificationsScheduler implements NotificationScheduler {
  static const _channelId = 'reminders';

  LocalNotificationsScheduler({
    FlutterLocalNotificationsPlugin? plugin,
    AppLocalizations Function()? messages,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _messages = messages ?? AppLocalizationsEn.new;

  final FlutterLocalNotificationsPlugin _plugin;
  final AppLocalizations Function() _messages;
  Future<void>? _init;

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
    final l10n = _messages();
    await _android?.createNotificationChannel(
      AndroidNotificationChannel(
        _channelId,
        l10n.reminders,
        description: l10n.reminderChannelDescription,
        importance: Importance.defaultImportance,
      ),
    );
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: when,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          l10n.reminders,
          channelDescription: l10n.reminderChannelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: 'ic_stat_notify',
        ),
      ),
      // Inexact: no special "exact alarm" permission is needed.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }, null);

  @override
  Future<void> cancel(int id) => _guard(() => _plugin.cancel(id: id), null);
}
