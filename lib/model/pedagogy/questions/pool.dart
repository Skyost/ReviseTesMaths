import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/category.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/settings.dart';

/// The question database provider.
final questionPoolProvider = AsyncNotifierProvider.autoDispose.family<QuestionPool, List<ChapterQuestion>, String?>(QuestionPool.new);

/// Allows to query for the questions of a given chapter.
class QuestionPool extends FamilyAsyncNotifier<List<ChapterQuestion>, String?> {
  @override
  FutureOr<List<ChapterQuestion>> build(String? chapterId) async {
    QuestionDatabase database = ref.watch(questionDatabaseProvider);
    List<ChapterQuestion> questions = await database.listQuestions();
    return chapterId == null
        ? questions
        : [
            for (ChapterQuestion question in questions)
              if (question.chapterId == chapterId) question,
          ];
  }
}

/// Allows to query for the questions of a given category.
extension QuestionsOfCategory on List<ChapterQuestion> {
  /// Returns the questions of a given category.
  List<ChapterQuestion> ofCategory(QuestionCategory category) => [
    for (ChapterQuestion question in this)
      if (question.category == category) question,
  ];

  /// Prepares the question before displaying them.
  List<ChapterQuestionContext> prepare({QuestionListSettings? settings}) {
    List<ChapterQuestion> questions = List.from(this);
    questions.shuffle();
    if (settings != null && questions.isNotEmpty) {
      questions = questions.sublist(0, settings.count);
    }
    return [
      for (ChapterQuestion question in questions) ChapterQuestionContext(question),
    ];
  }
}
