import 'package:revise_tes_maths/math/expressions/binaries/binary.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';

/// Represents an or expression.
class OrExpression extends BinaryExpression {
  /// The or symbol.
  static const String or = '||';

  /// Creates a new or expression instance.
  const OrExpression({
    required super.left,
    required super.right,
  }) : super(
         operator: or,
       );

  @override
  bool evaluate(EvaluationContext evaluationContext) {
    Object? leftValue = left.evaluate(evaluationContext);
    Object? rightValue = right.evaluate(evaluationContext);
    if (leftValue is! bool || rightValue is! bool) {
      throw ArgumentError('Cannot use $or on non-boolean values.');
    }
    return leftValue || rightValue;
  }
}
