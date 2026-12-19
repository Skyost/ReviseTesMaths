import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/pages/questions/answers_review.dart';
import 'package:revise_tes_maths/pages/questions/settings.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/questions/figure.dart';
import 'package:revise_tes_maths/widgets/questions/math_keyboard.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';
import 'package:val_latex_flutter/val_latex_flutter.dart';

import 'campaign.dart';
import 'demo.dart';

/// Loads the application fonts before building any widget or measuring a caption.
Future<void> loadFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<Object?>;
  for (final Map<String, dynamic> family in manifest.cast<Map<String, dynamic>>()) {
    final FontLoader loader = FontLoader(family['family'] as String);
    for (final Map<String, dynamic> font in (family['fonts'] as List<Object?>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
  // Register the math glyphs before the first capture so the fonts never change mid-frame.
  await Future.wait([MathPainter.preloadFont(MathFont.latinModern), MathPainter.preloadFont(MathFont.stixTwo)]);
  // SVG axis labels explicitly request the system sans-serif font.
  final FontLoader sans = FontLoader('sans-serif');
  sans.addFont(rootBundle.load('packages/forui/assets/fonts/inter/Inter.ttf'));
  await sans.load();
  final FontLoader emoji = FontLoader('Noto Color Emoji');
  emoji.addFont(Future.value(ByteData.sublistView(File('tool/screenshots/assets/emoji.ttf').readAsBytesSync())));
  await emoji.load();
}

/// Renders the selected application viewport, including modal routes.
Future<Uint8List> capture(WidgetTester tester, Shot shot, Demo demo) async {
  final Device device = shot.device;
  debugDefaultTargetPlatformOverride = device.apple ? TargetPlatform.iOS : TargetPlatform.android;
  tester.view
    ..devicePixelRatio = device.ratio
    ..physicalSize = Size(device.pixelWidth.toDouble(), device.pixelHeight.toDouble());
  const channel = MethodChannel('plugins.flutter.io/url_launcher');
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async => call.method == 'canLaunch');
  try {
    // Widget tests have no system emoji fallback. Keep the app's typeface and
    // supply the three score glyphs that a mobile OS would normally provide.
    final FThemeData theme = buildAppTheme(
      shot.theme == 'dark' ? Brightness.dark : Brightness.light,
      touch: true,
      fontFamilyFallback: const ['Noto Color Emoji'],
    );
    final GlobalKey boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: demo.scope(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('fr'),
            localizationsDelegates: FLocalizations.localizationsDelegates,
            supportedLocales: FLocalizations.supportedLocales,
            theme: theme.toApproximateMaterialTheme(),
            builder: (context, child) => FTheme(
              data: theme,
              child: ColoredBox(
                color: theme.colors.background,
                child: child,
              ),
            ),
            home: demo.page(shot.scene),
          ),
        ),
      ),
    );
    await _settle(tester);
    await _openScene(tester, shot, demo);
    expect(find.byType(ErrorWidget), findsNothing);

    final RenderRepaintBoundary render = tester.renderObject(find.byKey(boundary));
    return (await tester.runAsync(() async {
      final ui.Image image = await render.toImage(pixelRatio: device.ratio);
      try {
        expect(image.width, device.pixelWidth);
        expect(image.height, device.pixelHeight);
        return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
      } finally {
        image.dispose();
      }
    }))!;
  } finally {
    await tester.pumpWidget(const SizedBox.shrink());
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
    tester.view.reset();
    debugDefaultTargetPlatformOverride = null;
  }
}

/// Waits for delayed vector transitions as well as animations that have already started.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pumpAndSettle();
}

/// Opens a sheet or enters a sample answer using the same controls as the student.
Future<void> _openScene(WidgetTester tester, Shot shot, Demo demo) async {
  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  switch (shot.scene) {
    case Scene.home:
      expect(find.text(demo.grade.name), findsOneWidget);
      expect(find.text(demo.chapters.first.name), findsOneWidget);
    case Scene.grades:
      expect(find.text('Choisis ta classe'), findsOneWidget);
    case Scene.figure:
      expect(find.byType(QuestionFigureWidget), findsOneWidget);
      expect(find.text(demo.figure.question.figure!.description), findsNothing);
      tester.widget<MathField>(find.byType(MathField)).controller.insert(demo.figure.parsedAnswer.split(''));
      await tester.pumpAndSettle();
    case Scene.pairs:
      final String first = demo.pairs.parsedAnswers[demo.pairs.targetAssociations[0]!];
      await tap(find.byWidgetPredicate((widget) => widget is QuestionTextWidget && widget.text == first));
      expect(find.byIcon(FLucideIcons.undo2), findsOneWidget);
    case Scene.mental:
    case Scene.fluency:
      final Finder training = find.text(shot.scene == Scene.mental ? 'Calcul mental' : 'Automatismes');
      if (training.evaluate().isEmpty) {
        await tester.scrollUntilVisible(training, 300, scrollable: find.byType(Scrollable).first);
      }
      await tap(training);
      final Finder sheet = find.byType(QuestionListSettingsSheet);
      expect(sheet, findsOneWidget);
      if (shot.scene == Scene.mental) {
        await tap(find.text('Nombres décimaux'));
        await tap(find.text('Chronomètre'));
        final Rect bounds = tester.getRect(sheet);
        expect(tester.getTopLeft(find.text('Paramètres de la série')).dy, greaterThanOrEqualTo(bounds.top));
        expect(tester.getBottomLeft(find.byType(StartSeriesButton)).dy, lessThanOrEqualTo(bounds.bottom));
      } else {
        await tap(find.text('Classe'));
        expect(find.text('Terminale'), findsOneWidget);
      }
    case Scene.correction:
      await tap(find.text('Voir la correction'));
      await tester.timedDrag(find.byType(AnswersReview), Offset(0, -shot.device.height * 0.30), const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
      await tap(find.text('Question 1'));
      expect(find.byWidgetPredicate((widget) => widget is QuestionTextWidget && widget.text == demo.questions.first.explanation), findsOneWidget);
    case Scene.score:
      expect(find.bySemanticsLabel(RegExp('9 sur 10')), findsOneWidget);
  }
}
