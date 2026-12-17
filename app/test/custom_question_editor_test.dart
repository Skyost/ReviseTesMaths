import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/custom_questions/custom_questions.dart';
import 'package:revise_tes_maths/model/custom_questions/database.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/pages/custom_questions/editor.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';

/// Checks that a student can write a question and is told what is missing.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('A typed-answer question is validated, then saved', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    AppDatabase app = AppDatabase(executor: NativeDatabase.memory());
    CustomQuestionDao database = app.customQuestionDao;
    int deckId = (await tester.runAsync(() => database.createDeck('Puissances')))!;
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

    List<CustomQuestion> questions = (await tester.runAsync(() => database.listQuestions(deckId)))!;
    expect(questions, hasLength(1));
    expect(questions.single.question, isA<InputQuestion>().having((question) => question.answer, 'answer', '9'));
    await tester.runAsync(app.close);
  });
}
