import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:jovial_svg/jovial_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/settings/enable_scores.dart';
import 'package:revise_tes_maths/pages/questions/answers_review.dart';
import 'package:revise_tes_maths/utils/utils.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/image_with_halftone_background.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/score_badge.dart';

/// Displayed when there is no more question to show.
class EndOfQuestions extends ConsumerWidget {
  /// The questions.
  final List<QuestionContext> questions;

  /// The answers.
  final List<Answer> answers;

  /// The callback to call when the done button is pressed.
  final VoidCallback onDone;

  /// The duration, if any.
  final Duration? duration;

  /// Creates a new question widget.
  const EndOfQuestions({
    super.key,
    required this.questions,
    required this.answers,
    required this.onDone,
    this.duration,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool enableScores = ref.watch(enableScoresSettingsEntryProvider).value == true;
    ScoreData? flames = ref.watch(flameScoreProvider).value;
    ScoreData? claps = ref.watch(clapScoreProvider).value;
    return AppScaffold(
      header: const FHeader.nested(
        title: Text('Fin des questions'),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
          child: ImageWithHalftoneBackground(
            readImage: () => ScalableImage.fromSIAsset(rootBundle, 'assets/images/checkmark.si'),
            backgroundColor: color.shade200,
          ),
        ),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(
                text: 'Tu as obtenu ',
              ),
              TextSpan(
                text: '$_correctAnswers',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const TextSpan(
                text: ' sur ',
              ),
              TextSpan(
                text: '${answers.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (duration == null)
                const TextSpan(
                  text: '.',
                )
              else ...[
                const TextSpan(
                  text: ' en ',
                ),
                TextSpan(
                  text: duration!.hms,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const TextSpan(
                  text: '.',
                ),
              ],
            ],
          ),
          textAlign: TextAlign.center,
        ),
        if (enableScores)
          Padding(
            padding: const EdgeInsets.only(top: kSeparatorSize),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: kSeparatorSize,
              runSpacing: kSeparatorSize,
              children: [
                if (flames != null)
                  ScoreBadgeWidget(
                    score: flames,
                  ),
                if (claps != null)
                  ScoreBadgeWidget(
                    score: claps,
                  ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: kSeparatorSize),
          child: createDescription(context),
        ),
        Padding(
          padding: const EdgeInsets.only(top: kSeparatorSize * 2),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: kSeparatorSize,
            runSpacing: kSeparatorSize,
            children: [
              IntrinsicWidth(
                child: FButton(
                  prefix: const Icon(FLucideIcons.messageCircleWarning),
                  variant: .outline,
                  onPress: () => AnswersReview.show(context, questions, answers),
                  child: const Text('Voir la correction'),
                ),
              ),
              IntrinsicWidth(
                child: FButton(
                  prefix: const Icon(FLucideIcons.checkCheck),
                  onPress: onDone,
                  child: const Text('Terminer'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Creates the description widget.
  Widget createDescription(BuildContext context) {
    double score = _correctAnswers / answers.length;
    Color color = this.color;
    if (score < 0.25) {
      return Text(
        'Il reste un peu de travail... 😬',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: color,
        ),
      );
    } else if (score < 0.5) {
      return Text(
        'Un peu juste, mais on touche au but ! 😉',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: color,
        ),
      );
    } else if (score < 0.75) {
      return Text(
        'Pas mal ! 🙂',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: color,
        ),
      );
    } else {
      return Text(
        'Excellent ! 😎',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: color,
        ),
      );
    }
  }

  /// Returns the correct answers color.
  MaterialColor get color {
    double score = _correctAnswers / answers.length;
    if (score < 0.25) {
      return Colors.red;
    } else if (score < 0.5) {
      return Colors.orange;
    } else if (score < 0.75) {
      return Colors.green;
    } else {
      return Colors.teal;
    }
  }

  /// Returns the correct answers count.
  int get _correctAnswers => answers.correctAnswers;
}
