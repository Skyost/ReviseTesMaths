import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency/question.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/settings/auto_refresh_current_grade.dart';
import 'package:revise_tes_maths/model/settings/enable_memorization_chips.dart';
import 'package:revise_tes_maths/model/settings/enable_scores.dart';
import 'package:revise_tes_maths/model/settings/show_intro.dart';
import 'package:revise_tes_maths/model/stats.dart';
import 'package:revise_tes_maths/pages/home.dart';
import 'package:revise_tes_maths/pages/questions/answers_review.dart';
import 'package:revise_tes_maths/pages/questions/page.dart';
import 'package:revise_tes_maths/pages/questions/question_display.dart';
import 'package:revise_tes_maths/pages/questions/settings.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';

Widget _app(Widget child) => ProviderScope(
  overrides: [
    currentGradeProvider.overrideWithBuild((_, _) => const Grade(id: 'seconde', name: 'Seconde', short: '2nde', chapters: [])),
    chapterListProvider.overrideWithBuild((_, _) => []),
    statsProvider.overrideWithBuild((_, _) => const Stats()),
    autoRefreshCurrentGradeSettingsEntryProvider.overrideWithBuild((_, _) => false),
    showIntroSettingsEntryProvider.overrideWithBuild((_, _) => false),
    enableScoresSettingsEntryProvider.overrideWithBuild((_, _) => false),
    enableMemorizationChipsSettingsEntryProvider.overrideWithBuild((_, _) => false),
    clapScoreProvider.overrideWithBuild((_, _) => const ClapScoreData(value: 0)),
    flameScoreProvider.overrideWithBuild((_, _) => const FlameScoreData(value: 0)),
  ],
  child: MaterialApp(
    localizationsDelegates: FLocalizations.localizationsDelegates,
    supportedLocales: FLocalizations.supportedLocales,
    theme: appThemes.light.toApproximateMaterialTheme(),
    builder: (context, child) => FTheme(data: appThemes.light, child: child!),
    home: child,
    routes: {
      QuestionsPage.routeName: (context) {
        final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        return QuestionsPage(
          questions: args[QuestionsPage.questionsArgument],
          enableCounter: args[QuestionsPage.enableCounterArgument],
        );
      },
    },
  ),
);

void main() {
  setUpAll(() async {
    FontLoader loader = FontLoader('packages/forui/Inter');
    loader.addFont(rootBundle.load('packages/forui/assets/fonts/inter/Inter.ttf'));
    await loader.load();
  });

  testWidgets('A fluency series can use a different level without changing the saved grade', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const HomePage()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Automatismes'));
    await tester.tap(find.text('Automatismes'));
    await tester.pumpAndSettle();
    expect(find.text(FluencyLevel.seconde.topics), findsOneWidget);
    await tester.tapAt(tester.getTopRight(find.byType(FSlider)) + const Offset(-12, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Troisième'));
    await tester.pumpAndSettle();
    expect(find.text(FluencyLevel.troisieme.topics), findsOneWidget);
    await tester.tap(find.text('Chronomètre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text("C'est parti !"));
    await tester.pumpAndSettle();
    final page = tester.widget<QuestionsPage>(find.byType(QuestionsPage));
    expect(page.enableCounter, isTrue);
    expect(page.questions, hasLength(20));
    expect(page.questions.every((context) => context.question is FluencyQuestion), isTrue);
    expect(find.text('Question 1/20'), findsOneWidget);
    await tester.tap(find.byIcon(FLucideIcons.x));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oui'));
    await tester.pumpAndSettle();
    expect(find.text('Seconde'), findsOneWidget);
  });

  testWidgets('Mental calculation options can be combined and additions can be disabled', (tester) async {
    MentalCalculationQuestionListSettings? settings;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => FButton(
            onPress: () async {
              settings = await QuestionListSettingsSheet.configure<MentalCalculationQuestionListSettings>(context, maxQuestionCount: 20);
            },
            child: const Text('Configurer'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Configurer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Opérations'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Additions'));
    await tester.pumpAndSettle();
    for (final label in ['Nombres négatifs', 'Nombres décimaux', 'Calculs enchaînés', "C'est parti !"]) {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(settings?.operations, {Operation.minus, Operation.multiply, Operation.divide});
    expect(settings?.allowNegatives, isTrue);
    expect(settings?.allowDecimals, isTrue);
    expect(settings?.allowChains, isFalse);
  });

  testWidgets('Numerical questions reject expressions and show the solution only during review', (tester) async {
    final question = const FluencyQuestion(
      text: 'Quelle est la moitié de −3 ?',
      answer: -1.5,
      explanation: 'On divise par deux.',
    ).toContext();
    Answer? submitted;
    await tester.pumpWidget(
      _app(
        QuestionDisplay(
          questions: [question],
          answers: const [],
          onAnswerSubmitted: (answer) => submitted = answer,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('On divise', findRichText: true), findsNothing);
    await tester.enterText(find.byType(EditableText), '-3/2');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminer'));
    expect(submitted, isNull);
    await tester.enterText(find.byType(EditableText), '1,5');
    await tester.pumpAndSettle();
    await tester.tap(find.text('±'));
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, '-1,5');
    await tester.tap(find.text('Terminer'));
    expect(await question.verify(submitted!.object), isTrue);
    await tester.pumpWidget(
      _app(
        AnswersReview(
          questions: [question],
          answers: const [Answer<String>(object: '1,5')],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Question 1'));
    await tester.pumpAndSettle();
    expect(find.text('±'), findsNothing);
    expect(find.textContaining('Réponse : -1,5', findRichText: true), findsWidgets);
    expect(find.textContaining('On divise', findRichText: true), findsWidgets);
  });
}
