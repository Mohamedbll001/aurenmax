// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coach_memories_dao.dart';

// ignore_for_file: type=lint
mixin _$CoachMemoriesDaoMixin on DatabaseAccessor<AppDatabase> {
  $CoachMemoriesTable get coachMemories => attachedDatabase.coachMemories;
  CoachMemoriesDaoManager get managers => CoachMemoriesDaoManager(this);
}

class CoachMemoriesDaoManager {
  final _$CoachMemoriesDaoMixin _db;
  CoachMemoriesDaoManager(this._db);
  $$CoachMemoriesTableTableManager get coachMemories =>
      $$CoachMemoriesTableTableManager(_db.attachedDatabase, _db.coachMemories);
}
