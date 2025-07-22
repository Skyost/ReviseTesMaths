import 'package:revise_tes_maths/math/expressions/binaries/binary.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';

/// Represents a multiplication expression.
class MultiplicationExpression extends BinaryExpression {
  /// The times symbol.
  static const String times = '*';

  /// Creates a new multiplication expression instance.
  const MultiplicationExpression({
    required super.left,
    required super.right,
  }) : super(
         operator: times,
       );

  @override
  num evaluate(EvaluationContext evaluationContext) {
    Object? leftValue = left.evaluate(evaluationContext);
    Object? rightValue = right.evaluate(evaluationContext);
    if (leftValue is! num || rightValue is! num) {
      throw ArgumentError('Cannot multiply non-numeric values.');
    }
    return leftValue * rightValue;
  }
}
