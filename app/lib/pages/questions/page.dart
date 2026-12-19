import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/score_tier.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/stats.dart';
import 'package:revise_tes_maths/pages/questions/answers_controller.dart';
import 'package:revise_tes_maths/pages/questions/end.dart';
import 'package:revise_tes_maths/pages/questions/question_display.dart';
import 'package:revise_tes_maths/widgets/app_dialog.dart';
import 'package:revise_tes_maths/widgets/chronometer.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';

/// The questions page.
class QuestionsPage extends ConsumerStatefulWidget {
  /// The route name.
  static const String routeName = '/questions';

  /// The questions to display.
  final List<QuestionContext<Object?>> questions;

  /// Whether to enable the countdown.
  final bool enableCounter;

  /// Whether this is an editor preview that should leave progress unchanged.
  final bool preview;

  /// The route to go back to once the series is over, or `null` for the first page of the app.
  final String? returnRouteName;

  /// Creates a new questions page.
  const QuestionsPage({
    super.key,
    required this.questions,
    this.enableCounter = false,
    this.preview = false,
    this.returnRouteName,
  });

  /// Opens a series of [questions].
  static Future<void> push(
    BuildContext context, {
    required List<QuestionContext<Object?>> questions,
    bool enableCounter = false,
    bool preview = false,
    String? returnRouteName,
  }) => Navigator.pushNamed(
    context,
    routeName,
    arguments: QuestionsPage(
      questions: questions,
      enableCounter: enableCounter,
      preview: preview,
      returnRouteName: returnRouteName,
    ),
  );

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _QuestionsPageState();
}

/// The questions page state.
class _QuestionsPageState extends ConsumerState<QuestionsPage> {
  /// The answers controller.
  late AnswersController answersController = AnswersController(questionCount: widget.questions.length)..addListener(onAnswersChanged);

  /// Measures the series, if the student enabled the chronometer.
  late final Chronometer? chronometer = widget.enableCounter ? Chronometer() : null;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: answersController,
    builder: (context, _) => PopScope<void>(
      canPop: answersController.isFinished,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !answersController.isFinished) {
          onCancel();
        }
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: buildChild(),
      ),
    ),
  );

  @override
  void dispose() {
    answersController.dispose();
    chronometer?.dispose();
    super.dispose();
  }

  /// Builds the child widget.
  Widget buildChild() {
    final List<Answer<Object?>> answers = answersController.answers;
    if (answersController.isFinished) {
      return EndOfQuestions(
        key: const ValueKey('question-end'),
        questions: widget.questions,
        answers: answers,
        onDone: () => Navigator.popUntil(
          context,
          (route) => widget.returnRouteName == null ? route.isFirst : route.settings.name == widget.returnRouteName,
        ),
        duration: chronometer?.value,
      );
    }
    return QuestionDisplay(
      key: ValueKey('question-${answers.length}'),
      questions: widget.questions,
      answers: answers,
      chronometer: chronometer,
      onAnswerSubmitted: (answer) {
        // Ignore repeated taps on the outgoing question during the transition.
        if (answers.length == answersController.answerCount) {
          answersController.verifyAndAddAnswer(answer, widget.questions[answers.length]);
        }
      },
      onCancel: onCancel,
    );
  }

  /// Confirms both the close button and system back during a series.
  Future<void> onCancel() async {
    final bool? confirmed = await showAppDialog<bool>(
      context: context,
      title: const Text('Série en cours'),
      body: const Text('Veux-tu arrêter maintenant ?'),
      actions: [
        FButton(
          variant: .outline,
          onPress: () => Navigator.pop(context, false),
          child: const Text('Non'),
        ),
        FButton(
          onPress: () => Navigator.pop(context, true),
          child: const Text('Oui'),
        ),
      ],
    );
    if (confirmed == true && mounted) {
      Navigator.pop(context);
    }
  }

  /// Called when the answers change.
  Future<void> onAnswersChanged() async {
    if (!answersController.isFinished) {
      return;
    }
    chronometer?.stop();
    if (widget.preview) {
      return;
    }
    final List<Answer<Object?>> answers = answersController.answers;
    final int correctAnswers = answers.correctAnswers;
    // A daily revision counts as one series, but each chapter keeps its own result.
    final Map<String, List<Answer<Object?>>> byChapter = {};
    for (final (index, question) in widget.questions.indexed) {
      if (question is ChapterQuestionContext) {
        byChapter.putIfAbsent(question.question.chapterId, () => []).add(answers[index]);
      }
    }
    final Map<Chapter, ScoreTier> results = {
      for (final Chapter chapter in ref.read(chapterListProvider).value ?? const <Chapter>[])
        if (byChapter[chapter.id] case final result?) chapter: ScoreTier.of(result.correctAnswers, result.length),
    };
    await Future.wait([
      ref.read(flameScoreProvider.notifier).onQuestionsFinished(correctAnswers),
      ref.read(clapScoreProvider.notifier).onQuestionsFinished(correctAnswers),
      ref.read(statsProvider.notifier).onQuestionsFinished(),
      if (results.isNotEmpty) ref.read(currentGradeMemorizationLevelProvider.notifier).onQuestionsFinished(results),
    ]);
  }
}
