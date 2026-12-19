import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';

/// A short label on a colored background, slightly tilted like a sticker in the neo-brutalism style.
class Sticker extends StatelessWidget {
  /// The label.
  final String label;

  /// The leading icon, if any.
  final IconData? icon;

  /// The text and icon color.
  final Color color;

  /// The background color.
  final Color background;

  /// The angle of the neo-brutalism style, in radians.
  final double angle;

  /// Whether the sticker casts a shadow in the neo-brutalism style.
  final bool raised;

  /// Creates a new sticker instance.
  const Sticker({
    super.key,
    required this.label,
    this.icon,
    required this.color,
    required this.background,
    this.angle = 0,
    this.raised = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool comic = context.palette.neoBrutalism;
    return Transform.rotate(
      angle: comic ? angle : 0,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: background,
          shape: RoundedRectangleBorder(
            side: comic ? BorderSide(color: color, width: raised ? 2 : 1.5) : BorderSide.none,
            borderRadius: BorderRadius.circular(kSmallRadius),
          ),
          shadows: comic && raised ? [BoxShadow(color: color, offset: const Offset(2, 2))] : null,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: kTinySpacing,
            children: [
              if (icon != null) Icon(icon, size: 14, color: color),
              Text(
                label,
                style: context.theme.typography.body.xs.copyWith(color: color, fontSize: 12, fontWeight: context.palette.strong, height: 1.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
