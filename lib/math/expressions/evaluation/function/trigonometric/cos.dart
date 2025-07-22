import 'dart:math' as math;

import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the cosine function.
class CosFunction extends EvaluableFunction {
  /// Creates a cosine function instance.
  const CosFunction()
      : super(
          identifier: 'cos',
        );

  @override
  num evaluate(List<Object?> arguments) {
    if (arguments.length != 1 || arguments.first is! num) {
      throw ArgumentError('This function takes one argument of type number.');
    }

    return math.cos(arguments.first as num);
  }
}
