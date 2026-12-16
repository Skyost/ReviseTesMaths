import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';

/// A widget to display an association question.
class AssociationQuestionWidget extends StatelessWidget {
  /// The question context.
  final AssociationQuestionContext questionContext;

  /// Triggered when the user answers the question.
  final Function(Map<int, int>)? onAnswerUpdated;

  /// The user answer.
  final Answer<Map<int, int>> answer;

  /// Whether to display the feedback.
  final bool displayFeedback;

  /// Creates a new association question widget.
  const AssociationQuestionWidget({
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
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize),
        child: FTileGroup(
          description: displayFeedback ? AnswerDescriptionWidget(answer: answer) : null,
          children: [
            for (int i = 0; i < questionContext.parsedQuestions.length; i++)
              if (displayFeedback)
                FTile(
                  title: QuestionTextWidget(text: questionContext.parsedQuestions[i]),
                  details: const Text('👉'),
                  suffix: QuestionTextWidget(
                    text: questionContext.parsedAnswers[questionContext.targetAssociations[i]!],
                    textColor: questionContext.targetAssociations[i] == answer.object[i] ? Colors.teal : context.theme.colors.error,
                  ),
                )
              else
                FTile(
                  title: QuestionTextWidget(text: questionContext.parsedQuestions[i]),
                  details: answer.object.containsKey(i) ? const Text('👉') : null,
                  suffix: answer.object.containsKey(i)
                      ? QuestionTextWidget(
                          text: questionContext.parsedAnswers[answer.object[i]!],
                        )
                      : DragTarget<int>(
                          builder: (context, candidateData, rejectedData) => Icon(
                            FLucideIcons.squareDashed,
                            size: context.theme.typography.display.xl2.fontSize,
                          ),
                          onAcceptWithDetails: (details) {
                            Map<int, int> newAnswers = Map.of(answer.object);
                            newAnswers[i] = details.data;
                            onAnswerUpdated?.call(newAnswers);
                          },
                        ),
                ),
          ],
        ),
      ),
      if (!displayFeedback)
        Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize),
          child: Wrap(
            spacing: kSeparatorSize,
            runSpacing: kSeparatorSize,
            children: [
              for (int i = 0; i < questionContext.parsedAnswers.length; i++) createAnswerWidget(context, i),
            ],
          ),
        ),
      if (!displayFeedback)
        Align(
          alignment: Alignment.centerRight,
          child: Text.rich(
            TextSpan(
              text: 'Faire glisser les réponses sur les emplacements ',
              children: [
                WidgetSpan(
                  child: Icon(
                    FLucideIcons.squareDashed,
                    size: context.theme.typography.body.xs.fontSize,
                  ),
                  alignment: PlaceholderAlignment.middle,
                ),
              ],
            ),
            style: context.theme.typography.body.xs,
            textAlign: TextAlign.right,
          ),
        ),
    ],
  );

  /// Creates an answer widget.
  Widget createAnswerWidget(BuildContext context, int i) {
    double width = math.min(100, MediaQuery.sizeOf(context).width);
    Widget title = QuestionTextWidget(text: questionContext.parsedAnswers[i]);
    if (answer.object.containsValue(i)) {
      return SizedBox(
        width: width,
        child: FTile(
          title: title,
          selected: true,
          onPress: () {
            Map<int, int> newAnswers = Map.of(answer.object);
            newAnswers.removeWhere((key, value) => value == i);
            onAnswerUpdated?.call(newAnswers);
          },
          suffix: const Icon(FLucideIcons.undo2),
        ),
      );
    }
    return Draggable<int>(
      data: i,
      childWhenDragging: SizedBox(
        width: width,
        child: FTile(
          title: title,
        ),
      ),
      feedback: Opacity(
        opacity: 0.75,
        child: SizedBox(
          width: width,
          child: FTile(
            title: title,
          ),
        ),
      ),
      child: SizedBox(
        width: width,
        child: FTile(
          title: title,
          onPress: () {
            int firstEmpty = -1;
            for (int j = 0; j < questionContext.parsedAnswers.length; j++) {
              if (!answer.object.containsKey(j)) {
                firstEmpty = j;
                break;
              }
            }
            if (firstEmpty != -1) {
              Map<int, int> newAnswers = Map.of(answer.object);
              newAnswers[firstEmpty] = i;
              onAnswerUpdated?.call(newAnswers);
            }
          },
        ),
      ),
    );
  }
}
