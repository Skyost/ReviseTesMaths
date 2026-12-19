import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/practice.dart';
import 'package:revise_tes_maths/utils/utils.dart';
import 'package:revise_tes_maths_questions/question.dart';

/// The mental calculation exercises are published like a grade, with one chapter per operation
/// named after [Operation.name], and a `chains` chapter for two-step calculations.
/// They are downloaded with every grade.
const String kMentalCalculationGradeId = 'calcul-mental';

/// The chapter of the two-step calculations.
const String _kChainsChapterId = 'chains';

/// The mental calculation exercises.
final FutureProvider<List<ChapterQuestion>> mentalCalculationExercisesProvider = FutureProvider.autoDispose<List<ChapterQuestion>>(
  (ref) => ref.watch(questionDaoProvider).listQuestionsInChapters([
    for (final Operation operation in Operation.values) operation.name,
    _kChainsChapterId,
  ]),
);

/// Checks that every operation offered by the settings has a compatible exercise.
bool hasAllOperations(List<ChapterQuestion> exercises) {
  final Set<String> chapters = exercises.map((exercise) => exercise.chapterId).toSet();
  return Operation.values.every((operation) => chapters.contains(operation.name));
}

/// Draws a series of mental calculations from the [exercises], with the values chosen in the [settings].
/// Every fifth calculation has two steps when chains are allowed, and every other one uses tenths
/// when decimals are allowed.
List<ChapterQuestionContext<Object?>> generateMentalCalculationQuestions(
  List<ChapterQuestion> exercises,
  MentalCalculationQuestionListSettings settings, {
  Random? random,
}) {
  final Random rng = random ?? Random();
  final List<NumberSize> sizes = settings.numberSizes.toList();
  final List<Operation> operations = settings.operations.toList();
  if (sizes.isEmpty) {
    throw ArgumentError.value(sizes, 'numberSizes', 'Select at least one size.');
  }
  final Map<String, List<ChapterQuestion>> chapters = {};
  for (final ChapterQuestion exercise in exercises) {
    chapters.putIfAbsent(exercise.chapterId, () => []).add(exercise);
  }
  final List<ChapterQuestion> chains = chapters[_kChainsChapterId] ?? [];
  return generatePracticeSeries(
    random: rng,
    count: settings.count,
    skills: operations,
    generate: (operation, index) {
      final Map<String, Object?> values = {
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
      final List<ChapterQuestion>? choices = chapters[operation.name];
      if (choices == null) {
        throw FormatException('Opération indisponible (${operation.name}).');
      }
      return ChapterQuestionContext(
        rng.randomElement(choices),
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
