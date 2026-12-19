import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/sticker.dart';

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
    final AppPalette palette = context.palette;
    return switch (needsRevision) {
      null => const SizedBox.shrink(),
      final bool due when palette.original => Semantics(
        label: due ? 'À revoir' : 'Révisé récemment',
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: due ? palette.due : palette.right, shape: BoxShape.circle),
        ),
      ),
      false => Icon(
        palette.modern ? FLucideIcons.circleCheck : FLucideIcons.check,
        size: 18,
        color: palette.right,
        semanticLabel: 'Révisé récemment',
      ),
      true => Sticker(
        label: 'À revoir',
        icon: palette.modern ? FLucideIcons.clock3 : null,
        color: palette.due,
        background: palette.dueBackground,
        angle: -0.035,
      ),
    };
  }
}
