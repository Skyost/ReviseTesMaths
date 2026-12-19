import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/question.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/settings/settings.dart';
import 'package:revise_tes_maths/model/stats.dart';
import 'package:revise_tes_maths/pages/categories.dart';
import 'package:revise_tes_maths/pages/home.dart';
import 'package:revise_tes_maths/pages/questions/answers_review.dart';
import 'package:revise_tes_maths/pages/questions/end.dart';
import 'package:revise_tes_maths/pages/questions/page.dart';
import 'package:revise_tes_maths/pages/questions/question_display.dart';
import 'package:revise_tes_maths/pages/questions/settings.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/utils/grade_colors.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/math_keyboard.dart';
import 'package:revise_tes_maths_questions/question.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Two fluency levels, each with two exercises.
Map<String, dynamic> _fluencyBundle() => {
  'id': kFluencyGradeId,
  'name': 'Automatismes',
  'short': 'Auto',
  'chapters': ['/$kFluencyGradeId/seconde', '/$kFluencyGradeId/troisieme'],
  'content': [
    for (final (id, name) in [('seconde', 'Seconde'), ('troisieme', 'Troisième')])
      {
        'id': id,
        'name': name,
        'icon': 0,
        'description': 'Exercices de $name',
        'questions': ['/$kFluencyGradeId/$id/1.json', '/$kFluencyGradeId/$id/2.json'],
        'content': [
          for (int i = 1; i <= 2; i++)
            {
              'type': 'input',
              'decimalOnly': true,
              'variables': {'a': 'randint(1, 100)'},
              'text': '$name $i : {{a}}',
              'answer': '{{a}}',
            },
        ],
      },
  ],
};

Widget _app(Widget child, {AppDatabase? database, FThemeData? theme}) => ProviderScope(
  overrides: [
    if (database != null) appDatabaseProvider.overrideWithValue(database),
    currentGradeProvider.overrideWithBuild((_, _) => const Grade(id: 'seconde', name: 'Seconde', short: '2nde', chapters: [])),
    chapterListProvider.overrideWith((_) => Stream.value([])),
    statsProvider.overrideWithBuild((_, _) => const Stats()),
    autoRefreshCurrentGradeSettingsEntryProvider.overrideWithBuild((_, _) => false),
    showIntroSettingsEntryProvider.overrideWithBuild((_, _) => false),
    enableScoresSettingsEntryProvider.overrideWithBuild((_, _) => false),
    enableMemorizationChipsSettingsEntryProvider.overrideWithBuild((_, _) => false),
    clapScoreProvider.overrideWithBuild((_, _) => const ClapScoreData(value: 0, gradeId: 'seconde')),
    flameScoreProvider.overrideWithBuild((_, _) => const FlameScoreData(value: 0)),
  ],
  child: MaterialApp(
    localizationsDelegates: FLocalizations.localizationsDelegates,
    supportedLocales: FLocalizations.supportedLocales,
    theme: (theme ?? appThemes.light).toApproximateMaterialTheme(),
    builder: (context, child) => FTheme(data: theme ?? appThemes.light, child: child!),
    home: child,
    routes: {
      QuestionsPage.routeName: (context) => ModalRoute.settingsOf(context)!.arguments as QuestionsPage,
    },
  ),
);

/// Presses the keys of the math keyboard with the given labels.
Future<void> _type(WidgetTester tester, List<String> keys) async {
  for (final String key in keys) {
    await tester.tap(find.bySemanticsLabel(key).last);
    await tester.pump();
  }
}

/// The text of the math field.
String _typed(WidgetTester tester) => tester.widget<MathField>(find.byType(MathField)).controller.text;

