import 'dart:math' as math;

import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the sine function.
class SinFunction extends EvaluableFunction {
  /// Creates a sine function instance.
  const SinFunction()
      : super(
          identifier: 'sin',
        );

  @override
  num evaluate(List<Object?> arguments) {
    if (arguments.length != 1 || arguments.first is! num) {
      throw ArgumentError('This function takes one argument of type number.');
    }

    return math.sin(arguments.first as num);
  }
}
