import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/expressions/expression.dart';
import 'package:revise_tes_maths/math/expressions/literals/null.dart';
import 'package:revise_tes_maths/math/statements/statement.dart';

/// A statement that evaluates an expression.
class ExpressionStatement extends Statement {
  /// The expression.
  final Expression expression;

  /// Creates a new expression statement instance.
  const ExpressionStatement({
    this.expression = const NullLiteral(),
  });

  @override
  RunResult? run(EvaluationContext evaluationContext) {
    expression.evaluate(evaluationContext);
    return null;
  }

  @override
  String toString() => '$expression;';
}
