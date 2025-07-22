import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';
import 'package:revise_tes_maths/math/expressions/expression.dart';

/// An expression that calls a function.
class FunctionCallExpression extends Expression {
  /// The identifier of the function.
  final String identifier;

  /// The arguments of the function.
  final List<Expression> arguments;

  /// Creates a new function call expression instance.
  const FunctionCallExpression({
    required this.identifier,
    this.arguments = const [],
  });

  @override
  Object? evaluate(EvaluationContext evaluationContext) {
    EvaluableFunction? function = evaluationContext.getFunction(identifier);
    if (function == null) {
      throw UnimplementedError('Unknown function : $identifier.');
    }
    return function.evaluate(
      [
        for (Expression argument in arguments) argument.evaluate(evaluationContext),
      ],
    );
  }

  @override
  String toString() => '$identifier(${arguments.join(', ')})';
}
