import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the ceiling function.
class CeilFunction extends EvaluableFunction {
  /// Creates a ceiling function instance.
  const CeilFunction()
      : super(
          identifier: 'ceil',
        );

  @override
  num evaluate(List<Object?> arguments) {
    if (arguments.length != 1 || arguments.first is! num) {
      throw ArgumentError('This function takes one argument of type number.');
    }

    return (arguments.first as num).ceil();
  }
}
