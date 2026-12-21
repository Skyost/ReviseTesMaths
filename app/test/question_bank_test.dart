import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/question.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/widgets/questions/figure.dart';
import 'package:revise_tes_maths_questions/question.dart';
import 'package:val_latex_flutter/val_latex_flutter.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// Checks synchronization and the compiled question bank, when available.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('An incomplete download cannot replace a saved grade', () {
    final Map<String, Object> json = {
      'id': 'test',
      'name': 'Test',
      'short': 'T',
      'chapters': ['/test/maths'],
      'content': [
        {
          'id': 'maths',
          'name': 'Maths',
          'icon': 1,
          'questions': ['/test/maths/1.json'],
          'content': [],
        },
      ],
    };
    expect(() => GradeBundle.fromJson(json), throwsFormatException);
  });

  // Exercise the same JSON, Drift storage, shuffling and TeX parser as the app.
  const api = '../website/public/api/v1';
  final index = File('$api/index.json');
  if (!index.existsSync()) {
    test('Compiled question bank', () {}, skip: 'Run dart run bin/compile_questions.dart in questions/ first.');
    return;
  }
  GradeBundle read(String path) => GradeBundle.fromJson(jsonDecode(File('$api$path/bundle.json').readAsStringSync()) as Map<String, dynamic>);

  test('Fluency series are varied and answerable at every level', () async {
    final GradeBundle bundle = read('/$kFluencyGradeId');
    expect(bundle.chapters, hasLength(7));
    for (final Chapter level in bundle.chapters) {
      final List<ChapterQuestion> exercises = bundle.questions.where((question) => question.chapterId == level.id).toList();
      expect(exercises, hasLength(greaterThanOrEqualTo(35)), reason: level.id);
      final List<ChapterQuestionContext<Object?>> series = generateFluencyQuestions(exercises, count: 20, random: Random(314));
      expect(series.map((context) => context.parsedText).toSet(), hasLength(20), reason: level.id);
      for (final context in series) {
        _checkQuestion(context, '${level.id} — ${context.parsedText}');
      }
      for (final exercise in exercises) {
        await _checkFigure(exercise, '${level.id} — ${exercise.text}');
        for (int i = 0; i < 5; i++) {
          _checkQuestion(ChapterQuestionContext(exercise), '${level.id} — ${exercise.text}');
        }
      }
    }
  });

  test('Mental calculation series are answerable with every option', () {
    final GradeBundle bundle = read('/$kMentalCalculationGradeId');
    expect(bundle.chapters.map((chapter) => chapter.id), [for (final Operation operation in Operation.values) operation.name, 'chains']);
    final random = Random(271);
    for (final Set<Operation> operations in [
      Operation.values.toSet(),
      {Operation.minus},
      {Operation.divide},
    ]) {
      for (final NumberSize size in NumberSize.values) {
        for (final options in [false, true]) {
          final List<ChapterQuestionContext<Object?>> series = generateMentalCalculationQuestions(
            bundle.questions,
            MentalCalculationQuestionListSettings(
              count: 10,
              operations: operations,
              numberSizes: {size},
              allowNegatives: options,
              allowDecimals: options,
            ),
            random: random,
          );
          for (final context in series) {
            _checkQuestion(context, '${context.question.chapterId} — ${context.parsedText}');
          }
        }
      }
    }
  });

  for (final String path in (jsonDecode(index.readAsStringSync()) as List<Object?>).cast<String>()) {
    test('Compiled question bank $path', () async {
      final GradeBundle bundle = read(path);
      final app = AppDatabase(executor: NativeDatabase.memory());
      addTearDown(app.close);
      final QuestionDao database = app.questionDao;
      await database.replaceContent(chapters: bundle.chapters, questions: bundle.questions);
      for (final Chapter chapter in bundle.chapters) {
        final List<ChapterQuestion> questions = await database.listQuestions(chapterId: chapter.id);
        expect(questions, hasLength(chapter.questionCount), reason: chapter.id);
        // Each chapter should allow a full series in either category.
        for (final QuestionCategory category in QuestionCategory.values) {
          final int minimum = category == QuestionCategory.quick ? 30 : 10;
          expect(questions.where((q) => q.category == category).length, greaterThanOrEqualTo(minimum), reason: '$path/${chapter.id} — ${category.name}');
        }
        // A missing figure may leave a perfectly valid but unanswerable prompt.
        final Iterable<ChapterQuestion> figures = bundle.questions.where((q) => q.chapterId == chapter.id && q.figure != null);
        expect(questions.where((q) => q.figure != null), hasLength(figures.length), reason: chapter.id);
        for (final question in questions) {
          final id = '$path/${chapter.id} — ${question.text}';
          await _checkFigure(question, id);
          for (int i = 0; i < (question.template.isEmpty ? 1 : 5); i++) {
            _checkQuestion(ChapterQuestionContext(question), id);
          }
        }
      }
    });
  }
}

