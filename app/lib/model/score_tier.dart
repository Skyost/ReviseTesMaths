import 'package:flutter/painting.dart';

/// How well a series went. Messages use no-break spaces so that the punctuation and the emoji never wrap alone.
/// Shared by the end of a series and the revision planning.
enum ScoreTier {
  /// Less than a quarter of the answers are correct.
  low(message: 'Il reste un peu de travail…\u00A0😬', color: Color(0xFFFF8977), daysBeforeNextRevision: 1),

  /// Less than half of the answers are correct.
  fair(message: 'Un peu juste, mais on touche au but\u202F!\u00A0😉', color: Color(0xFFFFDA47), daysBeforeNextRevision: 7),

  /// Less than three quarters of the answers are correct.
  good(message: 'Pas mal\u202F!\u00A0🙂', color: Color(0xFFB6E37A), daysBeforeNextRevision: 15),

  /// At least three quarters of the answers are correct.
  excellent(message: 'Excellent\u202F!\u00A0😎', color: Color(0xFF62DCD0), daysBeforeNextRevision: 31);

  /// The message displayed at the end of the series.
  final String message;

  /// The color of the halftone dots behind the result, taken from the website.
  final Color color;

  /// When the chapter should be revised again.
  final int daysBeforeNextRevision;

  /// Creates a new score tier instance.
  const ScoreTier({
    required this.message,
    required this.color,
    required this.daysBeforeNextRevision,
  });

  /// Returns the tier of [goodAnswersCount] correct answers out of [questionCount].
  static ScoreTier of(int goodAnswersCount, int questionCount) {
    double ratio = questionCount == 0 ? 0 : goodAnswersCount / questionCount;
    if (ratio < 0.25) {
      return low;
    }
    if (ratio < 0.5) {
      return fair;
    }
    return ratio < 0.75 ? good : excellent;
  }
}
