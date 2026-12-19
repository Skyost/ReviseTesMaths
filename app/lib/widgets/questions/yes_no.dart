import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';
import 'package:revise_tes_maths/widgets/tiles.dart';

/// A widget to display a yes no question.
class YesNoQuestionWidget extends StatelessWidget {
  /// The question context.
  final YesNoQuestionContext questionContext;

  /// Triggered when the user answers the question.
  final Function(bool)? onAnswerUpdated;

  /// The user answer.
  final Answer<bool?> answer;

  /// Whether to display the feedback.
  final bool displayFeedback;

  /// Creates a new choice question widget.
  const YesNoQuestionWidget({
    super.key,
    required this.questionContext,
    this.onAnswerUpdated,
    this.answer = const Answer(object: null),
    this.displayFeedback = false,
  });

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
        child: QuestionTextWidget.prompt(questionContext.parsedText),
      ),
      FTileGroup(
        description: displayFeedback ? AnswerDescriptionWidget(answer: answer) : null,
        children: [
          for (final value in [true, false])
            MergedTile(
              child: FTile(
                title: Text(value ? 'Vrai' : 'Faux'),
                prefix: FRadio(
                  value: answer.object == value,
                  enabled: !displayFeedback,
                  onChange: (_) => onAnswerUpdated?.call(value),
                ),
                onPress: displayFeedback ? null : () => onAnswerUpdated?.call(value),
                suffix: displayFeedback && value == questionContext.targetAnswer ? Icon(FLucideIcons.check, color: context.palette.right, semanticLabel: 'Réponse attendue') : null,
              ),
            ),
        ],
      ),
    ],
  );
}
