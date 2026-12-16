import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';

/// A widget to display a yes no question.
class YesNoQuestionWidget extends StatelessWidget {
  /// The question context.
  final YesNoQuestionContext questionContext;

  /// Triggered when the user answers the question.
  final Function(bool)? onAnswerUpdated;

  /// The user answer.
  final Answer<bool> answer;

  /// Whether to display the feedback.
  final bool displayFeedback;

  /// Creates a new choice question widget.
  const YesNoQuestionWidget({
    super.key,
    required this.questionContext,
    this.onAnswerUpdated,
    this.answer = const Answer(object: false),
    this.displayFeedback = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget tabs = FTabs(
      control: .managed(
        initial: answer.object ? 0 : 1,
        onChange: displayFeedback ? null : (index) => onAnswerUpdated?.call(index == 0),
      ),
      style: displayFeedback
          ? .delta(
              spacing: 0,
              labelTextStyle: .delta([
                .exact({.selected}, .delta(color: answer.isCorrect ? Colors.teal : context.theme.colors.error)),
              ]),
            )
          : const .context(),
      children: [
        const FTabEntry(
          label: Text('Vrai'),
          child: SizedBox.shrink(),
        ),
        const FTabEntry(
          label: Text('Faux'),
          child: SizedBox.shrink(),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
          child: Center(
            child: QuestionTextWidget(
              text: questionContext.parsedText,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        displayFeedback
            ? Padding(
                padding: const EdgeInsets.only(bottom: kSeparatorSize),
                child: IgnorePointer(
                  child: tabs,
                ),
              )
            : tabs,
        if (displayFeedback)
          FLabel(
            layout: .vertical,
            child: AnswerDescriptionWidget(answer: answer),
          ),
      ],
    );
  }
}
