import 'package:revise_tes_maths/model/pedagogy/questions/settings.dart';

/// The school levels available for fluency practice.
enum FluencyLevel {
  /// Exercises for the sixth grade.
  sixieme(
    label: 'Sixième',
    topics: 'Fractions, durées, périmètres et conversions',
  ),

  /// Exercises for the seventh grade.
  cinquieme(
    label: 'Cinquième',
    topics: 'Proportionnalité, angles et nombres relatifs',
  ),

  /// Exercises for the eighth grade.
  quatrieme(
    label: 'Quatrième',
    topics: 'Équations, puissances, Pythagore et vitesses',
  ),

  /// Exercises for the ninth grade.
  troisieme(
    label: 'Troisième',
    topics: 'Fonctions, probabilités et arithmétique',
  ),

  /// Exercises for the tenth grade.
  seconde(
    label: 'Seconde',
    topics: 'Vecteurs, fonctions et taux de variation',
  ),

  /// Exercises for the eleventh grade.
  premiere(
    label: 'Première',
    topics: 'Suites, dérivation et second degré',
  ),

  /// Exercises for the twelfth grade.
  terminale(
    label: 'Terminale',
    topics: 'Limites, logarithmes, intégrales et probabilités',
  );

  /// The name of the level.
  final String label;

  /// Examples of topics covered at this level.
  final String topics;

  /// Creates a new level.
  const FluencyLevel({
    required this.label,
    required this.topics,
  });

  /// Returns the default level for the selected grade.
  static FluencyLevel forGrade(String? id) {
    String? grade = id?.toLowerCase().split('-').first;
    return values.firstWhere((level) => level.name == grade, orElse: () => sixieme);
  }
}

/// The fluency questions settings.
class FluencyQuestionListSettings extends QuestionListSettings {
  /// The selected level.
  final FluencyLevel level;

  /// Creates a new fluency questions settings instance.
  const FluencyQuestionListSettings({
    super.count,
    super.chronometer,
    this.level = FluencyLevel.sixieme,
  });

  @override
  FluencyQuestionListSettings copyWith({
    int? count,
    bool? chronometer,
    FluencyLevel? level,
  }) => FluencyQuestionListSettings(
    count: count ?? this.count,
    chronometer: chronometer ?? this.chronometer,
    level: level ?? this.level,
  );

  @override
  bool operator ==(Object other) => other is FluencyQuestionListSettings && super == other && level == other.level;

  @override
  int get hashCode => Object.hash(super.hashCode, level);
}
