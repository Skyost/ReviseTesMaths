import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/custom_questions/custom_questions.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/utils/database.dart';
import 'package:revise_tes_maths_questions/question.dart';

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
  TextColumn get data => text().map(const JsonMapConverter())();

  /// The creation date, used to keep the order chosen by the student.
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Stores the decks and questions written by the student. They never leave the device.
@DriftAccessor(tables: [CustomDeckTable, CustomQuestionTable])
class CustomQuestionDao extends DatabaseAccessor<AppDatabase> with _$CustomQuestionDaoMixin {
  /// Creates a new custom question accessor instance.
  CustomQuestionDao(super.attachedDatabase);

  /// Watches all decks, with their question count, in alphabetical order.
  Stream<List<CustomDeck>> watchDecks() => _queryDecks().watch();

  /// Watches a single deck.
  Stream<CustomDeck?> watchDeck(int id) => _queryDecks(id: id).watch().map((decks) => decks.firstOrNull);

  /// Queries the decks and counts their questions.
  Selectable<CustomDeck> _queryDecks({int? id}) {
    final Expression<int> questionCount = customQuestionTable.id.count();
    final JoinedSelectStatement<HasResultSet, Object?> query =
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
        final DriftCustomDeck deck = row.readTable(customDeckTable);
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
    final DriftCustomQuestion? question = await (select(customQuestionTable)..where((question) => question.id.equals(id))).getSingleOrNull();
    return question?.asCustomQuestion;
  }

  /// Adds a question to a deck.
  Future<int> addQuestion(int deckId, ChapterQuestion question) => into(customQuestionTable).insert(
    CustomQuestionTableCompanion.insert(
      deckId: deckId,
      data: question.toJson(),
    ),
  );

  /// Replaces the content of a question.
  Future<void> updateQuestion(int id, ChapterQuestion question) => (update(customQuestionTable)..where((entry) => entry.id.equals(id))).write(
    CustomQuestionTableCompanion(data: Value(question.toJson())),
  );

  /// Deletes a question.
  Future<void> deleteQuestion(int id) => (delete(customQuestionTable)..where((question) => question.id.equals(id))).go();
}

/// The custom question accessor provider.
final customQuestionDaoProvider = Provider<CustomQuestionDao>((ref) => ref.watch(appDatabaseProvider).customQuestionDao);

/// Contains some useful methods from the generated [DriftCustomQuestion] class.
extension _ReviseTesMaths on DriftCustomQuestion {
  /// Converts this instance to a [CustomQuestion].
  CustomQuestion? get asCustomQuestion {
    final ChapterQuestion? question = CustomQuestion.questionFromJson(deckId, data);
    return question == null
        ? null
        : CustomQuestion(
            id: id,
            deckId: deckId,
            question: question,
          );
  }
}
