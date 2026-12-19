import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/hint_text.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';
import 'package:revise_tes_maths/widgets/tiles.dart';

/// A widget to display a choice question.
class ChoiceQuestionWidget extends StatelessWidget {
  /// The question context.
  final ChoiceQuestionContext questionContext;

  /// Triggered when the user answers the question.
  final Function(Set<int>)? onAnswerUpdated;

  /// The user answer.
  final Answer<Set<int>> answer;

  /// Whether to display the feedback.
  final bool displayFeedback;

  /// Creates a new choice question widget.
  const ChoiceQuestionWidget({
    super.key,
    required this.questionContext,
    this.onAnswerUpdated,
    this.answer = const Answer(object: {}),
    this.displayFeedback = false,
  });

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
        child: QuestionTextWidget.prompt(_prompt),
      ),
      if (questionContext.question.fillBlank && !displayFeedback)
        Wrap(
          alignment: WrapAlignment.center,
          spacing: kSeparatorSize,
          runSpacing: kSeparatorSize,
          children: [
            for (int i = 0; i < questionContext.parsedChoices.length; i++)
              FButton(
                variant: .outline,
                mainAxisSize: .min,
                selected: answer.object.contains(i),
                prefix: answer.object.contains(i) ? const Icon(FLucideIcons.check) : null,
                onPress: () => _updateAnswer(i),
                child: Flexible(
                  child: QuestionTextWidget(
                    text: questionContext.parsedChoices[i],
                    textAlign: TextAlign.center,
                    textColor: answer.object.contains(i) ? context.selectedButtonText : null,
                    isLabel: true,
                  ),
                ),
              ),
          ],
        )
      else
        FTileGroup(
          description: displayFeedback ? AnswerDescriptionWidget(answer: answer) : null,
          children: [
            for (int i = 0; i < questionContext.parsedChoices.length; i++) _createTile(context, i),
          ],
        ),
      if (!questionContext.question.fillBlank && !displayFeedback && !_single)
        const Padding(
          padding: EdgeInsets.only(top: kSeparatorSize),
          child: HintText('Plusieurs réponses attendues', textAlign: TextAlign.center),
        ),
    ],
  );

  /// Creates the tile of a choice, marked as right or wrong in the correction.
  ChoiceTile _createTile(BuildContext context, int index) {
    final bool selected = answer.object.contains(index);
    final ChoiceFeedback? feedback = displayFeedback ? ChoiceFeedback.of(selected: selected, expected: questionContext.targetChoices.contains(index)) : null;
    return ChoiceTile(
      multiple: !_single,
      selected: selected,
      feedback: feedback,
      title: QuestionTextWidget(
        text: questionContext.parsedChoices[index],
        textColor: feedback?.color(context),
        isLabel: true,
      ),
      onPress: () => _updateAnswer(index),
    );
  }

  /// Whether selecting a choice replaces the previous answer.
  bool get _single => questionContext.targetChoices.length == 1;

  /// Completes the prompt with the current choice, or the expected choice during the review.
  String get _prompt {
    final String text = questionContext.parsedText;
    if (!questionContext.question.fillBlank) {
      return text;
    }
    final int? index = (displayFeedback ? questionContext.targetChoices : answer.object).singleOrNull;
    if (index == null) {
      return text;
    }
    String choice = questionContext.parsedChoices[index];
    if (text.contains('…')) {
      // A trailing gap also serves as the sentence's final punctuation.
      if (text.endsWith('…') && !RegExp(r'[.!?…]$').hasMatch(choice)) {
        choice = '$choice.';
      }
      return text.replaceFirst('…', choice);
    }
    // The gap is inside a formula. Avoid nesting dollar delimiters.
    return text.replaceFirst(r'\dots', ' ${choice.replaceAll(r'$', '')} ');
  }

  /// Updates the user answer.
  void _updateAnswer(int index) {
    if (_single) {
      onAnswerUpdated?.call({index});
      return;
    }
    final Set<int> answers = Set.of(answer.object);
    if (!answers.remove(index)) {
      answers.add(index);
    }
    onAnswerUpdated?.call(answers);
  }
}
