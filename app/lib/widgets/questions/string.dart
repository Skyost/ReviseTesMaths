import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/context.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';

/// A widget to display a string question.
class TextFieldQuestionWidget extends StatelessWidget {
  /// The question context.
  final QuestionContext<String> questionContext;

  /// Triggered when the user answers the question.
  final Function(String)? onAnswerUpdated;

  /// The user answer.
  final Answer<String> answer;

  /// The feedback to display.
  final String? feedback;

  /// Creates a new input question widget.
  const TextFieldQuestionWidget({
    super.key,
    required this.questionContext,
    this.onAnswerUpdated,
    this.answer = const Answer<String>(object: ''),
    this.feedback,
  });

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
        child: QuestionTextWidget(
          text: questionContext.parsedText,
          textAlign: TextAlign.center,
        ),
      ),
      FTextField(
        control: .managed(
          initial: TextEditingValue(text: answer.object),
          onChange: (value) => onAnswerUpdated?.call(value.text),
        ),
        hint: 'Réponse',
        enabled: !displayFeedback,
        style: displayFeedback
            ? .delta(
                contentTextStyle: .delta([
                  .all(.delta(color: answer.isCorrect ? Colors.teal : context.theme.colors.error)),
                ]),
              )
            : const .context(),
        description: displayFeedback && answer.isCorrect ? AnswerDescriptionWidget(answer: answer) : null,
        error: displayFeedback && !answer.isCorrect
            ? Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(
                      text: 'Réponse : ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: feedback,
                    ),
                    const TextSpan(
                      text: '.',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                style: TextStyle(color: context.theme.colors.error),
              )
            : null,
      ),
    ],
  );

  /// Whether to display the feedback.
  bool get displayFeedback => feedback != null;
}

/// A widget to display an input question.
class InputQuestionWidget extends StatelessWidget {
  /// The question context.
  final InputQuestionContext questionContext;

  /// Triggered when the user answers the question.
  final Function(String)? onAnswerUpdated;

  /// The user answer.
  final Answer<String> answer;

  /// Whether to display the feedback.
  final bool displayFeedback;

  /// Creates a new input question widget.
  const InputQuestionWidget({
    super.key,
    required this.questionContext,
    this.onAnswerUpdated,
    this.answer = const Answer<String>(object: ''),
    this.displayFeedback = false,
  });

  @override
  Widget build(BuildContext context) => TextFieldQuestionWidget(
    questionContext: questionContext,
    onAnswerUpdated: onAnswerUpdated,
    answer: answer,
    feedback: displayFeedback ? questionContext.parsedAnswer : null,
  );
}

/// A widget to display a mental calculation question.
class MentalCalculationQuestionWidget extends StatelessWidget {
  /// The question context.
  final MentalCalculationQuestionContext questionContext;

  /// Triggered when the user answers the question.
  final Function(String)? onAnswerUpdated;

  /// The user answer.
  final Answer<String> answer;

  /// Whether to display the feedback.
  final bool displayFeedback;

  /// Creates a new input question widget.
  const MentalCalculationQuestionWidget({
    super.key,
    required this.questionContext,
    this.onAnswerUpdated,
    this.answer = const Answer<String>(object: ''),
    this.displayFeedback = false,
  });

  @override
  Widget build(BuildContext context) => TextFieldQuestionWidget(
    questionContext: questionContext,
    onAnswerUpdated: onAnswerUpdated,
    answer: answer,
    feedback: displayFeedback ? questionContext.evaluatedAnswer?.toString() : null,
  );
}
