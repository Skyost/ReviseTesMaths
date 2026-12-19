import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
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
  Widget build(BuildContext context) => Text(
    text,
    style: switch (context.palette.style) {
      .neoBrutalism => TextStyle(
        fontFamily: kDisplayFontFamily,
        fontSize: 28,
        height: 1.3,
        letterSpacing: 0.5,
        color: context.theme.colors.foreground,
      ),
      .modern => context.theme.typography.display.xl.copyWith(fontWeight: .w800),
      .original => context.theme.typography.display.xl2.copyWith(fontWeight: .w700),
    },
  );
}
