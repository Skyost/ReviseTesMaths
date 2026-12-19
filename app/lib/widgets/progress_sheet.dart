import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/settings/settings.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/app_sheet.dart';
import 'package:revise_tes_maths/widgets/hint_text.dart';
import 'package:revise_tes_maths/widgets/memorization_chip.dart';
import 'package:revise_tes_maths/widgets/score_badge.dart';

/// Only display scores once the preferences and the current grade are available.
final Provider<({ClapScoreData? claps, FlameScoreData? flames})> _scoresProvider = Provider.autoDispose((ref) {
  final enabled = ref.watch(enableScoresSettingsEntryProvider).value == true;
  final FlameScoreData? flames = enabled ? ref.watch(flameScoreProvider).value : null;
  final ClapScoreData? claps = enabled ? ref.watch(clapScoreProvider).value : null;
  return (flames: flames, claps: claps != null && claps.value >= 0 ? claps : null);
});

/// The same counters open the progress sheet from the home and results screens.
class ScoreBadges extends ConsumerWidget {
  /// Whether the counters must share the header width with the title.
  final bool compact;

  /// Shows the available counters and opens their explanations on tap.
  const ScoreBadges({super.key, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:FlameScoreData? flames, :ClapScoreData? claps) = ref.watch(_scoresProvider);
    if (flames == null && claps == null) {
      return const SizedBox.shrink();
    }
    final badges = [
      if (flames != null) ScoreBadgeWidget(score: flames),
      if (claps != null) ScoreBadgeWidget(score: claps),
    ];
    return FTappable(
      semanticsHint: 'Comprendre les scores et les pastilles',
      onPress: () => showProgressSheet(context),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: 48, maxWidth: compact ? MediaQuery.sizeOf(context).width * 0.44 : double.infinity),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(spacing: compact ? kSmallSpacing : kSeparatorSize, children: badges),
        ),
      ),
    );
  }
}

/// Explains the indicators displayed in the home header and next to each chapter.
Future<void> showProgressSheet(BuildContext context) => showAppSheet<void>(
  context,
  fitContent: true,
  builder: (controller) => Consumer(
    builder: (context, ref, _) {
      final (:FlameScoreData? flames, :ClapScoreData? claps) = ref.watch(_scoresProvider);
      // At large text sizes, let the explanation use the entire row below the badge.
      final bool stacked = MediaQuery.textScalerOf(context).scale(16) * 20 > MediaQuery.sizeOf(context).width;
      FTile indicator(Widget badge, String title, String explanation) => FTile(
        suffix: stacked ? null : badge,
        title: DefaultTextStyle(
          style: context.theme.typography.body.md,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: kTinySpacing,
            children: [
              if (stacked) badge,
              Text(title, style: TextStyle(fontWeight: context.palette.strong)),
              HintText(explanation),
            ],
          ),
        ),
      );
      return AppSheet(
        spacing: kSeparatorSize * 2.5,
        controller: controller,
        title: 'Ta progression',
        action: FButton(onPress: () => Navigator.pop(context), child: const Text('Compris')),
        children: [
          FTileGroup(
            label: const Text('Scores'),
            children: [
              indicator(
                flames == null ? const Text(FlameScore.emoji) : ScoreBadgeWidget(score: flames),
                'Jours de suite',
                'Termine une série par jour pour garder ta flamme.',
              ),
              indicator(
                claps == null ? const Text(ClapScore.emoji) : ScoreBadgeWidget(score: claps),
                'Bonnes réponses',
                'Tu gagnes un applaudissement par bonne réponse.',
              ),
            ],
          ),
          FTileGroup(
            label: const Text('Pastilles de mémorisation'),
            children: [
              indicator(
                const MemorizationChipWidget(),
                'Révisé récemment',
                'Tu peux passer à un autre chapitre.',
              ),
              indicator(
                const MemorizationChipWidget(needsRevision: true),
                'Révision conseillée',
                'C’est le bon moment pour refaire une série.',
              ),
            ],
          ),
          const HintText('Tes résultats déterminent quand revoir chaque chapitre. Sans pastille, il reste à découvrir.'),
        ],
      );
    },
  ),
);
