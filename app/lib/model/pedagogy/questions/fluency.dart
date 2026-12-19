import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/practice.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/settings.dart';
import 'package:revise_tes_maths_questions/question.dart';

/// The fluency exercises are published like a grade, whose chapters are the levels.
/// They are downloaded with every grade, so that any level stays available offline.
const String kFluencyGradeId = 'automatismes';

/// The fluency levels, from the sixth grade to the twelfth grade.
final StreamProvider<List<Chapter>> fluencyLevelListProvider = StreamProvider.autoDispose<List<Chapter>>((ref) => ref.watch(questionDaoProvider).watchChapters(kFluencyGradeId));

/// Returns the level matching a grade, such as `premiere` for `premiere-stmg`.
Chapter? defaultFluencyLevel(List<Chapter> levels, String? gradeId) {
  final String? level = gradeId?.split('-').first;
  return levels.where((chapter) => chapter.id == level).firstOrNull ?? levels.firstOrNull;
}

/// Draws a series of fluency questions. Each exercise is drawn once per round,
/// with new values each time.
List<ChapterQuestionContext<Object?>> generateFluencyQuestions(List<ChapterQuestion> exercises, {required int count, Random? random}) {
  final Random rng = random ?? Random();
  return generatePracticeSeries(
    random: rng,
    count: count,
    skills: exercises,
    generate: (exercise, _) => ChapterQuestionContext(exercise, random: rng),
    text: (context) => context.parsedText,
  );
}

/// The fluency questions settings.
class FluencyQuestionListSettings extends QuestionListSettings {
  /// The id of the selected level.
  final String? level;

  /// Creates a new fluency questions settings instance.
  const FluencyQuestionListSettings({
    super.count,
    super.chronometer,
    this.level,
  });

  @override
  FluencyQuestionListSettings copyWith({
    int? count,
    bool? chronometer,
    String? level,
  }) => FluencyQuestionListSettings(
    count: count ?? this.count,
    chronometer: chronometer ?? this.chronometer,
    level: level ?? this.level,
  );

  @override
  bool get isTraining => true;

  @override
  double get sheetHeight => 590;

  @override
  List<Object?> get props => [...super.props, level];
}
