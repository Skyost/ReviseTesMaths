import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/stats.dart';
import 'package:revise_tes_maths/pages/home.dart';
import 'package:revise_tes_maths/pages/questions/answers_controller.dart';
import 'package:revise_tes_maths/pages/questions/end.dart';
import 'package:revise_tes_maths/pages/questions/question_display.dart';
import 'package:revise_tes_maths/utils/utils.dart';
import 'package:revise_tes_maths/widgets/app_dialog.dart';
import 'package:revise_tes_maths/widgets/countup.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';

/// The questions page.
class QuestionsPage extends ConsumerStatefulWidget {
  /// The route name.
  static const String routeName = '/questions';

  /// The questions argument.
  static const String questionsArgument = 'questions';

  /// The enable counter argument.
  static const String enableCounterArgument = 'enableCounter';

  /// The return route argument.
  static const String returnRouteNameArgument = 'returnRouteName';

  /// The questions to display.
  final List<QuestionContext> questions;

  /// Whether to enable the countdown.
  final bool enableCounter;

  /// The route to go back to once the series is over.
  final String returnRouteName;

  /// Creates a new questions page.
  const QuestionsPage({
    super.key,
    required this.questions,
    this.enableCounter = false,
    this.returnRouteName = HomePage.routeName,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _QuestionsPageState();
}

/// The questions page state.
class _QuestionsPageState extends ConsumerState<QuestionsPage> {
  /// The answers controller.
  late AnswersController answersController = AnswersController(questionCount: widget.questions.length)..addListener(onAnswersChanged);

  /// The countup controller.
  late CountupController? countupController = widget.enableCounter ? CountupController() : null;

  /// Whether to display a loading indicator.
  bool isLoading = false;

  /// Whether the questions are finished.
  bool isFinished = false;

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (didPop, result) async {
      if (didPop) {
        return;
      }
      bool shouldPop = await onCancel();
      if (context.mounted && shouldPop) {
        Navigator.pop(context, result);
      }
    },
    child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: buildChild(),
    ),
  );

  @override
  void dispose() {
    answersController.dispose();
    countupController?.cancel();
    super.dispose();
  }

  /// Builds the child widget.
  Widget buildChild() {
    List<Answer> answers = answersController.answers;
    if (isFinished) {
      return EndOfQuestions(
        key: const ValueKey('question-end'),
        questions: widget.questions,
        answers: answers,
        onDone: () => Navigator.popUntil(context, ModalRoute.withName(widget.returnRouteName)),
        duration: countupController?.currentDuration,
      );
    }
    return QuestionDisplay(
      key: ValueKey('question-${answers.length}'),
      questions: widget.questions,
      answers: answers,
      countupController: countupController,
      onAnswerSubmitted: (answer) async {
        setState(() => isLoading = true);
        int currentQuestionIndex = answers.length;
        QuestionContext questionContext = widget.questions[currentQuestionIndex];
        await answersController.verifyAndAddAnswer(answer, questionContext);
        setState(() => isLoading = false);
      },
      onCancel: isLoading
          ? null
          : () async {
              if (await onCancel() && mounted) {
                Navigator.pop(context);
              }
            },
    );
  }

  /// Shows the back dialog.
  Future<bool> onCancel() async =>
      (await showAppDialog<bool>(
        context: context,
        title: const Text('Série en cours'),
        body: const Text('Voulez-vous arrêter maintenant ?'),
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
      )) ==
      true;

  /// Called when the answers change.
  Future<void> onAnswersChanged() async {
    if (!mounted) {
      return;
    }
    bool isFinished = answersController.isFinished;
    if (this.isFinished != isFinished) {
      setState(() => this.isFinished = isFinished);
    }
    if (isFinished) {
      countupController?.pause();
      await Future.delayed(const Duration(milliseconds: 200));
      String? chapterId = this.chapterId;
      List<Chapter> chapters = chapterId == null ? [] : await ref.read(chapterListProvider.future);
      Chapter? chapter = chapters.firstWhereOrNull((chapter) => chapter.id == chapterId);
      if (mounted) {
        List<Answer> answers = answersController.answers;
        int correctAnswers = answers.correctAnswers;
        ref.read(flameScoreProvider.notifier).onQuestionsFinished(correctAnswers);
        ref.read(clapScoreProvider.notifier).onQuestionsFinished(correctAnswers);
        ref.read(statsProvider.notifier).onQuestionsFinished();
        if (chapter != null) {
          ref.read(currentGradeMemorizationLevelProvider.notifier).onQuestionsFinished(chapter, answers.length, correctAnswers);
        }
      }
    }
  }

  /// Returns the chapter id, if possible.
  String? get chapterId {
    if (!mounted) {
      return null;
    }
    String? result;
    for (QuestionContext questionContext in widget.questions) {
      if (questionContext is ChapterQuestionContext) {
        String candidate = questionContext.question.chapterId;
        if (result == null) {
          result = candidate;
        } else if (result != candidate) {
          return null;
        }
      }
    }
    return result;
  }
}
