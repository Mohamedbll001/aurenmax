// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_tasks_dao.dart';

// ignore_for_file: type=lint
mixin _$DailyTasksDaoMixin on DatabaseAccessor<AppDatabase> {
  $DailyTasksTable get dailyTasks => attachedDatabase.dailyTasks;
  DailyTasksDaoManager get managers => DailyTasksDaoManager(this);
}

class DailyTasksDaoManager {
  final _$DailyTasksDaoMixin _db;
  DailyTasksDaoManager(this._db);
  $$DailyTasksTableTableManager get dailyTasks =>
      $$DailyTasksTableTableManager(_db.attachedDatabase, _db.dailyTasks);
}
