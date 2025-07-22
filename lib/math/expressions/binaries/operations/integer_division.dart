import 'package:revise_tes_maths/math/expressions/binaries/binary.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';

/// Represents an integer division expression.
class IntegerDivisionExpression extends BinaryExpression {
  /// The quotient symbol.
  static const String quotient = '~/';

  /// Creates a new integer division expression instance.
  const IntegerDivisionExpression({
    required super.left,
    required super.right,
  }) : super(
         operator: quotient,
       );

  @override
  num evaluate(EvaluationContext evaluationContext) {
    Object? leftValue = left.evaluate(evaluationContext);
    Object? rightValue = right.evaluate(evaluationContext);
    if (leftValue is! num || rightValue is! num) {
      throw ArgumentError('Cannot divide non-numeric values.');
    }
    return leftValue ~/ rightValue;
  }
}
