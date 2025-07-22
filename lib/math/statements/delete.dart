import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/expressions/expression.dart';
import 'package:revise_tes_maths/math/expressions/variables/collection_access.dart';
import 'package:revise_tes_maths/math/expressions/variables/identifier.dart';
import 'package:revise_tes_maths/math/statements/statement.dart';

/// A statement that unassigns a variable.
class DeleteStatement extends Statement {
  /// The delete keyword.
  static const String keyword = 'delete';

  /// The target expression.
  final Expression expression;

  /// Creates a new delete statement instance.
  const DeleteStatement({
    required this.expression,
  });

  @override
  RunResult? run(EvaluationContext evaluationContext) {
    if (expression is IdentifierExpression) {
      evaluationContext.removeVariable((expression as IdentifierExpression).identifier);
    }
    else if (expression is CollectionAccessExpression) {
      Object? collection = evaluationContext.getVariable((expression as CollectionAccessExpression).identifier)?.value;
      Object? key = (expression as CollectionAccessExpression).key.evaluate(evaluationContext);
      if (collection is List) {
        if (key is int) {
          collection.removeAt(key);
        } else {
          collection.remove(key);
        }
      }
      else if (collection is Map) {
        collection.remove(key);
      }
    }
    return null;
  }

  @override
  String toString() => '$keyword $expression;';
}
