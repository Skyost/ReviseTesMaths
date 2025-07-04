import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/memorization_level/database.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';

/// The current grade memorization level provider.
final currentGradeMemorizationLevelProvider = AsyncNotifierProvider.autoDispose<CurrentGradeMemorizationLevelNotifier, Map<String, MemorizationLevel>>(CurrentGradeMemorizationLevelNotifier.new);

/// The current grade memorization level notifier.
class CurrentGradeMemorizationLevelNotifier extends AsyncNotifier<Map<String, MemorizationLevel>> {
  @override
  FutureOr<Map<String, MemorizationLevel>> build() async {
    Grade? grade = await ref.watch(currentGradeProvider.future);
    if (grade == null) {
      return {};
    }
    MemorizationLevelDatabase database = ref.watch(memorizationLevelDatabaseProvider);
    List<MemorizationLevel> memorizationLevels = await database.listMemorizationLevels(grade.id);
    return {
      for (MemorizationLevel memorizationLevel in memorizationLevels) memorizationLevel.chapterId: memorizationLevel,
    };
  }

  /// Updates the memorization level of a chapter.
  Future<void> onQuestionsFinished(Chapter chapter, int questionCount, int goodAnswersCount) async {
    double goodAnswersRatio = goodAnswersCount / questionCount;
    MemorizationLevel memorizationLevel =
        state.value?[chapter.id] ??
        MemorizationLevel(
          gradeId: chapter.gradeId,
          chapterId: chapter.id,
          newRevisionDueDate: DateTime.now(),
        );
    int daysBeforeNextRevision;
    if (goodAnswersRatio <= 0.25) {
      daysBeforeNextRevision = 1;
    } else if (goodAnswersRatio <= 0.5) {
      daysBeforeNextRevision = 7;
    } else if (goodAnswersRatio <= 0.75) {
      daysBeforeNextRevision = 15;
    } else {
      daysBeforeNextRevision = 31;
    }
    DateTime newRevisionDueDate = DateTime.now().add(Duration(days: daysBeforeNextRevision));
    await ref.read(memorizationLevelDatabaseProvider.notifier).updateStoredMemorizationLevel(memorizationLevel.copyWith(newRevisionDueDate: newRevisionDueDate));
    ref.invalidateSelf();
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

  /// Returns a copy of this instance.
  MemorizationLevel copyWith({
    String? gradeId,
    String? chapterId,
    DateTime? newRevisionDueDate,
  }) => MemorizationLevel(
    gradeId: gradeId ?? this.gradeId,
    chapterId: chapterId ?? this.chapterId,
    newRevisionDueDate: newRevisionDueDate ?? this.newRevisionDueDate,
  );
}
