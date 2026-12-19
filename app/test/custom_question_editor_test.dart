import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/custom_questions/custom_questions.dart';
import 'package:revise_tes_maths/model/custom_questions/database.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/pages/custom_questions/editor.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths_questions/question.dart';

/// Checks that a student can write a question and is told what is missing.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('A typed-answer question is validated, then saved', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase app = AppDatabase(executor: NativeDatabase.memory());
    final CustomQuestionDao database = app.customQuestionDao;
    final int deckId = (await tester.runAsync(() => database.createDeck('Puissances')))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(app),
        ],
        child: MaterialApp(
          localizationsDelegates: FLocalizations.localizationsDelegates,
          supportedLocales: FLocalizations.supportedLocales,
          theme: appThemes.light.toApproximateMaterialTheme(),
          builder: (context, child) => FTheme(data: appThemes.light, child: child!),
          home: Builder(
            builder: (context) => Center(
              child: GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CustomQuestionEditorPage(deckId: deckId))),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Écris l\'énoncé de la question.'), findsOneWidget);

    await tester.tap(find.text('Réponse à saisir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).first, r'Combien vaut $3^2$ ?');
    await tester.pumpAndSettle();
    expect(find.text('Aperçu'), findsOneWidget);

    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Écris la réponse attendue.'), findsOneWidget);

    await tester.enterText(find.widgetWithText(FTextField, 'Réponse attendue'), '9');
    await tester.tap(find.text('Enregistrer'));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    expect(find.text('Ouvrir'), findsOneWidget);

    final List<CustomQuestion> questions = (await tester.runAsync(() => database.listQuestions(deckId)))!;
    expect(questions, hasLength(1));
    expect(questions.single.question, isA<InputQuestion>().having((question) => question.answer, 'answer', '9'));
    await tester.runAsync(app.close);
  });

  testWidgets('Editing a choice question keeps the other types, and an association is checked before saving', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase app = AppDatabase(executor: NativeDatabase.memory());
    final CustomQuestionDao database = app.customQuestionDao;
    final int deckId = (await tester.runAsync(() => database.createDeck('Fractions')))!;
    final String chapterId = CustomDeck.chapterIdOf(deckId);
    final int id = (await tester.runAsync(
      () => database.addQuestion(deckId, ChoiceQuestion(chapterId: chapterId, text: 'Moitié de 1 ?', choices: const ['0,5', '2'], answers: const {1})),
    ))!;
    final CustomQuestion question = (await tester.runAsync<CustomQuestion?>(() => database.getQuestion(id)))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(app)],
        child: MaterialApp(
          localizationsDelegates: FLocalizations.localizationsDelegates,
          supportedLocales: FLocalizations.supportedLocales,
          theme: appThemes.light.toApproximateMaterialTheme(),
          builder: (context, child) => FTheme(data: appThemes.light, child: child!),
          home: Builder(
            builder: (context) => Center(
              child: GestureDetector(
                onTap: () => CustomQuestionEditorPage.push(context, deckId: deckId, question: question),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
          routes: {CustomQuestionEditorPage.routeName: (context) => ModalRoute.settingsOf(context)!.arguments as CustomQuestionEditorPage},
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FTextField, 'Proposition 1'), findsOneWidget);
    expect(find.text('0,5'), findsOneWidget);

    // A third choice is kept when switching to another type and back.
    await tester.tap(find.text('Ajouter une proposition'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(FTextField, 'Proposition 3'), '1/2');
    await tester.tap(find.text('Association'));
    await tester.pumpAndSettle();
    expect(find.text('1/2'), findsNothing);
    await tester.tap(find.text('Choix'));
    await tester.pumpAndSettle();
    expect(find.text('1/2'), findsOneWidget);

    // An association needs an answer for each item.
    await tester.tap(find.text('Association'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(FTextField, 'Élément 1'), '1/2');
    await tester.enterText(find.widgetWithText(FTextField, 'Élément 2'), '1/4');
    await tester.enterText(find.widgetWithText(FTextField, 'Réponse 1'), '0,5');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Chaque élément doit avoir sa réponse.'), findsOneWidget);
    await tester.enterText(find.widgetWithText(FTextField, 'Réponse 2'), '0,25');
    await tester.tap(find.text('Enregistrer'));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    expect(find.text('Ouvrir'), findsOneWidget);

    final CustomQuestion saved = (await tester.runAsync<CustomQuestion?>(() => database.getQuestion(id)))!;
    expect(saved.question, isA<AssociationQuestion>().having((question) => question.associations, 'associations', {'1/2': '0,5', '1/4': '0,25'}));
    await tester.runAsync(app.close);
  });
}
