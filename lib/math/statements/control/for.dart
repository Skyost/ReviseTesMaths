import 'package:revise_tes_maths/math/algorithm.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/expressions/evaluation/variable.dart';
import 'package:revise_tes_maths/math/expressions/expression.dart';
import 'package:revise_tes_maths/math/statements/control/keywords/break.dart';
import 'package:revise_tes_maths/math/statements/control/keywords/continue.dart';
import 'package:revise_tes_maths/math/statements/control/keywords/return.dart';
import 'package:revise_tes_maths/math/statements/statement.dart';

/// A statement that runs a list of statements for each element in a collection.
class ForStatement extends Statement {
  /// The for keyword.
  static const String keyword = 'for';

  /// The counter identifier.
  final String identifier;

  /// The collection.
  final Expression collection;

  /// The body.
  final List<Statement> body;

  /// Creates a new for statement instance.
  ForStatement({
    required this.identifier,
    required this.collection,
    this.body = const [],
  });

  @override
  RunResult? run(EvaluationContext evaluationContext) {
    Object? collectionResult = collection.evaluate(evaluationContext);
    if (collectionResult is! List) {
      throw Exception('Can only iterate over a list.');
    }
    Object? oldValue = evaluationContext.getVariable(identifier)?.value;
    bool shouldRestore = evaluationContext.hasVariable(identifier);
    void onReturn () {
      if (shouldRestore) {
        evaluationContext.addVariable(
          Variable(
            identifier: identifier,
            value: oldValue,
          ),
        );
      } else {
        evaluationContext.removeVariable(identifier);
      }
    };
    for (Object? value in collectionResult) {
      evaluationContext.addVariable(
        Variable(
          identifier: identifier,
          value: value,
        ),
      );
      RunResult? result = body.run(evaluationContext);
      switch (result) {
        case ContinueResult():
          continue;
        case BreakResult():
          break;
        case ReturnResult():
          onReturn();
          return result;
      }
    }
    onReturn();
    return null;
  }

  @override
  String toString() {
    String result = '$keyword ($identifier in $collection) {';
    for (Statement statement in body) {
      result += '\n  $statement';
    }
    result += '\n}';
    return result;
  }
}
