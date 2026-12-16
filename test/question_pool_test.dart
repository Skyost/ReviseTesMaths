import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revise_tes_maths/model/memorization_level/database.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/category.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/pool.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';

void main() {
  test('The question pool reads stored questions and follows updates for the requested chapter and category', () async {
    final database = QuestionDatabase(executor: NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer.test(
      overrides: [questionDatabaseProvider.overrideWithValue(database)],
    );
    const sums = (chapterId: 'sums', category: QuestionCategory.quick);
    final pool = questionPoolProvider((chapterId: sums.chapterId, category: sums.category, count: 1));
    const first = InputQuestion(chapterId: 'sums', category: QuestionCategory.quick, text: '1 + 1', answer: '2');
    const second = ChoiceQuestion(chapterId: 'sums', category: QuestionCategory.quick, text: '3 + 2', choices: ['4', '5'], answers: {2});
    await database.updateQuestions([
      const InputQuestion(chapterId: 'other', category: QuestionCategory.quick, text: '3 - 1', answer: '2'),
      const InputQuestion(chapterId: 'sums', text: '2 + 2', answer: '4'),
      first,
      second,
    ]);
    final updated = Completer<ChapterQuestion>();
    container.listen(pool, (_, next) {
      final item = next.value?.singleOrNull;
      if (item is ChoiceQuestion && !updated.isCompleted) {
        updated.complete(item);
      }
    });
    expect((await container.read(pool.future)).single.toJson(), first.toJson());
    final count = container.listen(questionCountProvider(sums).future, (_, _) {});
    expect(await count.read(), 2);

    await database.updateQuestions([second]);
    expect((await updated.future).toJson(), second.toJson());
  });

  test('The memorization database reads version 1 records and replaces them by grade and chapter', () async {
    final database = MemorizationLevelDatabase(
      executor: NativeDatabase.memory(
        setup: (db) {
          db.execute('CREATE TABLE memorization_level_table (grade_id TEXT NOT NULL, chapter_id TEXT NOT NULL, new_revision_due_date INTEGER NOT NULL, PRIMARY KEY (grade_id, chapter_id))');
          db.execute('INSERT INTO memorization_level_table VALUES (?, ?, ?)', ['6e', 'sums', 1700000000]);
          db.execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(database.close);
    final previous = (await database.listMemorizationLevels('6e')).single;
    expect(previous.newRevisionDueDate.millisecondsSinceEpoch, 1700000000000);
    final next = DateTime(2027, 1, 2);
    await database.updateMemorizationLevel(MemorizationLevel(gradeId: '6e', chapterId: 'sums', newRevisionDueDate: next));
    expect((await database.listMemorizationLevels('6e')).single.newRevisionDueDate, next);
  });
}
