import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/score_tier.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/settings/enable_scores.dart';
import 'package:revise_tes_maths/pages/questions/answers_review.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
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
    final byGrade = context.palette.byGrade;
    final errors = answers.length - _correctAnswers;
    return AppScaffold(
      header: const FHeader.nested(
        title: Text('Fin des questions'),
      ),
      children: [
        ImageWithHalftoneBackground(
          asset: 'assets/images/checkmark.svg',
          backgroundColor: byGrade ? context.palette.action : tier.color,
          // On short screens, the illustration shrinks so that the buttons stay visible.
          backgroundMaxWidth: math.min(300, MediaQuery.sizeOf(context).height * 0.3),
          imageMaxWidth: math.min(170, MediaQuery.sizeOf(context).height * 0.17),
        ),
        Column(
          spacing: kSeparatorSize,
          children: [
            _Score(correct: _correctAnswers, total: answers.length, duration: duration),
            if (byGrade)
              Text(
                tier.message,
                textAlign: TextAlign.center,
                style: context.theme.typography.display.xl.copyWith(fontWeight: .w800),
              )
            else
              Transform.rotate(
                angle: -0.05,
                child: Text(
                  tier.message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: kHandwritingFontFamily,
                    fontWeight: FontWeight.w700,
                    fontSize: 30,
                    height: 1.2,
                    color: context.palette.margin,
                  ),
                ),
              ),
            if (enableScores)
              Wrap(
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
          ],
        ),
        // The correction comes first when there is something to review.
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: kSeparatorSize * 1.5,
          children: [
            for (bool review in errors > 0 ? [true, false] : [false, true])
              if (review)
                FButton(
                  prefix: const Icon(FLucideIcons.messageCircleWarning),
                  variant: errors > 0 ? .primary : .outline,
                  onPress: () => AnswersReview.show(context, questions, answers),
                  child: const Text('Voir la correction'),
                )
              else
                FButton(
                  prefix: const Icon(FLucideIcons.checkCheck),
                  variant: errors > 0 ? .outline : .primary,
                  onPress: onDone,
                  child: const Text('Terminer'),
                ),
          ],
        ),
      ],
    );
  }

  /// Returns the tier of the series.
  ScoreTier get tier => ScoreTier.of(_correctAnswers, answers.length);

  /// Returns the correct answers count.
  int get _correctAnswers => answers.correctAnswers;
}

/// The result, written like the title of a comic, then the duration of the series.
class _Score extends StatelessWidget {
  /// The number of correct answers.
  final int correct;

  /// The number of questions.
  final int total;

  /// The duration of the series, if any.
  final Duration? duration;

  /// Creates a new score instance.
  const _Score({
    required this.correct,
    required this.total,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    String sentence = 'Tu as obtenu $correct sur $total${duration == null ? '' : ' en ${duration!.hms}'}.';
    final byGrade = context.palette.byGrade;
    TextStyle display = byGrade ? context.theme.typography.display.xl.copyWith(fontWeight: .w800, height: 1) : TextStyle(fontFamily: kDisplayFontFamily, color: context.theme.colors.foreground, height: 1);
    return Semantics(
      label: sentence,
      excludeSemantics: true,
      child: Column(
        spacing: kSeparatorSize,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: kSmallSpacing,
              children: [
                if (byGrade)
                  Text('$correct', style: display.copyWith(fontSize: 78, color: context.theme.colors.primary))
                else
                  Stack(
                    children: [
                      // The outline and the shadow are drawn under the yellow letters.
                      Text(
                        '$correct',
                        style: display.copyWith(
                          fontSize: 96,
                          foreground: Paint()
                            ..style = PaintingStyle.stroke
                            ..strokeWidth = 8
                            ..strokeJoin = StrokeJoin.round
                            ..color = AppPalette.ink,
                          shadows: const [Shadow(color: AppPalette.ink, offset: Offset(5, 5))],
                        ),
                      ),
                      Text('$correct', style: display.copyWith(fontSize: 96, color: AppPalette.sun)),
                    ],
                  ),
                Text('/$total', style: display.copyWith(fontSize: 36)),
              ],
            ),
          ),
          if (duration != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: kSmallSpacing,
              children: [
                Icon(FLucideIcons.timer, size: 18, color: context.theme.colors.mutedForeground),
                Text(
                  duration!.hms,
                  style: context.theme.typography.body.md.copyWith(fontWeight: FontWeight.w800, color: context.theme.colors.mutedForeground),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
