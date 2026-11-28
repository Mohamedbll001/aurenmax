import 'package:drift/drift.dart';

import 'daos/consent_dao.dart';
import 'daos/daily_tasks_dao.dart';
import 'daos/gamification_dao.dart';
import 'daos/profile_dao.dart';
import 'daos/settings_dao.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    UserProfiles,
    AppSettings,
    ConsentLogs,
    DailyTasks,
    XpEvents,
    Streaks,
    UserAchievements,
  ],
  daos: [ProfileDao, SettingsDao, ConsentDao, DailyTasksDao, GamificationDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Add one step per schema version here. Never edit old steps.
      if (from < 2) {
        await m.createTable(dailyTasks); // M5: daily plan
      }
      if (from < 3) {
        // M6: gamification
        await m.createTable(xpEvents);
        await m.createTable(streaks);
        await m.createTable(userAchievements);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
