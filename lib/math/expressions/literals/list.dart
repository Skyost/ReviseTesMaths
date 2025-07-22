import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/expressions/literals/literal.dart';

/// An expression that represents a list.
class ListLiteral extends Literal<List> {
  /// Creates a new list literal instance.
  const ListLiteral({
    required super.value,
  });

  @override
  List evaluate(EvaluationContext evaluationContext) => [
    for (final value in value) value.evaluate(evaluationContext),
  ];
}
