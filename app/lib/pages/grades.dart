import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/grade.dart';

/// The grade picker page.
class GradePickerPage extends ConsumerStatefulWidget {
  /// The route name.
  static const String routeName = '/grades';

  /// Creates a new grade page.
  const GradePickerPage({
    super.key,
  });

  @override
  ConsumerState<GradePickerPage> createState() => _GradePickerPageState();
}

/// Keeps the picker open until the selected grade is available offline.
class _GradePickerPageState extends ConsumerState<GradePickerPage> {
  /// The grade currently being downloaded, if any.
  Grade? downloading;

  /// The grade for which the last download failed.
  Grade? failed;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Grade>> grades = ref.watch(gradeListProvider);
    return PopScope(
      canPop: downloading == null,
      child: AppScaffold(
        header: FHeader.nested(
          prefixes: [
            FHeaderAction.back(
              onPress: downloading == null ? () => Navigator.pop(context) : null,
            ),
          ],
          title: const Text('Choisis ta classe'),
        ),
        scrollableWidgetBuilder: scrollableWidgetWithRefreshIndicator(
          onRefresh: () async {
            if (downloading == null) {
              await ref.read(gradeListProvider.notifier).refreshGrades();
            }
          },
        ),
        children: buildAppScaffoldChildrenFromAsyncValue(
          context: context,
          value: grades,
          builder: createBodyWidgets,
          onRetryPressed: ref.read(gradeListProvider.notifier).refreshGrades,
        ),
      ),
    );
  }

  /// Creates the body widgets: the grades on two columns, or three on wide screens.
  List<Widget> createBodyWidgets(BuildContext context, List<Grade> grades) {
    final Grade? current = ref.watch(currentGradeProvider).value;
    return [
      LayoutBuilder(
        builder: (context, constraints) {
          final int columns = constraints.maxWidth < 600 ? 2 : 3;
          return Column(
            spacing: kSeparatorSize * 2,
            children: [
              for (int row = 0; row < grades.length; row += columns)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: kSeparatorSize * 1.5,
                    children: [
                      for (int i = row; i < row + columns; i++)
                        Expanded(
                          child: i < grades.length
                              ? _GradeCard(
                                  grade: grades[i],
                                  current: grades[i].id == current?.id,
                                  downloading: downloading == grades[i],
                                  failed: failed == grades[i],
                                  onPress: downloading == null ? () => selectGrade(grades[i]) : null,
                                )
                              : const SizedBox.shrink(),
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: kSeparatorSize,
        children: [
          Icon(FLucideIcons.wifiOff, size: 16, color: context.theme.colors.mutedForeground),
          Flexible(
            child: Text(
              'Une fois téléchargées, les questions restent disponibles hors ligne.',
              style: context.theme.typography.body.xs.copyWith(color: context.theme.colors.mutedForeground),
            ),
          ),
        ],
      ),
    ];
  }

  /// Only report a successful selection once all chapters and questions are saved.
  Future<void> selectGrade(Grade grade) async {
    setState(() {
      downloading = grade;
      failed = null;
    });
    final bool success = await ref.read(currentGradeProvider.notifier).changeGrade(grade);
    if (!mounted) {
      return;
    }
    if (success) {
      Navigator.pop(context, grade);
    } else {
      setState(() {
        downloading = null;
        failed = grade;
      });
    }
  }
}

/// A grade, drawn as a comic panel. The current grade wears a yellow sticker.
class _GradeCard extends StatelessWidget {
  /// The grade.
  final Grade grade;

  /// Whether it is the current grade.
  final bool current;

  /// Whether its questions are being downloaded.
  final bool downloading;

  /// Whether the last download failed.
  final bool failed;

  /// Selects the grade, or `null` while another grade is being downloaded.
  final VoidCallback? onPress;

  /// Creates a new grade card instance.
  const _GradeCard({
    required this.grade,
    required this.current,
    required this.downloading,
    required this.failed,
    required this.onPress,
  });

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextStyle small = context.theme.typography.body.xs.copyWith(color: context.theme.colors.mutedForeground, fontWeight: FontWeight.w700);
    final BorderRadius radius = BorderRadius.circular(kLargeRadius);
    return Semantics(
      button: true,
      selected: current,
      child: FTappable(
        onPress: onPress,
        builder: (context, states, child) => Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: context.theme.colors.card,
                  shape: RoundedRectangleBorder(borderRadius: radius),
                  shadows: palette.shadow(states.contains(FTappableVariant.pressed) ? 1 : (current ? 5 : 3)),
                ),
              ),
            ),
            child!,
            // The outline is drawn over the illustration, which would otherwise hide its top.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: RoundedRectangleBorder(
                      side: current && !palette.neoBrutalism ? BorderSide(color: context.theme.colors.primary, width: 2) : palette.side,
                      borderRadius: radius,
                    ),
                  ),
                ),
              ),
            ),
            if (current && !palette.neoBrutalism)
              Positioned(
                top: 8,
                right: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: context.theme.colors.card),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(FLucideIcons.circleCheck, size: 20, color: context.theme.colors.primary, semanticLabel: 'Ma classe'),
                  ),
                ),
              )
            else if (current)
              Positioned(
                top: -10,
                right: -6,
                child: Transform.rotate(
                  angle: 0.09,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: AppPalette.sun,
                      shape: RoundedRectangleBorder(
                        side: const BorderSide(color: AppPalette.ink, width: 2),
                        borderRadius: BorderRadius.circular(kSmallRadius),
                      ),
                      shadows: const [BoxShadow(color: AppPalette.ink, offset: Offset(2, 2))],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: kTinySpacing,
                        children: [
                          const Icon(FLucideIcons.check, size: 14, color: AppPalette.ink),
                          Text(
                            'Ma classe',
                            style: small.copyWith(color: AppPalette.ink, fontWeight: FontWeight.w900, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: radius.topLeft),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(border: Border(bottom: palette.side)),
                child: GradeWidget(grade: grade, height: 96),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(grade.name, style: context.theme.typography.body.md.copyWith(fontWeight: palette.strong, height: 1.25)),
                  if (downloading)
                    Row(
                      spacing: kSmallSpacing,
                      children: [
                        const FCircularProgress(style: .delta(iconStyle: .delta(size: 14))),
                        Flexible(child: Text('Téléchargement…', style: small)),
                      ],
                    )
                  else if (failed) ...[
                    Text('Téléchargement impossible. Vérifie ta connexion.', style: small.copyWith(color: palette.wrong)),
                    Text(
                      'Réessayer',
                      style: small.copyWith(color: context.theme.colors.foreground, fontWeight: FontWeight.w900, decoration: TextDecoration.underline),
                    ),
                  ] else
                    Text('${grade.chapterCount} chapitres', style: small),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
