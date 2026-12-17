import 'package:flutter_math_fork/flutter_math.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/math_keyboard.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';
import 'package:revise_tes_maths_questions/expression.dart';
import 'package:revise_tes_maths_questions/question.dart';

/// A widget to display a question answered in several fields, in a line or in a table.
class FieldsQuestionWidget extends StatefulWidget {
  /// The question context.
  final FieldsQuestionContext questionContext;

  /// Triggered when the user answers the question.
  final Function(List<String>)? onAnswerUpdated;

  /// The user answer, one value per gap.
  final Answer<List<String>> answer;

  /// Whether to display the feedback.
  final bool displayFeedback;

  /// Creates a new fields question widget.
  const FieldsQuestionWidget({
    super.key,
    required this.questionContext,
    this.onAnswerUpdated,
    required this.answer,
    this.displayFeedback = false,
  });

  @override
  State<FieldsQuestionWidget> createState() => _FieldsQuestionWidgetState();
}

/// The state of the fields question widget.
class _FieldsQuestionWidgetState extends State<FieldsQuestionWidget> {
  /// The controllers of the gaps.
  late final List<MathFieldController> controllers = [
    for (int i = 0; i < widget.questionContext.expectedAnswers.length; i++) MathFieldController(i < widget.answer.object.length ? widget.answer.object[i] : '')..addListener(onChanged),
  ];

  /// The index of the gap being edited.
  int focused = 0;

  @override
  Widget build(BuildContext context) {
    int gap = 0;
    // Each gap is numbered in reading order, across the cells of the table.
    List<List<Widget>> cells = [
      for (List<List<FieldSegment>> row in widget.questionContext.parsedRows)
        [
          for (List<FieldSegment> cell in row)
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              runSpacing: 6,
              children: [
                for (FieldSegment segment in cell)
                  if (segment.answer == null) QuestionTextWidget(text: segment.text, textAlign: TextAlign.center) else buildGap(context, gap++),
              ],
            ),
        ],
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
          child: QuestionTextWidget(
            text: widget.questionContext.parsedText,
            textAlign: TextAlign.center,
          ),
        ),
        if (widget.questionContext.question.isTable) buildTable(context, cells) else Center(child: cells.single.single),
        const SizedBox(height: kSeparatorSize),
        if (widget.displayFeedback)
          AnswerDescriptionWidget(answer: widget.answer)
        else
          MathKeyboard(
            controller: controllers[focused],
            variables: widget.questionContext.variables,
            onNext: focused + 1 < controllers.length ? () => setState(() => focused++) : null,
            onPrevious: focused > 0 ? () => setState(() => focused--) : null,
          ),
      ],
    );
  }

  /// Displays the cells in a table, whose first column holds the headers.
  ///
  /// A table wider than the screen is scaled down, so that every column stays visible.
  Widget buildTable(BuildContext context, List<List<Widget>> cells) {
    FColors colors = context.theme.colors;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ClipRRect(
          borderRadius: context.theme.style.borderRadius.md,
          child: Table(
            defaultColumnWidth: const IntrinsicColumnWidth(),
            defaultVerticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
            border: TableBorder.all(color: colors.border, borderRadius: context.theme.style.borderRadius.md),
            children: [
              for (List<Widget> row in cells)
                TableRow(
                  children: [
                    for (int column = 0; column < row.length; column++)
                      ColoredBox(
                        color: column == 0 && row.length > 1 ? colors.muted : colors.card,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          child: Center(child: row[column]),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Displays a gap, and the expected answer under a wrong one.
  Widget buildGap(BuildContext context, int index) {
    if (!widget.displayFeedback) {
      return MathField(
        controller: controllers[index],
        focused: index == focused,
        compact: true,
        hint: 'Case ${index + 1}',
        onTap: () => setState(() => focused = index),
      );
    }
    bool correct = widget.questionContext.isCorrect(widget.answer.object, index);
    Widget field = MathField(
      controller: controllers[index],
      compact: true,
      color: correct ? context.palette.right : context.palette.wrong,
    );
    if (correct) {
      return field;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        field,
        Math.tex(
          Expression.parse(widget.questionContext.expectedAnswers[index]).toTex(),
          mathStyle: MathStyle.text,
          textScaleFactor: 1,
          options: MathOptions(
            sizeUnderTextStyle: MathSize.large,
            color: context.palette.right,
            fontSize: context.theme.typography.body.sm.fontSize,
          ),
        ),
      ],
    );
  }

  /// Sends the values of all gaps.
  void onChanged() => widget.onAnswerUpdated?.call([for (MathFieldController controller in controllers) controller.text]);

  @override
  void dispose() {
    for (MathFieldController controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }
}
