import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/daily_revision.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/question.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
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
import 'package:revise_tes_maths/pages/settings.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/utils/async_read.dart';
import 'package:revise_tes_maths/utils/utils.dart';
import 'package:revise_tes_maths/widgets/app_card.dart';
import 'package:revise_tes_maths/widgets/app_dialog.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/chapter_list.dart';
import 'package:revise_tes_maths/widgets/grade.dart';
import 'package:revise_tes_maths/widgets/hint_text.dart';
import 'package:revise_tes_maths/widgets/link_button.dart';
import 'package:revise_tes_maths/widgets/score_badge.dart';
import 'package:revise_tes_maths/widgets/tiles.dart';
import 'package:revise_tes_maths_questions/question.dart';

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
class _HomePageState extends ConsumerState<HomePage> with SeriesLoader<HomePage> {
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
    spacing: kSeparatorSize * 2,
    header: const _Header(),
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

  void openSettings() => Navigator.pushNamed(context, SettingsPage.routeName);

  /// Creates the body widgets.
  List<Widget> createBodyWidgets(List<Chapter> chapters) {
    bool enableMemorizationChips = ref.watch(enableMemorizationChipsSettingsEntryProvider).value == true;
    Map<String, MemorizationLevel>? memorizationLevels = enableMemorizationChips ? ref.watch(currentGradeMemorizationLevelProvider).value : null;
    List<Chapter> due = enableMemorizationChips ? ref.watch(dueChaptersProvider) : [];
    final grade = ref.watch(currentGradeProvider).value;
    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CurrentGrade(),
          Align(
            alignment: Alignment.centerRight,
            child: Semantics(
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: isLoading ? null : () => Navigator.pushNamed(context, GradePickerPage.routeName),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: const Align(
                    alignment: Alignment.centerRight,
                    widthFactor: 1,
                    child: HintText(
                      'Pas la bonne classe ?',
                      small: true,
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      if (due.isNotEmpty)
        _DailyRevisionCard(
          due: due,
          onPress: isLoading ? null : () => startDailyRevision(due),
        ),
      if (chapters.isNotEmpty)
        ChapterList(
          key: ValueKey(grade?.id),
          chapters: chapters,
          levels: memorizationLevels,
          onSelect: isLoading ? null : (chapter) => QuestionCategoryPickerPage.push(context, chapter.id),
        ),
      FTileGroup(
        label: const Text('Entraînement général'),
        children: [
          NavigationTile(
            prefix: const Icon(FLucideIcons.calculator),
            title: const Text('Calcul mental'),
            onPress: isLoading ? null : startMentalCalculation,
          ),
          NavigationTile(
            prefix: const Icon(FLucideIcons.zap),
            title: const Text('Automatismes'),
            onPress: isLoading ? null : startFluency,
          ),
          NavigationTile(
            prefix: const Icon(FLucideIcons.messageCircleQuestionMark),
            title: const Text('Questions personnalisées', softWrap: true, maxLines: 3),
            onPress: isLoading ? null : () => Navigator.pushNamed(context, CustomDecksPage.routeName),
          ),
        ],
      ),
      FTileGroup(
        label: const Text('Paramètres'),
        children: [
          NavigationTile(
            prefix: const Icon(FLucideIcons.settings),
            title: const Text('Paramètres de l\'application', maxLines: 2),
            onPress: isLoading ? null : openSettings,
          ),
          NavigationTile(
            prefix: const Icon(FLucideIcons.smartphone),
            title: const Text('À propos'),
            onPress: isLoading ? null : () => Navigator.pushNamed(context, AboutPage.routeName),
          ),
        ],
      ),
    ];
  }

  /// Opens a mixed series from the chapters with a red chip.
  Future<void> startDailyRevision(List<Chapter> due) => loadSeries(() async {
    List<ChapterQuestion> questions = await ref.read(questionDaoProvider).listQuestionsInChapters(due.map((chapter) => chapter.id));
    if (!mounted) {
      return;
    }
    final series = prepareDailyRevision(due, questions);
    if (series.isEmpty) {
      throw const FormatException('Aucune question à réviser.');
    }
    await QuestionsPage.push(context, questions: series);
  });

  /// Starts a mental calculation series.
  Future<void> startMentalCalculation() => loadSeries(() async {
    List<ChapterQuestion> exercises = await ref.readOnce(mentalCalculationExercisesProvider.future);
    if (!mounted) {
      return;
    }
    if (!hasAllOperations(exercises)) {
      throw const FormatException('Exercices de calcul mental incomplets.');
    }
    await startSeries(
      context,
      settings: const MentalCalculationQuestionListSettings(),
      maxQuestionCount: 20,
      generate: (settings) => generateMentalCalculationQuestions(exercises, settings),
    );
  });

  /// Starts a fluency series, at the level of the current grade by default.
  Future<void> startFluency() => loadSeries(() async {
    List<Chapter> levels = await ref.readOnce(fluencyLevelListProvider.future);
    if (!mounted) {
      return;
    }
    String? gradeId = ref.read(currentGradeProvider).value?.id;
    Chapter? level = defaultFluencyLevel(levels, gradeId);
    if (level == null) {
      throw const FormatException('Aucun niveau disponible pour les automatismes.');
    }
    await startSeries(
      context,
      settings: FluencyQuestionListSettings(level: level.id),
      maxQuestionCount: 20,
      generate: (settings) async => generateFluencyQuestions(
        await ref.read(questionDaoProvider).listQuestions(chapterId: settings.level),
        count: settings.count,
      ),
    );
  });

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

/// The header widget.
class _Header extends ConsumerWidget {
  /// Creates a new header instance.
  const _Header();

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
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 6),
            child: ScoreBadgeWidget(
              score: claps,
            ),
          ),
      ],
    );
  }
}

