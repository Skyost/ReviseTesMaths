import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/category.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/utils/database.dart';

part 'database.g.dart';

/// The selected grade, stored alongside its downloaded content.
@DataClassName('DriftGrade')
class GradeTable extends Table {
  /// There is only one offline grade at a time.
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// The grade metadata, in the format of the question bank.
  TextColumn get data => text().map(const JsonMapConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Allows to save a [Chapter].
@DataClassName('DriftChapter')
class ChapterTable extends Table {
  /// Maps to [Chapter.gradeId].
  TextColumn get gradeId => text()();

  /// Maps to [Chapter.id].
  TextColumn get id => text()();

  /// Maps to [Chapter.name].
  TextColumn get name => text()();

  /// Maps to [Chapter.iconCodePoint].
  IntColumn get icon => integer()();

  /// Maps to [Chapter.description].
  TextColumn get description => text().nullable()();

  /// Maps to [Chapter.questionCount].
  IntColumn get questionCount => integer()();

  /// The position of the chapter in the course.
  IntColumn get position => integer()();

  @override
  Set<Column<Object>> get primaryKey => {gradeId, id};
}

/// Allows to save a [ChapterQuestion].
@DataClassName('DriftQuestion')
class QuestionTable extends Table {
  /// Maps to [ChapterQuestion.chapterId].
  TextColumn get chapterId => text()();

  /// Maps to [ChapterQuestion.category], to filter the questions.
  TextColumn get category => textEnum<QuestionCategory>()();

  /// The question, in the format of the question bank.
  TextColumn get data => text().map(const JsonMapConverter())();
}

/// Reads and replaces the downloaded chapters and questions.
@DriftAccessor(tables: [GradeTable, ChapterTable, QuestionTable])
class QuestionDao extends DatabaseAccessor<AppDatabase> with _$QuestionDaoMixin {
  /// Creates a new question accessor instance.
  QuestionDao(super.attachedDatabase);

  /// Reads the grade saved with the last successful download.
  Future<Grade?> readGrade() => select(gradeTable).map((row) => Grade.fromJson(row.data)).getSingleOrNull();

  /// Imports the selection from preferences only if its chapters are still available.
  Future<Grade?> importGrade(Grade grade) async {
    final chapters = selectOnly(chapterTable)
      ..addColumns([chapterTable.id])
      ..where(chapterTable.gradeId.equals(grade.id))
      ..limit(1);
    if (await chapters.getSingleOrNull() == null) {
      return null;
    }
    await into(gradeTable).insert(GradeTableCompanion.insert(data: grade.toJson()), mode: InsertMode.insertOrIgnore);
    return readGrade();
  }

  /// Watches the chapters of a grade, in course order.
  Stream<List<Chapter>> watchChapters(String gradeId) =>
      (select(chapterTable)
            ..where((chapter) => chapter.gradeId.equals(gradeId))
            ..orderBy([(chapter) => OrderingTerm(expression: chapter.position)]))
          .map(
            (chapter) => Chapter(
              gradeId: chapter.gradeId,
              id: chapter.id,
              name: chapter.name,
              iconCodePoint: chapter.icon,
              description: chapter.description,
              questionCount: chapter.questionCount,
            ),
          )
          .watch();

  /// Filters the questions available for a series.
  Expression<bool> _matches(String? chapterId, QuestionCategory? category) => Expression.and([
    if (chapterId != null) questionTable.chapterId.equals(chapterId),
    if (category != null) questionTable.category.equalsValue(category),
  ]);

  /// Counts matching questions without loading their JSON or figures.
  Stream<int> watchQuestionCount({
    String? chapterId,
    QuestionCategory? category,
  }) => questionTable.count(where: (_) => _matches(chapterId, category)).watchSingle();

  /// Watches all questions.
  Stream<List<ChapterQuestion>> watchQuestions({
    String? chapterId,
    QuestionCategory? category,
  }) => _queryQuestions(_matches(chapterId, category)).watch().map((questions) => questions.nonNulls.toList());

  /// Lists all questions.
  Future<List<ChapterQuestion>> listQuestions({
    String? chapterId,
    QuestionCategory? category,
  }) async => (await _queryQuestions(_matches(chapterId, category)).get()).nonNulls.toList();

  /// Loads a group of chapters in one query.
  Future<List<ChapterQuestion>> listQuestionsInChapters(Iterable<String> chapterIds) async => (await _queryQuestions(questionTable.chapterId.isIn(chapterIds)).get()).nonNulls.toList();

  /// Queries all matching questions. A question that this version cannot read is `null`.
  Selectable<ChapterQuestion?> _queryQuestions(Expression<bool> filter) => (select(questionTable)..where((_) => filter)).map((question) => ChapterQuestion.fromJson(question.chapterId, question.data));

  /// Replaces the grade, chapters and questions in a single batch,
  /// so readers never see an empty pool during a refresh.
  /// The chapters of each grade are given in course order.
  Future<void> replaceContent({
    Grade? grade,
    List<Chapter> chapters = const [],
    required List<ChapterQuestion> questions,
  }) => batch((batch) {
    batch.deleteAll(gradeTable);
    if (grade != null) {
      batch.insert(gradeTable, GradeTableCompanion.insert(data: grade.toJson()));
    }
    batch.deleteAll(chapterTable);
    batch.deleteAll(questionTable);
    batch.insertAll(chapterTable, [
      for (final (position, chapter) in chapters.indexed)
        ChapterTableCompanion.insert(
          gradeId: chapter.gradeId,
          id: chapter.id,
          name: chapter.name,
          icon: chapter.iconCodePoint,
          description: Value(chapter.description),
          questionCount: chapter.questionCount,
          position: position,
        ),
    ]);
    batch.insertAll(questionTable, [
      for (ChapterQuestion question in questions)
        QuestionTableCompanion.insert(
          chapterId: question.chapterId,
          category: question.category,
          data: question.toJson(),
        ),
    ]);
  });
}

/// The question accessor provider.
final questionDaoProvider = Provider<QuestionDao>((ref) => ref.watch(appDatabaseProvider).questionDao);
