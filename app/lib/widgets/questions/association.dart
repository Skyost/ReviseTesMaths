import 'dart:math';

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/hint_text.dart';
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
        child: QuestionTextWidget.prompt(questionContext.parsedText),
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
      if (!displayFeedback) const HintText('Touche une réponse ou fais-la glisser en face.', textAlign: TextAlign.center),
    ],
  );

  /// Gives both sides of a completed pair room to wrap on narrow screens.
  FTile _createPairWidget(BuildContext context, int index) {
    final Widget prompt = QuestionTextWidget(text: questionContext.parsedQuestions[index]);
    final int? selected = answer.object[index];
    final int? value = displayFeedback ? questionContext.targetAssociations[index] : selected;
    if (value == null) {
      return FTile(
        title: prompt,
        suffix: DragTarget<int>(
          builder: (context, candidateData, rejectedData) => Icon(
            FLucideIcons.squareDashed,
            size: context.theme.typography.display.xl2.fontSize,
          ),
          onAcceptWithDetails: (details) {
            final Map<int, int> newAnswers = Map.of(answer.object);
            newAnswers[index] = details.data;
            onAnswerUpdated?.call(newAnswers);
          },
        ),
      );
    }
    final int promptFlex = _promptFlex;
    return FTile(
      title: Row(
        spacing: kSeparatorSize,
        children: [
          Expanded(flex: promptFlex, child: prompt),
          const Icon(FLucideIcons.arrowRight, size: 16),
          Expanded(
            flex: 10 - promptFlex,
            child: !displayFeedback
                ? QuestionTextWidget(text: questionContext.parsedAnswers[value])
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: kTinySpacing,
                    children: [
                      if (selected != null && selected != value) _createReviewedAnswer(context, selected, correct: false),
                      _createReviewedAnswer(context, value, correct: true),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// Shares the row between prompts and answers according to their longest text, the same way in every row so that the arrows line up.
  int get _promptFlex {
    int longest(List<String> texts) => texts.fold(0, (length, text) => max(length, text.replaceAll(RegExp(r'\\[a-zA-Z]+|[{}$]'), '').length));
    final int prompts = longest(questionContext.parsedQuestions);
    final int answers = longest(questionContext.parsedAnswers);
    return (10 * prompts / max(prompts + answers, 1)).round().clamp(3, 7);
  }

  /// Shows an answer in the correction, with the marks of the choice questions.
  Widget _createReviewedAnswer(BuildContext context, int index, {required bool correct}) {
    final Color color = correct ? context.palette.right : context.palette.wrong;
    return Row(
      spacing: kSmallSpacing,
      children: [
        Icon(correct ? FLucideIcons.circleCheck : FLucideIcons.circleX, size: 18, color: color, semanticLabel: correct ? 'Réponse attendue' : 'Ta réponse'),
        Expanded(
          child: QuestionTextWidget(text: questionContext.parsedAnswers[index], textColor: color),
        ),
      ],
    );
  }

  /// Sizes each answer to its content, including the undo icon once selected.
  Widget createAnswerWidget(BuildContext context, int i) {
    final bool selected = answer.object.containsValue(i);
    final Widget button = FButton(
      variant: .outline,
      selected: selected,
      mainAxisSize: .min,
      suffix: selected ? const Icon(FLucideIcons.undo2) : null,
      onPress: () => _toggleAnswer(i),
      child: Flexible(
        child: QuestionTextWidget(text: questionContext.parsedAnswers[i], textAlign: TextAlign.center, textColor: selected ? context.selectedButtonText : null, isLabel: true),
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
    final Map<int, int> newAnswers = Map.of(answer.object);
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
