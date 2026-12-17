import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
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
            for (int i = 0; i < questionContext.parsedQuestions.length; i++) _createPairWidget(context, i),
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

  /// Gives both sides of a completed pair room to wrap on narrow screens.
  FTile _createPairWidget(BuildContext context, int index) {
    Widget prompt = QuestionTextWidget(text: questionContext.parsedQuestions[index]);
    int? selected = answer.object[index];
    int? value = displayFeedback ? questionContext.targetAssociations[index] : selected;
    if (value == null) {
      return FTile(
        title: prompt,
        suffix: DragTarget<int>(
          builder: (context, candidateData, rejectedData) => Icon(
            FLucideIcons.squareDashed,
            size: context.theme.typography.display.xl2.fontSize,
          ),
          onAcceptWithDetails: (details) {
            Map<int, int> newAnswers = Map.of(answer.object);
            newAnswers[index] = details.data;
            onAnswerUpdated?.call(newAnswers);
          },
        ),
      );
    }
    return FTile(
      title: Row(
        spacing: kSeparatorSize,
        children: [
          Expanded(child: prompt),
          const Icon(FLucideIcons.arrowRight, size: 16),
          Expanded(
            child: QuestionTextWidget(
              text: questionContext.parsedAnswers[value],
              textColor: !displayFeedback
                  ? null
                  : value == selected
                  ? context.palette.right
                  : context.palette.wrong,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  /// Sizes each answer to its content, including the undo icon once selected.
  Widget createAnswerWidget(BuildContext context, int i) {
    bool selected = answer.object.containsValue(i);
    Widget button = FButton(
      variant: .outline,
      selected: selected,
      mainAxisSize: .min,
      suffix: selected ? const Icon(FLucideIcons.undo2) : null,
      onPress: () => _toggleAnswer(i),
      child: Flexible(
        // Selected answers are yellow in both themes.
        child: QuestionTextWidget(text: questionContext.parsedAnswers[i], textAlign: TextAlign.center, textColor: selected ? AppPalette.ink : null),
      ),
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
