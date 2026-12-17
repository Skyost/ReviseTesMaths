import 'dart:math';

import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/question.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/number.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths_questions/template.dart';
import 'package:scriny/scriny.dart';

void _expectValidFormulas(String text) {
  List<String> parts = text.split(r'$');
  expect(parts.length.isOdd, isTrue, reason: text);
  for (int i = 1; i < parts.length; i += 2) {
    expect(Math.tex(parts[i]).parseError, isNull, reason: text);
  }
}

void main() {
  test('Only a numerical answer is accepted, with French or English decimal notation', () {
    InputQuestionContext context = ChapterQuestionContext(
      const InputQuestion(chapterId: 'seconde', text: 'Question', answer: '{{-1234.5}}', decimalOnly: true),
    ) as InputQuestionContext;
    for (String value in ['-1234,5', '−1 234,50', ' -1234.50 ', '-1\u202f234,5']) {
      expect(context.verify(value), isTrue);
    }
    for (String value in ['', ' ', '-1234,5+0', '−12 34,5', '1/0', '-2469/2', 'NaN', 'Infinity', '-12345e-1', '1234,5 €']) {
      expect(ExactNumber.tryParse(value, decimalOnly: true), isNull);
      expect(context.canSubmit(value), isFalse);
    }
    expect(context.verify('1234,5'), isFalse);
    expect(QuestionDraw.format(12.0), '12');
  });

  test('Subtraction and division preserve right-hand parentheses', () {
    MentalCalculationQuestionContext difference = MentalCalculationQuestionContext(
      MentalCalculationQuestion(
        expression: const SubtractionExpression(
          left: NumberLiteral(value: 12),
          right: SubtractionExpression(left: NumberLiteral(value: 7), right: NumberLiteral(value: 5)),
        ),
      ),
    );
    MentalCalculationQuestionContext quotient = MentalCalculationQuestionContext(
      MentalCalculationQuestion(
        expression: const DivisionExpression(
          left: NumberLiteral(value: 24),
          right: DivisionExpression(left: NumberLiteral(value: 8), right: NumberLiteral(value: 2)),
        ),
      ),
    );
    expect(difference.parsedText, r'$12 - (7 - 5)$');
    expect(difference.verify('10'), isTrue);
    expect(difference.explanation, contains(r'$12 - 2 = 10$'));
    expect(quotient.parsedText, r'$24 \div (8 \div 2)$');
    expect(quotient.verify('6'), isTrue);
    expect(quotient.explanation, contains(r'$24 \div 4 = 6$'));
    expect(quotient.verify('24/(8/2)'), isFalse);
  });

  test('Decimal products and quotients use the exact tenths shown in the correction', () {
    final product = MentalCalculationQuestionContext(
      MentalCalculationQuestion(
        expression: const MultiplicationExpression(left: NumberLiteral(value: 2.7), right: NumberLiteral(value: 3)),
        tenths: true,
      ),
    );
    final quotient = MentalCalculationQuestionContext(
      MentalCalculationQuestion(
        expression: const DivisionExpression(left: NumberLiteral(value: 8.1), right: NumberLiteral(value: 3)),
        tenths: true,
      ),
    );
    expect(product.parsedText, r'$2{,}7 \times 3$');
    expect(product.verify('8,1'), isTrue);
    expect(product.verify('8,09'), isFalse);
    expect(quotient.verify('2.7'), isTrue);
    expect(quotient.explanation, contains(r'$2{,}7 \times 3 = 8{,}1$'));
  });

  test('Each round covers the selected operations with no compulsory addition', () {
    List<MentalCalculationQuestion> questions = generateMentalCalculationQuestions(
      const MentalCalculationQuestionListSettings(
        count: 20,
        operations: {Operation.multiply, Operation.divide},
        numberSizes: {NumberSize.small},
        allowChains: false,
      ),
      random: Random(45),
    );
    expect(questions.where((question) => question.expression is MultiplicationExpression), hasLength(10));
    expect(questions.where((question) => question.expression is DivisionExpression), hasLength(10));
    expect(questions.map((question) => question.text).toSet(), hasLength(20));
    for (MentalCalculationQuestion question in questions) {
      BinaryExpression expression = question.expression as BinaryExpression;
      expect(expression.left, isA<NumberLiteral>());
      expect(expression.right, isA<NumberLiteral>());
    }
  });

  test('Every size and operation yields exact, finite and correctly signed results', () {
    Random random = Random(107);
    for (Operation operation in Operation.values) {
      for (NumberSize size in NumberSize.values) {
        for (bool signed in [false, true]) {
          for (bool decimal in [false, true]) {
            List<MentalCalculationQuestion> questions = generateMentalCalculationQuestions(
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
              MentalCalculationQuestion question = questions[i];
              MentalCalculationQuestionContext context = MentalCalculationQuestionContext(question);
              BinaryExpression expression = question.expression as BinaryExpression;
              expect(expression.left is BinaryExpression || expression.right is BinaryExpression, i % 5 == 4);
              expect(question.result.isFinite, isTrue);
              expect(question.result, closeTo(expression.evaluate(EvaluationContext()) as num, 1e-8), reason: question.text);
              expect(context.verify(context.expectedAnswer), isTrue);
              expect(context.explanation, isNotEmpty);
              if (i == 0 || i == 4) {
                _expectValidFormulas(context.parsedText);
                _expectValidFormulas(context.explanation!);
              }
              if (!signed) {
                expect(question.result, greaterThanOrEqualTo(0));
              }
              if (!decimal) {
                expect(question.result, question.result.truncate());
              }
            }
          }
        }
      }
    }
  });

  test('The selected grade suggests a level without changing the grade', () {
    List<Chapter> levels = [
      for (String id in ['sixieme', 'seconde', 'premiere']) Chapter(gradeId: kFluencyGradeId, id: id, name: id, iconCodePoint: 0),
    ];
    expect(defaultFluencyLevel(levels, 'seconde')?.id, 'seconde');
    expect(defaultFluencyLevel(levels, 'premiere-stmg')?.id, 'premiere');
    expect(defaultFluencyLevel(levels, null)?.id, 'sixieme');
    expect(defaultFluencyLevel(levels, 'unknown')?.id, 'sixieme');
    expect(defaultFluencyLevel([], 'seconde'), isNull);
  });

  test('A fluency series draws each exercise once per round, with new values', () {
    List<ChapterQuestion> exercises = [
      for (int i = 0; i < 4; i++)
        InputQuestion(
          chapterId: 'seconde',
          text: 'Calcule {{a}} + $i.',
          answer: '{{a + $i}}',
          decimalOnly: true,
          template: const QuestionTemplate(variables: {'a': 'randint(1, 50)'}),
        ),
    ];
    List<ChapterQuestionContext> series = generateFluencyQuestions(exercises, count: 12, random: Random(5));
    expect(series, hasLength(12));
    expect(series.map((context) => context.parsedText).toSet(), hasLength(12));
    for (int round = 0; round < 3; round++) {
      expect(series.skip(4 * round).take(4).map((context) => context.question).toSet(), hasLength(4));
    }
  });
}
