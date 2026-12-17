import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/practice.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/utils/utils.dart';

/// The mental calculation exercises are published like a grade, with one chapter per operation
/// named after [Operation.name], and a `chains` chapter for two-step calculations.
/// They are downloaded with every grade.
const String kMentalCalculationGradeId = 'calcul-mental';

/// The chapter of the two-step calculations.
const String _kChainsChapterId = 'chains';

/// The mental calculation exercises.
final mentalCalculationExercisesProvider = FutureProvider.autoDispose<List<ChapterQuestion>>(
  (ref) async => [
    for (String chapterId in [for (Operation operation in Operation.values) operation.name, _kChainsChapterId]) ...await ref.watch(questionDaoProvider).listQuestions(chapterId: chapterId),
  ],
);

/// Draws a series of mental calculations from the [exercises], with the values chosen in the [settings].
/// Every fifth calculation has two steps when chains are allowed, and every other one uses tenths
/// when decimals are allowed.
List<ChapterQuestionContext> generateMentalCalculationQuestions(
  List<ChapterQuestion> exercises,
  MentalCalculationQuestionListSettings settings, {
  Random? random,
}) {
  random ??= Random();
  Random rng = random;
  List<NumberSize> sizes = settings.numberSizes.toList();
  List<Operation> operations = settings.operations.toList();
  if (sizes.isEmpty) {
    throw ArgumentError.value(sizes, 'numberSizes', 'Select at least one size.');
  }
  Map<String, List<ChapterQuestion>> chapters = {};
  for (ChapterQuestion exercise in exercises) {
    chapters.putIfAbsent(exercise.chapterId, () => []).add(exercise);
  }
  List<ChapterQuestion> chains = chapters[_kChainsChapterId] ?? [];
  return generatePracticeSeries(
    random: rng,
    count: settings.count,
    skills: operations,
    generate: (operation, index) {
      Map<String, Object?> values = {
        'size': rng.randomElement(sizes).index + 1,
        'negatives': settings.allowNegatives,
      };
      if (settings.allowChains && index % 5 == 4 && chains.isNotEmpty) {
        return ChapterQuestionContext(
          rng.randomElement(chains),
          random: rng,
          parameters: {
            ...values,
            'inner': operation.index,
            'outer': rng.randomElement(operations).index,
          },
        );
      }
      return ChapterQuestionContext(
        rng.randomElement(chapters[operation.name]!),
        random: rng,
        parameters: {
          ...values,
          'decimals': settings.allowDecimals && index.isEven,
        },
      );
    },
    text: (context) => context.parsedText,
  );
}
