import 'package:revise_tes_maths/math/expressions/evaluation/function/function.dart';

/// Represents the min function.
class MinFunction extends EvaluableFunction {
  /// Creates a min function instance.
  const MinFunction()
      : super(
          identifier: 'min',
        );

  @override
  num evaluate(List<Object?> arguments) {
    num? value;
    for (Object? argument in arguments) {
      if (argument is! num) {
        throw ArgumentError('Invalid argument passed to $identifier : $argument.');
      }

      if (value == null || argument.compareTo(value) < 0) {
        value = argument;
      }
    }

    return value ?? 0;
  }
}
