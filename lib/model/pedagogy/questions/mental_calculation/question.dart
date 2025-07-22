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
  // Initial implementation :
  // for (int i = 0; i < settings.count; i++) {
  //   NumberSize numberSize = settings.numberSizes.toList()[random.nextInt(settings.numberSizes.length)];
  //   RationalNumber generateRandomNumber() => RationalNumber.randomInt(
  //     random: random,
  //     numberSize: numberSize,
  //     allowNegatives: settings.allowNegatives,
  //     onlyIntegers: !settings.allowFractions,
  //   );
  //   LeftRightExpression generateRandomLeftRightExpression({Expression? left, Expression? right}) => LeftRightExpression(
  //     left: left ?? generateRandomNumber(),
  //     operation: settings.operations.toList()[random.nextInt(settings.operations.length)],
  //     right: right ?? generateRandomNumber(),
  //   );
  //   bool leftIsLeftRight = random.nextBool();
  //   bool rightIsLeftRight = !leftIsLeftRight && random.nextBool();
  //   Expression left = leftIsLeftRight ? generateRandomLeftRightExpression() : generateRandomNumber();
  //   Expression right = rightIsLeftRight ? generateRandomLeftRightExpression() : generateRandomNumber();
  //   LeftRightExpression expression = generateRandomLeftRightExpression(
  //     left: left,
  //     right: right,
  //   );
  //   questions.add(
  //     MentalCalculationQuestion(
  //       expression: expression,
  //     ),
  //   );
  // }
  // Second implementation :
  // LeftRightExpression generateRandomLeftRightExpression({
  //   Expression? left,
  //   Expression? right,
  // }) {
  //   // Pick an operation at random from the allowed set.
  //   Operation operation = settings.operations.toList()[random.nextInt(settings.operations.length)];
  //   switch (operation) {
  //     case Operation.plus:
  //     case Operation.minus:
  //       // For addition and subtraction, just choose two random numbers from the allowed sizes.
  //       NumberSize sizeLeft = settings.numberSizes.toList()[random.nextInt(settings.numberSizes.length)];
  //       NumberSize sizeRight = settings.numberSizes.toList()[random.nextInt(settings.numberSizes.length)];
  //       left ??= RationalNumber.randomInt(
  //         random: random,
  //         numberSize: sizeLeft,
  //         onlyIntegers: !settings.allowFractions,
  //         allowNegatives: settings.allowNegatives,
  //       );
  //       right ??= RationalNumber.randomInt(
  //         random: random,
  //         numberSize: sizeRight,
  //         onlyIntegers: !settings.allowFractions,
  //         allowNegatives: settings.allowNegatives,
  //       );
  //       // If negatives are not allowed, make sure that subtraction does not yield a negative result.
  //       if (operation == Operation.minus && !settings.allowNegatives) {
  //         if (left.evaluate(evaluationContext) < right.evaluate(evaluationContext)) {
  //           // Swap to guarantee a non-negative result.
  //           Expression temp = left;
  //           left = right;
  //           right = temp;
  //         }
  //       }
  //       return LeftRightExpression(
  //         left: left,
  //         operation: operation,
  //         right: right,
  //       );
  //     case Operation.multiply:
  //       // For multiplication: use the pairing rule.
  //       // "Large numbers only multiply with small numbers, medium with medium/small, and small with large."
  //       // Start by getting the list of allowed sizes.
  //       List<NumberSize> allowed = settings.numberSizes.toList();
  //       NumberSize leftSize;
  //       NumberSize rightSize;
  //       if (allowed.length == 1) {
  //         leftSize = allowed.first;
  //         rightSize = allowed.first;
  //       } else {
  //         // Randomly select left's size.
  //         leftSize = allowed[random.nextInt(allowed.length)];
  //         switch (leftSize) {
  //           case NumberSize.small:
  //             // When left is small, choose right as large if possible…
  //             if (allowed.contains(NumberSize.big)) {
  //               rightSize = NumberSize.big;
  //             } else if (allowed.contains(NumberSize.medium)) {
  //               rightSize = NumberSize.medium;
  //             } else {
  //               rightSize = NumberSize.small;
  //             }
  //             break;
  //           case NumberSize.medium:
  //             // When left is medium, right can be small or medium.
  //             List<NumberSize> candidates = allowed.where((s) => s == NumberSize.small || s == NumberSize.medium).toList();
  //             rightSize = candidates.isNotEmpty ? candidates[random.nextInt(candidates.length)] : leftSize;
  //             break;
  //           case NumberSize.big:
  //             // When left is big, right must be small if available.
  //             if (allowed.contains(NumberSize.small)) {
  //               rightSize = NumberSize.small;
  //             } else if (allowed.contains(NumberSize.medium)) {
  //               rightSize = NumberSize.medium;
  //             } else {
  //               rightSize = NumberSize.big;
  //             }
  //             break;
  //         }
  //       }
  //       // For multiplication, if fractions aren’t allowed (or if the number is big) generate only integers.
  //       bool leftIntegers = !settings.allowFractions || leftSize == NumberSize.big;
  //       bool rightIntegers = !settings.allowFractions || rightSize == NumberSize.big;
  //       RationalNumber left = RationalNumber.randomInt(
  //         random: random,
  //         numberSize: leftSize,
  //         onlyIntegers: leftIntegers,
  //         allowNegatives: settings.allowNegatives,
  //       );
  //       RationalNumber right = RationalNumber.randomInt(
  //         random: random,
  //         numberSize: rightSize,
  //         onlyIntegers: rightIntegers,
  //         allowNegatives: settings.allowNegatives,
  //       );
  //       return LeftRightExpression(
  //         left: left,
  //         operation: operation,
  //         right: right,
  //       );
  //     case Operation.divide:
  //       // For division, we have two modes: (a) if fractions are NOT allowed, generate an exact division,
  //       // and (b) if fractions are allowed, generate two numbers using the same pairing rules as multiplication,
  //       // plus a check to avoid trivial cases like 1÷1.
  //       if (!settings.allowFractions) {
  //         // Integer division: generate a divisor and a "factor" then compute dividend = divisor × factor.
  //         // (We follow the same pairing rules by picking sizes from allowed set.)
  //         List<NumberSize> allowed = settings.numberSizes.toList();
  //         NumberSize divisorSize;
  //         NumberSize factorSize;
  //         if (allowed.length == 1) {
  //           divisorSize = allowed.first;
  //           factorSize = allowed.first;
  //         } else {
  //           // Choose divisor size randomly.
  //           divisorSize = allowed[random.nextInt(allowed.length)];
  //           switch (divisorSize) {
  //             case NumberSize.small:
  //               if (allowed.contains(NumberSize.big)) {
  //                 factorSize = NumberSize.big;
  //               } else if (allowed.contains(NumberSize.medium)) {
  //                 factorSize = NumberSize.medium;
  //               } else {
  //                 factorSize = NumberSize.small;
  //               }
  //               break;
  //             case NumberSize.medium:
  //               List<NumberSize> candidates = allowed.where((s) => s == NumberSize.small || s == NumberSize.medium).toList();
  //               factorSize = candidates.isNotEmpty ? candidates[random.nextInt(candidates.length)] : divisorSize;
  //               break;
  //             case NumberSize.big:
  //               if (allowed.contains(NumberSize.small)) {
  //                 factorSize = NumberSize.small;
  //               } else if (allowed.contains(NumberSize.medium)) {
  //                 factorSize = NumberSize.medium;
  //               } else {
  //                 factorSize = NumberSize.big;
  //               }
  //               break;
  //           }
  //         }
  //         // Both divisor and factor must be generated as integers.
  //         RationalNumber divisor = RationalNumber.randomInt(
  //           random: random,
  //           numberSize: divisorSize,
  //           onlyIntegers: true,
  //           allowNegatives: settings.allowNegatives,
  //         );
  //         RationalNumber factor = RationalNumber.randomInt(
  //           random: random,
  //           numberSize: factorSize,
  //           onlyIntegers: true,
  //           allowNegatives: settings.allowNegatives,
  //         );
  //         // Avoid trivial cases such as 1 ÷ 1 or the same numbers.
  //         while ((divisor.numerator.abs() == 1 && factor.numerator.abs() == 1) || (divisor.numerator.abs() == factor.numerator.abs())) {
  //           factor = RationalNumber.randomInt(
  //             random: random,
  //             numberSize: factorSize,
  //             onlyIntegers: true,
  //             allowNegatives: settings.allowNegatives,
  //           );
  //         }
  //         // The dividend is simply the product (always an integer).
  //         int dividendValue = divisor.numerator * factor.numerator;
  //         RationalNumber dividend = RationalNumber(
  //           numerator: dividendValue,
  //           denominator: 1,
  //         );
  //         return LeftRightExpression(
  //           left: dividend,
  //           operation: operation,
  //           right: divisor,
  //         );
  //       } else {
  //         // Allow fractions: use multiplication-like pairing rules.
  //         List<NumberSize> allowed = settings.numberSizes.toList();
  //         NumberSize leftSize;
  //         NumberSize rightSize;
  //         if (allowed.length == 1) {
  //           leftSize = allowed.first;
  //           rightSize = allowed.first;
  //         } else {
  //           leftSize = allowed[random.nextInt(allowed.length)];
  //           switch (leftSize) {
  //             case NumberSize.small:
  //               if (allowed.contains(NumberSize.big)) {
  //                 rightSize = NumberSize.big;
  //               } else if (allowed.contains(NumberSize.medium)) {
  //                 rightSize = NumberSize.medium;
  //               } else {
  //                 rightSize = NumberSize.small;
  //               }
  //               break;
  //             case NumberSize.medium:
  //               List<NumberSize> candidates = allowed.where((s) => s == NumberSize.small || s == NumberSize.medium).toList();
  //               rightSize = candidates.isNotEmpty ? candidates[random.nextInt(candidates.length)] : leftSize;
  //               break;
  //             case NumberSize.big:
  //               if (allowed.contains(NumberSize.small)) {
  //                 rightSize = NumberSize.small;
  //               } else if (allowed.contains(NumberSize.medium)) {
  //                 rightSize = NumberSize.medium;
  //               } else {
  //                 rightSize = NumberSize.big;
  //               }
  //               break;
  //           }
  //         }
  //         // For fractions allowed, we only allow fractions on small or medium numbers; for big numbers use integers.
  //         bool leftIntegers = leftSize == NumberSize.big;
  //         bool rightIntegers = rightSize == NumberSize.big;
  //         RationalNumber left = RationalNumber.randomInt(
  //           random: random,
  //           numberSize: leftSize,
  //           onlyIntegers: leftIntegers,
  //           allowNegatives: settings.allowNegatives,
  //         );
  //         RationalNumber right = RationalNumber.randomInt(
  //           random: random,
  //           numberSize: rightSize,
  //           onlyIntegers: rightIntegers,
  //           allowNegatives: settings.allowNegatives,
  //         );
  //         // Avoid trivial divisions like 1 ÷ 1 or 2 ÷ 2.
  //         if (right.evaluate(evaluationContext) != 0 && (left.evaluate(evaluationContext) / right.evaluate(evaluationContext)).abs() == 1) {
  //           while (right.evaluate(evaluationContext) != 0 && (left.evaluate(evaluationContext) / right.evaluate(evaluationContext)).abs() == 1) {
  //             right = RationalNumber.randomInt(
  //               random: random,
  //               numberSize: rightSize,
  //               onlyIntegers: rightIntegers,
  //               allowNegatives: settings.allowNegatives,
  //             );
  //           }
  //         }
  //         return LeftRightExpression(
  //           left: left,
  //           operation: operation,
  //           right: right,
  //         );
  //       }
  //   }
  // }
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
