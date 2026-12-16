import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/settings/enable_memorization_chips.dart';
import 'package:revise_tes_maths/model/settings/enable_scores.dart';
import 'package:revise_tes_maths/model/settings/show_intro.dart';
import 'package:revise_tes_maths/pages/grades.dart';
import 'package:revise_tes_maths/pages/home.dart';
import 'package:revise_tes_maths/pages/intro.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';

void main() {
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
