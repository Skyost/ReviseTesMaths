import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/chronometer.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';

/// Allows to display a question.
class QuestionDisplay extends StatefulWidget {
  /// The questions to display.
  final List<QuestionContext<Object?>> questions;

  /// The answers to the questions.
  final List<Answer<Object?>> answers;

  /// The callback to call when an answer has been submitted.
  final Function(Answer<Object?>)? onAnswerSubmitted;

  /// The callback to call when the question has been cancelled.
  final VoidCallback? onCancel;

  /// The chronometer of the series, if enabled.
  final Chronometer? chronometer;

  /// Creates a new question widget.
  const QuestionDisplay({
    super.key,
    required this.questions,
    required this.answers,
    this.onAnswerSubmitted,
    this.onCancel,
    this.chronometer,
  });

  @override
  State<StatefulWidget> createState() => _QuestionDisplayState();
}

/// The state of the questions display widget.
class _QuestionDisplayState extends State<QuestionDisplay> {
  /// The current answer.
  late Answer<Object?> answer = Answer.empty(widget.questions[currentQuestionIndex]);

  @override
  Widget build(BuildContext context) => AppScaffold(
    header: FHeader.nested(
      title: Text('Question ${currentQuestionIndex + 1}/${widget.questions.length}'),
      prefixes: [
        if (widget.onCancel != null)
          FHeaderAction.x(
            onPress: widget.onCancel,
          ),
      ],
      suffixes: [
        if (widget.chronometer != null)
          ChronometerText(
            chronometer: widget.chronometer!,
          ),
      ],
    ),
    children: [
      QuestionWidget(
        questionContext: widget.questions[currentQuestionIndex],
        onAnswerUpdated: (object) {
          setState(() => answer = answer.copyWith(object: object));
        },
        answer: answer,
      ),
      FButton(
        onPress: canSubmit ? () => widget.onAnswerSubmitted!(answer) : null,
        suffix: Icon(currentQuestionIndex + 1 == widget.questions.length ? FLucideIcons.check : FLucideIcons.chevronRight),
        child: Text(currentQuestionIndex + 1 == widget.questions.length ? 'Terminer' : 'Suivant'),
      ),
    ],
  );

  /// Whether the current answer can be submitted.
  bool get canSubmit {
    if (widget.onAnswerSubmitted == null || answer.object == null) {
      return false;
    }
    return widget.questions[currentQuestionIndex].canSubmit(answer.object);
  }

  /// The current question index.
  int get currentQuestionIndex => widget.answers.length;
}
