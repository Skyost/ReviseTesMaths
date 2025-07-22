import 'dart:math';

import 'package:revise_tes_maths/math/expressions/binaries/binary.dart';
import 'package:revise_tes_maths/math/expressions/binaries/operations/addition.dart';
import 'package:revise_tes_maths/math/expressions/binaries/operations/division.dart';
import 'package:revise_tes_maths/math/expressions/binaries/operations/multiplication.dart';
import 'package:revise_tes_maths/math/expressions/binaries/operations/subtraction.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/expressions/expression.dart';
import 'package:revise_tes_maths/math/expressions/literals/number.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/utils/utils.dart';

/// Generates mental calculation questions.
List<MentalCalculationQuestion> generateMentalCalculationQuestions(MentalCalculationQuestionListSettings settings) {
  Random random = Random();
  EvaluationContext evaluationContext = EvaluationContext();
  List<MentalCalculationQuestion> questions = [];
  NumberLiteral randomInteger({
    Random? random,
    NumberSize numberSize = NumberSize.small,
    bool allowNegatives = false,
  }) {
    random ??= Random();
    bool isNegative = allowNegatives ? (random.nextDouble() <= 0.25) : allowNegatives;
    return NumberLiteral(
      value: (isNegative ? -1 : 1) * numberSize.generateRandomNumber(random),
    );
  }
  BinaryExpression binaryExpressionFromOperation({
    required Operation operation,
    required Expression left,
    required Expression right,
  }) => switch (operation) {
    Operation.plus => AdditionExpression(left: left, right: right),
    Operation.minus => SubtractionExpression(left: left, right: right),
    Operation.multiply => MultiplicationExpression(left: left, right: right),
    Operation.divide => DivisionExpression(left: left, right: right),
  };
  BinaryExpression generateRandomBinaryExpression({
    Expression? left,
    Expression? right,
  }) {
    Operation operation = random.randomElement(settings.operations.toList());
    NumberSize randomAcceptedSize([NumberSize? other]) {
      List<NumberSize> allowed = [];
      if (operation == Operation.multiply || operation == Operation.divide) {
        switch (other) {
          case NumberSize.small:
            allowed = [
              if (settings.numberSizes.contains(NumberSize.big)) NumberSize.big,
            ];
            break;
          case NumberSize.medium:
            allowed = [
              if (settings.numberSizes.contains(NumberSize.small)) NumberSize.small,
              if (settings.numberSizes.contains(NumberSize.medium)) NumberSize.medium,
            ];
          case NumberSize.big:
            allowed = [
              if (settings.numberSizes.contains(NumberSize.small)) NumberSize.small,
            ];
            break;
          default:
            break;
        }
      }
      return random.randomElement(allowed.isEmpty ? settings.numberSizes.toList() : allowed);
    }
    if (operation == Operation.multiply || operation == Operation.divide) {
      if (left != null && right != null) {
        return binaryExpressionFromOperation(
          left: left,
          operation: operation,
          right: right,
        );
      }
      if (left == null && right == null) {
        if (operation == Operation.divide) {
          NumberLiteral divisor = randomInteger(
            random: random,
            numberSize: randomAcceptedSize(),
            allowNegatives: settings.allowNegatives,
          );
          NumberLiteral factor = randomInteger(
            random: random,
            numberSize: randomAcceptedSize(NumberSize.of(divisor.evaluate(evaluationContext))),
            allowNegatives: settings.allowNegatives,
          );
          NumberLiteral dividend = NumberLiteral(
            value: divisor.value * factor.value,
          );
          return binaryExpressionFromOperation(
            left: dividend,
            operation: operation,
            right: divisor,
          );
        }
        NumberSize leftNumberSize = randomAcceptedSize();
        return binaryExpressionFromOperation(
          left: randomInteger(
            random: random,
            numberSize: leftNumberSize,
            allowNegatives: settings.allowNegatives,
          ),
          operation: operation,
          right: randomInteger(
            random: random,
            numberSize: randomAcceptedSize(leftNumberSize),
            allowNegatives: settings.allowNegatives,
          ),
        );
      }
      bool wantMediumOrBigNumbers = settings.numberSizes.contains(NumberSize.medium) || settings.numberSizes.contains(NumberSize.big);
      if (left == null) {
        if (operation == Operation.divide) {
          num value = right?.evaluate(evaluationContext) as num;
          NumberSize rightNumberSize = NumberSize.of(value) ?? NumberSize.big;
          left = NumberLiteral(
            value: value * (wantMediumOrBigNumbers && rightNumberSize == NumberSize.small ? NumberSize.medium : NumberSize.small).generateRandomNumber(random),
          );
        } else {
          left = randomInteger(
            random: random,
            numberSize: randomAcceptedSize(NumberSize.of(right!.evaluate(evaluationContext) as num?)),
            allowNegatives: settings.allowNegatives,
          );
        }
      } else {
        if (operation == Operation.divide) {
          num value = left.evaluate(evaluationContext) as num;
          num divisor;
          if (value is int) {
            List<int> divisors = [];
            for (int divisor = 1; divisor <= sqrt(value); divisor++) {
              if (value % divisor == 0) {
                divisors.add(divisor);
                if (divisor != value ~/ divisor) {
                  divisors.add(value ~/ divisor);
                }
              }
            }
            divisor = divisors.isEmpty ? value : random.randomElement(divisors);
          } else {
            divisor = value;
          }
          right = NumberLiteral(
            value: divisor,
          );
        } else {
          right = randomInteger(
            random: random,
            numberSize: randomAcceptedSize(NumberSize.of(left.evaluate(evaluationContext) as num)),
            allowNegatives: settings.allowNegatives,
          );
        }
      }
      return binaryExpressionFromOperation(
        left: left,
        operation: operation,
        right: right!,
      );
    }
    left ??= randomInteger(
      random: random,
      numberSize: randomAcceptedSize(NumberSize.of(right?.evaluate(evaluationContext) as num?)),
      allowNegatives: settings.allowNegatives,
    );
    right ??= randomInteger(
      random: random,
      numberSize: randomAcceptedSize(NumberSize.of(left.evaluate(evaluationContext) as num?)),
      allowNegatives: settings.allowNegatives,
    );
    if (operation == Operation.minus && !settings.allowNegatives) {
      if ((left.evaluate(evaluationContext) as num) < (right.evaluate(evaluationContext) as num)) {
        Expression temp = left;
        left = right;
        right = temp;
      }
    }
    return binaryExpressionFromOperation(
      left: left,
      operation: operation,
      right: right,
    );
  }
  for (int i = 0; i < settings.count; i++) {
    BinaryExpression expression = generateRandomBinaryExpression();
    double randomValue = random.nextDouble();
    if (randomValue < 0.1) {
      expression = generateRandomBinaryExpression(left: expression);
    } else if (randomValue > 0.9) {
      expression = generateRandomBinaryExpression(right: expression);
    }
    questions.add(MentalCalculationQuestion(expression: expression));
  }
  return questions;
}

