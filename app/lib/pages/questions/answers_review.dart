import 'package:flutter/gestures.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';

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
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize),
        child: Text(
          'Correction',
          style: context.theme.typography.display.xl2.copyWith(
            fontWeight: FontWeight.bold,
            color: context.theme.colors.foreground,
            height: 1.5,
          ),
        ),
      ),
      FAccordion(
        children: [
          for (int i = 0; i < questions.length; i++)
            FAccordionItem(
              title: Text(
                'Question ${i + 1}',
                style: context.theme.typography.body.md.copyWith(
                  color: answers[i].isCorrect ? Colors.teal : context.theme.colors.error,
                ),
              ),
              style: .delta(
                iconStyle: .delta([
                  .all(.delta(color: answers[i].isCorrect ? Colors.teal : context.theme.colors.error)),
                ]),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  QuestionWidget(
                    questionContext: questions[i],
                    answer: answers[i],
                    displayFeedback: true,
                  ),
                  if (questions[i] case ChapterQuestionContext(explanation: final explanation?))
                    Padding(
                      padding: const EdgeInsets.only(top: kSeparatorSize),
                      child: QuestionTextWidget(text: explanation),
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
