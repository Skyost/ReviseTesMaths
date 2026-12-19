import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/daily_revision.dart';
import 'package:revise_tes_maths/model/score_tier.dart';
import 'package:revise_tes_maths_questions/question.dart';

Chapter chapter(String id) => Chapter(gradeId: 'seconde', id: id, name: id, iconCodePoint: 0);

List<ChapterQuestion> pool(String id, int count) => [
  for (int i = 0; i < count; i++) InputQuestion(chapterId: id, text: '$id $i', answer: '$i'),
];

void main() {
  test('Only due chapters of the current grade are proposed', () async {
    final container = ProviderContainer.test(
      overrides: [
        chapterListProvider.overrideWith((_) => Stream.value([chapter('a'), chapter('b'), chapter('c'), chapter('d')])),
        currentGradeMemorizationLevelProvider.overrideWithBuild(
          (_, _) => Stream.value({
            for (final String id in ['a', 'b', 'c', 'e']) id: MemorizationLevel(gradeId: id == 'c' ? 'autre' : 'seconde', chapterId: id, newRevisionDueDate: DateTime(id == 'b' ? 2100 : 2000)),
          }),
        ),
      ],
    );
    container.listen(dueChaptersProvider, (_, _) {});
    await container.read(chapterListProvider.future);
    await container.read(currentGradeMemorizationLevelProvider.future);
    expect(container.read(dueChaptersProvider), [chapter('a')]);
  });

  test('A daily series covers all due chapters without repetitions', () {
    final List<ChapterQuestionContext<Object?>> questions = prepareDailyRevision(
      [chapter('a'), chapter('b'), chapter('c')],
      [...pool('a', 1), ...pool('b', 14), ...pool('c', 15), ...pool('d', 10)],
      random: Random(45),
    );
    expect(questions.map((q) => q.parsedText).toSet(), hasLength(10));
    final Iterable<String> ids = questions.map((q) => q.question.chapterId);
    expect(ids.where((id) => id == 'a'), hasLength(1));
    expect(ids.where((id) => id == 'b').length, inInclusiveRange(4, 5));
    expect(ids.where((id) => id == 'c').length, inInclusiveRange(4, 5));
    expect(ids, isNot(contains('d')));
  });

  test('Each revised chapter receives its own deadline in the same update', () async {
    final database = AppDatabase(executor: NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer.test(overrides: [appDatabaseProvider.overrideWithValue(database)]);
    final CurrentGradeMemorizationLevelNotifier notifier = container.read(currentGradeMemorizationLevelProvider.notifier);
    await notifier.onQuestionsFinished({chapter('a'): ScoreTier.low, chapter('b'): ScoreTier.excellent});
    final List<MemorizationLevel> levels = await database.memorizationLevelDao.listMemorizationLevels('seconde');
    final Map<String, DateTime> dates = {for (final level in levels) level.chapterId: level.newRevisionDueDate};
    expect(dates.keys, unorderedEquals(['a', 'b']));
    expect(dates['b']!.difference(dates['a']!), const Duration(days: 30));
  });

  test('Small pools terminate, and more than ten chapters each have a turn', () {
    expect(prepareDailyRevision([chapter('a')], pool('a', 2)), hasLength(2));
    final List<Chapter> chapters = [for (int i = 0; i < 13; i++) chapter('$i')];
    final List<ChapterQuestionContext<Object?>> series = prepareDailyRevision(chapters, [for (final item in chapters) ...pool(item.id, 4)]);
    expect(series.map((q) => q.question.chapterId).toSet(), hasLength(13));
  });
}
