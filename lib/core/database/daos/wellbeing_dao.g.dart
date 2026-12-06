// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wellbeing_dao.dart';

// ignore_for_file: type=lint
mixin _$WellbeingDaoMixin on DatabaseAccessor<AppDatabase> {
  $WellbeingFlagsTable get wellbeingFlags => attachedDatabase.wellbeingFlags;
  WellbeingDaoManager get managers => WellbeingDaoManager(this);
}

class WellbeingDaoManager {
  final _$WellbeingDaoMixin _db;
  WellbeingDaoManager(this._db);
  $$WellbeingFlagsTableTableManager get wellbeingFlags =>
      $$WellbeingFlagsTableTableManager(
        _db.attachedDatabase,
        _db.wellbeingFlags,
      );
}
