import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';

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
          style: context.theme.typography.xl2.copyWith(
            fontWeight: FontWeight.bold,
            color: context.theme.colors.foreground,
            height: 1.5,
          ),
        ),
      ),
      FAccordion(
        controller: FAccordionController(),
        children: [
          for (int i = 0; i < questions.length; i++)
            FAccordionItem(
              title: Text(
                'Question ${i + 1}',
                style: context.theme.typography.base.copyWith(
                  color: answers[i].isCorrect ? Colors.teal : context.theme.colors.error,
                ),
              ),
              style: context.theme.accordionStyle.copyWith(
                iconStyle: context.theme.accordionStyle.iconStyle.map(
                  (iconStyle) => iconStyle.copyWith(
                    color: answers[i].isCorrect ? Colors.teal : context.theme.colors.error,
                  ),
                ),
              ),
              // initiallyExpanded: !answers[i].isCorrect,
              child: QuestionWidget(
                questionContext: questions[i],
                answer: answers[i],
                displayFeedback: true,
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
