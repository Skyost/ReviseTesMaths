import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:revise_tes_maths/model/custom_questions/database.dart';
import 'package:revise_tes_maths_questions/question.dart';

/// Watches the decks written by the student.
final StreamProvider<List<CustomDeck>> customDeckListProvider = StreamProvider.autoDispose<List<CustomDeck>>(
  (ref) => ref.watch(customQuestionDaoProvider).watchDecks(),
);

/// Watches a single deck, which becomes `null` once deleted.
final StreamProviderFamily<CustomDeck?, int> customDeckProvider = StreamProvider.autoDispose.family<CustomDeck?, int>(
  (ref, id) => ref.watch(customQuestionDaoProvider).watchDeck(id),
);

/// Watches the questions of a deck.
final StreamProviderFamily<List<CustomQuestion>, int> customQuestionListProvider = StreamProvider.autoDispose.family<List<CustomQuestion>, int>(
  (ref, deckId) => ref.watch(customQuestionDaoProvider).watchQuestions(deckId),
);

/// A named set of questions written by the student.
class CustomDeck extends Equatable {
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
  List<Object?> get props => [id, name, questionCount];
}

/// A question written by the student.
class CustomQuestion {
  /// The maximum number of choices or associations in a custom question.
  static const int kMaxRows = 8;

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
      return ChapterQuestion.fromJson(CustomDeck.chapterIdOf(deckId), json);
    } catch (_) {
      return null;
    }
  }
}
