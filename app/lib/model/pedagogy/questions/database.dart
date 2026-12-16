import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/category.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/utils/database.dart';

part 'database.g.dart';

/// Allows to save a [Question].
@DataClassName('DriftQuestion')
class QuestionTable extends Table {
  /// Maps to [Question.chapterId].
  TextColumn get chapterId => text()();

  /// Maps to [Question.type].
  TextColumn get type => text()();

  /// Maps to [Question.category].
  TextColumn get category => text().map(const EnumNameConverter<QuestionCategory>(QuestionCategory.values))();

  /// Maps to [Question.text].
  TextColumn get questionText => text()();

  /// Maps to [Question.verifyScript].
  TextColumn get verifyScript => text().nullable()();

  /// Contains additional data.
  TextColumn get data => text().map(_JsonMapTypeConverter())();
}

@DriftDatabase(tables: [QuestionTable])
class QuestionDatabase extends _$QuestionDatabase {
  /// The database file name.
  static const String _kDbFileName = 'questions';

  /// Creates a new Drift storage instance.
  QuestionDatabase({QueryExecutor? executor}) : super(executor ?? SqliteUtils.openConnection(_kDbFileName));

  @override
  int get schemaVersion => 1;

  /// Watches all questions.
  Stream<List<ChapterQuestion>> watchQuestions({
    String? chapterId,
    QuestionCategory? category,
    int? limit,
  }) => _queryQuestions(
    chapterId: chapterId,
    category: category,
    limit: limit,
  ).watch();

  /// Lists all questions.
  Future<List<ChapterQuestion>> listQuestions({
    String? chapterId,
    QuestionCategory? category,
    int? limit,
  }) => _queryQuestions(
    chapterId: chapterId,
    category: category,
    limit: limit,
  ).get();

  /// Queries all questions.
  Selectable<ChapterQuestion> _queryQuestions({
    String? chapterId,
    QuestionCategory? category,
    int? limit,
  }) {
    SimpleSelectStatement<$QuestionTableTable, DriftQuestion> query = select(questionTable);
    query = query
      ..where(
        (question) => question.type.isIn(
          [
            ChoiceQuestion.type,
            AssociationQuestion.type,
            InputQuestion.type,
            YesNoQuestion.type,
          ],
        ),
      );
    if (chapterId != null) {
      query = query..where((question) => question.chapterId.equals(chapterId));
    }
    if (category != null) {
      query = query..where((question) => question.category.equals(category.name));
    }
    if (limit != null) {
      query = query..limit(limit);
    }
    return query.map((question) => question.asQuestion);
  }

  /// Replaces the questions in a single batch so readers never see an empty pool during a refresh.
  Future<void> updateQuestions(List<ChapterQuestion> questions) async {
    await batch((batch) {
      batch.deleteAll(questionTable);
      batch.insertAll(
        questionTable,
        [
          for (ChapterQuestion question in questions) question.asDriftQuestion,
        ],
      );
    });
  }
}

/// The question database provider.
final questionDatabaseProvider = Provider<QuestionDatabase>((ref) {
  QuestionDatabase storage = QuestionDatabase();
  ref.onDispose(storage.close);
  return storage;
});

/// Allows to use JSON maps with Drift.
class _JsonMapTypeConverter extends TypeConverter<Map<String, dynamic>, String> {
  @override
  Map<String, dynamic> fromSql(String fromDb) => jsonDecode(fromDb);

  @override
  String toSql(Map<String, dynamic> value) => jsonEncode(value);
}

/// Contains some useful methods from the generated [DriftQuestion] class.
extension _ReviseTesMaths on DriftQuestion {
  /// Converts this instance to a [Question].
  ChapterQuestion get asQuestion => switch (type) {
    ChoiceQuestion.type => ChoiceQuestion(
      chapterId: chapterId,
      category: category,
      text: questionText,
      verifyScript: verifyScript,
      explanation: data['explanation'],
      figure: QuestionFigure.fromJson(data['figure']),
      choices: data['choices'].cast<String>(),
      fillBlank: data['fillBlank'] ?? false,
      answers: data['answers'] is List ? Set.from(data['answers'].cast<int>()) : null,
    ),
    AssociationQuestion.type => AssociationQuestion(
      chapterId: chapterId,
      category: category,
      text: questionText,
      verifyScript: verifyScript,
      explanation: data['explanation'],
      figure: QuestionFigure.fromJson(data['figure']),
      associations: data['associations'].cast<String, String>(),
    ),
    InputQuestion.type => InputQuestion(
      chapterId: chapterId,
      category: category,
      text: questionText,
      verifyScript: verifyScript,
      explanation: data['explanation'],
      figure: QuestionFigure.fromJson(data['figure']),
      answer: data['answer']?.toString(),
      decimalOnly: data['decimalOnly'] ?? false,
    ),
    YesNoQuestion.type => YesNoQuestion(
      chapterId: chapterId,
      category: category,
      text: questionText,
      verifyScript: verifyScript,
      explanation: data['explanation'],
      figure: QuestionFigure.fromJson(data['figure']),
      answer: data['answer']?.toString(),
    ),
    _ => throw Exception('Unknown question type: $type.'),
  };
}

/// Contains some useful methods to use [Question] with Drift.
extension _Drift on ChapterQuestion {
  /// Converts this instance to a [DriftQuestion] with the type-specific fields stored in its JSON data.
  DriftQuestion get asDriftQuestion => DriftQuestion(
    chapterId: chapterId,
    type: questionType,
    category: category,
    questionText: text,
    verifyScript: verifyScript,
    data: {
      if (explanation != null) 'explanation': explanation,
      if (figure != null) 'figure': figure!.toJson(),
      ...switch (this) {
        ChoiceQuestion(:final choices, :final answers, :final fillBlank) => {
          'choices': choices,
          'answers': answers?.toList(),
          if (fillBlank) 'fillBlank': true,
        },
        AssociationQuestion(:final associations) => {'associations': associations},
        InputQuestion(:final answer, :final decimalOnly) => {
          'answer': answer,
          if (decimalOnly) 'decimalOnly': true,
        },
        YesNoQuestion(:final answer) => {'answer': answer},
      },
    },
  );
}
