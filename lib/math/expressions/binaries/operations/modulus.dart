import 'package:revise_tes_maths/math/expressions/binaries/binary.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';

/// Represents a modulus expression.
class ModulusExpression extends BinaryExpression {
  /// The modulus symbol.
  static const String modulus = '%';

  /// Creates a new modulus expression instance.
  const ModulusExpression({
    required super.left,
    required super.right,
  }) : super(
         operator: modulus,
       );

  @override
  num evaluate(EvaluationContext evaluationContext) {
    Object? leftValue = left.evaluate(evaluationContext);
    Object? rightValue = right.evaluate(evaluationContext);
    if (leftValue is! num || rightValue is! num) {
      throw ArgumentError('Cannot divide non-numeric values.');
    }
    return leftValue % rightValue;
  }
}
