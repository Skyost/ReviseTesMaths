import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the absolute value function.
class AbsFunction extends EvaluableFunction {
  /// Creates an absolute value function instance.
  const AbsFunction()
      : super(
          identifier: 'abs',
        );

  @override
  num evaluate(List<Object?> arguments) {
    if (arguments.length != 1 || arguments.first is! num) {
      throw ArgumentError('This function takes one argument of type number.');
    }

    return (arguments.first as num).abs();
  }
}
