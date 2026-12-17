import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/question.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/settings.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/settings/auto_refresh_current_grade.dart';
import 'package:revise_tes_maths/model/settings/enable_memorization_chips.dart';
import 'package:revise_tes_maths/model/settings/enable_scores.dart';
import 'package:revise_tes_maths/model/settings/show_intro.dart';
import 'package:revise_tes_maths/model/stats.dart';
import 'package:revise_tes_maths/pages/about.dart';
import 'package:revise_tes_maths/pages/categories.dart';
import 'package:revise_tes_maths/pages/custom_questions/decks.dart';
import 'package:revise_tes_maths/pages/grades.dart';
import 'package:revise_tes_maths/pages/intro.dart';
import 'package:revise_tes_maths/pages/questions/page.dart';
import 'package:revise_tes_maths/pages/questions/settings.dart';
import 'package:revise_tes_maths/pages/settings.dart';
import 'package:revise_tes_maths/utils/async_read.dart';
import 'package:revise_tes_maths/utils/utils.dart';
import 'package:revise_tes_maths/widgets/app_card.dart';
import 'package:revise_tes_maths/widgets/app_dialog.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/grade.dart';
import 'package:revise_tes_maths/widgets/memorization_chip.dart';
import 'package:revise_tes_maths/widgets/score_badge.dart';
import 'package:url_launcher/url_launcher.dart';

/// The home page.
class HomePage extends ConsumerStatefulWidget {
  /// The route name.
  static const String routeName = '/home';