/// Represents a mental calculation question.
class MentalCalculationQuestion extends Question {
  /// The expression.
  final Expression expression;

  /// Creates a new mental calculation question instance.
  MentalCalculationQuestion({
    required this.expression,
  }) : super(
         text: expression.latex,
       );
}

/// Allows to get the LaTeX representation of an expression.
extension _Latex on Expression {
  /// Returns the LaTeX representation of the expression.
  String get latex {
    if (this is BinaryExpression) {
      /// Returns true if the [other] expression should be surrounded by parenthesis.
      bool shouldAddParenthesis(Expression other) {
        if (other is! BinaryExpression) {
          return false;
        }
        String operator = (this as BinaryExpression).operator;
        if (operator == AdditionExpression.plus || operator == SubtractionExpression.minus) {
          return false;
        }
        if (operator != other.operator) {
          return true;
        }
        return false;
      }
      Expression left = (this as BinaryExpression).left;
      Expression right = (this as BinaryExpression).right;
      String result = shouldAddParenthesis(left) ? '(${left.latex})' : left.latex;
      result += ' ${(this as BinaryExpression).latexOperator} ';
      result += shouldAddParenthesis(right) ? '(${right.latex})' : right.latex;
      return result;
    }
    if (this is NumberLiteral) {
      num number = (this as NumberLiteral).value;
      return number < 0 ? '($number)' : number.toString();
    }
    return toString();
  }
}

/// Allows to get the LaTeX representation of an operator of a binary expression.
extension _LatexOperator on BinaryExpression {
  /// The LaTeX operator.
  String? get latexOperator => switch (this) {
    AdditionExpression() => '+',
    SubtractionExpression() => '-',
    MultiplicationExpression() => '\\times',
    DivisionExpression() => '\\div',
    _ => null,
  };
}
