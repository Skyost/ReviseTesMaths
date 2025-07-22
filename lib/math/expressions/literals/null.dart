import 'package:revise_tes_maths/math/expressions/literals/literal.dart';

/// An expression that represents a null value.
class NullLiteral extends Literal<Null> {
  /// Creates a new null literal instance.
  const NullLiteral()
    : super(
        value: null,
      );
}