void main() {
  setUpAll(() async {
    final FontLoader loader = FontLoader('packages/forui/Inter');
    loader.addFont(rootBundle.load('packages/forui/assets/fonts/inter/Inter.ttf'));
    await loader.load();
  });

  testWidgets('The modern style follows the same series flow as the neo-brutalism style', (tester) async {
    final database = AppDatabase(executor: NativeDatabase.memory());
    addTearDown(database.close);
    await tester.runAsync(
      () => database.questionDao.replaceContent(
        questions: const [
          InputQuestion(chapterId: 'maths', text: '1 + 1', answer: '2'),
          InputQuestion(chapterId: 'maths', text: '1 + 2', answer: '3'),
        ],
      ),
    );
    final FThemeData theme = buildAppTheme(Brightness.light, style: .modern, gradeColor: GradeColors.second.background);
    await tester.pumpWidget(
      _app(
        const QuestionCategoryPickerPage(chapterId: 'maths'),
        database: database,
        theme: theme,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Questions normales'));
    await tester.pumpAndSettle();
    expect(find.text('Paramètres de la série'), findsOneWidget);
    await tester.tap(find.text("C'est parti !"));
    await tester.pumpAndSettle();
    expect(find.text('Question 1/2'), findsOneWidget);
    await tester.tap(find.byIcon(FLucideIcons.x));
    await tester.pumpAndSettle();
    expect(find.text('Série en cours'), findsOneWidget);
    await tester.tap(find.text('Oui'));
    await tester.pumpAndSettle();
    expect(find.text('Quel type de questions souhaites-tu faire ?'), findsOneWidget);
    // Release the live question-count stream before closing the in-memory database.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('The modern style shows the same results and correction as the neo-brutalism style', (tester) async {
    final FThemeData theme = buildAppTheme(Brightness.dark, style: .modern, gradeColor: GradeColors.second.background);
    final List<ChapterQuestionContext<Object?>> questions = [
      for (int i = 1; i <= 2; i++) ChapterQuestionContext(InputQuestion(chapterId: 'maths', text: 'Combien font $i + 1 ?', answer: '${i + 1}')),
    ];
    const List<Answer<String>> answers = [Answer(object: '2', isCorrect: true), Answer(object: '4')];
    await tester.pumpWidget(
      _app(
        EndOfQuestions(questions: questions, answers: answers, onDone: () {}),
        theme: theme,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Fin des questions'), findsOneWidget);
    await tester.tap(find.text('Voir la correction'));
    await tester.pumpAndSettle();
    expect(find.text('Correction'), findsOneWidget);
    expect(find.text('Question 1'), findsOneWidget);
    expect(find.text('Question 2'), findsOneWidget);
  });

  testWidgets('A series advances exactly once per answer and reviews the correct score', (tester) async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final List<ChapterQuestionContext<Object?>> questions = [
      for (int i = 1; i <= 3; i++) ChapterQuestionContext(InputQuestion(chapterId: 'maths', text: 'Combien font $i + 1 ?', answer: '${i + 1}')),
    ];
    await tester.pumpWidget(_app(QuestionsPage(questions: questions, enableCounter: true)));
    await tester.pumpAndSettle();
    final ProviderContainer container = ProviderScope.containerOf(tester.element(find.byType(QuestionsPage)));
    final ProviderSubscription<AsyncValue<List<Chapter>>> chapters = container.listen(chapterListProvider, (_, _) {});
    addTearDown(chapters.close);
    await tester.pump(const Duration(seconds: 2));
    for (int i = 1; i <= 3; i++) {
      expect(find.text('Question $i/3'), findsOneWidget);
      expect(_typed(tester), isEmpty);
      await _type(tester, ['2']);
      await tester.pumpAndSettle();
      final Finder submit = find.text(i == 3 ? 'Terminer' : 'Suivant');
      await tester.tap(submit);
      // A second tap before the next frame must not submit another answer.
      await tester.tap(submit);
      await tester.pumpAndSettle();
    }
    final EndOfQuestions end = tester.widget<EndOfQuestions>(find.byType(EndOfQuestions));
    expect(end.answers.map((answer) => answer.isCorrect), [true, false, false]);
    expect(end.duration!.inSeconds, greaterThanOrEqualTo(2));
    expect(container.read(clapScoreProvider).value?.value, 1);
    expect(container.read(flameScoreProvider).value?.value, 1);
    await tester.ensureVisible(find.text('Voir la correction'));
    await tester.tap(find.text('Voir la correction'));
    await tester.pumpAndSettle();
    expect(find.text('Question 3'), findsOneWidget);
  });

  testWidgets('System back asks before leaving a series and exits the results directly', (tester) async {
    final ChapterQuestionContext<Object?> question = ChapterQuestionContext(const InputQuestion(chapterId: 'maths', text: '1 + 1 ?', answer: '2'));
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => FButton(
            onPress: () => QuestionsPage.push(context, questions: [question], preview: true),
            child: const Text('Commencer'),
          ),
        ),
      ),
    );
    for (final finish in [false, true]) {
      await tester.tap(find.text('Commencer'));
      await tester.pumpAndSettle();
      await _type(tester, ['2']);
      await tester.pumpAndSettle();
      if (finish) {
        await tester.tap(find.text('Terminer'));
        await tester.pumpAndSettle();
        expect(find.byType(EndOfQuestions), findsOneWidget);
        await tester.binding.handlePopRoute();
      } else {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Série en cours'), findsOneWidget);
        await tester.tap(find.text('Non'));
        await tester.pumpAndSettle();
        expect(_typed(tester), '2');
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Oui'));
      }
      await tester.pumpAndSettle();
      expect(find.text('Commencer'), findsOneWidget);
      expect(find.text('Série en cours'), findsNothing);
    }
  });

  testWidgets('Trying an unsaved question does not affect scores or revision dates', (tester) async {
    final ChapterQuestionContext<Object?> question = ChapterQuestionContext.custom(const InputQuestion(chapterId: 'custom-1', text: '1 + 1 ?', answer: '2'));
    await tester.pumpWidget(_app(QuestionsPage(questions: [question], preview: true)));
    await tester.pumpAndSettle();
    final ProviderContainer container = ProviderScope.containerOf(tester.element(find.byType(QuestionsPage)));
    await _type(tester, ['2']);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminer'));
    await tester.pumpAndSettle();
    expect(tester.widget<EndOfQuestions>(find.byType(EndOfQuestions)).answers.single.isCorrect, isTrue);
    expect(container.read(clapScoreProvider).value?.value, 0);
    expect(container.read(flameScoreProvider).value?.value, 0);
    expect(container.read(statsProvider).value?.lastRevisionDate, isNull);
  });

  testWidgets('Missing operations show a single dialog and leave training available', (tester) async {
    final exercises = Completer<List<ChapterQuestion>>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mentalCalculationExercisesProvider.overrideWith((_) => exercises.future)],
        child: _app(const HomePage()),
      ),
    );
    await tester.pumpAndSettle();
    final Finder tile = find.text('Calcul mental');
    // The list builds its children lazily: the first scroll only reveals the real extent.
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.tap(tile);
    exercises.complete(const [InputQuestion(chapterId: 'plus', text: '1 + 1 ?', answer: '2')]);
    await tester.pumpAndSettle();
    expect(find.text('Série indisponible'), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    expect(find.text('Série indisponible'), findsNothing);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.text('Série indisponible'), findsOneWidget);
  });

  testWidgets('A failed draw releases the category picker for a new attempt', (tester) async {
    final database = AppDatabase(executor: NativeDatabase.memory());
    addTearDown(database.close);
    await tester.runAsync(
      () => database.questionDao.replaceContent(
        questions: const [InputQuestion(chapterId: 'test', text: '{{missing}}', answer: '2')],
      ),
    );
    await tester.pumpWidget(_app(const QuestionCategoryPickerPage(chapterId: 'test'), database: database));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Questions normales'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text("C'est parti !"));
    await tester.tap(find.text("C'est parti !"));
    await tester.pumpAndSettle();
    expect(find.text('Série indisponible'), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mixte'));
    await tester.pumpAndSettle();
    expect(find.byType(QuestionListSettingsSheet), findsOneWidget);
  });

  testWidgets('A fluency series can use a different level without changing the saved grade', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final database = AppDatabase(executor: NativeDatabase.memory());
    addTearDown(database.close);
    final bundle = GradeBundle.fromJson(_fluencyBundle());
    await tester.runAsync(() => database.questionDao.replaceContent(chapters: bundle.chapters, questions: bundle.questions));
    await tester.pumpWidget(_app(const HomePage(), database: database));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Automatismes'));
    await tester.tap(find.text('Automatismes'));
    await tester.pumpAndSettle();
    expect(find.text('Exercices de Seconde'), findsOneWidget);
    await tester.tapAt(tester.getTopRight(find.byType(FSlider)) + const Offset(-12, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Troisième'));
    await tester.pumpAndSettle();
    expect(find.text('Exercices de Troisième'), findsOneWidget);
    await tester.tap(find.text('Chronomètre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text("C'est parti !"));
    await tester.pumpAndSettle();
    final QuestionsPage page = tester.widget<QuestionsPage>(find.byType(QuestionsPage));
    expect(page.enableCounter, isTrue);
    expect(page.questions, hasLength(20));
    expect(page.questions.every((context) => context is InputQuestionContext && context.question.chapterId == 'troisieme'), isTrue);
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
              settings = await QuestionListSettingsSheet.configure(context, settings: const MentalCalculationQuestionListSettings(), maxQuestionCount: 20);
            },
            child: const Text('Configurer'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Configurer'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Additions'));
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
    final question = ChapterQuestionContext(
      const InputQuestion(chapterId: 'seconde', text: 'Quelle est la moitié de −3 ?', answer: '-1,5', decimalOnly: true, explanation: 'On divise par deux.'),
    ) as InputQuestionContext;
    Answer<Object?>? submitted;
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
    expect(find.bySemanticsLabel('Fraction'), findsNothing);
    await _type(tester, ['1', 'Virgule']);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminer'));
    expect(submitted, isNull);
    await _type(tester, ['5', 'Moins']);
    await tester.pumpAndSettle();
    expect(_typed(tester), '-1,5');
    await tester.tap(find.text('Terminer'));
    expect(question.verify(submitted!.object as String), isTrue);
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
