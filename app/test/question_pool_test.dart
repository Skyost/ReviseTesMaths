import 'dart:async';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/model/memorization_level/database.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/pool.dart';
import 'package:revise_tes_maths_questions/question.dart';
import 'package:revise_tes_maths_questions/template.dart';

void main() {
  test('Each series draws from the entire chapter and balances the available categories', () {
    final List<InputQuestion> questions = [
      for (int i = 0; i < 40; i++)
        InputQuestion(
          chapterId: 'mixed',
          category: i < 30 ? QuestionCategory.quick : QuestionCategory.normal,
          text: '$i',
          answer: '$i',
        ),
    ];
    for (final size in [1, 5, 10, 19, 20, 25, 40]) {
      final List<ChapterQuestionContext<Object?>> series = questions.prepare(count: size, random: Random(42));
      final int normal = series.where((q) => q.question.category == QuestionCategory.normal).length;
      expect(series.map((q) => q.parsedText).toSet(), hasLength(size));
      expect(normal, inInclusiveRange(min(10, size ~/ 2), min(10, (size + 1) ~/ 2)));
    }
    final List<ChapterQuestionContext<Object?>> quick = questions.take(30).toList().prepare(count: 5, random: Random(42));
    expect(quick.any((q) => int.parse(q.parsedText) >= 5), isTrue);
    expect(questions.skip(30).toList().prepare(count: 5), hasLength(5));
  });

  test('French decimals, equivalent fractions and thousands separators work without access to the solution', () {
    final question = ChapterQuestionContext<String>(const InputQuestion(chapterId: 'test', text: 'Calculer.', answer: '0,75'));
    for (final value in ['0,75', ' 0.750 ', '3/4', '6 ÷ 8', '+0,75', '3 000/4000', '−3/−4']) {
      expect(question.verify(value), isTrue, reason: value);
    }
    for (final value in ['', '0,075', '3/0', '1++', 'parsedAnswer', 'return parsedAnswer', '075', '0,25 + 0,5', '0.75000000000000001', '3/2/2', '1,5/2', '0,7 500', '0.7.5', '3 × 0,25']) {
      expect(question.verify(value), isFalse, reason: value);
    }
    final large = ChapterQuestionContext<String>(const InputQuestion(chapterId: 'test', text: 'Calculer.', answer: '2030000'));
    expect(large.verify('2 030 000'), isTrue);
    expect(large.verify('2 03 0000'), isFalse);
  });

  test('An exercise asking for decimal notation does not accept a copy of the fraction', () async {
    final app = AppDatabase(executor: NativeDatabase.memory());
    addTearDown(app.close);
    final QuestionDao database = app.questionDao;
    const question = InputQuestion(chapterId: 'test', text: r"Donner l'écriture décimale de $-\frac{1}{2}$.", answer: '-0,5', decimalOnly: true);
    await database.replaceContent(questions: [question]);
    final ChapterQuestion saved = (await database.listQuestions()).single;
    expect(saved.toJson(), question.toJson());
    final context = ChapterQuestionContext<String>(saved);
    expect(context.verify('−0.50'), isTrue);
    expect(context.verify('−1/2'), isFalse);
    expect(context.verify('-1 ÷ 2'), isFalse);
    expect(context.verify('0,5'), isFalse);
  });

  test('Templates reuse the same draws after shuffling and exclude previous values', () {
    for (int i = 0; i < 20; i++) {
      final question = ChapterQuestionContext(
        const ChoiceQuestion(
          chapterId: 'test',
          template: QuestionTemplate(variables: {'a': 'randint(1, 2)', 'b': 'randint(1, 2, [a])'}),
          text: '{{a}} {{b}}',
          choices: ['{{a}}', '{{b}}', '0'],
          answers: {2},
          explanation: 'Somme = {{a + b}}.',
        ),
      ) as ChoiceQuestionContext;
      final List<String> numbers = question.parsedText.split(' ');
      expect(numbers.toSet(), {'1', '2'});
      expect(question.explanation, 'Somme = 3.');
      expect(question.verify({question.parsedChoices.indexOf(numbers.last)}), isTrue);
      expect(question.verify({question.parsedChoices.indexOf(numbers.first)}), isFalse);
    }
  });

  test('Calculated values use French decimal notation and remain numbers for later calculations', () {
    final question = ChapterQuestionContext(
      const InputQuestion(
        chapterId: 'test',
        template: QuestionTemplate(variables: {'a': '11 / 2', 'b': 'a * 2'}),
        text: 'On obtient {{a}} puis {{b}}.',
        answer: '{{b / 2}}',
        explanation: 'La moitié de {{b}} est {{a}}.',
      ),
    ) as InputQuestionContext;
    expect(question.parsedText, 'On obtient 5,5 puis 11.');
    expect(question.parsedAnswer, '5,5');
    expect(question.explanation, 'La moitié de 11 est 5,5.');
    expect(question.verify('5,5'), isTrue);
    expect(question.verify('5.5'), isTrue);
    expect(question.verify('5'), isFalse);
  });

  test('Explanations and gap choices survive local storage', () async {
    final app = AppDatabase(executor: NativeDatabase.memory());
    addTearDown(app.close);
    final QuestionDao database = app.questionDao;
    const question = ChoiceQuestion(chapterId: 'test', text: 'Un …', fillBlank: true, choices: ['cercle', 'disque'], answers: {1}, explanation: 'Tous les points sont à la même distance du centre.');
    await database.replaceContent(questions: [question]);
    expect((await database.listQuestions()).single.toJson(), question.toJson());
  });

  test('The question pool reads stored questions and follows updates for the requested chapter and category', () async {
    final app = AppDatabase(executor: NativeDatabase.memory());
    addTearDown(app.close);
    final QuestionDao database = app.questionDao;
    final container = ProviderContainer.test(
      overrides: [appDatabaseProvider.overrideWithValue(app)],
    );
    const ({QuestionCategory category, String chapterId}) sums = (chapterId: 'sums', category: QuestionCategory.quick);
    final StreamProvider<List<ChapterQuestion>> pool = questionPoolProvider(sums);
    const first = InputQuestion(chapterId: 'sums', category: QuestionCategory.quick, text: '1 + 1', answer: '2');
    const second = ChoiceQuestion(chapterId: 'sums', category: QuestionCategory.quick, text: '3 + 2', choices: ['4', '5'], answers: {2});
    await database.replaceContent(
      questions: [
        const InputQuestion(chapterId: 'other', category: QuestionCategory.quick, text: '3 - 1', answer: '2'),
        const InputQuestion(chapterId: 'sums', text: '2 + 2', answer: '4'),
        first,
        second,
      ],
    );
    final updated = Completer<ChapterQuestion>();
    container.listen(pool, (_, next) {
      final ChapterQuestion? item = next.value?.singleOrNull;
      if (item is ChoiceQuestion && !updated.isCompleted) {
        updated.complete(item);
      }
    });
    expect([for (final question in await container.read(pool.future)) question.toJson()], [first.toJson(), second.toJson()]);
    final recounted = Completer<int>();
    final ProviderSubscription<Future<int>> count = container.listen(questionCountProvider(sums).future, (_, _) {});
    container.listen(questionCountProvider(sums), (_, next) {
      if (next.value == 1 && !recounted.isCompleted) {
        recounted.complete(1);
      }
    });
    expect(await database.watchQuestionCount().first, 4);
    expect(await database.watchQuestionCount(chapterId: 'sums').first, 3);
    expect(await database.listQuestionsInChapters(['sums', 'missing']), hasLength(3));
    expect(await database.listQuestionsInChapters(['sums', 'other']), hasLength(4));
    expect(await count.read(), 2);

    await database.replaceContent(questions: [second]);
    expect((await updated.future).toJson(), second.toJson());
    expect(await recounted.future, 1);
  });

  test('The memorization levels are replaced by grade and chapter', () async {
    final app = AppDatabase(executor: NativeDatabase.memory());
    addTearDown(app.close);
    final MemorizationLevelDao database = app.memorizationLevelDao;
    await database.updateMemorizationLevels([MemorizationLevel(gradeId: '6e', chapterId: 'sums', newRevisionDueDate: DateTime(2026))]);
    final next = DateTime(2027, 1, 2);
    await database.updateMemorizationLevels([MemorizationLevel(gradeId: '6e', chapterId: 'sums', newRevisionDueDate: next)]);
    expect((await database.listMemorizationLevels('6e')).single.newRevisionDueDate, next);
    expect(await database.listMemorizationLevels('5e'), isEmpty);
  });
}
