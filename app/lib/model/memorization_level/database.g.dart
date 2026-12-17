// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
mixin _$MemorizationLevelDaoMixin on DatabaseAccessor<AppDatabase> {
  $MemorizationLevelTableTable get memorizationLevelTable => attachedDatabase.memorizationLevelTable;
  MemorizationLevelDaoManager get managers => MemorizationLevelDaoManager(this);
}

class MemorizationLevelDaoManager {
  final _$MemorizationLevelDaoMixin _db;
  MemorizationLevelDaoManager(this._db);
  $$MemorizationLevelTableTableTableManager get memorizationLevelTable => $$MemorizationLevelTableTableTableManager(
    _db.attachedDatabase,
    _db.memorizationLevelTable,
  );
}
