import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/practice.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/settings.dart';

/// The fluency exercises are published like a grade, whose chapters are the levels.
/// They are downloaded with every grade, so that any level stays available offline.
const String kFluencyGradeId = 'automatismes';

/// The fluency levels, from the sixth grade to the twelfth grade.
final fluencyLevelListProvider = StreamProvider.autoDispose<List<Chapter>>((ref) => ref.watch(questionDatabaseProvider).watchChapters(kFluencyGradeId));

/// Returns the level matching a grade, such as `premiere` for `premiere-stmg`.
Chapter? defaultFluencyLevel(List<Chapter> levels, String? gradeId) {
  String? level = gradeId?.split('-').first;
  return levels.where((chapter) => chapter.id == level).firstOrNull ?? levels.firstOrNull;
}

/// Draws a series of fluency questions. Each exercise is drawn once per round,
/// with new values each time.
List<ChapterQuestionContext> generateFluencyQuestions(List<ChapterQuestion> exercises, {required int count, Random? random}) {
  random ??= Random();
  return generatePracticeSeries(
    random: random,
    count: count,
    skills: exercises,
    generate: (exercise, _) => ChapterQuestionContext(exercise, random: random),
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
  bool operator ==(Object other) => other is FluencyQuestionListSettings && super == other && level == other.level;

  @override
  int get hashCode => Object.hash(super.hashCode, level);
}
