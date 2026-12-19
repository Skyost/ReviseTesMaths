import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/math_keyboard.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';

/// A widget to display a question answered with a number or an expression typed on the math keyboard.
class MathAnswerWidget extends StatefulWidget {
  /// The question context.
  final QuestionContext<String> questionContext;

  /// The keys of the keyboard.
  final MathKeyboardLayout layout;

  /// The letters shown on the keyboard.
  final List<String> variables;

  /// The expected answer, shown in the correction.
  final String expectedAnswer;

  /// What to type, shown under the field.
  final String? instructions;

  /// Explains why an answer equal to the expected one is wrong.
  final String? hint;

  /// Triggered when the user answers the question.
  final Function(String)? onAnswerUpdated;

  /// The user answer.
  final Answer<String> answer;

  /// Whether to display the feedback.
  final bool displayFeedback;

  /// Creates a new math answer widget.
  const MathAnswerWidget({
    super.key,
    required this.questionContext,
    this.layout = MathKeyboardLayout.expression,
    this.variables = const [],
    required this.expectedAnswer,
    this.instructions,
    this.hint,
    this.onAnswerUpdated,
    this.answer = const Answer<String>(object: ''),
    this.displayFeedback = false,
  });

  @override
  State<MathAnswerWidget> createState() => _MathAnswerWidgetState();
}

/// The state of the math answer widget.
class _MathAnswerWidgetState extends State<MathAnswerWidget> {
  /// The field controller.
  late final MathFieldController controller = MathFieldController(widget.answer.object)..addListener(() => widget.onAnswerUpdated?.call(controller.text));

  @override
  Widget build(BuildContext context) {
    final bool correct = widget.answer.isCorrect;
    final Color? feedbackColor = widget.displayFeedback ? (correct ? context.palette.right : context.palette.wrong) : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
          child: QuestionTextWidget.prompt(widget.questionContext.parsedText),
        ),
        MathField(
          controller: controller,
          focused: !widget.displayFeedback,
          color: feedbackColor,
        ),
        const SizedBox(height: kSeparatorSize),
        if (widget.displayFeedback) ...[
          AnswerDescriptionWidget(answer: widget.answer),
          if (!correct)
            QuestionTextWidget(
              text: '**Réponse :** ${widget.expectedAnswer}.',
              textColor: context.palette.wrong,
            ),
          if (widget.hint != null)
            Text(
              widget.hint!,
              style: context.theme.typography.body.sm.copyWith(color: context.theme.colors.mutedForeground),
            ),
        ] else ...[
          if (widget.instructions != null)
            Padding(
              padding: const EdgeInsets.only(bottom: kSeparatorSize),
              child: Text(
                widget.instructions!,
                textAlign: TextAlign.center,
                style: context.theme.typography.body.sm.copyWith(color: context.theme.colors.mutedForeground),
              ),
            ),
          MathKeyboard(
            controller: controller,
            layout: widget.layout,
            variables: widget.variables,
          ),
        ],
      ],
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
