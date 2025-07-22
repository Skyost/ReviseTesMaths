import 'dart:math' as math;

import 'package:revise_tes_maths/math/expressions/binaries/binary.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';

/// Represents a power expression.
class PowerExpression extends BinaryExpression {
  /// The power symbol.
  static const String power = '^';

  /// Creates a new power expression instance.
  const PowerExpression({
    required super.left,
    required super.right,
  }) : super(
         operator: power,
       );

  @override
  num evaluate(EvaluationContext evaluationContext) {
    Object? leftValue = left.evaluate(evaluationContext);
    Object? rightValue = right.evaluate(evaluationContext);
    if (leftValue is! num || rightValue is! num) {
      throw ArgumentError('Cannot evaluate power expression with non-numeric values.');
    }
    return math.pow(leftValue, rightValue);
  }
}
