import '../../../core/database/app_database.dart';
import '../domain/reminder_models.dart';
import 'notification_scheduler.dart';

class RemindersService {
  final AppDatabase db;
  final NotificationScheduler scheduler;

  RemindersService(this.db, this.scheduler);

  Future<ReminderConfig> load() async {
    final values = <String, String?>{};
    for (final k in reminderStorageKeys) {
      values[k] = await db.settingsDao.getValue(k);
    }
    return decodeReminderConfig((k) => values[k]);
  }

  /// Saves only valid configs. Returns the problems (empty list = saved).
  Future<List<ReminderProblem>> save(ReminderConfig config) async {
    final problems = validateReminders(config);
    if (problems.isNotEmpty) return problems;
    for (final e in encodeReminderConfig(config).entries) {
      await db.settingsDao.setValue(e.key, e.value);
    }
    await apply(config);
    return const [];
  }

  /// True if notifications are allowed, asking the system only when needed.
  Future<bool> ensurePermission() async {
    if (await scheduler.notificationsAllowed()) return true;
    return scheduler.requestPermission();
  }

  /// Makes the scheduled notifications match [config].
  /// Without permission nothing is scheduled (the settings stay saved).
  Future<void> apply(ReminderConfig config) async {
    for (final kind in ReminderKind.values) {
      await scheduler.cancel(kind.id);
    }
    if (!await scheduler.notificationsAllowed()) return;
    for (final s in config.enabled) {
      await scheduler.scheduleDaily(
        id: s.kind.id,
        title: s.kind.title,
        body: s.kind.body,
        hour: s.time.hour,
        minute: s.time.minute,
      );
    }
  }

  /// Call at app start so schedules survive time zone or system changes.
  Future<void> reapplyFromStorage() async => apply(await load());
}
