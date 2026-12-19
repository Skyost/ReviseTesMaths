import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/tiles.dart';

/// Invites the student to revise the chapters that are due.
class DailyRevisionCard extends StatelessWidget {
  /// The chapters to revise.
  final List<Chapter> due;

  /// Starts the daily revision, or `null` while a series is loading.
  final VoidCallback? onPress;

  /// Creates a new daily revision card instance.
  const DailyRevisionCard({
    super.key,
    required this.due,
    required this.onPress,
  });

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    if (palette.original) {
      return NavigationTile(
        prefix: const Icon(FLucideIcons.calendarCheck),
        title: const Text('Révision du jour'),
        subtitle: Text(due.length == 1 ? due.single.name : '${due.length} chapitres à revoir', maxLines: 3),
        onPress: onPress,
      );
    }
    final bool modern = palette.modern;
    final TextStyle text = context.theme.typography.body.sm.copyWith(color: palette.onAction, fontWeight: .w700);
    final button = FButton(
      variant: .outline,
      size: .sm,
      mainAxisSize: .min,
      suffix: const Icon(FLucideIcons.arrowRight),
      onPress: onPress,
      child: const Flexible(child: Text("C'est parti !")),
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: modern ? null : palette.action,
        gradient: modern ? LinearGradient(colors: [palette.action, palette.action, Color.lerp(palette.action, const Color(0xFFFFFFFF), 0.26)!], stops: const [0, 0.58, 1]) : null,
        shape: RoundedRectangleBorder(
          side: modern ? BorderSide.none : const BorderSide(color: AppPalette.ink, width: 2),
          borderRadius: BorderRadius.circular(kLargeRadius),
        ),
        shadows: palette.shadow(),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 16),
        child: Row(
          spacing: kSeparatorSize,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Révision du jour',
                    style: modern
                        ? text.copyWith(fontSize: 22, fontWeight: .w800, letterSpacing: -0.8, height: 1.3)
                        : const TextStyle(fontFamily: kDisplayFontFamily, fontSize: 22, height: 1.25, color: AppPalette.ink),
                  ),
                  Text(due.length == 1 ? due.single.name : 'Une série sur les chapitres à revoir.', style: text, maxLines: 3),
                  const SizedBox(height: kSeparatorSize * 1.5),
                  if (modern) button else FTheme(data: appThemes.light, child: button),
                ],
              ),
            ),
            _Sticker(count: due.length),
          ],
        ),
      ),
    );
  }
}

/// A round sticker showing how many chapters are due.
class _Sticker extends StatelessWidget {
  /// The number of chapters.
  final int count;

  /// Creates a new sticker instance.
  const _Sticker({required this.count});

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final bool modern = palette.modern;
    final Color color = modern ? context.theme.colors.primary : AppPalette.ink;
    return Transform.rotate(
      angle: modern ? 0 : 0.1,
      child: Container(
        width: 76,
        height: 76,
        padding: const EdgeInsets.all(kSeparatorSize),
        decoration: ShapeDecoration(
          color: modern ? context.theme.colors.card : const Color(0xFFFFFFFF),
          shape: modern ? const CircleBorder() : const CircleBorder(side: BorderSide(color: AppPalette.ink, width: 2)),
          shadows: modern ? palette.shadow() : const [BoxShadow(color: AppPalette.ink, offset: Offset(3, 3))],
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$count',
                style: modern
                    ? TextStyle(fontSize: 28, fontWeight: .w800, height: 1.1, color: color)
                    : const TextStyle(fontFamily: kDisplayFontFamily, fontSize: 30, height: 1.1, color: AppPalette.ink),
              ),
              Text(
                count == 1 ? 'chapitre' : 'chapitres',
                style: context.theme.typography.body.xs.copyWith(fontSize: 11, fontWeight: FontWeight.w900, color: color, height: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