/// Invites the student to revise the chapters that are due.
class _DailyRevisionCard extends StatelessWidget {
  /// The chapters to revise.
  final List<Chapter> due;

  /// Starts the daily revision, or `null` while a series is loading.
  final VoidCallback? onPress;

  /// Creates a new daily revision card instance.
  const _DailyRevisionCard({
    required this.due,
    required this.onPress,
  });

  @override
  Widget build(BuildContext context) {
    AppPalette palette = context.palette;
    final byGrade = palette.byGrade;
    final text = context.theme.typography.body.sm.copyWith(color: palette.onAction, fontWeight: .w700);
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
        color: byGrade ? null : palette.action,
        gradient: byGrade ? LinearGradient(colors: [palette.action, palette.action, Color.lerp(palette.action, const Color(0xFFFFFFFF), 0.26)!], stops: const [0, 0.58, 1]) : null,
        shape: RoundedRectangleBorder(
          side: byGrade ? BorderSide.none : const BorderSide(color: AppPalette.ink, width: 2),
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
                    style: byGrade ? text.copyWith(fontSize: 22, fontWeight: .w800, letterSpacing: -0.8, height: 1.3) : const TextStyle(fontFamily: kDisplayFontFamily, fontSize: 22, height: 1.25, color: AppPalette.ink),
                  ),
                  Text(due.length == 1 ? due.single.name : 'Une série sur les chapitres à revoir.', style: text, maxLines: 3),
                  const SizedBox(height: kSeparatorSize * 1.5),
                  byGrade ? button : FTheme(data: appThemes.light, child: button),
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
    AppPalette palette = context.palette;
    final byGrade = palette.byGrade;
    final color = byGrade ? context.theme.colors.primary : AppPalette.ink;
    return Transform.rotate(
      angle: byGrade ? 0 : 0.1,
      child: Container(
        width: 76,
        height: 76,
        padding: const EdgeInsets.all(kSeparatorSize),
        decoration: ShapeDecoration(
          color: byGrade ? context.theme.colors.card : const Color(0xFFFFFFFF),
          shape: byGrade ? const CircleBorder() : const CircleBorder(side: BorderSide(color: AppPalette.ink, width: 2)),
          shadows: byGrade ? palette.shadow() : const [BoxShadow(color: AppPalette.ink, offset: Offset(3, 3))],
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$count',
                style: byGrade ? TextStyle(fontSize: 28, fontWeight: .w800, height: 1.1, color: color) : const TextStyle(fontFamily: kDisplayFontFamily, fontSize: 30, height: 1.1, color: AppPalette.ink),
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
            child: Padding(
              padding: const EdgeInsets.only(top: kSeparatorSize),
              child: LinkButton(
                url: grade.mesCoursDeMathsLink,
                variant: .outline,
                icon: FLucideIcons.book,
                child: const Flexible(
                  child: LayoutBuilder(builder: _courseLabel),
                ),
              ),
            ),
          );
  }

  /// Uses the longest label that fits beside the book icon at the current text size.
  static Widget _courseLabel(BuildContext context, BoxConstraints constraints) {
    const fullLabel = 'Voir sur mes-cours-de-maths.fr';
    final style = DefaultTextStyle.of(context).style.copyWith(
      fontWeight: MediaQuery.boldTextOf(context) ? FontWeight.bold : null,
      letterSpacing: MediaQuery.maybeLetterSpacingOverrideOf(context),
      wordSpacing: MediaQuery.maybeWordSpacingOverrideOf(context),
    );
    for (final label in const [fullLabel, 'Voir en ligne']) {
      double width = TextPainter.computeWidth(
        text: TextSpan(text: label, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.localeOf(context),
      );
      if (width <= constraints.maxWidth) {
        return Text(label, maxLines: 1, semanticsLabel: fullLabel);
      }
    }
    return const FittedBox(
      fit: BoxFit.scaleDown,
      child: Text('Voir', maxLines: 1, semanticsLabel: fullLabel),
    );
  }
}

/// Shows when the questions were last synchronized.
class _LastSynchronizationDateText extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => _DateText(
    date: ref.watch(statsProvider.select((stats) => stats.value?.lastSynchronizationDate)),
    prefix: 'Questions synchronisées pour la dernière fois le ',
    empty: 'Questions pas encore synchronisées.',
  );
}

/// Shows when the student last revised.
class _LastRevisionDateText extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => _DateText(
    date: ref.watch(statsProvider.select((stats) => stats.value?.lastRevisionDate)),
    prefix: 'Dernières révisions le ',
    empty: 'Pas encore de révisions. Sélectionne un chapitre pour commencer.',
  );
}

/// A sentence ending with a date in bold, or [empty] when there is no date.
class _DateText extends StatelessWidget {
  /// The date, if any.
  final DateTime? date;

  /// The text before the date.
  final String prefix;

  /// The text shown when there is no date.
  final String empty;

  /// Creates a new date text instance.
  const _DateText({
    required this.date,
    required this.prefix,
    required this.empty,
  });

  @override
  Widget build(BuildContext context) => date == null
      ? Text(empty)
      : Text.rich(
          TextSpan(
            children: [
              TextSpan(text: prefix),
              TextSpan(
                text: date!.dmy(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: '.'),
            ],
          ),
        );
}
