import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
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
          description: displayFeedback
              ? AnswerDescriptionWidget(answer: answer)
              : _single
              ? null
              : const Text('Plusieurs réponses attendues'),
          children: [
            for (int i = 0; i < questionContext.parsedChoices.length; i++)
              if (displayFeedback)
                FTile(
                  suffix: FCheckbox(
                    value: answer.object.contains(i) || questionContext.targetChoices.contains(i),
                    style: answer.object.contains(i) || questionContext.targetChoices.contains(i)
                        ? .delta(
                            decoration: .delta([
                              .all(.shapeDelta(color: questionContext.targetChoices.contains(i) ? context.palette.right : context.palette.wrong)),
                            ]),
                          )
                        : const .context(),
                  ),
                  enabled: false,
                  title: QuestionTextWidget(
                    text: questionContext.parsedChoices[i],
                    textColor: answer.object.contains(i) || questionContext.targetChoices.contains(i)
                        ? (questionContext.targetChoices.contains(i) ? context.palette.right : context.palette.wrong)
                        : null,
                  ),
                )
              else
                MergedTile(
                  child: FTile(
                    prefix: context.palette.modern ? _ChoiceLetter(index: i, selected: answer.object.contains(i)) : null,
                    suffix: _single
                        ? FRadio(value: answer.object.contains(i), onChange: (_) => _updateAnswer(i))
                        : FCheckbox(
                            value: answer.object.contains(i),
                            onChange: (value) => _updateAnswer(i, add: value),
                          ),
                    title: QuestionTextWidget(
                      text: questionContext.parsedChoices[i],
                      isLabel: true,
                    ),
                    onPress: () => _updateAnswer(i),
                  ),
                ),
          ],
        ),
    ],
  );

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
  void _updateAnswer(int index, {bool? add}) {
    if (_single) {
      onAnswerUpdated?.call({index});
      return;
    }
    final Set<int> answers = Set.of(answer.object);
    add ??= !answers.contains(index);
    if (add) {
      answers.add(index);
    } else {
      answers.remove(index);
    }
    onAnswerUpdated?.call(answers);
  }
}

class _ChoiceLetter extends StatelessWidget {
  final int index;
  final bool selected;

  const _ChoiceLetter({required this.index, required this.selected});

  @override
  Widget build(BuildContext context) {
    final FColors colors = context.theme.colors;
    final TextStyle textStyle = context.theme.typography.body.sm;
    return Container(
      // A square, so that the choices stay aligned whatever the width of the letter.
      width: MediaQuery.textScalerOf(context).scale(textStyle.fontSize ?? 14) + 18,
      padding: const EdgeInsets.symmetric(vertical: 9),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: selected ? context.palette.action : colors.muted, borderRadius: BorderRadius.circular(kSmallRadius)),
      child: Text(
        String.fromCharCode(65 + index),
        style: textStyle.copyWith(
          color: selected ? context.palette.onAction : colors.mutedForeground,
          fontWeight: .w800,
          height: 1,
        ),
      ),
    );
  }
}
