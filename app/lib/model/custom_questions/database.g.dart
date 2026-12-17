// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
mixin _$CustomQuestionDaoMixin on DatabaseAccessor<AppDatabase> {
  $CustomDeckTableTable get customDeckTable => attachedDatabase.customDeckTable;
  $CustomQuestionTableTable get customQuestionTable => attachedDatabase.customQuestionTable;
  CustomQuestionDaoManager get managers => CustomQuestionDaoManager(this);
}

class CustomQuestionDaoManager {
  final _$CustomQuestionDaoMixin _db;
  CustomQuestionDaoManager(this._db);
  $$CustomDeckTableTableTableManager get customDeckTable => $$CustomDeckTableTableTableManager(
    _db.attachedDatabase,
    _db.customDeckTable,
  );
  $$CustomQuestionTableTableTableManager get customQuestionTable => $$CustomQuestionTableTableTableManager(
    _db.attachedDatabase,
    _db.customQuestionTable,
  );
}
