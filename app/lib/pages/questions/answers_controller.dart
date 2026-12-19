import 'package:flutter/widgets.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';

/// Allows to control the currently answered questions.
class AnswersController extends ChangeNotifier {
  /// The question count.
  final int questionCount;

  /// The answers.
  final List<Answer<Object?>> _answers = [];

  /// Creates a new answers controller instance.
  AnswersController({
    required this.questionCount,
  });

  /// The number of questions already answered.
  int get answerCount => _answers.length;

  /// Returns the answers.
  List<Answer<Object?>> get answers => List.of(_answers);

  /// Verifies and adds an answer to the list.
  void verifyAndAddAnswer(Answer<Object?> answer, QuestionContext<Object?> questionContext) {
    _answers.add(answer.copyWith(isCorrect: questionContext.verify(answer.object)));
    notifyListeners();
  }

  /// Returns whether the questions are all answered.
  bool get isFinished => _answers.length >= questionCount;

  @override
  void dispose() {
    _answers.clear();
    super.dispose();
  }
}
