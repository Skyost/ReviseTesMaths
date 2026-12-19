import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths_questions/question.dart';

/// Selects the questions of a chapter and a category. Null matches any.
typedef QuestionPoolParams = ({String? chapterId, QuestionCategory? category});

/// The number of questions matching a chapter and a category.
final StreamProviderFamily<int, QuestionPoolParams> questionCountProvider = StreamProvider.autoDispose.family<int, QuestionPoolParams>(
  (ref, params) => ref.watch(questionDaoProvider).watchQuestionCount(chapterId: params.chapterId, category: params.category),
);

/// Watches the questions matching a chapter and a category.
final StreamProviderFamily<List<ChapterQuestion>, QuestionPoolParams> questionPoolProvider = StreamProvider.autoDispose.family<List<ChapterQuestion>, QuestionPoolParams>(
  (ref, params) => ref
      .watch(questionDaoProvider)
      .watchQuestions(
        chapterId: params.chapterId,
        category: params.category,
      ),
);

/// Allows to query for the questions of a given category.
extension QuestionsOfCategory on List<ChapterQuestion> {
  /// Draws up to [count] questions from the full pool, without replacement.
  /// Mixed series use equal shares while both categories have enough questions.
  List<ChapterQuestionContext<Object?>> prepare({int? count, Random? random}) {
    final int size = (count ?? length).clamp(0, length);
    final List<ChapterQuestion> quick = where((q) => q.category == QuestionCategory.quick).toList()..shuffle(random);
    final List<ChapterQuestion> normal = where((q) => q.category == QuestionCategory.normal).toList()..shuffle(random);
    final int extra = size.isOdd && (random ?? Random()).nextBool() ? 1 : 0;
    // Fill any shortage in one category with questions from the other.
    final int quickCount = (size ~/ 2 + extra).clamp(max(0, size - normal.length), min(size, quick.length)).toInt();
    final List<ChapterQuestion> questions = [...quick.take(quickCount), ...normal.take(size - quickCount)]..shuffle(random);
    return [for (final ChapterQuestion question in questions) ChapterQuestionContext(question, random: random)];
  }
}
