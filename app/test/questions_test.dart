import 'dart:convert';
import 'dart:io';
import 'dart:ui' show CheckedState;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/pool.dart';
import 'package:revise_tes_maths/pages/categories.dart';
import 'package:revise_tes_maths/pages/questions/answers_review.dart';
import 'package:revise_tes_maths/pages/questions/page.dart';
import 'package:revise_tes_maths/pages/questions/question_display.dart';
import 'package:revise_tes_maths/pages/questions/settings.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/app_dialog.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths/widgets/questions/choice.dart';
import 'package:revise_tes_maths/widgets/questions/figure.dart';
import 'package:revise_tes_maths/widgets/questions/math_keyboard.dart';
import 'package:revise_tes_maths/widgets/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';
import 'package:revise_tes_maths_questions/question.dart';
import 'package:val_latex_flutter/val_latex_flutter.dart';

Widget _app(Widget child, {Map<String, WidgetBuilder> routes = const {}}) => ProviderScope(
  child: MaterialApp(
    localizationsDelegates: FLocalizations.localizationsDelegates,
    supportedLocales: FLocalizations.supportedLocales,
    theme: appThemes.light.toApproximateMaterialTheme(),
    builder: (context, child) => FTheme(data: appThemes.light, child: child!),
    home: child,
    routes: routes,
  ),
);

/// Each formula paints all its glyphs in one render object.
Iterable<RenderMath> _formulas(WidgetTester tester, {Finder? within}) {
  final Finder formulas = find.byElementPredicate((element) => element is RenderObjectElement && element.renderObject is RenderMath);
  return tester.renderObjectList<RenderMath>(within == null ? formulas : find.descendant(of: within, matching: formulas));
}