  /// Creates a new home page instance.
  const HomePage({
    super.key,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _HomePageState();
}

/// The grade page state.
class _HomePageState extends ConsumerState<HomePage> {
  /// Whether to display a loading indicator.
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      bool showIntro = await ref.readOnce(showIntroSettingsEntryProvider.future);
      if (!mounted) {
        return;
      }
      if (showIntro) {
        Navigator.pushNamed(context, IntroPage.routeName);
      } else {
        await refreshGrade(automatic: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) => AppScaffold(
    header: _Header(),
    scrollableWidgetBuilder: scrollableWidgetWithRefreshIndicator(
      onRefresh: refreshGrade,
    ),
    children: buildAppScaffoldChildrenFromAsyncValue(
      context: context,
      value: ref.watch(chapterListProvider),
      builder: (context, chapters) => createBodyWidgets(chapters),
      onRetryPressed: refreshGrade,
    ),
  );

  /// Creates the body widgets.
  List<Widget> createBodyWidgets(List<Chapter> chapters) {
    bool enableMemorizationChips = ref.watch(enableMemorizationChipsSettingsEntryProvider).value == true;
    Map<String, MemorizationLevel>? memorizationLevels = enableMemorizationChips ? ref.watch(currentGradeMemorizationLevelProvider).value : null;
    return [
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize),
        child: _CurrentGrade(),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
        child: Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: isLoading ? null : () => Navigator.pushNamed(context, kDebugMode ? IntroPage.routeName : GradePickerPage.routeName),
            child: Text(
              'Pas la bonne classe ?',
              style: context.theme.typography.body.xs.copyWith(
                color: context.theme.colors.mutedForeground,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ),
      ),
      if (chapters.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
          child: FTileGroup(
            label: const Text('Entraînement spécifique'),
            children: [
              for (Chapter chapter in chapters)
                FTile(
                  prefix: _ChapterIcon(chapter.iconCodePoint),
                  // The degree may be the only difference between two chapter names.
                  title: Text(chapter.name, softWrap: true, maxLines: 4),
                  details: MemorizationChipWidget.fromMemorizationLevel(
                    memorizationLevel: memorizationLevels?.of(chapter),
                  ),
                  suffix: const Icon(FLucideIcons.chevronRight),
                  onPress: isLoading
                      ? null
                      : () => Navigator.pushNamed(
                          context,
                          QuestionCategoryPickerPage.routeName,
                          arguments: {QuestionCategoryPickerPage.chapterIdArgument: chapter.id},
                        ),
                ),
            ],
          ),
        ),
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
        child: FTileGroup(
          label: const Text('Entraînement général'),
          children: [
            FTile(
              prefix: const Icon(FLucideIcons.calculator),
              title: const Text('Calcul mental'),
              suffix: const Icon(FLucideIcons.chevronRight),
              onPress: isLoading
                  ? null
                  : () => startTraining(
                      settings: const MentalCalculationQuestionListSettings(),
                      generate: (settings) => [
                        for (MentalCalculationQuestion question in generateMentalCalculationQuestions(settings)) MentalCalculationQuestionContext(question),
                      ],
                    ),
            ),
            FTile(
              prefix: const Icon(FLucideIcons.zap),
              title: const Text('Automatismes'),
              suffix: const Icon(FLucideIcons.chevronRight),
              onPress: isLoading ? null : startFluency,
            ),
            FTile(
              prefix: const Icon(FLucideIcons.messageCircleQuestionMark),
              title: const Text('Questions personnalisées', softWrap: true, maxLines: 3),
              suffix: const Icon(FLucideIcons.chevronRight),
              onPress: isLoading ? null : () => Navigator.pushNamed(context, CustomDecksPage.routeName),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
        child: FTileGroup(
          label: const Text('Paramètres'),
          children: [
            FTile(
              prefix: const Icon(FLucideIcons.settings),
              title: const Text('Paramètres de l\'application'),
              suffix: const Icon(FLucideIcons.chevronRight),
              onPress: isLoading ? null : () => Navigator.pushNamed(context, SettingsPage.routeName),
            ),
            FTile(
              prefix: const Icon(FLucideIcons.smartphone),
              title: const Text('À propos'),
              suffix: const Icon(FLucideIcons.chevronRight),
              onPress: isLoading ? null : () => Navigator.pushNamed(context, AboutPage.routeName),
            ),
          ],
        ),
      ),
    ];
  }

  /// Starts a fluency series, at the level of the current grade by default.
  Future<void> startFluency() async {
    List<Chapter> levels = await ref.readOnce(fluencyLevelListProvider.future);
    String? gradeId = ref.read(currentGradeProvider).value?.id;
    await startTraining(
      settings: FluencyQuestionListSettings(level: defaultFluencyLevel(levels, gradeId)?.id),
      maxQuestionCount: levels.isEmpty ? 0 : 20,
      generate: (settings) async => generateFluencyQuestions(
        await ref.read(questionDatabaseProvider).listQuestions(chapterId: settings.level),
        count: settings.count,
      ),
    );
  }

  /// Configures and starts a general training series.
  Future<void> startTraining<T extends QuestionListSettings>({
    required T settings,
    int maxQuestionCount = 20,
    required FutureOr<List<QuestionContext>> Function(T) generate,
  }) async {
    setState(() => isLoading = true);
    T? selected = await QuestionListSettingsSheet.configure<T>(
      context,
      settings: settings,
      maxQuestionCount: maxQuestionCount,
    );
    List<QuestionContext>? questions = selected == null ? null : await generate(selected);
    if (!mounted) {
      return;
    }
    setState(() => isLoading = false);
    if (selected != null) {
      Navigator.pushNamed(
        context,
        QuestionsPage.routeName,
        arguments: {
          QuestionsPage.questionsArgument: questions,
          QuestionsPage.enableCounterArgument: selected.chronometer,
        },
      );
    }
  }

  /// Applies the automatic refresh preference only at startup. Pulling down
  /// to refresh must still work when automatic downloads have been disabled.
  Future<void> refreshGrade({bool automatic = false}) async {
    Grade? grade = await ref.read(currentGradeProvider.future);
    if (!mounted) {
      return;
    }
    if (grade == null) {
      await Navigator.pushNamed(context, GradePickerPage.routeName);
      return;
    }
    if (automatic && !await ref.readOnce(autoRefreshCurrentGradeSettingsEntryProvider.future)) {
      return;
    }
    if (mounted) {
      bool success = await ref.read(currentGradeProvider.notifier).refreshGrade();
      if (mounted && !automatic && !success) {
        await showAppDialog<void>(
          context: context,
          title: const Text('Synchronisation impossible'),
          body: const Text('Tu peux continuer à réviser avec les questions déjà téléchargées.'),
          actions: [
            FButton(
              onPress: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ],
        );
      }
    }
  }
}

/// The API supplies Lucide code points at runtime. Use a separate text font
/// so Flutter can still tree-shake the static icons bundled with Forui.
class _ChapterIcon extends StatelessWidget {
  final int codePoint;

  const _ChapterIcon(this.codePoint);

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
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

/// The header widget.
class _Header extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool enableScores = ref.watch(enableScoresSettingsEntryProvider).value == true;
    ScoreData? flames = ref.watch(flameScoreProvider).value;
    ScoreData? claps = ref.watch(clapScoreProvider).value;
    return FHeader(
      // Leave room for both scores without cutting the title on narrow phones.
      title: const Padding(
        padding: EdgeInsetsDirectional.only(end: kSeparatorSize),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text('Révise tes maths !', maxLines: 1),
        ),
      ),
      suffixes: [
        if (enableScores && flames != null)
          ScoreBadgeWidget(
            score: flames,
          ),
        if (enableScores && claps != null)
          ScoreBadgeWidget(
            score: claps,
          ),
      ],
    );
  }
}

/// Allows to display the current grade.
class _CurrentGrade extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Grade? grade = ref.watch(currentGradeProvider).value;
    return grade == null
        ? const SizedBox.shrink()
        : AppCard(
            image: GradeWidget(
              grade: grade,
            ),
            title: Text(grade.name),
            subtitle: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LastSynchronizationDateText(),
                _LastRevisionDateText(),
              ],
            ),
            child: FutureBuilder(
              future: canLaunchUrl(grade.mesCoursDeMathsLink),
              builder: (context, asyncSnapshot) => Padding(
                padding: const EdgeInsets.only(top: kSeparatorSize),
                child: FButton(
                  prefix: const Icon(FLucideIcons.book),
                  onPress: asyncSnapshot.data == true ? () => launchUrl(grade.mesCoursDeMathsLink) : null,
                  child: const Flexible(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 4,
                      children: [
                        Text('Voir sur'),
                        Text('mes-cours-de-maths.fr', textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
  }
}

/// Allows to display the last synchronization date.
class _LastSynchronizationDateText extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    DateTime? date = ref.watch(statsProvider.select((stats) => stats.value?.lastSynchronizationDate));
    return Text.rich(
      TextSpan(
        children: [
          if (date == null)
            const TextSpan(text: 'Questions pas encore synchronisées.')
          else ...[
            const TextSpan(
              text: 'Questions synchronisées pour la dernière fois le ',
            ),
            TextSpan(
              text: date.dmy(),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const TextSpan(
              text: '.',
            ),
          ],
        ],
      ),
    );
  }
}

/// Allows to display the last revision date.
class _LastRevisionDateText extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    DateTime? date = ref.watch(statsProvider.select((stats) => stats.value?.lastRevisionDate));
    return Text.rich(
      TextSpan(
        children: [
          if (date == null)
            const TextSpan(text: 'Pas encore de révisions. Sélectionne un chapitre pour commencer.')
          else ...[
            const TextSpan(
              text: 'Dernières révisions le ',
            ),
            TextSpan(
              text: date.dmy(),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const TextSpan(
              text: '.',
            ),
          ],
        ],
      ),
    );
  }
}
