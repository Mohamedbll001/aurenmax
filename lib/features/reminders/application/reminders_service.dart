import '../../../core/database/app_database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/app_localizations_en.dart';
import '../domain/reminder_models.dart';
import 'notification_scheduler.dart';

class RemindersService {
  final AppDatabase db;
  final NotificationScheduler scheduler;
  final AppLocalizations Function() _messages;
  Future<void> _queue = Future.value();

  RemindersService(
    this.db,
    this.scheduler, {
    AppLocalizations Function()? messages,
  }) : _messages = messages ?? AppLocalizationsEn.new;

  Future<ReminderConfig> load() async {
    final values = <String, String?>{};
    for (final k in reminderStorageKeys) {
      values[k] = await db.settingsDao.getValue(k);
    }
    return decodeReminderConfig((k) => values[k]);
  }

  /// Saves only valid configs. Returns the problems (empty list = saved).
  Future<List<ReminderProblem>> save(ReminderConfig config) =>
      _serialize(() async {
        final problems = validateReminders(config);
        if (problems.isNotEmpty) return problems;
        await db.transaction(() async {
          for (final e in encodeReminderConfig(config).entries) {
            await db.settingsDao.setValue(e.key, e.value);
          }
        });
        await _apply(config);
        return const [];
      });

  /// True if notifications are allowed, asking the system only when needed.
  Future<bool> ensurePermission() async {
    if (await scheduler.notificationsAllowed()) return true;
    return scheduler.requestPermission();
  }

  /// Makes the scheduled notifications match [config].
  /// Without permission nothing is scheduled (the settings stay saved).
  Future<void> _apply(ReminderConfig config) async {
    for (final kind in ReminderKind.values) {
      await scheduler.cancel(kind.id);
    }
    if (!await scheduler.notificationsAllowed()) return;
    final l10n = _messages();
    for (final s in config.enabled) {
      final (title, body) = switch (s.kind) {
        ReminderKind.plan => (
          l10n.planNotificationTitle,
          l10n.planNotificationBody,
        ),
        ReminderKind.water => (l10n.reminderWater, l10n.waterNotificationBody),
        ReminderKind.sleep => (l10n.reminderSleep, l10n.sleepNotificationBody),
      };
      await scheduler.scheduleDaily(
        id: s.kind.id,
        title: title,
        body: body,
        hour: s.time.hour,
        minute: s.time.minute,
      );
    }
  }

  Future<void> reapplyFromStorage() =>
      _serialize(() async => _apply(await load()));

  Future<T> _serialize<T>(Future<T> Function() action) {
    final next = _queue.then((_) => action());
    _queue = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }
}
