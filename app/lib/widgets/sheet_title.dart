import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';

/// The title of a bottom sheet.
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
      style: context.theme.typography.display.xl2.copyWith(
        fontWeight: FontWeight.bold,
        color: context.theme.colors.foreground,
        height: 1.5,
      ),
    ),
  );
}
