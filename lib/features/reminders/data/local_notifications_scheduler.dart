import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../l10n/app_localizations.dart';
import '../../../l10n/app_localizations_en.dart';
import '../application/notification_scheduler.dart';
import '../domain/reminder_models.dart';

/// The permission plugin stays separate from Android's wall-clock scheduler.
class LocalNotificationsScheduler implements NotificationScheduler {
  static const _channel = MethodChannel('aurenmax/reminders');

  LocalNotificationsScheduler({
    FlutterLocalNotificationsPlugin? plugin,
    AppLocalizations Function()? messages,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _messages = messages ?? AppLocalizationsEn.new;

  final FlutterLocalNotificationsPlugin _plugin;
  final AppLocalizations Function() _messages;
  Future<bool?>? _init;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> notificationsAllowed() async {
    try {
      return await _android?.areNotificationsEnabled() ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      await (_init ??= _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/launcher_icon'),
        ),
      ));
      return await _android?.requestNotificationsPermission() ?? false;
    } on PlatformException {
      _init = null;
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> replace({
    required QuietHours quiet,
    required List<ScheduledReminder> reminders,
  }) async {
    final l10n = _messages();
    try {
      await _channel.invokeMethod<void>('replace', {
        'quietStart': quiet.start.minutesOfDay,
        'quietEnd': quiet.end.minutesOfDay,
        'channelName': l10n.reminders,
        'channelDescription': l10n.reminderChannelDescription,
        'reminders': [
          for (final reminder in reminders)
            {
              'id': reminder.id,
              'title': reminder.title,
              'body': reminder.body,
              'minuteOfDay': reminder.time.minutesOfDay,
            },
        ],
      });
    } on MissingPluginException {
      // Widget tests and unsupported platforms have no Android scheduler.
    }
  }
}
