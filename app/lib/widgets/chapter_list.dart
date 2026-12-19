import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/memorization_chip.dart';
import 'package:revise_tes_maths/widgets/tiles.dart';

/// Lists the chapters of the current grade.
class ChapterList extends StatelessWidget {
  /// The chapters.
  final List<Chapter> chapters;

  /// The memorization level of each chapter, if enabled.
  final Map<String, MemorizationLevel>? levels;

  /// Called when a chapter is selected, or `null` to disable the list.
  final ValueChanged<Chapter>? onSelect;

  /// Creates a new chapter list instance.
  const ChapterList({super.key, required this.chapters, required this.levels, required this.onSelect});

  @override
  Widget build(BuildContext context) => FTileGroup(
    label: const Text('Entraînement spécifique'),
    children: [
      for (final chapter in chapters)
        NavigationTile(
          prefix: AccentIcon(child: ChapterIcon(chapter.iconCodePoint)),
          // The degree may be the only difference between two chapter names.
          title: Text(chapter.name, softWrap: true, maxLines: 4),
          details: MemorizationChipWidget.fromMemorizationLevel(memorizationLevel: levels?.of(chapter)),
          onPress: onSelect == null ? null : () => onSelect!(chapter),
        ),
    ],
  );
}

/// Gives a leading icon a tinted background in the modern style.
class AccentIcon extends StatelessWidget {
  /// The icon that inherits the current accent color.
  final Widget child;

  /// Wraps [child] in the icon treatment for the current interface.
  const AccentIcon({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!context.palette.modern) {
      return child;
    }
    final FColors colors = context.theme.colors;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: colors.secondary, borderRadius: BorderRadius.circular(kSmallRadius)),
      child: IconTheme(
        data: IconThemeData(size: 17, color: colors.secondaryForeground),
        child: child,
      ),
    );
  }
}

/// The API supplies Lucide code points at runtime. Use a separate text font
/// so Flutter can still tree-shake the static icons bundled with Forui.
class ChapterIcon extends StatelessWidget {
  /// The Lucide glyph identifier supplied by the chapter metadata.
  final int codePoint;

  /// Displays the chapter glyph using the surrounding icon theme.
  const ChapterIcon(this.codePoint, {super.key});

  @override
  Widget build(BuildContext context) {
    final IconThemeData theme = IconTheme.of(context);
    return Text(
      String.fromCharCode(codePoint),
      textScaler: TextScaler.noScaling,
      semanticsLabel: '',
      style: TextStyle(
        inherit: false,
        package: 'lucide_flutter',
        fontFamily: 'LucideIcons',
        fontSize: theme.size,
        color: theme.color,
        height: 1,
      ),
    );
  }
}
