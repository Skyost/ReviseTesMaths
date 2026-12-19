import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';

/// The welcome screen wordmark, with a single-line version for the home header.
class AppTitle extends StatelessWidget {
  final bool compact;

  const AppTitle({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = compact
        ? DefaultTextStyle.of(context).style
        : palette.byGrade
        ? context.theme.typography.display.xl2.copyWith(fontWeight: .w800)
        : TextStyle(fontFamily: kDisplayFontFamily, fontSize: 44, letterSpacing: 0.5, color: context.theme.colors.foreground);
    const name = 'Révise tes maths !';
    Widget title = const Text(name);
    if (!palette.byGrade) {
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
          style: style.copyWith(height: palette.byGrade ? null : 1),
          child: title,
        ),
      ),
    );
  }
}
