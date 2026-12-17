import 'package:flutter/gestures.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';
import 'package:revise_tes_maths/widgets/sheet_title.dart';

/// The answers review sheet.
class AnswersReview extends StatelessWidget {
  /// The questions.
  final List<QuestionContext> questions;

  /// The answers.
  final List<Answer> answers;

  /// The scroll controller.
  final ScrollController? scrollController;

  /// Creates a new answers review instance.
  const AnswersReview({
    super.key,
    required this.questions,
    required this.answers,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) => ListView(
    controller: scrollController,
    padding: kListPadding,
    children: [
      const SheetTitle('Correction'),
      FAccordion(
        children: [
          for (int i = 0; i < questions.length; i++)
            FAccordionItem(
              title: Row(
                spacing: kSeparatorSize,
                children: [
                  Icon(
                    answers[i].isCorrect ? FLucideIcons.circleCheck : FLucideIcons.circleX,
                    color: answers[i].isCorrect ? context.palette.right : context.palette.wrong,
                    semanticLabel: answers[i].isCorrect ? 'Bonne réponse' : 'Mauvaise réponse',
                  ),
                  Text(
                    'Question ${i + 1}',
                    style: context.theme.typography.body.md.copyWith(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  QuestionWidget(
                    questionContext: questions[i],
                    answer: answers[i],
                    displayFeedback: true,
                  ),
                  if (questions[i] case QuestionContext(explanation: final explanation?))
                    Padding(
                      padding: const EdgeInsets.only(top: kSeparatorSize * 1.5),
                      child: NotebookPage(
                        child: QuestionTextWidget(text: explanation),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    ],
  );

  /// Asks the user for the settings for the questions.
  static Future<void> show(BuildContext context, List<QuestionContext> questions, List<Answer> answers) => showFSheet(
    context: context,
    side: FLayout.btt,
    mainAxisMaxRatio: null,
    useSafeArea: true,
    builder: (context) => DraggableScrollableSheet(
      builder: (context, scrollController) => ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: {
            PointerDeviceKind.touch,
            PointerDeviceKind.mouse,
            PointerDeviceKind.trackpad,
          },
        ),
        child: ColoredBox(
          color: context.theme.colors.background,
          child: AnswersReview(
            questions: questions,
            answers: answers,
            scrollController: scrollController,
          ),
        ),
      ),
    ),
  );
}

/// A page of a squared school notebook, with its red margin, holding the explanation.
class NotebookPage extends StatelessWidget {
  /// The explanation.
  final Widget child;

  /// Creates a new notebook page instance.
  const NotebookPage({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    AppPalette palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.theme.colors.card,
        border: Border.all(color: context.theme.colors.foreground.withValues(alpha: 0.25), width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: CustomPaint(
          painter: _NotebookPainter(grid: palette.grid, margin: palette.margin),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 8, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Transform.rotate(
                  angle: -0.03,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Corrigé',
                    style: TextStyle(fontFamily: kHandwritingFontFamily, fontWeight: FontWeight.w700, fontSize: 26, height: 1.2, color: palette.right),
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the squares and the margin of a notebook page.
class _NotebookPainter extends CustomPainter {
  /// The color of the squares.
  final Color grid;

  /// The color of the margin.
  final Color margin;

  /// The side of a square.
  static const double square = 14;

  const _NotebookPainter({
    required this.grid,
    required this.margin,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Paint line = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (double x = square; x < size.width; x += square) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (double y = square; y < size.height; y += square) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    canvas.drawLine(
      const Offset(16, 0),
      Offset(16, size.height),
      Paint()
        ..color = margin
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_NotebookPainter oldDelegate) => grid != oldDelegate.grid || margin != oldDelegate.margin;
}
