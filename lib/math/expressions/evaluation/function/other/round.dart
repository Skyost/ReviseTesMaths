import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the round function.
class RoundFunction extends EvaluableFunction {
  /// Creates a round function instance.
  const RoundFunction()
      : super(
          identifier: 'round',
        );

  @override
  num evaluate(List<Object?> arguments) {
    if (arguments.length != 1 || arguments.first is! num) {
      throw ArgumentError('This function takes one argument of type number.');
    }

    return (arguments.first as num).round();
  }
}
