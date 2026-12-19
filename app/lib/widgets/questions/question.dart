import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/association.dart';
import 'package:revise_tes_maths/widgets/questions/choice.dart';
import 'package:revise_tes_maths/widgets/questions/fields.dart';
import 'package:revise_tes_maths/widgets/questions/figure.dart';
import 'package:revise_tes_maths/widgets/questions/math_answer.dart';
import 'package:revise_tes_maths/widgets/questions/order.dart';
import 'package:revise_tes_maths/widgets/questions/string.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';
import 'package:revise_tes_maths/widgets/questions/yes_no.dart';
import 'package:revise_tes_maths_questions/expression.dart';
import 'package:revise_tes_maths_questions/question.dart';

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
  Widget build(BuildContext context) {
    final Widget question = _buildQuestion();
    if (questionContext case ChapterQuestionContext(question: ChapterQuestion(figure: final figure?))) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: kSeparatorSize,
        children: [
          QuestionFigureWidget(figure: figure),
          question,
        ],
      );
    }
    return question;
  }

  /// Builds the answer controls shared by the exercise and its correction.
  Widget _buildQuestion() => switch (questionContext) {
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
    TypedAnswerContext(isNumeric: true, :final bool decimalOnly, :final String expectedAnswer) => MathAnswerWidget(
      questionContext: questionContext as TypedAnswerContext,
      layout: decimalOnly ? .decimal : .number,
      expectedAnswer: expectedAnswer,
      instructions: decimalOnly ? 'Écris uniquement le nombre, sans unité.' : 'Écris un nombre ou une fraction, sans unité.',
      onAnswerUpdated: onAnswerUpdated as Function(String)?,
      answer: answer as Answer<String>,
      displayFeedback: displayFeedback,
    ),
    TypedAnswerContext() => TextFieldQuestionWidget(
      questionContext: questionContext as TypedAnswerContext,
      onAnswerUpdated: onAnswerUpdated as Function(String)?,
      answer: answer as Answer<String>,
      displayFeedback: displayFeedback,
    ),
    YesNoQuestionContext() => YesNoQuestionWidget(
      questionContext: questionContext as YesNoQuestionContext,
      onAnswerUpdated: onAnswerUpdated as Function(bool)?,
      answer: answer as Answer<bool?>,
      displayFeedback: displayFeedback,
    ),
    ExpressionQuestionContext(:final List<String> variables, :final Expression expected) => MathAnswerWidget(
      questionContext: questionContext as ExpressionQuestionContext,
      variables: variables,
      expectedAnswer: '\$${expected.toTex()}\$',
      hint: displayFeedback ? (questionContext as ExpressionQuestionContext).hint((answer as Answer<String>).object) : null,
      onAnswerUpdated: onAnswerUpdated as Function(String)?,
      answer: answer as Answer<String>,
      displayFeedback: displayFeedback,
    ),
    FieldsQuestionContext() => FieldsQuestionWidget(
      questionContext: questionContext as FieldsQuestionContext,
      onAnswerUpdated: onAnswerUpdated as Function(List<String>)?,
      answer: answer as Answer<List<String>>,
      displayFeedback: displayFeedback,
    ),
    OrderQuestionContext() => OrderQuestionWidget(
      questionContext: questionContext as OrderQuestionContext,
      onAnswerUpdated: onAnswerUpdated as Function(List<int>)?,
      answer: answer as Answer<List<int>>,
      displayFeedback: displayFeedback,
    ),
    _ => QuestionTextWidget.prompt(questionContext.parsedText),
  };
}

/// Tells whether the answer is right, followed by the expected one if it is not.
class AnswerDescriptionWidget extends StatelessWidget {
  /// The user answer.
  final Answer<Object?> answer;

  /// The expected answer, when the question does not already show it.
  final String? expected;

  /// The text before the [expected] answer.
  final String expectedLabel;

  /// Creates a new answer description widget.
  const AnswerDescriptionWidget({
    super.key,
    required this.answer,
    this.expected,
    this.expectedLabel = 'Réponse attendue',
  });

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        answer.isCorrect ? 'Bonne réponse !' : 'Mauvaise réponse.',
        style: context.theme.typography.body.sm.copyWith(
          fontWeight: FontWeight.bold,
          color: answer.isCorrect ? context.palette.right : context.palette.wrong,
        ),
      ),
      if (expected != null && !answer.isCorrect)
        QuestionTextWidget(
          text: '**$expectedLabel :** $expected',
          textColor: context.palette.right,
        ),
    ],
  );
}
