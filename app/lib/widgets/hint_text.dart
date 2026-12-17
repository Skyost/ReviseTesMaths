import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// A secondary text, such as a hint or a caption, in the muted color.
class HintText extends StatelessWidget {
  /// The text.
  final String text;

  /// Whether to use the extra small size, for captions and links.
  final bool small;

  /// The text alignment.
  final TextAlign? textAlign;

  /// Creates a new hint text instance.
  const HintText(
    this.text, {
    super.key,
    this.small = false,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: (small ? context.theme.typography.body.xs : context.theme.typography.body.sm).copyWith(
      color: context.theme.colors.mutedForeground,
    ),
    textAlign: textAlign,
  );
}
