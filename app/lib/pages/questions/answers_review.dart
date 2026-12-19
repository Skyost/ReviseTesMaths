import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/app_sheet.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';

/// The answers review sheet.
class AnswersReview extends StatefulWidget {
  /// The questions.
  final List<QuestionContext<Object?>> questions;

  /// The answers.
  final List<Answer<Object?>> answers;

  /// The scroll controller.
  final ScrollController? scrollController;

  /// Creates a new answers review instance.
  const AnswersReview({
    super.key,
    required this.questions,
    required this.answers,
    this.scrollController,
  });

  /// Opens the correction sheet with each answer next to its question.
  static Future<void> show(BuildContext context, List<QuestionContext<Object?>> questions, List<Answer<Object?>> answers) => showAppSheet<void>(
    context,
    builder: (controller) => AnswersReview(questions: questions, answers: answers, scrollController: controller),
  );

  @override
  State<AnswersReview> createState() => _AnswersReviewState();
}

class _AnswersReviewState extends State<AnswersReview> {
  @override
  Widget build(BuildContext context) => AppSheet(
    title: 'Correction',
    spacing: kSeparatorSize,
    controller: widget.scrollController,
    children: [
      FAccordion(children: [for (int i = 0; i < widget.questions.length; i++) _item(i)]),
    ],
  );

  FAccordionItem _item(int i) {
    final List<Answer<Object?>> answers = widget.answers;
    final List<QuestionContext<Object?>> questions = widget.questions;
    return FAccordionItem(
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
            style: context.theme.typography.body.md.copyWith(fontWeight: context.palette.strong),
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
    );
  }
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
    final AppPalette palette = context.palette;
    if (!palette.neoBrutalism) {
      final Color accent = context.theme.colors.primary;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: kSmallSpacing,
        children: [
          Row(
            spacing: kSmallSpacing,
            children: [
              Icon(FLucideIcons.lightbulb, color: accent, size: 18),
              Text(
                'Corrigé',
                style: context.theme.typography.body.md.copyWith(color: accent, fontWeight: .w700),
              ),
            ],
          ),
          child,
        ],
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.theme.colors.card,
        border: Border.all(color: context.theme.colors.foreground.withValues(alpha: 0.25), width: 1.5),
        borderRadius: BorderRadius.circular(kSmallRadius),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(kSmallRadius - 1),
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
    final Paint line = Paint()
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
