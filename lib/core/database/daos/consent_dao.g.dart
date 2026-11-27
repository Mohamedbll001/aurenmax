// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'consent_dao.dart';

// ignore_for_file: type=lint
mixin _$ConsentDaoMixin on DatabaseAccessor<AppDatabase> {
  $ConsentLogsTable get consentLogs => attachedDatabase.consentLogs;
  ConsentDaoManager get managers => ConsentDaoManager(this);
}

class ConsentDaoManager {
  final _$ConsentDaoMixin _db;
  ConsentDaoManager(this._db);
  $$ConsentLogsTableTableManager get consentLogs =>
      $$ConsentLogsTableTableManager(_db.attachedDatabase, _db.consentLogs);
}
