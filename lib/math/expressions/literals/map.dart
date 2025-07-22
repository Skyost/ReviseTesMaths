import 'package:revise_tes_maths/math/expressions/evaluation/context.dart';
import 'package:revise_tes_maths/math/expressions/literals/literal.dart';

/// An expression that represents a map.
class MapLiteral extends Literal<Map> {
  /// Creates a new map literal instance.
  const MapLiteral({
    required super.value,
  });

  @override
  Map evaluate(EvaluationContext evaluationContext) => {
    for (final key in value.keys) key.evaluate(evaluationContext): value[key].evaluate(evaluationContext),
  };
}
