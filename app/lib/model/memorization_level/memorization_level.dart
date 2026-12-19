import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/memorization_level/database.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/score_tier.dart';

/// The current grade memorization level provider.
final StreamNotifierProvider<CurrentGradeMemorizationLevelNotifier, Map<String, MemorizationLevel>> currentGradeMemorizationLevelProvider =
    StreamNotifierProvider.autoDispose<CurrentGradeMemorizationLevelNotifier, Map<String, MemorizationLevel>>(CurrentGradeMemorizationLevelNotifier.new);

/// The current grade memorization level notifier.
class CurrentGradeMemorizationLevelNotifier extends StreamNotifier<Map<String, MemorizationLevel>> {
  @override
  Stream<Map<String, MemorizationLevel>> build() {
    final Grade? grade = ref.watch(currentGradeProvider).value;
    if (grade == null) {
      return Stream.value({});
    }
    return ref
        .watch(memorizationLevelDaoProvider)
        .watchMemorizationLevels(grade.id)
        .map(
          (levels) => {
            for (final MemorizationLevel level in levels) level.chapterId: level,
          },
        );
  }

  /// Plans each chapter's next revision using only its own answers.
  Future<void> onQuestionsFinished(Map<Chapter, ScoreTier> results) {
    final DateTime now = DateTime.now();
    return ref.read(memorizationLevelDaoProvider).updateMemorizationLevels([
      for (final entry in results.entries)
        MemorizationLevel(
          gradeId: entry.key.gradeId,
          chapterId: entry.key.id,
          newRevisionDueDate: now.add(Duration(days: entry.value.daysBeforeNextRevision)),
        ),
    ]);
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
