import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the floor function.
class FloorFunction extends EvaluableFunction {
  /// Creates floor function instance.
  const FloorFunction()
      : super(
          identifier: 'floor',
        );

  @override
  num evaluate(List<Object?> arguments) {
    if (arguments.length != 1 || arguments.first is! num) {
      throw ArgumentError('This function takes one argument of type number.');
    }

    return (arguments.first as num).floor();
  }
}
