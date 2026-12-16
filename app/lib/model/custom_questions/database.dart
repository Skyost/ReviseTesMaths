import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/custom_questions/custom_questions.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/utils/database.dart';

part 'database.g.dart';

/// Allows to save a [CustomDeck].
@DataClassName('DriftCustomDeck')
class CustomDeckTable extends Table {
  /// Maps to [CustomDeck.id].
  IntColumn get id => integer().autoIncrement()();

  /// Maps to [CustomDeck.name].
  TextColumn get name => text()();

  /// The creation date, used to keep a stable order.
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Allows to save a [CustomQuestion].
@DataClassName('DriftCustomQuestion')
class CustomQuestionTable extends Table {
  /// Maps to [CustomQuestion.id].
  IntColumn get id => integer().autoIncrement()();

  /// Maps to [CustomQuestion.deckId].
  IntColumn get deckId => integer()();

  /// The question, stored in the same JSON format as the downloaded questions.
  TextColumn get data => text().map(_JsonMapTypeConverter())();

  /// The creation date, used to keep the order chosen by the student.
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Stores the decks and questions written by the student. They never leave the device.
@DriftDatabase(tables: [CustomDeckTable, CustomQuestionTable])
class CustomQuestionDatabase extends _$CustomQuestionDatabase {
  /// The database file name.
  static const String _kDbFileName = 'custom_questions';

  /// Creates a new Drift storage instance.
  CustomQuestionDatabase({QueryExecutor? executor}) : super(executor ?? SqliteUtils.openConnection(_kDbFileName));

  @override
  int get schemaVersion => 1;

  /// Watches all decks, with their question count, in alphabetical order.
  Stream<List<CustomDeck>> watchDecks() => _queryDecks().watch();

  /// Watches a single deck.
  Stream<CustomDeck?> watchDeck(int id) => _queryDecks(id: id).watch().map((decks) => decks.firstOrNull);

  /// Queries the decks and counts their questions.
  Selectable<CustomDeck> _queryDecks({int? id}) {
    Expression<int> questionCount = customQuestionTable.id.count();
    JoinedSelectStatement query =
        select(customDeckTable).join([
            leftOuterJoin(customQuestionTable, customQuestionTable.deckId.equalsExp(customDeckTable.id)),
          ])
          ..addColumns([questionCount])
          ..groupBy([customDeckTable.id])
          ..orderBy([OrderingTerm.asc(customDeckTable.name.collate(Collate.noCase)), OrderingTerm.asc(customDeckTable.id)]);
    if (id != null) {
      query.where(customDeckTable.id.equals(id));
    }
    return query.map(
      (row) {
        DriftCustomDeck deck = row.readTable(customDeckTable);
        return CustomDeck(
          id: deck.id,
          name: deck.name,
          questionCount: row.read(questionCount) ?? 0,
        );
      },
    );
  }

  /// Creates a deck and returns its id.
  Future<int> createDeck(String name) => into(customDeckTable).insert(CustomDeckTableCompanion.insert(name: name));

  /// Renames a deck.
  Future<void> renameDeck(int id, String name) => (update(customDeckTable)..where((deck) => deck.id.equals(id))).write(CustomDeckTableCompanion(name: Value(name)));

  /// Deletes a deck and all its questions.
  Future<void> deleteDeck(int id) => transaction(() async {
    await (delete(customQuestionTable)..where((question) => question.deckId.equals(id))).go();
    await (delete(customDeckTable)..where((deck) => deck.id.equals(id))).go();
  });

  /// Watches the questions of a deck, in creation order.
  Stream<List<CustomQuestion>> watchQuestions(int deckId) => _queryQuestions(deckId).watch().map((questions) => questions.nonNulls.toList());

  /// Lists the questions of a deck, in creation order.
  Future<List<CustomQuestion>> listQuestions(int deckId) async => (await _queryQuestions(deckId).get()).nonNulls.toList();

  /// Queries the questions of a deck. Unreadable entries are skipped.
  Selectable<CustomQuestion?> _queryQuestions(int deckId) =>
      (select(customQuestionTable)
            ..where((question) => question.deckId.equals(deckId))
            ..orderBy([(question) => OrderingTerm.asc(question.createdAt), (question) => OrderingTerm.asc(question.id)]))
          .map((question) => question.asCustomQuestion);

  /// Returns a question, if it still exists.
  Future<CustomQuestion?> getQuestion(int id) async {
    DriftCustomQuestion? question = await (select(customQuestionTable)..where((question) => question.id.equals(id))).getSingleOrNull();
    return question?.asCustomQuestion;
  }

  /// Adds a question to a deck.
  Future<int> addQuestion(int deckId, ChapterQuestion question) => into(customQuestionTable).insert(
    CustomQuestionTableCompanion.insert(
      deckId: deckId,
      data: question.toCustomQuestionJson(),
    ),
  );

  /// Replaces the content of a question.
  Future<void> updateQuestion(int id, ChapterQuestion question) => (update(customQuestionTable)..where((entry) => entry.id.equals(id))).write(
    CustomQuestionTableCompanion(data: Value(question.toCustomQuestionJson())),
  );

  /// Deletes a question.
  Future<void> deleteQuestion(int id) => (delete(customQuestionTable)..where((question) => question.id.equals(id))).go();
}

/// The custom question database provider.
final customQuestionDatabaseProvider = Provider<CustomQuestionDatabase>((ref) {
  CustomQuestionDatabase storage = CustomQuestionDatabase();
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

/// Contains some useful methods from the generated [DriftCustomQuestion] class.
extension _ReviseTesMaths on DriftCustomQuestion {
  /// Converts this instance to a [CustomQuestion].
  CustomQuestion? get asCustomQuestion {
    ChapterQuestion? question = CustomQuestion.questionFromJson(deckId, data);
    return question == null
        ? null
        : CustomQuestion(
            id: id,
            deckId: deckId,
            question: question,
          );
  }
}
