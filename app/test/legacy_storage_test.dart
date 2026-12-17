import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/model/legacy_storage.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/model/preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _grade = Grade(id: 'sixieme', name: 'Sixième', short: '6e', chapters: ['/sixieme/calcul']);
const _question = InputQuestion(chapterId: 'calcul', text: '1 + 1 ?', answer: '2');

void main() {
  late Directory directory;
  late LegacyStorage storage;

  File file(String name) => File('${directory.path}/$name');
  File legacy(String name) => file('databases/${name}_debug.sqlite');
  AppDatabase open() => AppDatabase(executor: NativeDatabase(file('app.sqlite')), legacyStorage: storage);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('legacy');
    storage = LegacyStorage(() async => directory);
    await legacy('questions').parent.create(recursive: true);
    await file('grade/grade.json').create(recursive: true);
    await file('grade/grade.json').writeAsString(jsonEncode(_grade));
  });
  tearDown(() => directory.delete(recursive: true));

  test('Existing decks, revision dates and the offline course survive the upgrade exactly once', () async {
    final old = AppDatabase(executor: NativeDatabase(legacy('custom_questions')));
    int id = await old.customQuestionDao.createDeck('Ancienne série');
    await old.customQuestionDao.addQuestion(id, _question);
    await old.customStatement("INSERT INTO memorization_level_table VALUES ('sixieme', 'calcul', 123)");
    await old.questionDao.replaceContent(
      chapters: const [Chapter(gradeId: 'sixieme', id: 'calcul', name: 'Calcul', iconCodePoint: 1)],
      questions: const [_question],
    );
    await old.close();
    for (String name in ['memorization', 'questions']) {
      await legacy('custom_questions').copy(legacy(name).path);
    }

    final current = AppDatabase(executor: NativeDatabase(file('app.sqlite')));
    await current.customQuestionDao.createDeck('Nouvelle série');
    await current.customStatement('PRAGMA user_version = 2');
    await current.close();

    for (int i = 0; i < 2; i++) {
      final app = open();
      try {
        expect(await app.questionDao.readGrade(), _grade);
        expect((await app.questionDao.listQuestions()).single.text, _question.text);
        final decks = await app.customQuestionDao.watchDecks().first;
        expect(decks.map((deck) => deck.name), ['Ancienne série', 'Nouvelle série']);
        expect((await app.customQuestionDao.listQuestions(decks.first.id)).single.question.text, _question.text);
        expect(decks.last.questionCount, 0);
        expect((await app.select(app.memorizationLevelTable).getSingle()).chapterId, 'calcul');
      } finally {
        await app.close();
      }
    }
  });

  test('The original chapter file and static questions remain available offline', () async {
    await file('grade/chapters.json').writeAsString(
      jsonEncode([
        {
          'gradeId': 'sixieme',
          'id': 'calcul',
          'name': 'Calcul',
          'icon': 1,
          'questions': ['1', '2'],
        },
      ]),
    );
    final old = AppDatabase(executor: NativeDatabase(legacy('questions')));
    await old.customStatement('DROP TABLE chapter_table');
    await old.customStatement('DROP TABLE question_table');
    await old.customStatement('CREATE TABLE question_table (chapter_id TEXT, type TEXT, category TEXT, question_text TEXT, verify_script TEXT, data TEXT)');
    for (String text in [_question.text, '{{randint(1, 2)}}']) {
      await old.customStatement("INSERT INTO question_table VALUES ('calcul', 'input', 'normal', ?, NULL, ?)", [text, '{"answer":"2"}']);
    }
    await old.close();
    final app = open();
    addTearDown(app.close);
    expect(await app.questionDao.readGrade(), _grade);
    expect((await app.questionDao.listQuestions()).single.text, _question.text);
    expect((await app.questionDao.watchChapters('sixieme').first).single.name, 'Calcul');
  });

  test('Legacy JSON files fill missing preferences and never replace newer scores', () async {
    await file('scores/claps.json').create(recursive: true);
    await file('scores/claps.json').writeAsString('{"value":12}');
    await file('scores/flames.json').writeAsString('{"value":5,"lastDate":123}');
    await file('stats.json').writeAsString('{"lastRevisionDate":123}');
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({'scores.claps': '{"value":42}'});
    final container = ProviderContainer.test(overrides: [legacyStorageProvider.overrideWithValue(storage)]);
    final preferences = await container.read(sharedPreferencesProvider.future);
    expect(preferences.getJson('scores.claps')?['value'], 42);
    expect(preferences.getJson('scores.flames')?['value'], 5);
    expect(preferences.getJson('stats')?['lastRevisionDate'], 123);
    await preferences.remove('stats');
    await storage.importPreferences(preferences);
    expect(preferences.getJson('stats'), isNull);
  });
}
