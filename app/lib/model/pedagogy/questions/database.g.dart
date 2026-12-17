// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
mixin _$QuestionDaoMixin on DatabaseAccessor<AppDatabase> {
  $GradeTableTable get gradeTable => attachedDatabase.gradeTable;
  $ChapterTableTable get chapterTable => attachedDatabase.chapterTable;
  $QuestionTableTable get questionTable => attachedDatabase.questionTable;
  QuestionDaoManager get managers => QuestionDaoManager(this);
}

class QuestionDaoManager {
  final _$QuestionDaoMixin _db;
  QuestionDaoManager(this._db);
  $$GradeTableTableTableManager get gradeTable => $$GradeTableTableTableManager(_db.attachedDatabase, _db.gradeTable);
  $$ChapterTableTableTableManager get chapterTable => $$ChapterTableTableTableManager(_db.attachedDatabase, _db.chapterTable);
  $$QuestionTableTableTableManager get questionTable => $$QuestionTableTableTableManager(_db.attachedDatabase, _db.questionTable);
}
