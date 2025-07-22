import 'package:revise_tes_maths/math/expressions/binaries/binary.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';

/// Represents an equal expression.
/// Note: This performs equality on evaluated values, which can be numbers, strings, booleans, etc.
class EqualExpression extends BinaryExpression {
  /// The equal symbol.
  static const String equal = '==';

  /// Creates a new equal expression instance.
  const EqualExpression({
    required super.left,
    required super.right,
  }) : super(
    operator: equal,
  );

  @override
  bool evaluate(EvaluationContext evaluationContext) {
    Object? leftValue = left.evaluate(evaluationContext);
    Object? rightValue = right.evaluate(evaluationContext);
    return leftValue == rightValue;
  }
}
