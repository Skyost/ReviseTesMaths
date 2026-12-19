/// A decimal or a fraction read exactly from an answer, without evaluating an expression.
/// In particular, copying an operation from the prompt must not solve it.
class ExactNumber {
  /// Matches an integer with optional groups of three digits.
  static final RegExp _integer = RegExp(r'^[+-]?(?:\d+|\d{1,3}(?:[   ]\d{3})+)$');

  /// Spaces used to group digits, including nonbreaking and narrow spaces.
  static final RegExp _separators = RegExp(r'[   ]');

  /// Matches a part of a fraction typed on the math keyboard, such as `(10)` or `-(3)`.
  static final RegExp _group = RegExp(r'^([+-]?)\((.*)\)$');

  /// The numerator.
  final BigInt numerator;

  /// The denominator, which is never zero.
  final BigInt denominator;

  /// Creates a new exact number instance.
  const ExactNumber._(this.numerator, this.denominator);

  /// Reads a decimal, using a point or a comma, or a fraction of two integers unless [decimalOnly].
  /// Accepts the usual French thousands separators.
  static ExactNumber? tryParse(String text, {bool decimalOnly = false}) {
    final String normalized = text.trim().replaceAll('−', '-').replaceAll('÷', '/').replaceAll(',', '.');
    if (normalized.isEmpty || normalized.length > 128) {
      return null;
    }
    if (normalized.contains('/')) {
      final List<String> fraction = normalized.split('/');
      if (decimalOnly || fraction.length != 2) {
        return null;
      }
      final BigInt? numerator = _parseInteger(_ungroup(fraction.first));
      final BigInt? denominator = _parseInteger(_ungroup(fraction.last));
      if (numerator == null || denominator == null || denominator == BigInt.zero) {
        return null;
      }
      return ExactNumber._(numerator, denominator);
    }
    final List<String> parts = normalized.split('.');
    if (parts.length > 2 || !_integer.hasMatch(parts.first)) {
      return null;
    }
    final String decimals = parts.length == 1 ? '' : parts.last;
    if (parts.length == 2 && !RegExp(r'^\d+$').hasMatch(decimals)) {
      return null;
    }
    // Keep the sign of -0,5 when combining the integer and decimal parts.
    final String digits = parts.first.replaceAll(_separators, '') + decimals;
    return ExactNumber._(BigInt.parse(digits), BigInt.from(10).pow(decimals.length));
  }

  /// Removes the parentheses around a part of a fraction.
  static String _ungroup(String text) => text.trim().replaceFirstMapped(_group, (match) => '${match[1]}${match[2]}');

  /// Reads a signed integer, accepting the usual French thousands separators.
  static BigInt? _parseInteger(String text) => _integer.hasMatch(text) ? BigInt.tryParse(text.replaceAll(_separators, '')) : null;

  /// Compares the cross products exactly, even for long decimal answers.
  @override
  bool operator ==(Object other) => other is ExactNumber && numerator * other.denominator == other.numerator * denominator;

  @override
  int get hashCode => (numerator / denominator).hashCode;
}
