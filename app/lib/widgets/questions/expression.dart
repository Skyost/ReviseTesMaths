import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/math_keyboard.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';

/// A widget to display a question answered with an expression typed on the math keyboard.
class ExpressionQuestionWidget extends StatefulWidget {
  /// The question context.
  final ExpressionQuestionContext questionContext;

  /// Triggered when the user answers the question.
  final Function(String)? onAnswerUpdated;

  /// The user answer.
  final Answer<String> answer;

  /// Whether to display the feedback.
  final bool displayFeedback;

  /// Creates a new expression question widget.
  const ExpressionQuestionWidget({
    super.key,
    required this.questionContext,
    this.onAnswerUpdated,
    this.answer = const Answer<String>(object: ''),
    this.displayFeedback = false,
  });

  @override
  State<ExpressionQuestionWidget> createState() => _ExpressionQuestionWidgetState();
}

/// The state of the expression question widget.
class _ExpressionQuestionWidgetState extends State<ExpressionQuestionWidget> {
  /// The field controller.
  late final MathFieldController controller = MathFieldController(widget.answer.object)..addListener(() => widget.onAnswerUpdated?.call(controller.text));

  @override
  Widget build(BuildContext context) {
    bool correct = widget.answer.isCorrect;
    Color? feedbackColor = widget.displayFeedback ? (correct ? context.palette.right : context.palette.wrong) : null;
    String? hint = widget.displayFeedback ? widget.questionContext.hint(widget.answer.object) : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
          child: QuestionTextWidget(
            text: widget.questionContext.parsedText,
            textAlign: TextAlign.center,
          ),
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
              text: '**Réponse :** \$${widget.questionContext.expected.toTex()}\$.',
              textColor: context.palette.wrong,
            ),
          if (hint != null)
            Text(
              hint,
              style: context.theme.typography.body.sm.copyWith(color: context.theme.colors.mutedForeground),
            ),
        ] else
          MathKeyboard(
            controller: controller,
            variables: widget.questionContext.variables,
          ),
      ],
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
