import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/pool.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/settings.dart';
import 'package:revise_tes_maths_questions/question.dart';

/// Refreshes the home page as soon as the next chip turns red.
final dueChaptersProvider = Provider.autoDispose<List<Chapter>>((ref) {
  List<Chapter> chapters = ref.watch(chapterListProvider).value ?? [];
  Map<String, MemorizationLevel> levels = ref.watch(currentGradeMemorizationLevelProvider).value ?? {};
  DateTime now = DateTime.now();
  DateTime? next;
  List<Chapter> due = [];
  for (Chapter chapter in chapters) {
    MemorizationLevel? level = levels.of(chapter);
    if (level == null || level.gradeId != chapter.gradeId) {
      continue;
    }
    DateTime date = level.newRevisionDueDate;
    if (!date.isAfter(now)) {
      due.add(chapter);
    } else if (next == null || date.isBefore(next)) {
      next = date;
    }
  }
  if (next != null) {
    Timer timer = Timer(next.difference(now), ref.invalidateSelf);
    ref.onDispose(timer.cancel);
  }
  return due;
});

/// Gives every due chapter a turn before drawing another question from it.
/// A small or partially compatible chapter can run out before the others.
List<ChapterQuestionContext> prepareDailyRevision(List<Chapter> chapters, List<ChapterQuestion> questions, {Random? random}) {
  Map<String, List<ChapterQuestion>> pools = {for (Chapter chapter in chapters) chapter.id: []};
  for (ChapterQuestion question in questions) {
    pools[question.chapterId]?.add(question);
  }
  List<String> available = pools.keys.where((id) => pools[id]!.isNotEmpty).toList()..shuffle(random);
  Map<String, int> counts = {};
  int remaining = max(QuestionListSettings.kDefaultCount, available.length);
  while (remaining > 0 && available.isNotEmpty) {
    for (String id in available) {
      counts[id] = (counts[id] ?? 0) + 1;
      if (--remaining == 0) {
        break;
      }
    }
    available.removeWhere((id) => counts[id] == pools[id]!.length);
  }
  return [
    for (final entry in counts.entries) ...pools[entry.key]!.prepare(count: entry.value, random: random),
  ]..shuffle(random);
}
