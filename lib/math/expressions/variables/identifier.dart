import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/variable.dart';
import 'package:revise_tes_maths/math/expressions/expression.dart';

/// An expression that represents a variable.
class IdentifierExpression extends Expression {
  /// The identifier of the variable.
  final String identifier;

  /// Creates a new variable expression instance.
  const IdentifierExpression({
    required this.identifier,
  });

  @override
  Object? evaluate(EvaluationContext evaluationContext) {
    Variable? variable = evaluationContext.getVariable(identifier);
    if (variable == null) {
      throw UnimplementedError('Unknown variable : $identifier.');
    }
    return variable.value;
  }

  @override
  String toString() => identifier;
}
