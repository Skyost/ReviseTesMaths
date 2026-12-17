import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';

/// Shows whether a chapter needs a revision. The state is written or drawn, so it does not rely on color alone.
class MemorizationChipWidget extends StatelessWidget {
  /// Whether a revision is needed.
  final bool? needsRevision;

  /// Creates a new memorization chip instance.
  const MemorizationChipWidget({
    super.key,
    this.needsRevision = false,
  });

  /// Creates a new memorization chip instance according to the given [memorizationLevel].
  MemorizationChipWidget.fromMemorizationLevel({
    Key? key,
    required MemorizationLevel? memorizationLevel,
  }) : this(
         key: key,
         needsRevision: memorizationLevel?.isDue,
       );

  @override
  Widget build(BuildContext context) {
    AppPalette palette = context.palette;
    return switch (needsRevision) {
      null => const SizedBox.shrink(),
      false => Icon(
        FLucideIcons.check,
        size: 18,
        color: palette.right,
        semanticLabel: 'Révisé récemment',
      ),
      true => Transform.rotate(
        angle: -0.035,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.wrongBackground,
            border: Border.all(color: palette.wrong, width: 1.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            child: Text(
              'À revoir',
              style: context.theme.typography.body.xs.copyWith(
                color: palette.wrong,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                height: 1.3,
              ),
            ),
          ),
        ),
      ),
    };
  }
}
