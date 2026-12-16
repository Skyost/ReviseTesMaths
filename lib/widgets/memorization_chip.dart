import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';

/// A chip representing a memorization level.
class MemorizationChipWidget extends StatelessWidget {
  /// Whether a revision is needed.
  final bool? needsRevision;

  /// The radius of the chip.
  final double radius;

  /// Creates a new memorization chip instance.
  const MemorizationChipWidget({
    super.key,
    this.needsRevision = false,
    this.radius = 6,
  });

  /// Creates a new memorization chip instance according to the given [memorizationLevel].
  MemorizationChipWidget.fromMemorizationLevel({
    Key? key,
    required MemorizationLevel? memorizationLevel,
    double radius = 6,
  }) : this(
         key: key,
         needsRevision: memorizationLevel?.isDue,
         radius: radius,
       );

  @override
  Widget build(BuildContext context) => needsRevision == null
      ? const SizedBox.shrink()
      : Container(
          height: radius,
          width: radius,
          decoration: BoxDecoration(
            color: needsRevision! ? context.theme.colors.error : Colors.teal,
            borderRadius: BorderRadius.circular(radius),
          ),
          child: const SizedBox.expand(),
        );
}
