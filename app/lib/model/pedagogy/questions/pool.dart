import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/category.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';

/// Allows to pass some parameters to the question count provider.
typedef QuestionCountParams = ({String? chapterId, QuestionCategory? category});

/// The question count provider.
final questionCountProvider = FutureProvider.autoDispose.family<int, QuestionCountParams>((ref, params) async {
  List<ChapterQuestion> questions = await ref.watch(
    questionPoolProvider(
      (
        chapterId: params.chapterId,
        category: params.category,
        count: null,
      ),
    ).future,
  );
  return questions.length;
});

/// Allows to pass some parameters to the question pool provider.
typedef QuestionPoolParams = ({String? chapterId, QuestionCategory? category, int? count});

/// Watches the questions matching a chapter, category and limit.
final questionPoolProvider = StreamProvider.autoDispose.family<List<ChapterQuestion>, QuestionPoolParams>((ref, params) {
  return ref
      .watch(questionDatabaseProvider)
      .watchQuestions(
        chapterId: params.chapterId,
        category: params.category,
        limit: params.count,
      );
});

/// Allows to query for the questions of a given category.
extension QuestionsOfCategory on List<ChapterQuestion> {
  /// Draw from the full pool, balancing mixed series while both decks last.
  List<ChapterQuestionContext> prepare({int? count, Random? random}) {
    final size = min(count ?? length, length);
    final quick = where((q) => q.category == QuestionCategory.quick).toList()..shuffle(random);
    final normal = where((q) => q.category == QuestionCategory.normal).toList()..shuffle(random);
    final extra = size.isOdd && (random ?? Random()).nextBool() ? 1 : 0;
    final quickCount = (size ~/ 2 + extra).clamp(max(0, size - normal.length), min(size, quick.length)).toInt();
    final questions = [...quick.take(quickCount), ...normal.take(size - quickCount)]..shuffle(random);
    return [for (final question in questions) ChapterQuestionContext(question)];
  }
}
