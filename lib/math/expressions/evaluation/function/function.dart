

/// Represents an abstract function.
abstract class EvaluableFunction {
  /// The function identifier.
  final String identifier;

  /// Creates a new function.
  const EvaluableFunction({
    required this.identifier,
  });

  /// Evaluates the current function.
  Object? evaluate(List<Object?> arguments);
}
