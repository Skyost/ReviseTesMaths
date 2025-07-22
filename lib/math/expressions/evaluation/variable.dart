/// Represents a variable.
class Variable {
  /// The variable identifier.
  final String identifier;

  /// The variable value.
  final Object? value;

  /// Creates a new variable instance.
  const Variable({
    required this.identifier,
    this.value,
  });
}
