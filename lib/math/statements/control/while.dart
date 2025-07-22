import 'package:revise_tes_maths/math/algorithm.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/expressions/expression.dart';
import 'package:revise_tes_maths/math/statements/control/keywords/break.dart';
import 'package:revise_tes_maths/math/statements/control/keywords/continue.dart';
import 'package:revise_tes_maths/math/statements/control/keywords/return.dart';
import 'package:revise_tes_maths/math/statements/statement.dart';

/// A statement that runs a list of statements while the condition is true.
class WhileStatement extends Statement {
  /// The while keyword.
  static const String keyword = 'while';

  /// The condition.
  final Expression condition;

  /// The body.
  final List<Statement> body;

  /// Creates a new while statement instance.
  const WhileStatement({
    required this.condition,
    this.body = const [],
  });

  @override
  RunResult? run(EvaluationContext evaluationContext) {
    Object? conditionResult = condition.evaluate(evaluationContext);
    if (conditionResult is! bool) {
      throw Exception('Condition must be a boolean.');
    }
    while (conditionResult == true) {
      RunResult? result = body.run(evaluationContext);
      switch (result) {
        case ContinueResult():
          continue;
        case BreakResult():
          break;
        case ReturnResult():
          return result;
      }
      conditionResult = condition.evaluate(evaluationContext);
      if (conditionResult is! bool) {
        throw Exception('Condition must be a boolean.');
      }
    }
    return null;
  }

  @override
  String toString() {
    String result = '$keyword ($condition) {';
    for (Statement statement in body) {
      result += '\n  $statement';
    }
    result += '\n}';
    return result;
  }
}
