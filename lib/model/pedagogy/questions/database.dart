import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:revise_tes_maths/model/pedagogy/questions/category.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/utils/database.dart';

part 'database.g.dart';

/// Allows to save a [Question].
@DataClassName('_DriftQuestion')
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
  QuestionDatabase() : super(SqliteUtils.openConnection(_kDbFileName));

  @override
  int get schemaVersion => 1;

  /// Lists all questions.
  Future<List<ChapterQuestion>> listQuestions({int? limit}) async {
    List<_DriftQuestion> list = await _listDriftQuestions(limit: limit);
    List<ChapterQuestion> questions = [];
    for (_DriftQuestion driftQuestion in list) {
      ChapterQuestion? question = driftQuestion.asQuestion;
      if (question != null) {
        questions.add(question);
      }
    }
    return questions;
  }

  /// List the Drift questions.
  Future<List<_DriftQuestion>> _listDriftQuestions({int? limit}) async {
    SimpleSelectStatement<$QuestionTableTable, _DriftQuestion> query = select(questionTable) /*..orderBy([(table) => OrderingTerm(expression: table.questionText)])*/;
    if (limit != null) {
      query = query..limit(limit);
    }
    return await query.get();
  }

  /// Updates the questions.
  Future<void> _updateQuestions(List<ChapterQuestion> questions) async {
    await delete(questionTable).go();
    await batch((batch) {
      batch.insertAll(
        questionTable,
        [
          for (ChapterQuestion question in questions) question.asDriftQuestion,
        ],
      );
    });
  }

  /// Returns the last modification date of the database.
  Future<DateTime?> getLastModificationDate() async {
    Directory directory = await SqliteUtils.getDatabasesDirectory();
    String filename = SqliteUtils.getDatabaseFilename(_kDbFileName);
    File file = File(path.join(directory.path, '$filename.sqlite'));
    if (await file.exists()) {
      DateTime lastModified = await file.lastModified();
      return lastModified;
    }
    return null;
  }
}

/// The question database provider.
final questionDatabaseProvider = NotifierProvider<QuestionDatabaseNotifier, QuestionDatabase>(QuestionDatabaseNotifier.new);

/// The question database notifier.
class QuestionDatabaseNotifier extends Notifier<QuestionDatabase> {
  @override
  QuestionDatabase build() {
    QuestionDatabase storage = QuestionDatabase();
    ref.onDispose(storage.close);
    return storage;
  }

  /// Updates the questions.
  Future<void> updateStoredQuestions(List<ChapterQuestion> questions) async {
    await state._updateQuestions(questions);
    ref.invalidateSelf();
  }
}

/// Allows to use JSON maps with Drift.
class _JsonMapTypeConverter extends TypeConverter<Map<String, dynamic>, String> {
  @override
  Map<String, dynamic> fromSql(String fromDb) => jsonDecode(fromDb);

  @override
  String toSql(Map<String, dynamic> value) => jsonEncode(value);
}

/// Contains some useful methods from the generated [_DriftQuestion] class.
extension _ReviseTesMaths on _DriftQuestion {
  /// Converts this instance to a [Question].
  ChapterQuestion? get asQuestion => switch (type) {
    ChoiceQuestion.type => ChoiceQuestion(
      chapterId: chapterId,
      category: category,
      text: questionText,
      verifyScript: verifyScript,
      choices: data['choices'].cast<String>(),
      answers: Set.from(data['answers'].cast<int>()),
    ),
    AssociationQuestion.type => AssociationQuestion(
      chapterId: chapterId,
      category: category,
      text: questionText,
      verifyScript: verifyScript,
      associations: data['associations'].cast<String, String>(),
    ),
    InputQuestion.type => InputQuestion(
      chapterId: chapterId,
      category: category,
      text: questionText,
      verifyScript: verifyScript,
      answer: data['answer'],
    ),
    _ => null,
  };
}

/// Contains some useful methods to use [Question] with Drift.
extension _Drift on ChapterQuestion {
  /// Converts this instance to a Drift generated [Secret].
  _DriftQuestion get asDriftQuestion => _DriftQuestion(
    chapterId: chapterId,
    type: questionType,
    category: category,
    questionText: text,
    verifyScript: verifyScript,
    data: switch (this) {
      ChoiceQuestion() => {
        'choices': (this as ChoiceQuestion).choices,
        'answers': (this as ChoiceQuestion).answers.toList(),
      },
      AssociationQuestion() => {
        'associations': (this as AssociationQuestion).associations,
      },
      InputQuestion() => {
        'answer': (this as InputQuestion).answer,
      },
    },
  );
}
