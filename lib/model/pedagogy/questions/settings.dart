/// The question list settings.
class QuestionListSettings {
  /// The default number of questions to generate.
  static const kDefaultCount = 10;

  /// The number of questions to generate.
  final int count;

  /// Whether to include a chronometer in the questions.
  final bool chronometer;

  /// Creates a new questions settings instance.
  const QuestionListSettings({
    int count = kDefaultCount,
    this.chronometer = false,
  }) : count = count < 1 ? 1 : count;

  @override
  bool operator ==(Object other) {
    if (other is! QuestionListSettings) {
      return super == other;
    }
    return identical(this, other) || (count == other.count && chronometer == other.chronometer);
  }

  @override
  int get hashCode => Object.hash(count, chronometer);

  /// Creates a new mental calculation questions settings instance with the given properties.
  QuestionListSettings copyWith({
    int? count,
    bool? chronometer,
  }) => QuestionListSettings(
    count: count ?? this.count,
    chronometer: chronometer ?? this.chronometer,
  );
}
