import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/features/reminders/application/notification_scheduler.dart';
import 'package:aurenmax/features/reminders/application/reminders_service.dart';
import 'package:aurenmax/features/reminders/domain/reminder_models.dart';
import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:aurenmax/l10n/app_localizations_en.dart';
import 'package:aurenmax/l10n/app_localizations_fr.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeScheduler implements NotificationScheduler {
  bool allowed;
  bool grantOnRequest;
  int requests = 0;
  final Map<int, ({String title, int hour, int minute})> scheduled = {};

  FakeScheduler({this.allowed = true, this.grantOnRequest = true});

  @override
  Future<bool> notificationsAllowed() async => allowed;

  @override
  Future<bool> requestPermission() async {
    requests++;
    if (grantOnRequest) allowed = true;
    return allowed;
  }

  @override
  Future<void> replace({
    required QuietHours quiet,
    required List<ScheduledReminder> reminders,
  }) async {
    scheduled.clear();
    for (final reminder in reminders) {
      scheduled[reminder.id] = (
        title: reminder.title,
        hour: reminder.time.hour,
        minute: reminder.time.minute,
      );
    }
  }
}

ReminderConfig _config(List<(ReminderKind, int, int)> on) {
  var c = ReminderConfig.defaults();
  for (final (kind, h, m) in on) {
    c = c.withSetting(
      c.settings[kind]!.copyWith(enabled: true, time: ClockTime(h, m)),
    );
  }
  return c;
}

void main() {
  late AppDatabase db;
  late FakeScheduler scheduler;
  late RemindersService service;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    scheduler = FakeScheduler();
    service = RemindersService(db, scheduler);
  });
  tearDown(() => db.close());

  test('starts with everything off', () async {
    expect((await service.load()).enabled, isEmpty);
  });

  test('a valid config is saved and scheduled', () async {
    final problems = await service.save(
      _config([(ReminderKind.plan, 9, 30), (ReminderKind.water, 15, 0)]),
    );
    expect(problems, isEmpty);
    expect(scheduler.scheduled.keys, {
      ReminderKind.plan.id,
      ReminderKind.water.id,
    });
    expect(scheduler.scheduled[ReminderKind.water.id]!.hour, 15);

    final loaded = await service.load();
    expect(loaded.settings[ReminderKind.plan]!.enabled, isTrue);
    expect(loaded.settings[ReminderKind.sleep]!.enabled, isFalse);
  });

  test('an invalid config saves and schedules nothing', () async {
    final problems = await service.save(
      _config([
        (ReminderKind.plan, 9, 30),
        (ReminderKind.water, 15, 0),
        (ReminderKind.sleep, 17, 0),
      ]),
    );
    expect(problems, [isA<TooManyReminders>()]);
    expect(scheduler.scheduled, isEmpty);
    expect((await service.load()).enabled, isEmpty);
  });

  test(
    'without permission the settings are saved but nothing is scheduled',
    () async {
      scheduler.allowed = false;
      await service.save(_config([(ReminderKind.plan, 9, 30)]));
      expect(scheduler.scheduled, isEmpty);
      expect((await service.load()).enabled, hasLength(1));
    },
  );

  test('turning one off cancels only that one', () async {
    await service.save(
      _config([(ReminderKind.plan, 9, 30), (ReminderKind.water, 15, 0)]),
    );
    await service.save(_config([(ReminderKind.water, 15, 0)]));
    expect(scheduler.scheduled.keys, {ReminderKind.water.id});
  });

  test('ensurePermission only asks when needed', () async {
    expect(await service.ensurePermission(), isTrue);
    expect(scheduler.requests, 0);

    scheduler.allowed = false;
    expect(await service.ensurePermission(), isTrue);
    expect(scheduler.requests, 1);

    scheduler.allowed = false;
    scheduler.grantOnRequest = false;
    expect(await service.ensurePermission(), isFalse);
  });

  test('reapplyFromStorage restores the schedule', () async {
    await service.save(_config([(ReminderKind.plan, 8, 0)]));
    scheduler.scheduled.clear();
    await service.reapplyFromStorage();
    expect(scheduler.scheduled[ReminderKind.plan.id]!.hour, 8);
  });

  test('upgrade and repeated reapply cancel invalid old times and preserve preferences', () async {
    await service.save(_config([(ReminderKind.sleep, 20, 59)]));
    await db.settingsDao.setValue('reminder.sleep.time', '21:00');
    await db.settingsDao.setValue('reminder.water.enabled', '1');
    await db.settingsDao.setValue('reminder.water.time', '21:00');
    await db.settingsDao.setValue('reminder.plan.enabled', '1');
    await service.reapplyFromStorage();
    await service.reapplyFromStorage();
    expect(scheduler.scheduled.keys, {ReminderKind.plan.id});
    var config = await service.load();
    expect(config.settings[ReminderKind.sleep]!.enabled, isTrue);
    expect(config.settings[ReminderKind.sleep]!.time, const ClockTime(21, 0));
    expect(config.settings[ReminderKind.water]!.enabled, isTrue);
    config = config.withSetting(
      config.settings[ReminderKind.sleep]!.copyWith(enabled: false),
    );
    expect(await service.save(config), isEmpty);
    expect(scheduler.scheduled.keys, {ReminderKind.plan.id});
    expect(
      (await service.load()).settings[ReminderKind.water]!.time,
      const ClockTime(21, 0),
    );
  });

  test(
    'locale reapply keeps IDs and times while replacing notification copy',
    () async {
      AppLocalizations messages = AppLocalizationsEn();
      service = RemindersService(db, scheduler, messages: () => messages);
      await service.save(_config([(ReminderKind.plan, 8, 15)]));
      expect(
        scheduler.scheduled[ReminderKind.plan.id]!.title,
        messages.planNotificationTitle,
      );

      messages = AppLocalizationsFr();
      await service.reapplyFromStorage();
      expect(scheduler.scheduled, {
        ReminderKind.plan.id: (
          title: messages.planNotificationTitle,
          hour: 8,
          minute: 15,
        ),
      });
    },
  );
}
