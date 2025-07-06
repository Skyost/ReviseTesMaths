import 'package:flutter/material.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';

/// Allows to control the currently answered questions.
class AnswersController extends ChangeNotifier {
  /// The question count.
  final int questionCount;

  /// The answers.
  final List<Answer> _answers = [];

  /// Creates a new answers controller instance.
  AnswersController({
    required this.questionCount,
  });

  /// Returns the answers.
  List<Answer> get answers => List.of(_answers);

  /// Adds an answer to the list.
  void addAnswer(Answer answer) {
    _answers.add(answer);
    notifyListeners();
  }

  /// Verifies and adds an answer to the list.
  Future<void> verifyAndAddAnswer(Answer answer, QuestionContext questionContext) async {
    Answer correctedAnswer = answer.copyWith(
      isCorrect: await questionContext.verify(answer.object),
    );
    addAnswer(correctedAnswer);
  }

  /// Removes an answer from the list.
  void removeAnswer(Answer answer) {
    _answers.remove(answer);
    notifyListeners();
  }

  /// Clears the answers.
  void clearAnswers() {
    _answers.clear();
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
