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
              text: 'Toucher une réponse ou la faire glisser sur ',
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

  /// Sizes each answer to its content, including the undo icon once selected.
  Widget createAnswerWidget(BuildContext context, int i) {
    bool selected = answer.object.containsValue(i);
    Widget button = FButton(
      variant: .outline,
      selected: selected,
      mainAxisSize: .min,
      suffix: selected ? const Icon(FLucideIcons.undo2) : null,
      onPress: () => _toggleAnswer(i),
      child: QuestionTextWidget(text: questionContext.parsedAnswers[i]),
    );
    if (selected) {
      return button;
    }
    return Draggable<int>(
      data: i,
      childWhenDragging: Opacity(opacity: 0.3, child: button),
      feedback: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width),
        child: Opacity(opacity: 0.75, child: button),
      ),
      child: button,
    );
  }

  /// Fills the first vacant slot, or clears the slot holding this answer.
  void _toggleAnswer(int index) {
    Map<int, int> newAnswers = Map.of(answer.object);
    if (newAnswers.containsValue(index)) {
      newAnswers.removeWhere((key, value) => value == index);
    } else {
      for (int i = 0; i < questionContext.parsedQuestions.length; i++) {
        if (!newAnswers.containsKey(i)) {
          newAnswers[i] = index;
          break;
        }
      }
    }
    onAnswerUpdated?.call(newAnswers);
  }
}
