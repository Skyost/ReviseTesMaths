import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/model/scores/score.dart';

/// A widget that displays a score badge. A new value slides in from below.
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
    variant: .secondary,
    child: ClipRect(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) => SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: Text(
          '${score.value} ${score.emoji}',
          key: ValueKey(score.value),
        ),
      ),
    ),
  );
}
