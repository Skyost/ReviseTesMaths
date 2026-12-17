import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';

/// A widget to display a question answered by typing a text or a number.
class TextFieldQuestionWidget extends StatefulWidget {
  /// The question context.
  final TypedAnswerContext questionContext;

  /// Triggered when the user answers the question.
  final Function(String)? onAnswerUpdated;

  /// The user answer.
  final Answer<String> answer;

  /// Whether to display the feedback.
  final bool displayFeedback;

  /// Creates a new input question widget.
  const TextFieldQuestionWidget({
    super.key,
    required this.questionContext,
    this.onAnswerUpdated,
    this.answer = const Answer<String>(object: ''),
    this.displayFeedback = false,
  });

  @override
  State<StatefulWidget> createState() => _TextFieldQuestionWidgetState();
}

/// The state of the string question widget.
class _TextFieldQuestionWidgetState extends State<TextFieldQuestionWidget> {
  /// The answer controller.
  late TextEditingController controller = TextEditingController(text: widget.answer.object);

  /// Whether a numerical result is required.
  bool get isNumeric => widget.questionContext.decimalOnly;

  /// Whether to display the feedback.
  bool get displayFeedback => widget.displayFeedback;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
        child: QuestionTextWidget(
          text: widget.questionContext.parsedText,
          textAlign: TextAlign.center,
        ),
      ),
      FTextField(
        control: .managed(
          controller: controller,
          onChange: (value) => widget.onAnswerUpdated?.call(value.text),
        ),
        hint: isNumeric ? 'Résultat' : 'Réponse',
        keyboardType: isNumeric ? const TextInputType.numberWithOptions(signed: true, decimal: true) : TextInputType.text,
        suffixBuilder: isNumeric && !displayFeedback
            ? (_, _, _) => TextFieldTapRegion(
                child: FButton.icon(
                  variant: .ghost,
                  onPress: toggleSign,
                  semanticsLabel: 'Changer le signe',
                  child: Text('±', style: context.theme.typography.body.lg),
                ),
              )
            : null,
        enabled: !displayFeedback,
        style: displayFeedback
            ? .delta(
                contentTextStyle: .delta([
                  .all(.delta(color: widget.answer.isCorrect ? context.palette.right : context.palette.wrong)),
                ]),
              )
            : const .context(),
        description: displayFeedback && widget.answer.isCorrect
            ? AnswerDescriptionWidget(answer: widget.answer)
            : !displayFeedback && isNumeric
            ? const Text('Écris uniquement le nombre, sans unité.')
            : null,
        error: displayFeedback && !widget.answer.isCorrect
            ? Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(
                      text: 'Réponse : ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: widget.questionContext.expectedAnswer,
                    ),
                    const TextSpan(
                      text: '.',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                style: TextStyle(color: context.palette.wrong),
              )
            : null,
      ),
    ],
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  /// Allows to enter a negative number even on keyboards without a minus key.
  void toggleSign() {
    String text = controller.text.trim();
    if (text.startsWith('-') || text.startsWith('−')) {
      text = text.substring(1);
    } else {
      text = '-${text.replaceFirst(RegExp(r'^\+'), '')}';
    }
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
