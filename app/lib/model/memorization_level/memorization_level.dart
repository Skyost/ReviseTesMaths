import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/memorization_level/database.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/score_tier.dart';

/// The current grade memorization level provider.
final currentGradeMemorizationLevelProvider = StreamNotifierProvider.autoDispose<CurrentGradeMemorizationLevelNotifier, Map<String, MemorizationLevel>>(CurrentGradeMemorizationLevelNotifier.new);

/// The current grade memorization level notifier.
class CurrentGradeMemorizationLevelNotifier extends StreamNotifier<Map<String, MemorizationLevel>> {
  @override
  Stream<Map<String, MemorizationLevel>> build() {
    Grade? grade = ref.watch(currentGradeProvider).value;
    if (grade == null) {
      return Stream.value({});
    }
    return ref
        .watch(memorizationLevelDaoProvider)
        .watchMemorizationLevels(grade.id)
        .map(
          (levels) => {
            for (MemorizationLevel level in levels) level.chapterId: level,
          },
        );
  }

  /// Plans the next revision of [chapter] according to the result of a series.
  Future<void> onQuestionsFinished(Chapter chapter, int questionCount, int goodAnswersCount) async {
    ScoreTier tier = ScoreTier.of(goodAnswersCount, questionCount);
    await ref
        .read(memorizationLevelDaoProvider)
        .updateMemorizationLevel(
          MemorizationLevel(
            gradeId: chapter.gradeId,
            chapterId: chapter.id,
            newRevisionDueDate: DateTime.now().add(Duration(days: tier.daysBeforeNextRevision)),
          ),
        );
  }
}

/// Allows to get the memorization level of a chapter.
extension MemorizationLevelOfChapter on Map<String, MemorizationLevel> {
  /// Returns the memorization level of a chapter.
  MemorizationLevel? of(Chapter chapter) => this[chapter.id];
}

/// Allows to quantify the level of memorization of a chapter.
class MemorizationLevel {
  /// The grade id.
  final String gradeId;

  /// The chapter id.
  final String chapterId;

  /// Whether a new revision is due.
  final DateTime newRevisionDueDate;

  /// Creates a new memorization level instance.
  const MemorizationLevel({
    required this.gradeId,
    required this.chapterId,
    required this.newRevisionDueDate,
  });

  /// Returns whether a new revision is due.
  bool get isDue => DateTime.now().isAfter(newRevisionDueDate);
}