void main() {
  testWidgets('Every active table cell stays visible while typing on a narrow phone', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    final ChapterQuestionContext<Object?> question = ChapterQuestionContext(
      const FieldsQuestion(
        chapterId: 'maths',
        text: 'Compléter le tableau.',
        isTable: true,
        rows: [
          ['x', '1', '2', '3', '4', '5'],
          ['f(x)', '[[1]]', '[[2]]', '[[3]]', '[[4]]', '[[5]]'],
        ],
      ),
    );
    Answer<Object?>? submitted;
    await tester.pumpWidget(_app(QuestionDisplay(questions: [question], answers: const [], onAnswerSubmitted: (answer) => submitted = answer)));
    await tester.pumpAndSettle();
    for (int i = 1; i <= 5; i++) {
      if (i > 1) {
        await tester.tap(find.bySemanticsLabel('Vers la droite'));
        await tester.pump();
      }
      await tester.tap(find.bySemanticsLabel('$i').last);
      await tester.pump();
      final Finder active = find.byWidgetPredicate((widget) => widget is MathField && widget.focused);
      expect(tester.widget<MathField>(active).controller.text, '$i');
      expect(tester.getTopLeft(active).dx, greaterThanOrEqualTo(0));
      expect(tester.getTopRight(active).dx, lessThanOrEqualTo(320));
    }
    await tester.tap(find.text('Terminer'));
    await tester.pumpAndSettle();
    expect(submitted!.object, ['1', '2', '3', '4', '5']);
  });

  testWidgets('An eight-column variation table fits in a narrow question', (tester) async {
    const table = r'''Lire les variations de $f$.

| $x$ | $-3$ |   | $-1$ |   | $2$ |   | $5$ |
| --- | --- | --- | --- | --- | --- | --- | --- |
| $f(x)$ | $1$ | $\nearrow$ | $6$ | $\searrow$ | $-2$ | $\nearrow$ | $4$ |''';
    // Match the available width on a 340 px phone after applying the page padding.
    await tester.pumpWidget(
      _app(
        const Center(
          child: SizedBox(width: 308, child: QuestionTextWidget(text: table)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Table), findsOneWidget);
    expect(tester.getSize(find.byType(Table)).width, lessThanOrEqualTo(308));
    expect(find.descendant(of: find.byType(Table), matching: find.byType(Math)), findsWidgets);
  });

  // Include accents such as \overline when measuring the intrinsic width of table columns.
  for (final grade in ['sixieme', 'cinquieme', 'quatrieme', 'troisieme', 'seconde', 'premiere-stmg']) {
    final bundle = File('../website/public/api/v1/$grade/bundle.json');
    testWidgets('Every table of $grade is laid out on a phone', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);
      final List<ChapterQuestion> questions = GradeBundle.fromJson(jsonDecode(bundle.readAsStringSync()) as Map<String, dynamic>).questions;
      for (final ChapterQuestion question in questions.where((q) => q.text.contains('\n|') || (q is FieldsQuestion && q.isTable))) {
        await tester.pumpWidget(_app(QuestionDisplay(key: ObjectKey(question), questions: [ChapterQuestionContext(question)], answers: const [])));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: question.text);
        for (final RenderMath formula in _formulas(tester, within: find.byType(Table))) {
          expect(formula.mathLayout.lineCount, 1, reason: question.text);
        }
      }
    }, skip: !bundle.existsSync());
  }

  // Use a real diagram compiled with the question bank when running integration tests.
  final file = File('../website/public/api/v1/troisieme/bundle.json');
  testWidgets('Zooming in on a graph preserves the current answer', (tester) async {
    final grade = GradeBundle.fromJson(jsonDecode(file.readAsStringSync()) as Map<String, dynamic>);
    final InputQuestion graph = grade.questions.whereType<InputQuestion>().firstWhere((q) => q.chapterId == 'fonctions' && q.figure != null);
    final ChapterQuestionContext<Object?> question = ChapterQuestionContext(graph);
    await tester.pumpWidget(_app(QuestionDisplay(questions: [question], answers: const [])));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3, character: '3');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(QuestionFigureWidget));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.tap(find.byIcon(FLucideIcons.x));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(tester.widget<MathField>(find.byType(MathField)).controller.text, '3');
  }, skip: !file.existsSync());

  testWidgets('The fraction key leaves room above and below the formula', (tester) async {
    final controller = MathFieldController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(Center(child: MathKeyboard(controller: controller))));
    final Finder key = find.byWidgetPredicate((widget) => widget is FButton && widget.semanticsLabel == 'Fraction');
    final Finder formula = find.descendant(of: key, matching: find.byType(Math));
    expect(tester.getTopLeft(formula).dy - tester.getTopLeft(key).dy, greaterThanOrEqualTo(5));
    expect(tester.getBottomLeft(key).dy - tester.getBottomLeft(formula).dy, greaterThanOrEqualTo(5));
    await tester.tap(key);
    await tester.pumpAndSettle();
    expect(controller.isEmpty, isFalse);
  });

  testWidgets('Identical glyphs stay aligned across powers, operators and vectors', (tester) async {
    for (final (text, glyph) in [(r'Réduire $4x^2-6x+7-8x^2+x$.', 'x'), (r'On a $AB=8$ cm. Donner $\|\overrightarrow{BA}\|$ en cm.', 'A')]) {
      await tester.pumpWidget(_app(Center(child: QuestionTextWidget.prompt(text))));
      await tester.pumpAndSettle();
      final List<double> baselines = [
        for (final formula in _formulas(tester))
          for (final item in formula.mathLayout.items.whereType<GlyphItem>())
            if (item.info.span?.textOf(formula.result!.source.text) == glyph) formula.localToGlobal(Offset(0, (formula.mathLayout.height + item.y) * formula.fontSize)).dy,
      ];
      expect(baselines, hasLength(greaterThanOrEqualTo(2)));
      for (final double baseline in baselines.skip(1)) {
        expect(baseline, closeTo(baselines.first, 1), reason: text);
      }
    }
  });

  testWidgets('Operators keep the same space on both sides and signs stay with their number', (tester) async {
    // Glyph positions and advances are measured in em.
    double gap(GlyphItem left, GlyphItem right) => right.x - left.x - left.advance;
    for (final operator in ['+', '=']) {
      await tester.pumpWidget(_app(Center(child: QuestionTextWidget(text: '\$2${operator}3\$'))));
      final List<GlyphItem> glyphs = _formulas(tester).single.mathLayout.items.whereType<GlyphItem>().toList();
      final double before = gap(glyphs[0], glyphs[1]);
      expect(before, greaterThan(0.1));
      expect(gap(glyphs[1], glyphs[2]), closeTo(before, 0.01), reason: operator);
    }
    await tester.pumpWidget(_app(const Center(child: QuestionTextWidget(text: r'$x=-3$'))));
    final List<GlyphItem> glyphs = _formulas(tester).single.mathLayout.items.whereType<GlyphItem>().toList();
    expect(gap(glyphs[2], glyphs[3]), closeTo(0, 0.01));
  });

  testWidgets('A long formula wraps without shrinking or separating a minus sign from its number', (tester) async {
    const tex = r'$4x^2-6x+7-8x^2+x=4-6+7-8+1=-2$';
    await tester.pumpWidget(
      _app(
        const Center(
          child: SizedBox(width: 180, child: QuestionTextWidget(text: tex)),
        ),
      ),
    );
    final RenderMath formula = _formulas(tester).single;
    expect(formula.mathLayout.lineCount, greaterThan(1));
    expect(formula.mathLayout.width * formula.fontSize, lessThanOrEqualTo(180));
    final List<GlyphItem> glyphs = formula.mathLayout.items.whereType<GlyphItem>().toList();
    expect(glyphs[glyphs.length - 2].y, glyphs.last.y);
  });

  testWidgets('The caret moves inside a number and stays visible in an unfinished fraction', (tester) async {
    final controller = MathFieldController('12');
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(Center(child: MathField(controller: controller, focused: true))));
    controller.move(-1);
    await tester.pump();
    final List<DisplayItem> items = _formulas(tester).single.mathLayout.items;
    final List<GlyphItem> digits = items.whereType<GlyphItem>().toList();
    final RectItem caret = items.whereType<RectItem>().single;
    expect(caret.x, greaterThan(digits.first.x));
    expect(caret.x, lessThan(digits.last.x));
    controller.move(1);
    controller.insertFraction();
    await tester.pump();
    final RenderMath fraction = _formulas(tester).single;
    expect(fraction.result!.errors, isEmpty);
    expect(fraction.mathLayout.items.whereType<RectItem>().where((item) => item.color == caret.color && item.height > item.width), hasLength(1));
  });

  testWidgets('Tall formulas are not clipped', (tester) async {
    for (final scale in [1.0, 2.0]) {
      await tester.pumpWidget(
        _app(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: const Center(child: QuestionTextWidget.prompt(r'Soit $\frac{x^2-25}{x-5}$.')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Rect clip = tester.getRect(find.byType(QuestionTextWidget));
      for (final Widget math in tester.widgetList(find.byType(MathLayoutView))) {
        final Rect formula = tester.getRect(find.byWidget(math));
        // Allow for rounding.
        expect(formula.top, greaterThanOrEqualTo(clip.top - 1), reason: 'scale $scale');
        expect(formula.bottom, lessThanOrEqualTo(clip.bottom + 1), reason: 'scale $scale');
      }
    }
  });

  testWidgets('A short prompt is centered above its answer', (tester) async {
    await tester.pumpWidget(
      _app(
        QuestionDisplay(
          questions: [ChapterQuestionContext(const InputQuestion(chapterId: 'maths', text: r'Calculer $x$.', answer: '2'))],
          answers: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final Rect text = tester.getRect(find.byType(MathText));
    expect(text.center.dx, closeTo(tester.getCenter(find.byType(MathField)).dx, 1));
    expect(text.width, lessThan(400));
  });

  testWidgets('Punctuation stays with the formula at the end of a line', (tester) async {
    await tester.pumpWidget(
      _app(
        const Center(
          child: SizedBox(
            width: 360,
            child: QuestionTextWidget(text: r'Deux droites sécantes ($d$) forment un angle de $38^\circ$. L’angle adjacent mesure-t-il $90^\circ$, $142^\circ$ ou $180^\circ$ ?'),
          ),
        ),
      ),
    );
    // A separate text span can wrap to the next line, even with a word joiner.
    // Check that the marks are actually rendered with the adjacent numbers.
    final List<String> punctuation = [
      for (final formula in _formulas(tester))
        for (final item in formula.mathLayout.items.whereType<TextItem>()) item.text.trim(),
    ];
    expect(punctuation, containsAll(['(', ')', '.', ',', '?']));
  });

  testWidgets('Inequality signs are slanted, the French way', (tester) async {
    for (final text in [r'Résoudre $x \ge 2$ et $y \leq 3$, sans $\left( x \right)$.', '| a | b |\n|---|---|\n| \$x \\geq 2\$ | \$y \\le 3\$ |']) {
      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pumpWidget(_app(QuestionTextWidget(text: text)));
      await tester.pumpAndSettle();
      final List<String?> commands = [
        for (final formula in _formulas(tester))
          for (final item in formula.mathLayout.items.whereType<GlyphItem>()) item.info.span?.textOf(formula.result!.source.text),
      ];
      expect(commands, containsAll([r'\geqslant', r'\leqslant']), reason: text);
      expect(commands, isNot(anyOf(contains(r'\geq'), contains(r'\le'), contains(r'\ge'), contains(r'\leq'))), reason: text);
    }
  });

  testWidgets('Code is shown as code, without its backticks', (tester) async {
    const program = '''Quel nombre ce programme affiche-t-il ?

```python
print(7 // 2)
```''';
    for (final text in [r'Que renvoie l’instruction Python `7 // 2` ?', program]) {
      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pumpWidget(_app(QuestionTextWidget(text: text)));
      await tester.pumpAndSettle();
      expect(find.textContaining('7 // 2', findRichText: true), findsWidgets, reason: text);
      expect(find.textContaining('`', findRichText: true), findsNothing, reason: text);
      // The app does not bundle Material icons: a code header would show empty boxes.
      expect(find.byType(Icon), findsNothing, reason: text);
    }
  });

  testWidgets('A quantity is written the French way and keeps its punctuation', (tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app(const QuestionTextWidget(text: r'Le rayon mesure $\qty{5{,}5}{cm^2}$, soit $\qty{12500}{m}$. Combien vaut $x$ ?')));
    final List<String> marks = [
      for (final formula in _formulas(tester)) formula.mathLayout.items.whereType<TextItem>().map((item) => item.text).join(),
    ];
    expect(marks, [',', '.', ' ?']);
    // Screen readers say the unit, and the number as a whole.
    expect(find.bySemanticsLabel(RegExp('5 virgule 5 cm².*12500 m')), findsOneWidget);
    semantics.dispose();
    // A decimal comma, and a thin space between thousands.
    double width(String text) => tester.getSize(find.byWidgetPredicate((widget) => widget is QuestionTextWidget && widget.text == text)).width;

    const List<(String, String)> pairs = [(r'$\qty{5{,}5}{cm^2}$', r'$5{,}5\,\mathrm{cm}^2$'), (r'$\qty{12500}{m}$', r'$12\,500\,\mathrm{m}$')];
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            for (final (quantity, written) in pairs) ...[
              Row(children: [QuestionTextWidget(text: quantity)]),
              Row(children: [QuestionTextWidget(text: written)]),
            ],
          ],
        ),
      ),
    );
    for (final (quantity, written) in pairs) {
      expect(width(quantity), moreOrLessEquals(width(written), epsilon: 0.5), reason: quantity);
    }
  });

  testWidgets('A formula with spaces at its edges still renders as math', (tester) async {
    await tester.pumpWidget(_app(const QuestionTextWidget(text: r'Compléter $7 \times 10 + 7 \times 3 $ pour traduire la distributivité.')));
    expect(find.byType(MathLayoutView), findsWidgets);
  });

  testWidgets('The minus sign of an interval is not a subtraction', (tester) async {
    double width(String tex) => tester.getSize(find.byWidgetPredicate((widget) => widget is QuestionTextWidget && widget.text == tex)).width;
    const french = r'$]-3;1[$';
    const closed = r'$[-3;1]$';
    await tester.pumpWidget(
      _app(
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            QuestionTextWidget(text: french),
            QuestionTextWidget(text: closed),
          ],
        ),
      ),
    );
    expect(width(french), closeTo(width(closed), 0.5));
  });

  testWidgets('A standalone comparison sign renders as math', (tester) async {
    await tester.pumpWidget(_app(const QuestionTextWidget(text: r'$<$')));
    expect(find.byType(Math), findsWidgets);
  });

  testWidgets('A formula is read in French', (tester) async {
    await tester.pumpWidget(_app(const QuestionTextWidget(text: r'$2-1=1$')));
    expect(find.bySemanticsLabel(RegExp('moins.*égale')), findsOneWidget);
  });

  testWidgets('A screen reader announces each choice once, with its formula and its state', (tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    for (final answers in [
      {1},
      {1, 2},
    ]) {
      final question = ChapterQuestionContext(
        ChoiceQuestion(chapterId: 'equations', text: r'Résoudre $(2x-1)^2=9$.', choices: const [r'$-1$', r'$x=2$ ou plus', 'aucune'], answers: answers),
      ) as ChoiceQuestionContext;
      await tester.pumpWidget(
        _app(
          ChoiceQuestionWidget(
            questionContext: question,
            // The choices are shuffled.
            answer: Answer(object: {question.parsedChoices.indexOf(r'$-1$')}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Merged nodes are sent to the screen reader with their parent.
      final List<(String, CheckedState)> controls = [
        for (final node in find.semantics.byPredicate((node) => !node.isMergedIntoParent).evaluate())
          if (node.getSemanticsData() case final data when data.hasAction(SemanticsAction.tap)) (data.label, data.flagsCollection.isChecked),
      ];
      expect(controls, hasLength(3));
      expect(controls.where((control) => control.$2 == CheckedState.isTrue), [('moins 1', CheckedState.isTrue)]);
      expect(controls.map((control) => control.$1), containsAll([contains('égale'), 'aucune']));
      await tester.pumpWidget(const SizedBox());
    }
    semantics.dispose();
  });

  testWidgets('A long answer fits in the button and stays readable in the correction', (tester) async {
    // At this width even the correct option needs several lines, especially
    // once the check mark is shown to the left of the selected answer.
    tester.view.physicalSize = const Size(340, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const label = 'ne dépend pas du résultat de la première épreuve';
    final question = ChapterQuestionContext(
      const ChoiceQuestion(
        chapterId: 'loi-bernoulli',
        text: 'La probabilité du succès lors de la deuxième épreuve …',
        choices: [label, 'est doublée'],
        answers: {1},
        fillBlank: true,
      ),
    ) as ChoiceQuestionContext;
    final answer = Answer<Set<int>>(object: question.targetChoices);
    for (final review in [false, true]) {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: SingleChildScrollView(
              child: QuestionWidget(questionContext: question, answer: answer, displayFeedback: review),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Finder option = find.text(label, findRichText: true);
      expect(option, findsOneWidget);
      expect(tester.getSize(option).height, greaterThan(30));
      expect(tester.getTopRight(option).dx, lessThanOrEqualTo(340));
    }
  });

  testWidgets('An isolated equality sign inside a sentence is kept as a formula', (tester) async {
    await tester.pumpWidget(_app(const QuestionTextWidget(text: r'Compléter $1$ m² $=$ $100$ dm².')));
    expect(find.byType(MathLayoutView), findsAtLeastNWidgets(3));
  });

  testWidgets('An association can be filled, undone and completed by tapping the answer buttons', (tester) async {
    final question = ChapterQuestionContext(
      const AssociationQuestion(
        chapterId: 'triangles',
        text: 'Associer.',
        associations: {'Trois côtés égaux': 'Équilatéral', 'Un angle droit': 'Rectangle'},
      ),
    ) as AssociationQuestionContext;
    Answer<Object?>? submitted;
    await tester.pumpWidget(
      _app(QuestionDisplay(questions: [question], answers: const [], onAnswerSubmitted: (answer) => submitted = answer)),
    );
    await tester.pumpAndSettle();
    Future<void> togglePair(int index) async {
      final String label = question.parsedAnswers[question.targetAssociations[index]!];
      await tester.tap(find.descendant(of: find.byType(FButton), matching: find.text(label, findRichText: true)).first);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Terminer'));
    expect(submitted, isNull);
    await togglePair(0);
    await togglePair(1);
    await togglePair(0); // Undo the first pair.
    await tester.tap(find.text('Terminer'));
    expect(submitted, isNull);
    await togglePair(0);
    await tester.tap(find.text('Terminer'));
    await tester.pumpAndSettle();
    expect(question.verify(submitted!.object as Map<int, int>), isTrue);
  });

  testWidgets('A single choice replaces the previous selection and a gap is filled in the prompt', (tester) async {
    for (final fillBlank in [false, true]) {
      final question = ChapterQuestionContext(
        ChoiceQuestion(
          chapterId: 'test',
          text: 'Un carré est un …',
          fillBlank: fillBlank,
          choices: const ['rectangle', 'triangle'],
          answers: const {1},
          explanation: 'Il possède quatre angles droits.',
        ),
      ) as ChoiceQuestionContext;
      Answer<Object?>? submitted;
      await tester.pumpWidget(
        _app(
          QuestionDisplay(
            key: ValueKey(fillBlank),
            questions: [question],
            answers: const [],
            onAnswerSubmitted: (answer) => submitted = answer,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FRadio), fillBlank ? findsNothing : findsNWidgets(2));
      await tester.tap(find.text('Terminer'));
      expect(submitted, isNull);
      await tester.tap(find.text('triangle', findRichText: true).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('rectangle', findRichText: true).first);
      await tester.pumpAndSettle();
      if (fillBlank) {
        expect(find.text('Un carré est un rectangle.', findRichText: true), findsWidgets);
      }
      expect(find.textContaining('angles droits', findRichText: true), findsNothing);
      await tester.tap(find.text('Terminer'));
      await tester.pumpAndSettle();
      expect(question.verify(submitted!.object as Set<int>), isTrue);
      await tester.pumpWidget(_app(AnswersReview(questions: [question], answers: [submitted!.copyWith(isCorrect: true)])));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Question 1'));
      await tester.pumpAndSettle();
      expect(find.textContaining('angles droits', findRichText: true), findsWidgets);
    }
  });

  testWidgets('A multiple choice accepts any non-empty selection, including an incorrect one', (tester) async {
    final ChapterQuestionContext<Object?> question = ChapterQuestionContext(
      const ChoiceQuestion(chapterId: 'maths', text: 'Nombres pairs ?', choices: ['deux', 'trois', 'quatre'], answers: {1, 3}),
    );
    Answer<Object?>? submitted;
    await tester.pumpWidget(_app(QuestionDisplay(questions: [question, question], answers: const [], onAnswerSubmitted: (answer) => submitted = answer)));
    await tester.pumpAndSettle();
    final Finder choices = find.byType(FTile);
    final Finder hint = find.text('Plusieurs réponses attendues');
    expect(tester.getTopLeft(hint).dy, greaterThanOrEqualTo(tester.getBottomLeft(choices.last).dy));
    final Finder option = find.text('trois', findRichText: true);
    await tester.tap(option);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
    expect(question.verify(submitted!.object), isFalse);
    submitted = null;
    await tester.tap(option);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
    expect(submitted, isNull);
  });

  testWidgets('A chapter can start a series even when its questions arrive after several frames', (tester) async {
    const question = InputQuestion(chapterId: 'sums', text: '1 + 1', answer: '2');
    int poolReads = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          questionCountProvider.overrideWith((ref, params) async* {
            await Future<void>.delayed(const Duration(milliseconds: 300));
            yield 1;
          }),
          questionPoolProvider.overrideWith((ref, params) async* {
            poolReads++;
            await Future<void>.delayed(const Duration(milliseconds: 300));
            yield [question];
          }),
        ],
        child: _app(
          const QuestionCategoryPickerPage(chapterId: 'sums'),
          routes: {
            QuestionsPage.routeName: (context) => ModalRoute.settingsOf(context)!.arguments as QuestionsPage,
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Questions normales'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, '1');
    expect(poolReads, 0);
    await tester.ensureVisible(find.text("C'est parti !"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("C'est parti !"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(poolReads, 1);
    expect(find.text('Question 1/1'), findsOneWidget);
    await tester.tap(find.byIcon(FLucideIcons.x));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oui'));
    await tester.pumpAndSettle();
    expect(find.text('Questions normales'), findsOneWidget);
  });

  testWidgets('A mental calculation renders as math and submits the entered answer', (tester) async {
    final question = ChapterQuestionContext(
      const InputQuestion(chapterId: 'chains', text: r'$(2 + 3) \times 4$', answer: '20', decimalOnly: true),
    ) as InputQuestionContext;
    expect(question.parsedText, r'$(2 + 3) \times 4$');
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
    expect(find.byType(Math), findsWidgets);
    for (final key in ['2', '0']) {
      await tester.tap(find.bySemanticsLabel(key).last);
    }
    await tester.pump();
    await tester.tap(find.text('Terminer'));
    await tester.pumpAndSettle();
    expect(submitted?.object, '20');
    expect(question.verify(submitted!.object as String), isTrue);
    expect(question.verify('14'), isFalse);
  });

  testWidgets('True/false selection and correction keep the same answer', (tester) async {
    final question = ChapterQuestionContext<bool>(
      const YesNoQuestion(chapterId: 'sums', text: r'$1 + 1 = 2$', answer: 'true'),
    );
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
    expect(tester.widgetList<FRadio>(find.byType(FRadio)).every((radio) => !radio.value), isTrue);
    await tester.tap(find.text('Vrai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminer'));
    await tester.pumpAndSettle();
    expect(submitted?.object, isTrue);
    final Answer<Object?> answer = submitted!.copyWith(isCorrect: question.verify(submitted!.object as bool));
    await tester.pumpWidget(_app(AnswersReview(questions: [question], answers: [answer])));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Question 1'));
    await tester.pumpAndSettle();
    expect(find.text('Bonne réponse !'), findsOneWidget);
  });

  testWidgets('The settings sheet returns the selected number of questions and timer', (tester) async {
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
    final Finder slider = find.byType(FSlider);
    final SemanticsHandle semantics = tester.ensureSemantics();
    final List<String> values = [
      for (final node in find.semantics.descendant(of: find.semantics.byPredicate((_) => true), matching: find.semantics.byFlag(SemanticsFlag.isSlider)).evaluate()) node.value,
    ];
    expect(values, ['10']);
    semantics.dispose();
    await tester.tapAt(tester.getTopRight(slider) + const Offset(-12, 10));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chronomètre'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text("C'est parti !"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("C'est parti !"));
    await tester.pumpAndSettle();
    expect(settings?.count, 20);
    expect(settings?.chronometer, isTrue);
  });

  testWidgets('A name cannot be left empty', (tester) async {
    String? name;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => FButton(
            onPress: () async => name = await showTextInputDialog(context: context, title: const Text('Nouvelle série'), label: 'Nom', confirmLabel: 'Créer'),
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '  ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Créer'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Nouvelle série'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), ' Vecteurs ');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Créer'));
    await tester.pumpAndSettle();
    expect(name, 'Vecteurs');
    // The controller is released once the dialog is closed.
    await tester.pump(const Duration(seconds: 1));
  });
}
