import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/features/trackers/application/trackers_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late TrackersActions actions;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    actions = TrackersActions(db, () => DateTime(2026, 11, 28, 12));
  });
  tearDown(() => db.close());

  test('addGlass and undoGlass', () async {
    await actions.addGlass();
    await actions.addGlass();
    final from = DateTime(2026, 11, 28);
    final to = DateTime(2026, 11, 29);
    expect(await db.trackersDao.waterBetween(from, to), hasLength(2));

    expect(await actions.undoGlass(), isTrue);
    expect(await db.trackersDao.waterBetween(from, to), hasLength(1));
  });

  test('water goal is clamped', () async {
    await actions.setWaterGoal(99999);
    expect(await db.settingsDao.getValue('water_goal_ml'), '5000');
  });

  test('valid sleep is saved under the wake date', () async {
    final ok = await actions.saveSleepFromTimes(
      bedHour: 23,
      bedMinute: 30,
      wakeHour: 7,
      wakeMinute: 0,
      quality: 4,
    );
    expect(ok, isTrue);
    final row = await db.trackersDao.sleepFor('2026-11-28');
    expect(row!.bedtime, DateTime(2026, 11, 27, 23, 30));
    expect(row.quality, 4);
  });

  test('invalid sleep saves nothing', () async {
    final ok = await actions.saveSleepFromTimes(
      bedHour: 7,
      bedMinute: 0,
      wakeHour: 7,
      wakeMinute: 0,
    );
    expect(ok, isFalse);
    expect(await db.trackersDao.sleepFor('2026-11-28'), isNull);
  });
}
