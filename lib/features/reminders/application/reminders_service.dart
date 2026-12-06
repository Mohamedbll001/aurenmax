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

  /// Saves changes that introduce no new invalid schedule.
  Future<List<ReminderProblem>> save(ReminderConfig config) =>
      _serialize(() async {
        final problems = validateReminderChanges(await load(), config);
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
    final allowed = await scheduler.notificationsAllowed();
    final reminders = <ScheduledReminder>[];
    final l10n = _messages();
    final eligible = config.enabled
        .where((reminder) => !config.quiet.blocks(reminder.time))
        .take(maxRemindersPerDay);
    for (final s in allowed ? eligible : const <ReminderSetting>[]) {
      final (title, body) = switch (s.kind) {
        ReminderKind.plan => (
          l10n.planNotificationTitle,
          l10n.planNotificationBody,
        ),
        ReminderKind.water => (l10n.reminderWater, l10n.waterNotificationBody),
        ReminderKind.sleep => (l10n.reminderSleep, l10n.sleepNotificationBody),
      };
      reminders.add((id: s.kind.id, title: title, body: body, time: s.time));
    }
    await scheduler.replace(quiet: config.quiet, reminders: reminders);
  }

  Future<void> reapplyFromStorage() =>
      _serialize(() async => _apply(await load()));

  Future<T> _serialize<T>(Future<T> Function() action) {
    final next = _queue.then((_) => action());
    _queue = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }
}
