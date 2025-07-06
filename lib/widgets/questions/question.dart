import 'package:flutter/material.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/context.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/association.dart';
import 'package:revise_tes_maths/widgets/questions/choice.dart';
import 'package:revise_tes_maths/widgets/questions/string.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';

/// The question widget.
class QuestionWidget<T> extends StatelessWidget {
  /// The question context.
  final QuestionContext<T> questionContext;

  /// Triggered when the user answers the question.
  final Function(T)? onAnswerUpdated;

  /// The user answer.
  final Answer<T> answer;

  /// Whether to display the feedback.
  final bool displayFeedback;

  /// Creates a new question widget.
  const QuestionWidget({
    super.key,
    required this.questionContext,
    this.onAnswerUpdated,
    required this.answer,
    this.displayFeedback = false,
  });

  @override
  Widget build(BuildContext context) => switch (questionContext) {
    ChoiceQuestionContext() => ChoiceQuestionWidget(
      questionContext: questionContext as ChoiceQuestionContext,
      onAnswerUpdated: onAnswerUpdated as Function(Set<int>)?,
      answer: answer as Answer<Set<int>>,
      displayFeedback: displayFeedback,
    ),
    AssociationQuestionContext() => AssociationQuestionWidget(
      questionContext: questionContext as AssociationQuestionContext,
      onAnswerUpdated: onAnswerUpdated as Function(Map<int, int>)?,
      answer: answer as Answer<Map<int, int>>,
      displayFeedback: displayFeedback,
    ),
    InputQuestionContext() => InputQuestionWidget(
      questionContext: questionContext as InputQuestionContext,
      onAnswerUpdated: onAnswerUpdated as Function(String)?,
      answer: answer as Answer<String>,
      displayFeedback: displayFeedback,
    ),
    MentalCalculationQuestionContext() => MentalCalculationQuestionWidget(
      questionContext: questionContext as MentalCalculationQuestionContext,
      onAnswerUpdated: onAnswerUpdated as Function(String)?,
      answer: answer as Answer<String>,
      displayFeedback: displayFeedback,
    ),
    _ => QuestionTextWidget(
      text: questionContext.parsedText,
      textAlign: TextAlign.center,
    ),
  };
}
