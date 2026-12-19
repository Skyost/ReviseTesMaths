import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/animations/rainbow_text.dart';

/// The welcome screen wordmark, with a single-line version for the home header.
class AppTitle extends StatelessWidget {
  /// Whether to fit the title on one line in the home header.
  final bool compact;

  /// Creates the app title for the welcome screen or the home header.
  const AppTitle({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextStyle style = compact
        ? DefaultTextStyle.of(context).style
        : switch (palette.style) {
            .neoBrutalism => TextStyle(fontFamily: kDisplayFontFamily, fontSize: 44, letterSpacing: 0.5, color: context.theme.colors.foreground),
            .modern => context.theme.typography.display.xl2.copyWith(fontWeight: .w800),
            .original => context.theme.typography.display.xl4.copyWith(fontWeight: .w700),
          };
    const name = 'Révise tes maths !';
    Widget title = const Text(name);
    if (palette.original && !compact) {
      title = const Row(mainAxisSize: MainAxisSize.min, children: [Text('Révise tes '), RainbowText('maths'), Text(' !')]);
    } else if (palette.neoBrutalism) {
      const first = Text('Révise tes');
      final last = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: compact ? kSmallSpacing : kSeparatorSize,
        children: [
          Transform.rotate(
            angle: -0.04,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: AppPalette.sun,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: palette.line, width: compact ? 1.5 : 2.5),
                  borderRadius: BorderRadius.circular(compact ? 6 : kSmallRadius),
                ),
                shadows: palette.shadow(compact ? 2 : 4),
              ),
              child: Padding(
                padding: compact ? const EdgeInsets.fromLTRB(5, 3, 5, 0) : const EdgeInsets.fromLTRB(10, 6, 10, 0),
                child: const Text('maths', style: TextStyle(color: AppPalette.ink)),
              ),
            ),
          ),
          const Text('!'),
        ],
      );
      title = compact ? Row(mainAxisSize: MainAxisSize.min, spacing: kSmallSpacing, children: [first, last]) : Column(mainAxisSize: MainAxisSize.min, children: [first, last]);
    }
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: compact ? AlignmentDirectional.centerStart : Alignment.center,
        child: DefaultTextStyle(
          style: style.copyWith(height: palette.neoBrutalism ? 1 : null),
          child: title,
        ),
      ),
    );
  }
}
