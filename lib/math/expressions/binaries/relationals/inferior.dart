import 'package:revise_tes_maths/math/expressions/binaries/binary.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';

/// Represents an inferior expression.
class InferiorExpression extends BinaryExpression {
  /// The inferior symbol.
  static const String inferior = '<';

  /// Creates a new inferior expression instance.
  const InferiorExpression({
    required super.left,
    required super.right,
  }) : super(
    operator: inferior,
  );

  @override
  bool evaluate(EvaluationContext evaluationContext) {
    Object? leftValue = left.evaluate(evaluationContext);
    Object? rightValue = right.evaluate(evaluationContext);
    if (leftValue is! num || rightValue is! num) {
      throw ArgumentError('Cannot check if $left is inferior than $right.');
    }
    return leftValue < rightValue;
  }
}
