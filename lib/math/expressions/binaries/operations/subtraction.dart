import 'package:revise_tes_maths/math/expressions/binaries/binary.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';

/// Represents an subtraction expression.
class SubtractionExpression extends BinaryExpression {
  /// The minus symbol.
  static const String minus = '-';

  /// Creates a new subtraction expression instance.
  const SubtractionExpression({
    required super.left,
    required super.right,
  }) : super(
         operator: minus,
       );

  @override
  Object evaluate(EvaluationContext evaluationContext) {
    Object? leftValue = left.evaluate(evaluationContext);
    Object? rightValue = right.evaluate(evaluationContext);
    if (leftValue is! num || rightValue is! num) {
      throw ArgumentError('Cannot subtract non-numeric values.');
    }
    return leftValue - rightValue;
  }
}
