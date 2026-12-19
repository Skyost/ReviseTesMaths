import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/pages/questions/answers_review.dart';
import 'package:revise_tes_maths/pages/questions/question_display.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/math_keyboard.dart';
import 'package:revise_tes_maths_questions/expression.dart';
import 'package:revise_tes_maths_questions/question.dart';

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: FLocalizations.localizationsDelegates,
  supportedLocales: FLocalizations.supportedLocales,
  theme: appThemes.light.toApproximateMaterialTheme(),
  builder: (context, child) => FTheme(data: appThemes.light, child: child!),
  home: child,
);

/// Displays a single question and returns the submitted answer.
Future<Answer<Object?>? Function()> _display(WidgetTester tester, QuestionContext<Object?> question) async {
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
  return () => submitted;
}

/// Presses the keys of the math keyboard with the given labels.
Future<void> _type(WidgetTester tester, List<String> keys) async {
  for (final String key in keys) {
    await tester.tap(find.bySemanticsLabel(key).last);
    await tester.pump();
  }
}

void main() {
  setUpAll(() async {
    final FontLoader loader = FontLoader('packages/forui/Inter');
    loader.addFont(rootBundle.load('packages/forui/assets/fonts/inter/Inter.ttf'));
    await loader.load();
  });

  testWidgets('An expression is typed on the math keyboard and its form is checked', (tester) async {
    final context = ChapterQuestionContext(
      const ExpressionQuestion(chapterId: 'maths', text: r'Développer $3(x+4)$.', answer: '3x+12', form: ExpressionForm.developed),
    ) as ExpressionQuestionContext;
    final Answer<Object?>? Function() submitted = await _display(tester, context);
    await _type(tester, ['3', 'Parenthèse ouvrante', 'x', 'Plus', '4', 'Parenthèse fermante']);
    await tester.tap(find.text('Terminer'));
    expect(submitted()!.object, '3(x+4)');
    expect(context.verify('3(x+4)'), isFalse);
    expect(context.hint('3(x+4)'), contains('développée'));

    await _type(tester, List.filled(6, 'Effacer'));
    await _type(tester, ['3', 'x', 'Plus', '1', '2']);
    await tester.tap(find.text('Terminer'));
    expect(submitted()!.object, '3x+12');
    expect(context.verify('3x+12'), isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('A fraction is typed on the number keyboard', (tester) async {
    final context = ChapterQuestionContext(const InputQuestion(chapterId: 'maths', text: 'Probabilité ?', answer: '-0,3')) as InputQuestionContext;
    final Answer<Object?>? Function() submitted = await _display(tester, context);
    expect(find.bySemanticsLabel('Racine carrée'), findsNothing);
    await _type(tester, ['3', 'Fraction']);
    await tester.tap(find.text('Terminer'));
    expect(submitted(), isNull);
    await _type(tester, ['1', '0', 'Moins']);
    await tester.tap(find.text('Terminer'));
    expect(submitted()!.object, '-3/(10)');
    expect(context.verify('-3/(10)'), isTrue);
    expect(context.verify('-(3)/(10)'), isTrue);
    expect(context.canSubmit('(3)/(10)2'), isFalse);
    await tester.pumpAndSettle();
  });

  test('Backspace never leaves a hidden parenthesis behind', () {
    String erase(String text, {int left = 0, int times = 1}) {
      final controller = MathFieldController(text);
      for (int i = 0; i < left; i++) {
        controller.move(-1);
      }
      for (int i = 0; i < times; i++) {
        controller.backspace();
      }
      return controller.text;
    }

    expect(erase('-3/(11)', left: 3), '-311');
    expect(erase('(3)/(11)', left: 3), '311');
    expect(erase('(3)/(11)', left: 7), '311');
    expect(erase('()/()', left: 4), '');
    expect(erase('3/()', left: 1), '3');
    expect(erase('3/(11)'), '3/(1)');
    expect(erase('3/(11)', times: 4), '');
    expect(erase('x^(2)', times: 2), 'x');
    expect(erase('√(12)', left: 3), '12');
    expect(erase('3(x+4)/(2)', left: 8), '3x+4)/(2)');
    expect(erase('3(x+4)', times: 1), '3(x+4');
    expect(erase('2(3)/(4)', left: 2), '2(3)4');
  });

  test('Words are compared without the capitals added by phones', () {
    final context = ChapterQuestionContext.custom(const InputQuestion(chapterId: 'custom-1', text: 'Quel solide ?', answer: 'cône')) as InputQuestionContext;
    expect(context.verify('Cône '), isTrue);
    expect(context.verify('cone'), isFalse);
  });

  testWidgets('A physical keyboard types the keys of the layout', (tester) async {
    final context = ChapterQuestionContext(const ExpressionQuestion(chapterId: 'maths', text: 'Réduire.', answer: '3x+12')) as ExpressionQuestionContext;
    final Answer<Object?>? Function() submitted = await _display(tester, context);
    for (final (key, character) in [
      (LogicalKeyboardKey.digit3, '3'),
      (LogicalKeyboardKey.keyY, 'y'),
      (LogicalKeyboardKey.keyX, 'x'),
      (LogicalKeyboardKey.numpadAdd, '+'),
      (LogicalKeyboardKey.digit2, '2'),
      (LogicalKeyboardKey.arrowLeft, null),
      (LogicalKeyboardKey.digit1, '1'),
      (LogicalKeyboardKey.digit4, '4'),
      (LogicalKeyboardKey.backspace, null),
    ]) {
      await tester.sendKeyEvent(key, character: character);
    }
    await tester.pump();
    await tester.tap(find.text('Terminer'));
    expect(submitted()!.object, '3x+12');
    await tester.pumpAndSettle();
  });

  testWidgets('A student question answered with words keeps the text field', (tester) async {
    final Answer<Object?>? Function() submitted = await _display(tester, ChapterQuestionContext.custom(const InputQuestion(chapterId: 'custom-1', text: 'Quel solide ?', answer: 'cône')));
    expect(find.byType(MathKeyboard), findsNothing);
    await tester.enterText(find.byType(EditableText), 'cône');
    await tester.pump();
    await tester.tap(find.text('Terminer'));
    expect(submitted()!.object, 'cône');
    await tester.pumpAndSettle();
  });

  testWidgets('The arrows move from one field to the next', (tester) async {
    final context = ChapterQuestionContext(
      const FieldsQuestion(
        chapterId: 'maths',
        text: r'Donner les coordonnées du milieu $I$.',
        rows: [
          [r'$I([[3]];[[-1]])$'],
        ],
      ),
    ) as FieldsQuestionContext;
    final Answer<Object?>? Function() submitted = await _display(tester, context);
    await tester.tap(find.text('Terminer'));
    expect(submitted(), isNull);
    await _type(tester, ['3', 'Vers la droite', 'Moins', '1']);
    await tester.tap(find.text('Terminer'));
    expect(submitted()!.object, ['3', '-1']);
    expect(context.verify(['3', '-1']), isTrue);
    expect(context.verify(['-1', '3']), isFalse);
    await tester.pumpAndSettle();
  });

  testWidgets('Items are shuffled, then reviewed in the expected order', (tester) async {
    final context = ChapterQuestionContext(
      const OrderQuestion(chapterId: 'maths', text: 'Ranger dans l’ordre croissant.', items: [r'$-2$', r'$0{,}5$', r'$3$'], separator: r'$<$'),
    ) as OrderQuestionContext;
    expect(context.parsedItems, isNot(context.expectedItems));
    final Answer<Object?>? Function() submitted = await _display(tester, context);
    expect(find.byIcon(FLucideIcons.gripVertical), findsNWidgets(3));
    await tester.tap(find.text('Terminer'));
    expect(context.verify(submitted()!.object as List<int>), isFalse);
    final List<int> expected = [for (final item in context.expectedItems) context.parsedItems.indexOf(item)];
    expect(context.verify(expected), isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('The review shows the expected answers of the new types', (tester) async {
    final List<ChapterQuestionContext<Object?>> questions = [
      ChapterQuestionContext(const ExpressionQuestion(chapterId: 'maths', text: r'Calculer $\sqrt{12}$.', answer: '2√3')),
      ChapterQuestionContext(
        const FieldsQuestion(
          chapterId: 'maths',
          text: 'Compléter le tableau de proportionnalité.',
          isTable: true,
          rows: [
            [r'Masse (en g)', r'$100$', r'$250$'],
            [r'Prix (en €)', r'$3$', '[[7,5]]'],
          ],
        ),
      ),
      ChapterQuestionContext(const OrderQuestion(chapterId: 'maths', text: 'Ranger.', items: [r'$1$', r'$2$', r'$3$'])),
    ];
    final answers = <Answer<Object?>>[
      const Answer<String>(object: '√12'),
      const Answer<List<String>>(object: ['7']),
      const Answer<List<int>>(object: [2, 1, 0]),
    ];
    tester.view.physicalSize = const Size(1080, 4000);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(_app(AnswersReview(questions: questions, answers: answers)));
    for (int i = 1; i <= 3; i++) {
      await tester.tap(find.text('Question $i'));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
    expect(find.textContaining('simplifiée'), findsOneWidget);
    expect(find.textContaining('Ordre attendu', findRichText: true), findsOneWidget);
  });

  testWidgets('The correction marks the wrong answers and the expected ones in every question', (tester) async {
    final List<ChapterQuestionContext<Object?>> questions = [
      ChapterQuestionContext<Object?>(const YesNoQuestion(chapterId: 'test', text: 'Pi est rationnel.', answer: 'false')),
      ChapterQuestionContext<Object?>(const ChoiceQuestion(chapterId: 'test', text: 'Quel nombre est pair ?', choices: ['deux', 'trois', 'cinq'], answers: {1})),
      ChapterQuestionContext<Object?>(const InputQuestion(chapterId: 'test', text: 'Quel solide ?', answer: 'cône')),
    ];
    final ChoiceQuestionContext choice = questions[1] as ChoiceQuestionContext;
    final int wrong = [0, 1, 2].firstWhere((index) => !choice.targetChoices.contains(index));
    final List<Answer<Object?>> answers = [
      const Answer<bool?>(object: true),
      Answer<Set<int>>(object: {wrong}),
      const Answer<String>(object: 'cube'),
    ];
    tester.view.physicalSize = const Size(1080, 4000);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(_app(AnswersReview(questions: questions, answers: answers)));
    for (int i = 1; i <= 3; i++) {
      await tester.tap(find.text('Question $i'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Mauvaise réponse.'), findsNWidgets(3));
    expect(find.widgetWithIcon(FTile, FLucideIcons.circleX), findsNWidgets(2));
    expect(find.widgetWithIcon(FTile, FLucideIcons.circleCheck), findsNWidgets(2));
    expect(find.textContaining('Réponse attendue : cône', findRichText: true), findsWidgets);
  });
}
