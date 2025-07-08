import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';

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
        child: QuestionTextWidget(
          text: questionContext.parsedText,
          textAlign: TextAlign.center,
        ),
      ),
      FTileGroup(
        description: displayFeedback ? AnswerDescriptionWidget(answer: answer) : null,
        children: [
          for (int i = 0; i < questionContext.parsedChoices.length; i++)
            if (displayFeedback && questionContext.targetChoices != null)
              FTile(
                suffix: FCheckbox(
                  value: answer.object.contains(i) || questionContext.targetChoices!.contains(i),
                  style: answer.object.contains(i) || questionContext.targetChoices!.contains(i)
                      ? (style) => style.copyWith(
                          decoration: FWidgetStateMap.all(
                            BoxDecoration(
                              color: questionContext.targetChoices!.contains(i) ? Colors.teal : context.theme.colors.error,
                            ),
                          ),
                        )
                      : null,
                ),
                enabled: false,
                title: QuestionTextWidget(
                  text: questionContext.parsedChoices[i],
                  textColor: answer.object.contains(i) || questionContext.targetChoices!.contains(i) ? (questionContext.targetChoices!.contains(i) ? Colors.teal : context.theme.colors.error) : null,
                ),
              )
            else
              FTile(
                suffix: FCheckbox(
                  value: answer.object.contains(i),
                  onChange: (value) => _updateAnswer(i, add: value),
                ),
                title: QuestionTextWidget(
                  text: questionContext.parsedChoices[i],
                ),
                onPress: () => _updateAnswer(i),
              ),
        ],
      ),
    ],
  );

  /// Updates the user answer.
  void _updateAnswer(int index, {bool? add}) {
    Set<int> answers = Set.of(answer.object);
    add ??= !answers.contains(index);
    if (add) {
      answers.add(index);
    } else {
      answers.remove(index);
    }
    onAnswerUpdated?.call(answers);
  }
}
