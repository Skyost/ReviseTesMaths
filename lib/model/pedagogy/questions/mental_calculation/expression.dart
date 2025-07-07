import 'dart:math';

import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';

/// Represents an expression, either a number or an operation.
mixin Expression {
  /// Evaluates the expression.
  num evaluate();

  /// The JS representation of the expression.
  String get js;

  /// The LaTeX representation of the expression.
  String get latex;
}

/// Represents a left / symbol / right expression.
class LeftRightExpression with Expression {
  /// The left expression.
  final Expression left;

  /// The operation.
  final Operation operation;

  /// The right expression.
  final Expression right;

  /// Creates a new left / symbol / right expression instance.
  const LeftRightExpression({
    required this.left,
    required this.operation,
    required this.right,
  });

  @override
  num evaluate() => switch (operation) {
    Operation.plus => left.evaluate() + right.evaluate(),
    Operation.minus => left.evaluate() - right.evaluate(),
    Operation.multiply => left.evaluate() * right.evaluate(),
    Operation.divide => left.evaluate() / right.evaluate(),
  };

  @override
  String get js {
    String result = _shouldAddParenthesis(left) ? '(${left.js})' : left.js;
    result += ' ${operation.jsSymbol} ';
    result += _shouldAddParenthesis(right) ? '(${right.js})' : right.js;
    return result;
  }

  @override
  String get latex {
    String result = _shouldAddParenthesis(left) ? '(${left.latex})' : left.latex;
    result += ' ${operation.latexSymbol} ';
    result += _shouldAddParenthesis(right) ? '(${right.latex})' : right.latex;
    return result;
  }

  /// Returns true if the [other] expression should be surrounded by parenthesis.
  bool _shouldAddParenthesis(Expression other) {
    if (other is! LeftRightExpression) {
      return false;
    }
    if (operation == Operation.plus || operation == Operation.minus) {
      return false;
    }
    if (operation != other.operation) {
      return true;
    }
    return false;
  }
}

/// Represents a number.
class NumberExpression with Expression {
  /// The number.
  final num number;

  /// Creates a new integer number instance.
  const NumberExpression({
    required this.number,
  });

  /// Constructs a new random rational number.
  factory NumberExpression.randomInt({
    Random? random,
    NumberSize numberSize = NumberSize.small,
    bool allowNegatives = false,
  }) {
    random ??= Random();
    bool isNegative = allowNegatives ? (random.nextDouble() <= 0.25) : allowNegatives;
    return NumberExpression(
      number: (isNegative ? -1 : 1) * numberSize.generateRandomNumber(random),
    );
  }

  @override
  num evaluate() => number;

  @override
  String get js => number < 0 ? '($number)' : number.toString();

  @override
  String get latex => js;
}
