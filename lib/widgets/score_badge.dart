import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/widgets/animations/counter.dart';

/// A widget that displays a score badge.
class ScoreBadgeWidget extends StatelessWidget {
  /// The score to display.
  final ScoreData score;

  /// Creates a new score badge widget instance.
  const ScoreBadgeWidget({
    super.key,
    required this.score,
  });

  @override
  Widget build(BuildContext context) => FBadge(
    style: FBadgeStyle.secondary(),
    child: AnimatedFlipCounter(
      value: score.value,
      suffix: ' ${score.emoji}',
    ),
  );
}
