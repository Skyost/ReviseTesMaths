import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/category.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';

/// Allows to pass some parameters to the question count provider.
typedef QuestionCountParams = ({String? chapterId, QuestionCategory? category});

/// The question count provider.
final questionCountProvider = FutureProvider.autoDispose.family<int, QuestionCountParams>((ref, params) async {
  List<ChapterQuestion>? questions = ref
      .watch(
        questionPoolProvider(
          (
            chapterId: params.chapterId,
            category: params.category,
            count: null,
          ),
        ),
      )
      .value;
  return questions?.length ?? 0;
});

/// Allows to pass some parameters to the question pool provider.
typedef QuestionPoolParams = ({String? chapterId, QuestionCategory? category, int? count});

/// The question database provider.
final questionPoolProvider = AsyncNotifierProvider.autoDispose.family<QuestionPool, List<ChapterQuestion>, QuestionPoolParams>(QuestionPool.new);

/// Allows to query for the questions of a given chapter.
class QuestionPool extends FamilyAsyncNotifier<List<ChapterQuestion>, QuestionPoolParams> {
  @override
  FutureOr<List<ChapterQuestion>> build(QuestionPoolParams params) async {
    QuestionDatabase database = ref.watch(questionDatabaseProvider);

    StreamSubscription subscription =
        database
            .watchQuestions(
              chapterId: params.chapterId,
              category: params.category,
              limit: params.count,
            )
            .listen(
              (value) => state = AsyncData(value),
            )
          ..onError(
            (error, stackTrace) => state = AsyncError(
              error,
              stackTrace,
            ),
          );
    ref.onDispose(subscription.cancel);
    return await database.listQuestions(
      chapterId: params.chapterId,
      category: params.category,
      limit: params.count,
    );
  }
}

/// Allows to query for the questions of a given category.
extension QuestionsOfCategory on List<ChapterQuestion> {
  /// Prepares the question before displaying them.
  List<ChapterQuestionContext> prepare() {
    List<ChapterQuestion> questions = List.from(this);
    questions.shuffle();
    return [
      for (ChapterQuestion question in questions) ChapterQuestionContext(question),
    ];
  }
}
