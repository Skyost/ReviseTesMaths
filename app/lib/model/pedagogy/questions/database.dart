import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/category.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/utils/database.dart';

part 'database.g.dart';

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

@DriftDatabase(tables: [ChapterTable, QuestionTable])
class QuestionDatabase extends _$QuestionDatabase {
  /// The database file name.
  static const String _kDbFileName = 'questions';

  /// Creates a new Drift storage instance.
  QuestionDatabase({QueryExecutor? executor}) : super(executor ?? SqliteUtils.openConnection(_kDbFileName));

  @override
  int get schemaVersion => 1;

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

  /// Watches all questions.
  Stream<List<ChapterQuestion>> watchQuestions({
    String? chapterId,
    QuestionCategory? category,
  }) => _queryQuestions(
    chapterId: chapterId,
    category: category,
  ).watch().map((questions) => questions.nonNulls.toList());

  /// Lists all questions.
  Future<List<ChapterQuestion>> listQuestions({
    String? chapterId,
    QuestionCategory? category,
  }) async => (await _queryQuestions(
    chapterId: chapterId,
    category: category,
  ).get()).nonNulls.toList();

  /// Queries all questions. A question that this version cannot read is `null`.
  Selectable<ChapterQuestion?> _queryQuestions({
    String? chapterId,
    QuestionCategory? category,
  }) {
    SimpleSelectStatement<$QuestionTableTable, DriftQuestion> query = select(questionTable);
    if (chapterId != null) {
      query.where((question) => question.chapterId.equals(chapterId));
    }
    if (category != null) {
      query.where((question) => question.category.equalsValue(category));
    }
    return query.map((question) => ChapterQuestion.fromJson(question.chapterId, question.data));
  }

  /// Replaces the chapters and questions in a single batch,
  /// so readers never see an empty pool during a refresh.
  /// The chapters of each grade are given in course order.
  Future<void> replaceContent({
    List<Chapter> chapters = const [],
    required List<ChapterQuestion> questions,
  }) => batch((batch) {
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

/// The question database provider.
final questionDatabaseProvider = Provider<QuestionDatabase>((ref) {
  QuestionDatabase storage = QuestionDatabase();
  ref.onDispose(storage.close);
  return storage;
});
