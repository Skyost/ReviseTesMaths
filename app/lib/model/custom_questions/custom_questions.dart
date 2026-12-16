import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/custom_questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';

/// Watches the decks written by the student.
final customDeckListProvider = StreamProvider.autoDispose<List<CustomDeck>>(
  (ref) => ref.watch(customQuestionDatabaseProvider).watchDecks(),
);

/// Watches a single deck, which becomes `null` once deleted.
final customDeckProvider = StreamProvider.autoDispose.family<CustomDeck?, int>(
  (ref, id) => ref.watch(customQuestionDatabaseProvider).watchDeck(id),
);

/// Watches the questions of a deck.
final customQuestionListProvider = StreamProvider.autoDispose.family<List<CustomQuestion>, int>(
  (ref, deckId) => ref.watch(customQuestionDatabaseProvider).watchQuestions(deckId),
);

/// A named set of questions written by the student.
class CustomDeck {
  /// The maximum length of a deck name.
  static const int kMaxNameLength = 60;

  /// The deck id.
  final int id;

  /// The deck name.
  final String name;

  /// The number of questions in the deck.
  final int questionCount;

  /// Creates a new custom deck instance.
  const CustomDeck({
    required this.id,
    required this.name,
    required this.questionCount,
  });

  /// The identifier given to the questions of this deck, so they are never
  /// mistaken for a downloaded chapter (memorization chips only track chapters).
  String get chapterId => chapterIdOf(id);

  /// Returns the chapter identifier of the questions of a deck.
  static String chapterIdOf(int deckId) => 'custom-$deckId';

  @override
  bool operator ==(Object other) {
    if (other is! CustomDeck) {
      return super == other;
    }
    return identical(this, other) || (id == other.id && name == other.name && questionCount == other.questionCount);
  }

  @override
  int get hashCode => Object.hash(id, name, questionCount);
}

/// A question written by the student.
class CustomQuestion {
  /// The question id.
  final int id;

  /// The deck id.
  final int deckId;

  /// The question, which works exactly like a downloaded one.
  final ChapterQuestion question;

  /// Creates a new custom question instance.
  const CustomQuestion({
    required this.id,
    required this.deckId,
    required this.question,
  });

  /// Reads a stored question. Returns `null` if the type is unknown.
  static ChapterQuestion? questionFromJson(int deckId, Map<String, dynamic> json) {
    try {
      return ChapterQuestion.fromJson(
        Chapter(
          gradeId: 'custom',
          id: CustomDeck.chapterIdOf(deckId),
          name: '',
          iconCodePoint: 0,
          questions: const [],
        ),
        json,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Allows to store a question written by the student.
extension CustomQuestionJson on ChapterQuestion {
  /// Converts the question to JSON, without the fields managed by the app.
  Map<String, dynamic> toCustomQuestionJson() => toJson()
    ..remove('chapterId')
    ..remove('verifyScript');
}
