import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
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
    final AppPalette palette = context.palette;
    final dueText = palette.dark ? const Color(0xFFFFC67C) : const Color(0xFF904300);
    return switch (needsRevision) {
      null => const SizedBox.shrink(),
      final bool due when palette.original => Semantics(
        label: due ? 'À revoir' : 'Révisé récemment',
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: due ? palette.wrong : palette.right, shape: BoxShape.circle),
        ),
      ),
      false => Icon(
        palette.modern ? FLucideIcons.circleCheck : FLucideIcons.check,
        size: 18,
        color: palette.right,
        semanticLabel: 'Révisé récemment',
      ),
      true when palette.modern => Container(
        decoration: ShapeDecoration(color: palette.dark ? const Color(0xFF422F20) : const Color(0xFFFFF1DF), shape: const StadiumBorder()),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: kTinySpacing,
          children: [
            Icon(FLucideIcons.clock3, size: 13, color: dueText),
            Text(
              'À revoir',
              style: context.theme.typography.body.xs.copyWith(color: dueText, fontSize: 11, fontWeight: .w700),
            ),
          ],
        ),
      ),
      true => Transform.rotate(
        angle: -0.035,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.wrongBackground,
            border: Border.all(color: palette.wrong, width: 1.5),
            borderRadius: BorderRadius.circular(kSmallRadius),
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
