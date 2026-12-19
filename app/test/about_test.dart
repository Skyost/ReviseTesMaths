import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:revise_tes_maths/pages/about.dart';
import 'package:revise_tes_maths/pages/licenses.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/utils/font_licenses.dart';

/// Checks the legal information and the version of the about page.
void main() {
  testWidgets('The about page shows the version, the privacy policy and the licenses', (tester) async {
    tester.view.physicalSize = const Size(340, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    PackageInfo.setMockInitialValues(appName: 'Révise tes maths', packageName: 'fr.skyost.revisetesmaths', version: '1.2.3', buildNumber: '4', buildSignature: '');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          licensesProvider.overrideWith(
            (_) => const [
              MapEntry('Flutter', [
                LicenseEntryWithLineBreaks(['Flutter'], 'Flutter license'),
              ]),
              MapEntry('Nunito', [
                LicenseEntryWithLineBreaks(['Nunito'], 'First notice'),
                LicenseEntryWithLineBreaks(['Nunito'], 'Second notice'),
              ]),
            ],
          ),
        ],
        child: MaterialApp(
          home: const AboutPage(),
          localizationsDelegates: FLocalizations.localizationsDelegates,
          supportedLocales: FLocalizations.supportedLocales,
          theme: appThemes.light.toApproximateMaterialTheme(),
          builder: (context, child) => FTheme(data: appThemes.light, child: child!),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 30));
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Version 1.2.3 (4)'), findsOneWidget);
    expect(find.text('Politique de confidentialité'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Licences'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Application libre sous licence GNU GPL v3.'), findsOneWidget);
    expect(find.text('Flutter'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'NUNI');
    await tester.pumpAndSettle();
    expect(find.text('Flutter'), findsNothing);
    await tester.tap(find.text('Nunito'));
    await tester.pumpAndSettle();
    expect(find.text('First notice'), findsOneWidget);
    expect(find.text('Second notice'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Nunito'), findsOneWidget);
    expect(find.text('Flutter'), findsNothing);
  });

  testWidgets('The licenses of the bundled fonts are available', (tester) async {
    registerFontLicenses();
    final List<String>? packages = await tester.runAsync(() async => [await for (final entry in LicenseRegistry.licenses) ...entry.packages]);
    expect(packages, containsAll(['Caveat', 'Luckiest Guy', 'Nunito']));
  });
}
