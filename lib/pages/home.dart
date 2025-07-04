import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/context.dart';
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
import 'package:revise_tes_maths/pages/grades.dart';
import 'package:revise_tes_maths/pages/intro.dart';
import 'package:revise_tes_maths/pages/questions/page.dart';
import 'package:revise_tes_maths/pages/questions/settings.dart';
import 'package:revise_tes_maths/pages/settings.dart';
import 'package:revise_tes_maths/utils/utils.dart';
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
      bool showIntro = /* kDebugMode || */ (await ref.read(showIntroSettingsEntryProvider.future));
      if (showIntro && mounted) {
        Navigator.pushNamed(context, IntroPage.routeName);
      }
      bool refreshCurrentGrade = /* kDebugMode || */ (await ref.read(autoRefreshCurrentGradeSettingsEntryProvider.future));
      if (refreshCurrentGrade && mounted) {
        await refresh();
      }
    });
  }

  @override
  Widget build(BuildContext context) => AppScaffold(
    header: _Header(),
    scrollableWidgetBuilder: (children) => CustomRefreshIndicator(
      onRefresh: refresh,
      builder: (context, child, controller) {
        double iconSize = 30;
        return Stack(
          alignment: Alignment.center,
          children: [
            if (!controller.isIdle)
              Positioned(
                top: 35 * controller.value,
                left: kListPadding.left,
                right: kListPadding.right,
                child: controller.isLoading
                    ? FProgress.circularIcon(
                        style: IconThemeData.fallback().copyWith(size: iconSize),
                      )
                    : Icon(
                        FIcons.loaderCircle,
                        size: iconSize,
                      ),
              ),
            Transform.translate(
              offset: Offset(0, 3 * iconSize * controller.value),
              child: child,
            ),
          ],
        );
      },
      child: ScrollConfiguration(
        behavior: _ScrollBehavior(),
        child: ListView(
          padding: kListPadding,
          children: children,
        ),
      ),
    ),
    children: createBodyWidgets(ref),
  );

  /// Creates the body widgets.
  List<Widget> createBodyWidgets(WidgetRef ref) {
    AsyncValue<List<Chapter>> chapters = ref.watch(chapterListProvider);
    if (chapters.hasError) {
      return [Text(chapters.error.toString())];
    }
    if (chapters.isLoading) {
      return const [FProgress.circularIcon()];
    }
    bool enableMemorizationChips = ref.watch(enableMemorizationChipsSettingsEntryProvider).value == true;
    Map<String, MemorizationLevel>? memorizationLevels = enableMemorizationChips ? ref.watch(currentGradeMemorizationLevelProvider).value : null;
    return [
      Padding(
        padding: EdgeInsets.only(bottom: kSeparatorSize),
        child: _CurrentGrade(),
      ),
      Padding(
        padding: EdgeInsets.only(bottom: kSeparatorSize * 2),
        child: Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: isLoading
                ? null
                : () async {
                    Grade? grade = await Navigator.pushNamed(context, kDebugMode ? IntroPage.routeName : GradePickerPage.routeName) as Grade?;
                    if (grade != null) {
                      ref.read(currentGradeProvider.notifier).changeGrade(grade);
                    }
                  },
            child: Text(
              'Pas la bonne classe ?',
              style: context.theme.typography.xs.copyWith(
                color: context.theme.colors.mutedForeground,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ),
      ),
      if (chapters.value!.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
          child: FTileGroup(
            label: Text('Entraînement spécifique'),
            children: [
              for (Chapter chapter in chapters.value!)
                FTile(
                  prefixIcon: Icon(
                    IconData(
                      chapter.iconCodePoint,
                      fontFamily: 'ForuiLucideIcons',
                      fontPackage: 'forui_assets',
                    ),
                  ),
                  title: Text(chapter.name),
                  details: MemorizationChipWidget.fromMemorizationLevel(
                    memorizationLevel: memorizationLevels?.of(chapter),
                  ),
                  suffixIcon: Icon(FIcons.chevronRight),
                  onPress: isLoading
                      ? null
                      : () => Navigator.pushNamed(
                          context,
                          QuestionCategoryPickerPage.routeName,
                          arguments: {QuestionCategoryPickerPage.kChapterIdArgument: chapter.id},
                        ),
                ),
            ],
          ),
        ),
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
        child: FTileGroup(
          label: Text('Entraînement général'),
          children: [
            FTile(
              prefixIcon: Icon(FIcons.plus),
              title: const Text('Calcul mental'),
              suffixIcon: Icon(FIcons.chevronRight),
              onPress: isLoading
                  ? null
                  : () async {
                      setState(() => isLoading = true);
                      MentalCalculationQuestionListSettings? settings = await QuestionListSettingsSheet.configure<MentalCalculationQuestionListSettings>(
                        context,
                        maxQuestionCount: 20,
                      );
                      if (!mounted) {
                        return;
                      }
                      if (settings == null) {
                        setState(() => isLoading = false);
                      } else {
                        List<MentalCalculationQuestionContext> questionContexts = [
                          for (MentalCalculationQuestion question in generateMentalCalculationQuestions(settings))
                            MentalCalculationQuestionContext(
                              question,
                            ),
                        ];
                        setState(() => isLoading = false);
                        Navigator.pushNamed(
                          context,
                          QuestionsPage.routeName,
                          arguments: {
                            QuestionsPage.kQuestionsArgument: questionContexts,
                            QuestionsPage.kEnableCounterArgument: settings.chronometer,
                          },
                        );
                      }
                    },
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
        child: FTileGroup(
          label: Text('Paramètres'),
          children: [
            FTile(
              prefixIcon: Icon(FIcons.settings),
              title: const Text('Paramètres de l\'application'),
              suffixIcon: Icon(FIcons.chevronRight),
              onPress: isLoading ? null : () => Navigator.pushNamed(context, SettingsPage.routeName),
            ),
            FTile(
              prefixIcon: Icon(FIcons.messageCircleQuestion),
              title: const Text('Questions personnalisées'),
              suffixIcon: FBadge(
                child: Text('Bientôt !'),
              ),
              onPress: isLoading ? null : null,
            ),
            FTile(
              prefixIcon: Icon(FIcons.smartphone),
              title: const Text('À propos'),
              suffixIcon: Icon(FIcons.chevronRight),
              onPress: isLoading ? null : () => Navigator.pushNamed(context, AboutPage.routeName),
            ),
          ],
        ),
      ),
      FAlert(
        title: const Text('Version bêta'),
        subtitle: const Text('Cette application est encore en version bêta, ce qui signifie que des bugs peuvent survenir. N\'hésitez pas à les signaler !'),
        style: FAlertStyle.destructive,
      ),
    ];
  }

  /// Refreshes the current grade.
  Future<void> refresh() async {
    // TODO: try-catch
    Grade? grade = await ref.read(currentGradeProvider.future);
    if (grade == null) {
      if (mounted) {
        grade = await Navigator.pushNamed(context, GradePickerPage.routeName) as Grade?;
        if (grade != null) {
          ref.read(currentGradeProvider.notifier).changeGrade(grade);
        }
      }
      return;
    }
    await ref.read(currentGradeProvider.notifier).refreshGrade();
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
      title: const Text('Révise tes maths !'),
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
    AsyncValue<Grade?> grade = ref.watch(currentGradeProvider);
    return switch (grade) {
      AsyncData(:final value) =>
        value == null
            ? Padding(
                padding: const EdgeInsets.only(bottom: kSeparatorSize),
                child: FProgress(),
              )
            : FCard(
                image: GradeWidget(
                  grade: value,
                ),
                title: Text(value.name),
                subtitle: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LastModificationDateText(),
                    _LastRevisionDateText(),
                  ],
                ),
                child: FutureBuilder(
                  future: canLaunchUrl(value.mesCoursDeMathsLink),
                  builder: (context, asyncSnapshot) => Padding(
                    padding: const EdgeInsets.only(top: kSeparatorSize),
                    child: FButton(
                      prefix: Icon(FIcons.book),
                      onPress: asyncSnapshot.data == true ? () => launchUrl(value.mesCoursDeMathsLink) : null,
                      child: Text('Voir sur mes-cours-de-maths.fr'),
                    ),
                  ),
                ),
              ),
      AsyncLoading() => const FProgress.circularIcon(),
      AsyncError(:final error) => Text(error.toString()),
    };
  }
}

