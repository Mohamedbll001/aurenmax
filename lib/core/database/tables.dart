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
