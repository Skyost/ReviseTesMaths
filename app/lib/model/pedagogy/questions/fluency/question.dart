import 'dart:math';

import 'package:revise_tes_maths/model/pedagogy/questions/fluency/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/practice.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/utils/utils.dart';

part 'high_school.dart';
part 'middle_school.dart';

/// Generates one question and its correction using the same operands.
typedef _FluencyExercise = FluencyQuestion Function();

/// Generates a balanced series of fluency questions for the selected level.
List<FluencyQuestion> generateFluencyQuestions(FluencyQuestionListSettings settings, {Random? random}) {
  random ??= Random();
  List<_FluencyExercise> exercises = switch (settings.level) {
    FluencyLevel.sixieme => random.sixieme,
    FluencyLevel.cinquieme => random.cinquieme,
    FluencyLevel.quatrieme => random.quatrieme,
    FluencyLevel.troisieme => random.troisieme,
    FluencyLevel.seconde => random.seconde,
    FluencyLevel.premiere => random.premiere,
    FluencyLevel.terminale => random.terminale,
  };
  return generatePracticeSeries(
    random: random,
    count: settings.count,
    skills: exercises,
    generate: (exercise, _) => exercise(),
  );
}

/// Represents a fluency question.
class FluencyQuestion extends Question {
  /// The expected numerical answer.
  final num answer;

  /// The worked solution shown when reviewing the series.
  final String explanation;

  /// Creates a new fluency question instance.
  const FluencyQuestion({
    required super.text,
    required this.answer,
    required this.explanation,
  });

  /// Prepares the question for display and verification.
  NumericQuestionContext toContext() => NumericQuestionContext(
    question: this,
    evaluatedAnswer: answer,
    explanation: explanation,
  );
}

/// Allows to generate the operands of an exercise.
extension _Operands on Random {
  /// Draws an integer between [min] and [max], inclusive.
  int _draw(int min, int max) => min + nextInt(max - min + 1);
}
