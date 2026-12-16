import 'dart:math';

import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency/question.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/question.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/practice.dart';
import 'package:scriny/scriny.dart';

void _expectValidFormulas(String text) {
  List<String> parts = text.split(r'$');
  expect(parts.length.isOdd, isTrue, reason: text);
  for (int i = 1; i < parts.length; i += 2) {
    expect(Math.tex(parts[i]).parseError, isNull, reason: text);
  }
}

void main() {
  test('Only a numerical answer is accepted, with French or English decimal notation', () async {
    NumericQuestionContext context = const FluencyQuestion(
      text: 'Question',
      answer: -1234.5,
      explanation: 'Correction',
    ).toContext();
    for (String value in ['-1234,5', '−1 234,50', ' -1234.50 ', '-1\u202f234,5']) {
      expect(await context.verify(value), isTrue);
    }
    for (String value in ['', ' ', '-1234,5+0', '−12 34,5', '1/0', 'NaN', 'Infinity', '-12345e-1', '1234,5 €']) {
      expect(NumericQuestionContext.parseAnswer(value), isNull);
    }
    expect(await context.verify('1234,5'), isFalse);
    expect(decimalText(12.0), '12');
  });

  test('Subtraction and division preserve right-hand parentheses', () async {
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
    expect(await difference.verify('10'), isTrue);
    expect(difference.explanation, contains(r'$12 - 2 = 10$'));
    expect(quotient.parsedText, r'$24 \div (8 \div 2)$');
    expect(await quotient.verify('6'), isTrue);
    expect(quotient.explanation, contains(r'$24 \div 4 = 6$'));
    expect(await quotient.verify('24/(8/2)'), isFalse);
  });

  test('Decimal products and quotients use the exact tenths shown in the correction', () async {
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
    expect(await product.verify('8,1'), isTrue);
    expect(await product.verify('8,09'), isFalse);
    expect(await quotient.verify('2.7'), isTrue);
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

  test('Every size and operation yields exact, finite and correctly signed results', () async {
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
              expect(await context.verify(context.formattedAnswer), isTrue);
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
    expect(FluencyLevel.forGrade('seconde'), FluencyLevel.seconde);
    expect(FluencyLevel.forGrade('premiere-specialite'), FluencyLevel.premiere);
    expect(FluencyLevel.forGrade(null), FluencyLevel.sixieme);
    expect(FluencyLevel.forGrade('unknown'), FluencyLevel.sixieme);
  });

  for (FluencyLevel level in FluencyLevel.values) {
    test('${level.label} has varied, answerable prompts and parseable solutions', () async {
      List<FluencyQuestion> questions = generateFluencyQuestions(
        FluencyQuestionListSettings(
          count: 20,
          level: level,
        ),
        random: Random(314),
      );
      expect(questions, hasLength(20));
      expect(questions.map((question) => question.text).toSet(), hasLength(20));
      for (FluencyQuestion question in questions) {
        NumericQuestionContext context = question.toContext();
        expect(context.explanation, isNotEmpty);
        expect(await context.verify(context.formattedAnswer), isTrue);
        expect(await context.verify(decimalText(question.answer + 1)), isFalse);
        _expectValidFormulas(question.text);
        _expectValidFormulas(question.explanation);
      }
    });
  }
}