/// Checks that the figure of a [question] can be drawn and described.
Future<void> _checkFigure(ChapterQuestion question, String id) async {
  if (question.figure case final figure?) {
    expect(figure.description, isNotEmpty, reason: id);
    final PictureInfo picture = await vg.loadPicture(QuestionFigureLoader(figure.data), null);
    try {
      expect(picture.size.isEmpty, isFalse, reason: id);
    } finally {
      picture.picture.dispose();
    }
  }
}

/// Checks one draw, including shuffled answers and formulas in the explanation.
void _checkQuestion(ChapterQuestionContext<Object?> context, String id) {
  // Check the actual explanation after the draw and the local database round trip.
  final String? explanation = context.explanation;
  expect(explanation, isNotEmpty, reason: id);
  final List<String> texts = [context.parsedText, ?explanation];
  switch (context) {
    case InputQuestionContext():
      final String expected = context.parsedAnswer;
      expect(expected, isNotEmpty, reason: id);
      expect(context.verify(expected), isTrue, reason: id);
      expect(context.verify(''), isFalse, reason: id);
      if (context.question.decimalOnly) {
        expect(expected, matches(RegExp(r'^[+-]?\d+([.,]\d+)?$')), reason: id);
      }
      // The whole bank is answered on the math keyboard.
      expect(context.isNumeric, isTrue, reason: id);
      expect(context.canSubmit(expected), isTrue, reason: id);
      texts.add(expected);
    case YesNoQuestionContext():
      final bool expected = context.targetAnswer;
      expect(context.verify(expected), isTrue, reason: id);
      expect(context.verify(!expected), isFalse, reason: id);
    case ChoiceQuestionContext():
      final List<String> choices = context.parsedChoices;
      expect(choices.toSet(), hasLength(choices.length), reason: id);
      final SplayTreeSet<int> expected = context.targetChoices;
      expect(context.verify(expected), isTrue, reason: id);
      expect(context.verify({...expected}..remove(expected.first)), isFalse, reason: id);
      if (context.question.template.isEmpty) {
        final ChoiceQuestion original = context.question;
        expect({for (final i in expected) choices[i]}, {for (final i in original.answers) original.choices[i - 1]}, reason: id);
      }
      texts.addAll(choices);
    case AssociationQuestionContext():
      final SplayTreeMap<int, int> expected = context.targetAssociations;
      expect(context.verify(expected), isTrue, reason: id);
      expect(context.verify({}), isFalse, reason: id);
      if (context.question.template.isEmpty) {
        for (final MapEntry<int, int> pair in expected.entries) {
          final String prompt = context.parsedQuestions[pair.key];
          expect(context.parsedAnswers[pair.value], context.question.associations[prompt], reason: id);
        }
      }
      texts.addAll([...context.parsedQuestions, ...context.parsedAnswers]);
    case ExpressionQuestionContext():
      final String expected = context.parsedAnswer;
      expect(context.verify(expected), isTrue, reason: id);
      expect(context.verify(_typed(expected)), isTrue, reason: '$id — ${_typed(expected)}');
      expect(context.verify(_reversed(expected)), isTrue, reason: '$id — ${_reversed(expected)}');
      expect(context.verify(''), isFalse, reason: id);
      texts.add('\$${context.expected.toTex()}\$');
    case FieldsQuestionContext():
      final List<String> expected = context.expectedAnswers;
      expect(context.verify(expected), isTrue, reason: id);
      expect(context.verify([for (final answer in expected) _typed(answer)]), isTrue, reason: id);
      expect(context.verify([for (final _ in expected) '']), isFalse, reason: id);
      for (final List<List<FieldSegment>> row in context.parsedRows) {
        for (final cell in row) {
          texts.addAll([for (final segment in cell) segment.text]);
        }
      }
    case OrderQuestionContext():
      final List<int> expected = [for (final item in context.expectedItems) context.parsedItems.indexOf(item)];
      expect(context.verify(expected), isTrue, reason: id);
      expect(context.verify([for (int i = 0; i < expected.length; i++) i]), isFalse, reason: id);
      texts.addAll(context.parsedItems);
  }
  for (final text in texts) {
    expect(text, isNot(matches(RegExp(r'{{|\bnull\b|\bNaN\b'))), reason: id);
    // In a template string, `"\times"` gives a tab followed by `imes`: write `"\\times"`.
    expect(text, isNot(matches(RegExp('[\t\r\b\f]'))), reason: id);
    // Units go inside the formula, as in `$\qty{11}{cm}$`, so that they stay with their number.
    expect(text, isNot(matches(_unitAfterFormula)), reason: id);
    // Two formulas side by side, such as `$\qty{7}{h}$ $38$`, are one formula: a line could break between them.
    expect(text, isNot(contains(r'$ $')), reason: id);
    for (final RegExpMatch match in RegExp(r'(?<!\\)\$([^$]+)\$').allMatches(text)) {
      final String tex = match.group(1)!;
      expect(parseLatex(tex).errors, isEmpty, reason: '$id — $tex');
      // A coefficient of one is not written: `x`, not `1x`, except to explain it.
      expect(tex.replaceAll('x = 1x', ''), isNot(matches(RegExp(r'(?<![\w.,{}^\\])1\s*[a-z](?![a-zA-Z])'))), reason: '$id — $tex');
      // A negative number after an operator takes parentheses: `x + (-3)`, not `x + -3`.
      expect(tex, isNot(matches(RegExp(r'(?:[+-]|\\times|\\div|\\cdot)\s*-'))), reason: '$id — $tex');
      // A positive number takes no parentheses: `2 + 3`, not `2 + (3)`. Write `{{paren(b)}}`.
      expect(tex, isNot(matches(RegExp(r'(?:[+=-]|\\times|\\div)\s*\((?:\d|\{,\}|\\,)+\)'))), reason: '$id — $tex');
      // After `|`, a minus is spaced as an operator: write `\lvert -5 \rvert`, not `|-5|`.
      expect(tex, isNot(matches(RegExp(r'(?<![\\l])(?:\||\\\||\\[vV]ert)\s*-'))), reason: '$id — $tex');
      // Thousands are separated, as in `\frac{1}{1\,000}`. A year such as `2025` stays as it is.
      expect(tex, isNot(matches(RegExp(r'\{\d{4,}\}|(?<![\d,{}.])\d{5,}'))), reason: '$id — $tex');
      // A run of nines or zeros betrays a rounding error, such as `894\,999{,}9999999999`. `0{,}0000005` is fine.
      expect(tex, isNot(matches(RegExp(r'\{,\}\d*(?:9{6,}|0{8,}[1-9])'))), reason: '$id — $tex');
    }
  }
}

