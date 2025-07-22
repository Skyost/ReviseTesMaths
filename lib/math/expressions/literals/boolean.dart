import 'package:revise_tes_maths/math/expressions/literals/literal.dart';

/// An expression that represents a boolean.
class BooleanLiteral extends Literal<bool> {
  /// Creates a new boolean literal instance.
  const BooleanLiteral({
    required super.value,
  });

  /// Creates a new boolean literal instance from a string.
  const BooleanLiteral.parse(String value)
    : this(
        value: value == 'true',
      );
}
