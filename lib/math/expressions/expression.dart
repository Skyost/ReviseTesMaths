import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/parser.dart';

/// An expression that can be evaluated.
abstract class Expression {
  /// Creates a new expression instance.
  const Expression();

  /// Parses an expression from a string.
  factory Expression.parse(String expression) => MathParser.parseExpression(expression);

  /// Evaluates the value of the current expression.
  Object? evaluate(EvaluationContext evaluationContext);
}