/// A unit written after a formula, such as `$11$ cm`.
final RegExp _unitAfterFormula = RegExp(r"(?<!\\)\$[ \u00A0](?:km/h|m/s|min|cm²|cm³|m²|m³|mm|cm|dm|km|mL|cL|L|kg|g|°C|ha|m|h|s|€|%)(?![\p{L}\p{N}’'²³/])", unicode: true);

/// Writes an answer as the math keyboard does, with parentheses after powers, roots and fraction bars.
String _typed(String answer) => answer
    .replaceAll(' ', '')
    .replaceAllMapped(RegExp(r'\^(\w+)'), (match) => '^(${match[1]})')
    .replaceAllMapped(RegExp(r'√(\w+)'), (match) => '√(${match[1]})')
    .replaceAllMapped(RegExp(r'/(\w+)'), (match) => '/(${match[1]})')
    .replaceAll('*', '×');

/// Writes the terms of a sum in reverse order, such as `-14+5x+x^2` for `x^2+5x-14`.
String _reversed(String answer) {
  final String compact = answer.replaceAll(' ', '');
  if (compact.contains('(')) {
    return compact;
  }
  final List<String> terms = [for (final match in RegExp(r'[+-]?[^+-]+').allMatches(compact)) match[0]!];
  final String reversed = [
    for (final term in terms.reversed)
      if (term.startsWith(RegExp(r'[+-]'))) term else '+$term',
  ].join();
  return reversed.startsWith('+') ? reversed.substring(1) : reversed;
}
