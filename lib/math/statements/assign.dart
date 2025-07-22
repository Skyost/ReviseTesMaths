import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/variable.dart';
import 'package:revise_tes_maths/math/expressions/expression.dart';
import 'package:revise_tes_maths/math/expressions/literals/null.dart';
import 'package:revise_tes_maths/math/statements/statement.dart';

/// A statement that assigns a value to a variable.
class AssignStatement extends Statement {
  /// The character used to define a variable.
  static const String define = '=';

  /// The identifier of the variable.
  final String identifier;

  /// The value of the variable.
  final Expression value;

  /// Creates a new assign statement instance.
  const AssignStatement({
    required this.identifier,
    this.value = const NullLiteral(),
  });

  @override
  RunResult? run(EvaluationContext evaluationContext) {
    Object? value = this.value.evaluate(evaluationContext);
    evaluationContext.addVariable(
      Variable(
        identifier: identifier,
        value: value,
      ),
    );
    return null;
  }

  @override
  String toString() => '$identifier $define $value;';
}
