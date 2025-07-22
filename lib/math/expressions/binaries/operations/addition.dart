import 'package:revise_tes_maths/math/expressions/binaries/binary.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';

/// Represents an addition expression.
class AdditionExpression extends BinaryExpression {
  /// The plus symbol.
  static const String plus = '+';

  /// Creates a new addition expression instance.
  const AdditionExpression({
    required super.left,
    required super.right,
  }) : super(
         operator: plus,
       );

  @override
  Object evaluate(EvaluationContext evaluationContext) {
    Object? leftValue = left.evaluate(evaluationContext);
    Object? rightValue = right.evaluate(evaluationContext);
    if (leftValue is String? || rightValue is String?) {
      return leftValue.toString() + rightValue.toString();
    }
    if (leftValue is num && rightValue is num) {
      return leftValue + rightValue;
    }
    if (leftValue is List && rightValue is List) {
      return leftValue + rightValue;
    }
    if (leftValue is Map && rightValue is Map) {
      return {...leftValue, ...rightValue};
    }
    throw ArgumentError('Cannot add these values : $leftValue and $rightValue.');
  }
}
