import 'package:material_ui/material_ui.dart';

/// How well a series went. Shared by the end of a series and the revision planning.
enum ScoreTier {
  /// Less than a quarter of the answers are correct.
  low(message: 'Il reste un peu de travail... 😬', color: Colors.red, daysBeforeNextRevision: 1),

  /// Less than half of the answers are correct.
  fair(message: 'Un peu juste, mais on touche au but ! 😉', color: Colors.orange, daysBeforeNextRevision: 7),

  /// Less than three quarters of the answers are correct.
  good(message: 'Pas mal ! 🙂', color: Colors.green, daysBeforeNextRevision: 15),

  /// At least three quarters of the answers are correct.
  excellent(message: 'Excellent ! 😎', color: Colors.teal, daysBeforeNextRevision: 31);

  /// The message displayed at the end of the series.
  final String message;

  /// The color of the result.
  final MaterialColor color;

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
