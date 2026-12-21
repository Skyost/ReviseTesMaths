import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/question.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/number.dart';
import 'package:revise_tes_maths_questions/compiler.dart';
import 'package:revise_tes_maths_questions/question.dart';
import 'package:revise_tes_maths_questions/template.dart';
import 'package:val_latex_flutter/val_latex_flutter.dart';

void _expectValidFormulas(String text) {
  final List<String> parts = text.split(r'$');
  expect(parts.length.isOdd, isTrue, reason: text);
  for (int i = 1; i < parts.length; i += 2) {
    expect(parseLatex(parts[i]).errors, isEmpty, reason: text);
  }
}

/// Reads the mental calculation exercises from the question bank.
List<ChapterQuestion> _mentalCalculation() => [
  for (final Directory chapter in Directory('../questions/donnees/entrainement/$kMentalCalculationGradeId').listSync().whereType<Directory>())
    for (final File file in chapter.listSync().whereType<File>())
      if (!file.path.endsWith('chapter.yaml')) ChapterQuestion.fromJson(chapter.uri.pathSegments.lastWhere((segment) => segment.isNotEmpty), readQuestion(file))!,
];

void main() {
  test('Only a numerical answer is accepted, with French or English decimal notation', () {
    final InputQuestionContext context = ChapterQuestionContext(
      const InputQuestion(chapterId: 'seconde', text: 'Question', answer: '{{-1234.5}}', decimalOnly: true),
    ) as InputQuestionContext;
    for (final String value in ['-1234,5', '−1 234,50', ' -1234.50 ', '-1\u202f234,5']) {
      expect(context.verify(value), isTrue);
    }
    for (final String value in ['', ' ', '-1234,5+0', '−12 34,5', '1/0', '-2469/2', 'NaN', 'Infinity', '-12345e-1', '1234,5 €']) {
      expect(ExactNumber.tryParse(value, decimalOnly: true), isNull);
      expect(context.canSubmit(value), isFalse);
    }
    expect(context.verify('1234,5'), isFalse);
    expect(QuestionDraw.format(12.0), '12');
  });

  test('Two-step calculations keep their parentheses and explain both steps', () {
    final ChapterQuestion chain = _mentalCalculation().firstWhere((exercise) => exercise.chapterId == 'chains');
    for (int seed = 0; seed < 20; seed++) {
      final InputQuestionContext context = ChapterQuestionContext(chain, random: Random(seed), parameters: {'inner': 1, 'outer': 3, 'size': 1, 'negatives': false}) as InputQuestionContext;
      expect(context.parsedText, matches(RegExp(r'^\$-?\d+ \\div \(\d+ - \d+\)\$$')));
      expect(context.verify(context.expectedAnswer), isTrue);
      expect(context.explanation, startsWith('On commence par les parenthèses : '));
      _expectValidFormulas(context.explanation!);
    }
  });

  test('Decimal products use the exact tenths shown in the correction', () {
    final ChapterQuestion product = _mentalCalculation().firstWhere((exercise) => exercise.chapterId == Operation.multiply.name);
    final InputQuestionContext context = ChapterQuestionContext(product, random: Random(2), parameters: {'size': 1, 'decimals': true}) as InputQuestionContext;
    expect(context.parsedText, contains('{,}'));
    expect(context.verify(context.expectedAnswer), isTrue);
    expect(ExactNumber.tryParse(context.expectedAnswer, decimalOnly: true), isNotNull);
  });

  test('Each round covers the selected operations with no compulsory addition', () {
    final List<ChapterQuestionContext<Object?>> questions = generateMentalCalculationQuestions(
      _mentalCalculation(),
      const MentalCalculationQuestionListSettings(
        count: 20,
        operations: {Operation.multiply, Operation.divide},
        numberSizes: {NumberSize.small},
        allowChains: false,
      ),
      random: Random(45),
    );
    expect(questions.where((context) => context.question.chapterId == Operation.multiply.name), hasLength(10));
    expect(questions.where((context) => context.question.chapterId == Operation.divide.name), hasLength(10));
    expect(questions.map((context) => context.parsedText).toSet(), hasLength(20));
  });

  test('Every size and operation yields exact and correctly signed results', () {
    final List<ChapterQuestion> exercises = _mentalCalculation();
    final Random random = Random(107);
    for (final Operation operation in Operation.values) {
      for (final NumberSize size in NumberSize.values) {
        for (final bool signed in [false, true]) {
          for (final bool decimal in [false, true]) {
            final List<ChapterQuestionContext<Object?>> questions = generateMentalCalculationQuestions(
              exercises,
              MentalCalculationQuestionListSettings(
                count: 20,
                operations: {operation},
                numberSizes: {size},
                allowNegatives: signed,
                allowDecimals: decimal,
              ),
              random: random,
            );
            expect(questions, hasLength(20));
            for (int i = 0; i < questions.length; i++) {
              final InputQuestionContext context = questions[i] as InputQuestionContext;
              expect(context.question.chapterId, i % 5 == 4 ? 'chains' : operation.name);
              expect(context.verify(context.expectedAnswer), isTrue);
              final num result = num.parse(context.expectedAnswer.replaceAll(',', '.'));
              if (!signed) {
                expect(result, greaterThanOrEqualTo(0), reason: context.parsedText);
              }
              if (!decimal || i.isOdd) {
                expect(result, result.truncate(), reason: context.parsedText);
              }
              if (i == 0 || i == 4) {
                _expectValidFormulas(context.parsedText);
                _expectValidFormulas(context.explanation!);
              }
            }
          }
        }
      }
    }
  });

  test('The selected grade suggests a level without changing the grade', () {
    final List<Chapter> levels = [
      for (final String id in ['sixieme', 'seconde', 'premiere']) Chapter(gradeId: kFluencyGradeId, id: id, name: id, iconCodePoint: 0),
    ];
    expect(defaultFluencyLevel(levels, 'seconde')?.id, 'seconde');
    expect(defaultFluencyLevel(levels, 'premiere-stmg')?.id, 'premiere');
    expect(defaultFluencyLevel(levels, null)?.id, 'sixieme');
    expect(defaultFluencyLevel(levels, 'unknown')?.id, 'sixieme');
    expect(defaultFluencyLevel([], 'seconde'), isNull);
  });

  test('A fluency series draws each exercise once per round, with new values', () {
    final List<ChapterQuestion> exercises = [
      for (int i = 0; i < 4; i++)
        InputQuestion(
          chapterId: 'seconde',
          text: 'Calcule {{a}} + $i.',
          answer: '{{a + $i}}',
          decimalOnly: true,
          template: const QuestionTemplate(variables: {'a': 'randint(1, 50)'}),
        ),
    ];
    final List<ChapterQuestionContext<Object?>> series = generateFluencyQuestions(exercises, count: 12, random: Random(5));
    expect(series, hasLength(12));
    expect(series.map((context) => context.parsedText).toSet(), hasLength(12));
    for (int round = 0; round < 3; round++) {
      expect(series.skip(4 * round).take(4).map((context) => context.question).toSet(), hasLength(4));
    }
  });
}
