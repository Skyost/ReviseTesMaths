import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';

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
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: palette.original ? palette.raised : context.theme.colors.card,
        shape: StadiumBorder(side: palette.side),
        shadows: palette.shadow(2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        child: ClipRect(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => SlideTransition(
              position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Text(
              '${score.value}\u00A0${score.emoji}',
              key: ValueKey(score.value),
              style: context.theme.typography.body.xs.copyWith(fontWeight: palette.strong, height: 1.3),
            ),
          ),
        ),
      ),
    );
  }
}
