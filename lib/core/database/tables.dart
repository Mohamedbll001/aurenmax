import 'package:drift/drift.dart';

/// Single-row table: the user's profile. The row id is always 1.
@DataClassName('UserProfile')
class UserProfiles extends Table {
  @override
  String get tableName => 'user_profile';

  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get displayName => text().nullable()();

  /// Birth year only (not a full date) to enforce the 18+ rule.
  IntColumn get birthYear => integer().nullable()();
  TextColumn get skinType => text().nullable()();
  TextColumn get hairType => text().nullable()();
  TextColumn get goalsJson => text().withDefault(const Constant('[]'))();
  TextColumn get units => text().withDefault(const Constant('metric'))();
  BoolColumn get onboardingDone =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Simple key/value settings (theme, reminders, flags).
@DataClassName('AppSetting')
class AppSettings extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Append-only log of consent decisions (never updated or deleted).
@DataClassName('ConsentLogEntry')
class ConsentLogs extends Table {
  @override
  String get tableName => 'consent_log';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get consentType => text()();
  BoolColumn get granted => boolean()();
  TextColumn get policyVersion => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// One row per task per day. The plan of a day is created once and then
/// only `done` / `doneAt` change.
@DataClassName('DailyTask')
class DailyTasks extends Table {
  @override
  String get tableName => 'daily_tasks';

  IntColumn get id => integer().autoIncrement()();

  /// Local date as yyyy-MM-dd.
  TextColumn get date => text()();

  /// Stable key of the task template (see plan_templates.dart).
  TextColumn get taskKey => text()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  DateTimeColumn get doneAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {date, taskKey},
  ];
}

/// Ledger of XP. Total XP is the sum. UNIQUE(source_type, source_id) makes
/// every reward idempotent (a task gives XP once, ever).
@DataClassName('XpEvent')
class XpEvents extends Table {
  @override
  String get tableName => 'xp_events';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get sourceType => text()();
  TextColumn get sourceId => text()();
  IntColumn get xp => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {sourceType, sourceId},
  ];
}

/// One row per streak kind (only 'daily' for now).
@DataClassName('StreakEntry')
class Streaks extends Table {
  @override
  String get tableName => 'streaks';

  TextColumn get kind => text()();
  IntColumn get currentCount => integer().withDefault(const Constant(0))();
  IntColumn get bestCount => integer().withDefault(const Constant(0))();

  /// Local date as yyyy-MM-dd.
  TextColumn get lastActiveDate => text().nullable()();

  @override
  Set<Column> get primaryKey => {kind};
}

@DataClassName('UserAchievement')
class UserAchievements extends Table {
  @override
  String get tableName => 'user_achievements';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get achievementKey => text().unique()();
  DateTimeColumn get unlockedAt => dateTime().withDefault(currentDateAndTime)();
}

/// One row per glass/drink logged. Daily total = sum for that local day.
@DataClassName('WaterLog')
class WaterLogs extends Table {
  @override
  String get tableName => 'water_logs';

  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get loggedAt => dateTime()();
  IntColumn get amountMl => integer()();
}

/// One night per date (the date you WOKE UP, yyyy-MM-dd).
@DataClassName('SleepLog')
class SleepLogs extends Table {
  @override
  String get tableName => 'sleep_logs';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text().unique()();
  DateTimeColumn get bedtime => dateTime()();
  DateTimeColumn get wakeTime => dateTime()();

  /// 1-5, optional.
  IntColumn get quality => integer().nullable()();
}

/// Coach conversation. Stays on the device, in the encrypted database.
@DataClassName('ChatMessage')
class ChatMessages extends Table {
  @override
  String get tableName => 'chat_messages';

  IntColumn get id => integer().autoIncrement()();

  /// 'user' or 'assistant'.
  TextColumn get role => text()();
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Manual, local memories. Only enabled entries may reach model context.
class CoachMemories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get category => text()();
  TextColumn get content => text().named('text')();
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    'CHECK (length(text) BETWEEN 1 AND 200)',
    "CHECK (category IN ('goal', 'routine', 'preference'))",
  ];
}

class FaceScans extends Table {
  TextColumn get id => text()();
  DateTimeColumn get takenAt => dateTime()();
  TextColumn get geometry => text()();
  BoolColumn get ready => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Wellbeing signals stay local and only drive gentle safeguards.
///
/// The partial index makes "at most one open flag per kind" a database
/// invariant, not only a DAO convention.
@DataClassName('WellbeingFlag')
@TableIndex.sql(
  'CREATE UNIQUE INDEX wellbeing_flags_open_kind '
  'ON wellbeing_flags (kind) WHERE resolved = 0',
)
class WellbeingFlags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()();

  /// 1 (gentle) to 3 (urgent). Never shown as a score.
  IntColumn get severity => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get resolved => boolean().withDefault(const Constant(false))();

  @override
  List<String> get customConstraints => [
    "CHECK (kind IN ('scan_frequency', 'restrictive_language', 'distress'))",
    'CHECK (severity BETWEEN 1 AND 3)',
  ];
}
