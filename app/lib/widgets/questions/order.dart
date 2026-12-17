import 'dart:ui';

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';

/// A widget to display a question whose items must be put in order.
class OrderQuestionWidget extends StatelessWidget {
  /// The question context.
  final OrderQuestionContext questionContext;

  /// Triggered when the user moves an item.
  final Function(List<int>)? onAnswerUpdated;

  /// The user answer: the indices of the items, in the order shown.
  final Answer<List<int>> answer;

  /// Whether to display the feedback.
  final bool displayFeedback;

  /// Creates a new order question widget.
  const OrderQuestionWidget({
    super.key,
    required this.questionContext,
    this.onAnswerUpdated,
    required this.answer,
    this.displayFeedback = false,
  });

  @override
  Widget build(BuildContext context) {
    List<int> order = answer.object;
    List<String> items = questionContext.itemsIn(order);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
          child: QuestionTextWidget(
            text: questionContext.parsedText,
            textAlign: TextAlign.center,
          ),
        ),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          proxyDecorator: (child, index, animation) => AnimatedBuilder(
            animation: animation,
            builder: (context, child) => Transform.scale(
              scale: lerpDouble(1, 1.03, Curves.easeOut.transform(animation.value)),
              child: child,
            ),
            child: child,
          ),
          onReorderItem: (from, to) {
            List<int> newOrder = [...order];
            newOrder.insert(to, newOrder.removeAt(from));
            onAnswerUpdated?.call(newOrder);
          },
          children: [
            for (int position = 0; position < items.length; position++)
              _OrderItem(
                key: ValueKey(order[position]),
                position: position,
                text: items[position],
                correct: displayFeedback ? items[position] == questionContext.expectedItems[position] : null,
              ),
          ],
        ),
        if (displayFeedback) ...[
          AnswerDescriptionWidget(answer: answer),
          if (!answer.isCorrect)
            QuestionTextWidget(
              text: '**Ordre attendu :** ${_join(questionContext.expectedItems)}',
              textColor: context.palette.wrong,
            ),
        ] else if (questionContext.separator != null)
          Center(
            child: QuestionTextWidget(
              text: _join(items),
              textAlign: TextAlign.center,
              textColor: context.theme.colors.mutedForeground,
            ),
          )
        else
          Text(
            'Fais glisser les étiquettes pour les ranger.',
            style: context.theme.typography.body.xs,
            textAlign: TextAlign.right,
          ),
      ],
    );
  }

  /// Writes the [items] in a line, separated by the sign of the question.
  /// Formulas are joined into a single one, so that the signs stay aligned.
  String _join(List<String> items) {
    String separator = questionContext.separator ?? ';';
    RegExp formula = RegExp(r'^\$([^$]+)\$$');
    if ([...items, separator].every(formula.hasMatch)) {
      String inner(String text) => formula.firstMatch(text)![1]!;
      return '\$${items.map(inner).join(' ${inner(separator)} ')}\$';
    }
    return items.join(' $separator ');
  }
}

/// An item to move, numbered with its current position.
class _OrderItem extends StatelessWidget {
  /// The current position, starting at 0.
  final int position;

  /// The item text.
  final String text;

  /// Whether the item is at its expected position, during the review.
  final bool? correct;

  /// Creates a new order item.
  const _OrderItem({
    super.key,
    required this.position,
    required this.text,
    this.correct,
  });

  @override
  Widget build(BuildContext context) {
    FColors colors = context.theme.colors;
    Color accent = switch (correct) {
      true => context.palette.right,
      false => context.palette.wrong,
      null => colors.primary,
    };
    Widget item = Padding(
      padding: const EdgeInsets.only(bottom: kSeparatorSize),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.card,
          border: Border.all(color: correct == null ? colors.border : accent, width: correct == null ? 1 : 2),
          borderRadius: context.theme.style.borderRadius.md,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            spacing: 12,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Text(
                  '${position + 1}',
                  style: context.theme.typography.body.sm.copyWith(color: accent, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: QuestionTextWidget(text: text, textColor: correct == null ? null : accent),
              ),
              if (correct == null)
                ReorderableDragStartListener(
                  index: position,
                  child: Icon(FLucideIcons.gripVertical, color: colors.mutedForeground, semanticLabel: 'Déplacer'),
                ),
            ],
          ),
        ),
      ),
    );
    return correct == null ? ReorderableDelayedDragStartListener(index: position, child: item) : item;
  }
}
