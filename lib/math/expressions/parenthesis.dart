import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/expressions/expression.dart';

/// An expression that is surrounded by parenthesis.
class ParenthesisExpression extends Expression {
  /// The child expression.
  final Expression expression;

  /// Creates a new parenthesis expression instance.
  const ParenthesisExpression({
    required this.expression,
  });

  @override
  Object? evaluate(EvaluationContext evaluationContext) => expression.evaluate(evaluationContext);

  @override
  String toString() => '($expression)';
}
