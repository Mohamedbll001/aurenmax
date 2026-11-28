// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trackers_dao.dart';

// ignore_for_file: type=lint
mixin _$TrackersDaoMixin on DatabaseAccessor<AppDatabase> {
  $WaterLogsTable get waterLogs => attachedDatabase.waterLogs;
  $SleepLogsTable get sleepLogs => attachedDatabase.sleepLogs;
  TrackersDaoManager get managers => TrackersDaoManager(this);
}

class TrackersDaoManager {
  final _$TrackersDaoMixin _db;
  TrackersDaoManager(this._db);
  $$WaterLogsTableTableManager get waterLogs =>
      $$WaterLogsTableTableManager(_db.attachedDatabase, _db.waterLogs);
  $$SleepLogsTableTableManager get sleepLogs =>
      $$SleepLogsTableTableManager(_db.attachedDatabase, _db.sleepLogs);
}
