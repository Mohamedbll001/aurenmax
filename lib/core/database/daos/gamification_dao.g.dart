// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gamification_dao.dart';

// ignore_for_file: type=lint
mixin _$GamificationDaoMixin on DatabaseAccessor<AppDatabase> {
  $XpEventsTable get xpEvents => attachedDatabase.xpEvents;
  $StreaksTable get streaks => attachedDatabase.streaks;
  $UserAchievementsTable get userAchievements =>
      attachedDatabase.userAchievements;
  GamificationDaoManager get managers => GamificationDaoManager(this);
}

class GamificationDaoManager {
  final _$GamificationDaoMixin _db;
  GamificationDaoManager(this._db);
  $$XpEventsTableTableManager get xpEvents =>
      $$XpEventsTableTableManager(_db.attachedDatabase, _db.xpEvents);
  $$StreaksTableTableManager get streaks =>
      $$StreaksTableTableManager(_db.attachedDatabase, _db.streaks);
  $$UserAchievementsTableTableManager get userAchievements =>
      $$UserAchievementsTableTableManager(
        _db.attachedDatabase,
        _db.userAchievements,
      );
}
