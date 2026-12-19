import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/preferences.dart';
import 'package:revise_tes_maths/model/settings/settings.dart';
import 'package:revise_tes_maths/pages/settings.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/utils/appearance.dart';
import 'package:revise_tes_maths/utils/grade_colors.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Grade _grade(String label) => Grade(id: label, name: label, short: label, chapters: const []);

double _contrast(Color text, Color background) {
  final ratio = (text.computeLuminance() + 0.05) / (background.computeLuminance() + 0.05);
  return ratio >= 1 ? ratio : 1 / ratio;
}

void main() {
  setUp(() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty());

  test('Picker lettering and grade accents use the same palette, including STMG', () {
    const labels = ['6ème', '5ème', '4ème', '3ème', '2nde', '1ère', 'Tale', '1ère STMG', 'Tale STMG'];
    expect(labels.map((label) => _grade(label).colors), GradeColors.values);
    expect(_grade('1ère STMG').lettering, (level: '1', ordinal: 'ère', track: 'STMG'));
    expect(_grade('Autre').lettering.level, 'Autre');
  });

  for (final brightness in Brightness.values) {
    test('Primary buttons keep a contrasting fill on hover and press in ${brightness.name} mode', () {
      for (final color in [null, ...GradeColors.values.map((grade) => grade.background)]) {
        final theme = buildAppTheme(brightness, gradeColor: color);
        final button = theme.buttonStyles.primary.md;
        for (final state in [FTappableVariant.hovered, FTappableVariant.pressed]) {
          final decoration = button.decoration.resolve({state}) as ShapeDecoration;
          expect(decoration.color, theme.extension<AppPalette>().action);
          expect(_contrast(button.contentStyle.textStyle.resolve({state}).color!, decoration.color!), greaterThanOrEqualTo(4.5));
        }
      }
    });

    test('Action labels, links and selections retain text contrast in ${brightness.name} mode', () {
      for (final grade in GradeColors.values) {
        final theme = buildAppTheme(brightness, gradeColor: grade.background);
        final palette = theme.extension<AppPalette>();
        final colors = theme.colors;
        expect(palette.gradeColor, grade.background);
        for (final (text, surface) in [
          (palette.onAction, palette.action),
          (colors.primary, colors.background),
          (colors.primary, colors.card),
          (colors.secondaryForeground, colors.secondary),
          (palette.right, palette.rightBackground),
          (palette.wrong, palette.wrongBackground),
        ]) {
          expect(_contrast(text, surface), greaterThanOrEqualTo(4.5), reason: '${grade.name} $text on $surface');
        }
      }
    });
  }

  testWidgets('Switching styles in Settings follows grade changes and persists independently from brightness', (tester) async {
    Grade? current;
    final container = ProviderContainer.test(overrides: [currentGradeProvider.overrideWithBuild((_, _) => current)]);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            final theme = ref.watch(appearanceProvider(Brightness.dark));
            return MaterialApp(
              localizationsDelegates: FLocalizations.localizationsDelegates,
              supportedLocales: FLocalizations.supportedLocales,
              theme: theme.toApproximateMaterialTheme(),
              builder: (context, child) => FTheme(data: theme, child: child!),
              home: const SettingsPage(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final preferences = container.read(sharedPreferencesProvider).requireValue;
    AppPalette palette() => tester.element(find.byType(SettingsPage)).palette;
    expect(palette().byGrade, isFalse);
    Future<void> select(String label) async {
      await tester.tap(find.text('Style de l’interface'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await select('Moderne');
    expect(palette().gradeColor, AppPalette.sun);
    expect(preferences.getString(interfaceStyleSetting.key), 'grade');
    for (final label in ['6ème', '3ème', '1ère STMG']) {
      current = _grade(label);
      container.invalidate(currentGradeProvider);
      await tester.pumpAndSettle();
      expect(palette().gradeColor, current.colors.background);
      expect(palette().dark, isTrue);
    }
    container.invalidate(interfaceStyleProvider);
    await tester.pumpAndSettle();
    expect(palette().byGrade, isTrue);
    await select('Néo-brutalisme');
    expect(palette().byGrade, isFalse);
    expect(preferences.getString(interfaceStyleSetting.key), 'notebook');
    expect(preferences.getString('theme'), isNull);
    await tester.tap(find.text("Thème de l'application"));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lumineux'));
    await tester.pumpAndSettle();
    expect(preferences.getString('theme'), 'light');
    expect(palette().dark, isFalse);
    expect(preferences.getString(interfaceStyleSetting.key), 'notebook');
  });
}