/// Allows to display the last synchronization date.
class _LastModificationDateText extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<DateTime?> date = ref.watch(lastSynchronizationDateProvider.future);
    return FutureBuilder(
      future: date,
      builder: (context, dateSnapshot) {
        return Text.rich(
          TextSpan(
            children: [
              if (dateSnapshot.hasData) ...[
                TextSpan(
                  text: 'Questions synchronisées pour la dernière fois le ',
                ),
                TextSpan(
                  text: dateSnapshot.data!.dmy(),
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: '.',
                ),
              ] else
                const TextSpan(text: 'Questions pas encore synchronisées.'),
            ],
          ),
        );
      },
    );
  }
}

/// Allows to display the last revision date.
class _LastRevisionDateText extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<DateTime?> date = ref.watch(lastRevisionDateProvider.future);
    return FutureBuilder(
      future: date,
      builder: (context, dateSnapshot) {
        return Text.rich(
          TextSpan(
            children: [
              if (dateSnapshot.hasData) ...[
                TextSpan(
                  text: 'Dernières révisions le ',
                ),
                TextSpan(
                  text: dateSnapshot.data!.dmy(),
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: '.',
                ),
              ] else
                const TextSpan(text: 'Pas encore de révisions. Sélectionne un chapitre pour commencer.'),
            ],
          ),
        );
      },
    );
  }
}

/// Allows to display a refresh indicator on desktop platforms as well.
class _ScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => kDebugMode
      ? {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
        }
      : super.dragDevices;
}
