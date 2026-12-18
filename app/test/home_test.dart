import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/settings/auto_refresh_current_grade.dart';
import 'package:revise_tes_maths/model/settings/enable_memorization_chips.dart';
import 'package:revise_tes_maths/model/settings/enable_scores.dart';
import 'package:revise_tes_maths/model/settings/show_intro.dart';
import 'package:revise_tes_maths/model/stats.dart';
import 'package:revise_tes_maths/pages/grades.dart';
import 'package:revise_tes_maths/pages/home.dart';
import 'package:revise_tes_maths/pages/intro.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';

/// Checks the home page layout and the initial navigation.
void main() {
  const grade = Grade(id: 'premiere-stmg', name: 'Première STMG', short: '1ère STMG', chapters: ['/premiere-stmg/second', '/premiere-stmg/troisieme']);
  final chapters = [
    for (final degree in ['second', 'troisième'])
      Chapter(
        gradeId: grade.id,
        id: degree,
        name: 'Fonctions polynômiales du $degree degré',
        iconCodePoint: 1,
      ),
  ];

  Future<void> showGrade(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentGradeProvider.overrideWithBuild((_, _) => grade),
          chapterListProvider.overrideWith((_) => Stream.value(chapters)),
          statsProvider.overrideWithBuild((_, _) => const Stats()),
          autoRefreshCurrentGradeSettingsEntryProvider.overrideWithBuild((_, _) => false),
          showIntroSettingsEntryProvider.overrideWithBuild((_, _) => false),
          enableScoresSettingsEntryProvider.overrideWithBuild((_, _) => true),
          clapScoreProvider.overrideWithBuild((_, _) => const ClapScoreData(value: 980)),
          enableMemorizationChipsSettingsEntryProvider.overrideWithBuild((_, _) => false),
          flameScoreProvider.overrideWithBuild((_, _) => const FlameScoreData(value: 0)),
        ],
        child: MaterialApp(
          home: const HomePage(),
          localizationsDelegates: FLocalizations.localizationsDelegates,
          supportedLocales: FLocalizations.supportedLocales,
          theme: appThemes.light.toApproximateMaterialTheme(),
          builder: (context, child) => FTheme(data: appThemes.light, child: child!),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('The course link fits on one line and keeps its accessible name when resized', (tester) async {
    const fullLabel = 'Voir sur mes-cours-de-maths.fr';
    await showGrade(tester, 380);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final (width, scale, label) in [
      (380.0, 1.0, 'Voir en ligne'),
      (380.0, 1.6, 'Voir'),
      (800.0, 1.0, fullLabel),
    ]) {
      tester.view.physicalSize = Size(width, 1400);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await tester.pumpAndSettle();
      final text = tester.renderObject<RenderParagraph>(find.descendant(of: find.text(label), matching: find.byType(RichText)));
      expect(text.maxLines, 1);
      expect(text.didExceedMaxLines, isFalse);
      expect(find.bySemanticsLabel(fullLabel), findsOneWidget);
    }
  });

  testWidgets('The title and both polynomial chapters remain readable with scores on a narrow phone', (tester) async {
    await showGrade(tester, 340);
    // The title shares its row with the two score badges.
    final header = tester.renderObject<RenderParagraph>(find.text('Révise tes maths !'));
    expect(header.didExceedMaxLines, isFalse);
    for (final chapter in chapters) {
      // Finding the Text widget alone would also match an ellipsized title.
      final title = tester.renderObject<RenderParagraph>(find.text(chapter.name));
      expect(title.didExceedMaxLines, isFalse, reason: chapter.name);
    }
  });

  for (final firstLaunch in [true, false]) {
    testWidgets('Only one page opens when no grade is saved (first launch: $firstLaunch)', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentGradeProvider.overrideWithBuild((_, _) async => null),
            showIntroSettingsEntryProvider.overrideWithBuild((_, _) async {
              await Future<void>.delayed(const Duration(milliseconds: 300));
              return firstLaunch;
            }),
            enableScoresSettingsEntryProvider.overrideWithBuild((_, _) => false),
            enableMemorizationChipsSettingsEntryProvider.overrideWithBuild((_, _) => false),
            flameScoreProvider.overrideWithBuild((_, _) => const FlameScoreData(value: 0)),
          ],
          child: MaterialApp(
            home: const HomePage(),
            localizationsDelegates: FLocalizations.localizationsDelegates,
            supportedLocales: FLocalizations.supportedLocales,
            theme: appThemes.dark.toApproximateMaterialTheme(),
            builder: (context, child) => FTheme(data: appThemes.dark, child: child!),
            routes: {
              GradePickerPage.routeName: (_) => const Text('Pick grade'),
              IntroPage.routeName: (_) => const Text('Introduction'),
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text(firstLaunch ? 'Introduction' : 'Pick grade'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Calcul mental'), findsOneWidget);
    });
  }
}
