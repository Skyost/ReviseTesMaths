import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';

/// The title of a bottom sheet, in the font of the logo.
class SheetTitle extends StatelessWidget {
  /// The title.
  final String text;

  /// Creates a new sheet title instance.
  const SheetTitle(
    this.text, {
    super.key,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: kSeparatorSize),
    child: Text(
      text,
      style: context.palette.byGrade
          ? context.theme.typography.display.xl.copyWith(fontWeight: .w800)
          : TextStyle(
              fontFamily: kDisplayFontFamily,
              fontSize: 28,
              height: 1.3,
              letterSpacing: 0.5,
              color: context.theme.colors.foreground,
            ),
    ),
  );
}

/// A titled group of controls that are not tiles, styled like the label of a tile group.
class SheetSection extends StatelessWidget {
  /// The title.
  final String title;

  /// The controls.
  final Widget child;

  /// Creates a new sheet section instance.
  const SheetSection({
    super.key,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: kLabelSpacing,
    children: [
      Text(
        title,
        style: context.palette.byGrade
            ? context.theme.typography.display.lg.copyWith(fontWeight: .w700)
            : TextStyle(
                fontFamily: kDisplayFontFamily,
                fontSize: kSectionTitleFontSize,
                height: 1.3,
                letterSpacing: 0.5,
                color: context.theme.colors.foreground,
              ),
      ),
      child,
    ],
  );
}
