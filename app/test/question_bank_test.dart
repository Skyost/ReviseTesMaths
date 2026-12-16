import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/category.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/widgets/questions/figure.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// Checks synchronization and the compiled question bank, when available.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('An incomplete download cannot replace a saved grade', () {
    final json = {
      'id': 'test',
      'name': 'Test',
      'short': 'T',
      'chapters': ['/test/maths'],
      'content': [
        {
          'id': 'maths',
          'name': 'Maths',
          'icon': 1,
          'questions': ['/test/maths/1.json'],
          'content': [],
        },
      ],
    };
    expect(() => GradeBundle.fromJson(json), throwsFormatException);
  });

  // Exercise the same JSON, Drift storage, shuffling and TeX parser as the app.
  const api = '../website/public/api/v1';
  final index = File('$api/index.json');
  if (!index.existsSync()) {
    test('Compiled question bank', () {}, skip: 'Run dart run bin/compile_questions.dart in questions/ first.');
    return;
  }
  for (final String path in jsonDecode(index.readAsStringSync())) {
    test('Compiled question bank $path', () async {
      final bundle = GradeBundle.fromJson(jsonDecode(File('$api$path/bundle.json').readAsStringSync()));
      final database = QuestionDatabase(executor: NativeDatabase.memory());
      addTearDown(database.close);
      await database.updateQuestions(bundle.questions);
      for (final chapter in bundle.chapters) {
        final questions = await database.listQuestions(chapterId: chapter.id);
        expect(questions, hasLength(chapter.questionCount), reason: chapter.id);
        // Each chapter should allow a full series in either category.
        for (final category in QuestionCategory.values) {
          int minimum = category == QuestionCategory.quick ? 30 : 10;
          expect(questions.where((q) => q.category == category).length, greaterThanOrEqualTo(minimum), reason: '$path/${chapter.id} — ${category.name}');
        }
        // A missing figure may leave a perfectly valid but unanswerable prompt.
        final figures = bundle.questions.where((q) => q.chapterId == chapter.id && q.figure != null);
        expect(questions.where((q) => q.figure != null), hasLength(figures.length), reason: chapter.id);
        for (final question in questions) {
          final id = '$path/${chapter.id} — ${question.text}';
          if (question.figure case final figure?) {
            expect(figure.description, isNotEmpty, reason: id);
            final picture = await vg.loadPicture(QuestionFigureLoader(figure.data), null);
            try {
              expect(picture.size.isEmpty, isFalse, reason: id);
            } finally {
              picture.picture.dispose();
            }
          }
          for (int i = 0; i < (question.text.contains('{{') ? 5 : 1); i++) {
            await _checkQuestion(question, id);
          }
        }
      }
    });
  }
}

/// Checks one draw, including shuffled answers and formulas in the explanation.
Future<void> _checkQuestion(ChapterQuestion question, String id) async {
  final context = ChapterQuestionContext(question);
  // Check the actual explanation after the draw and the local database round trip.
  final explanation = context.explanation;
  expect(explanation, isNotEmpty, reason: id);
  final texts = [context.parsedText, ?explanation];
  switch (context) {
    case InputQuestionContext():
      final expected = context.parsedAnswer!;
      expect(expected, isNotEmpty, reason: id);
      expect(await context.verify(expected), isTrue, reason: id);
      expect(await context.verify(''), isFalse, reason: id);
      if (context.question.decimalOnly) {
        expect(expected, matches(RegExp(r'^[+-]?\d+([.,]\d+)?$')), reason: id);
      }
      texts.add(expected);
    case YesNoQuestionContext():
      final expected = context.targetAnswer!;
      expect(await context.verify(expected), isTrue, reason: id);
      expect(await context.verify(!expected), isFalse, reason: id);
    case ChoiceQuestionContext():
      final choices = context.parsedChoices;
      expect(choices.toSet(), hasLength(choices.length), reason: id);
      final expected = context.targetChoices!;
      expect(await context.verify(expected), isTrue, reason: id);
      expect(await context.verify({...expected}..remove(expected.first)), isFalse, reason: id);
      if (!question.text.contains('{{')) {
        final original = context.question;
        expect({for (final i in expected) choices[i]}, {for (final i in original.answers!) original.choices[i - 1]}, reason: id);
      }
      texts.addAll(choices);
    case AssociationQuestionContext():
      final expected = context.targetAssociations;
      expect(await context.verify(expected), isTrue, reason: id);
      expect(await context.verify({}), isFalse, reason: id);
      for (final pair in expected.entries) {
        final prompt = context.parsedQuestions[pair.key];
        expect(context.parsedAnswers[pair.value], context.question.associations[prompt], reason: id);
      }
      texts.addAll([...context.parsedQuestions, ...context.parsedAnswers]);
  }
  for (final text in texts) {
    expect(text, isNot(matches(RegExp(r'{{|\bnull\b|\bNaN\b'))), reason: id);
    for (final match in RegExp(r'\$([^$]+)\$').allMatches(text)) {
      final tex = match.group(1)!;
      expect(Math.tex(tex).parseError, isNull, reason: '$id — $tex');
    }
  }
}
