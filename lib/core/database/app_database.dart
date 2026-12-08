import 'package:drift/drift.dart';

import 'daos/chat_dao.dart';
import 'daos/coach_memories_dao.dart';
import 'daos/consent_dao.dart';
import 'daos/daily_tasks_dao.dart';
import 'daos/gamification_dao.dart';
import 'daos/profile_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/trackers_dao.dart';
import 'daos/wellbeing_dao.dart';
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
    WaterLogs,
    SleepLogs,
    ChatMessages,
    CoachMemories,
    FaceScans,
    WellbeingFlags,
  ],
  daos: [
    ProfileDao,
    SettingsDao,
    ConsentDao,
    DailyTasksDao,
    GamificationDao,
    TrackersDao,
    ChatDao,
    CoachMemoriesDao,
    WellbeingDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 9;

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
      if (from < 4) {
        // M7: trackers
        await m.createTable(waterLogs);
        await m.createTable(sleepLogs);
      }
      if (from < 5) {
        await m.createTable(chatMessages); // M10: coach chat
      }
      if (from < 6) {
        await m.createTable(coachMemories); // M11: manual coach memory
      }
      if (from < 7) {
        await m.createTable(faceScans); // M15: encrypted scan index
      }
      if (from < 8) {
        await m.createTable(wellbeingFlags); // M22: local wellbeing signals
      }
      if (from < 9) {
        // Keep the highest severity for each kind and resolve any duplicates
        // created by older builds before enforcing the partial unique index.
        await transaction(() async {
          await customStatement('''
          UPDATE wellbeing_flags
          SET resolved = 1
          WHERE resolved = 0
            AND id NOT IN (
              SELECT kept.id
              FROM wellbeing_flags AS kept
              WHERE kept.resolved = 0
                AND NOT EXISTS (
                  SELECT 1
                  FROM wellbeing_flags AS better
                  WHERE better.resolved = 0
                    AND better.kind = kept.kind
                    AND (
                      better.severity > kept.severity
                      OR (better.severity = kept.severity
                          AND better.created_at < kept.created_at)
                      OR (better.severity = kept.severity
                          AND better.created_at = kept.created_at
                          AND better.id < kept.id)
                    )
                )
            )
        ''');
          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS wellbeing_flags_open_kind '
            'ON wellbeing_flags (kind) WHERE resolved = 0',
          );
        });
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
