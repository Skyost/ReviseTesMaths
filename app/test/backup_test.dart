import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revise_tes_maths/model/backup.dart';
import 'package:revise_tes_maths/model/custom_questions/custom_questions.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/model/preferences.dart';
import 'package:revise_tes_maths_questions/question.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  late AppDatabase database;
  late SharedPreferencesWithCache preferences;
  late int id;
  setUp(() async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    preferences = await SharedPreferencesWithCache.create(cacheOptions: const SharedPreferencesWithCacheOptions());
    database = AppDatabase(executor: NativeDatabase.memory());
    id = await database.customQuestionDao.createDeck('Révisions');
    for (final ChapterQuestion question in [
      const InputQuestion(chapterId: '', text: r'\frac{{x+1}}{2}', answer: '2', explanation: 'Un demi de quatre'),
      const ChoiceQuestion(chapterId: '', text: 'Pairs ?', choices: ['0', '1', '2'], answers: {1, 3}),
      const AssociationQuestion(chapterId: '', text: 'Associer', associations: {'1': 'Un', '2': 'Deux'}),
      const YesNoQuestion(chapterId: '', text: 'Vrai ?', answer: 'false'),
    ]) {
      await database.customQuestionDao.addQuestion(id, question);
    }
    await database.memorizationLevelDao.updateMemorizationLevels([MemorizationLevel(gradeId: 'seconde', chapterId: 'calcul', newRevisionDueDate: DateTime(2026, 12, 8))]);
    await preferences.setJson('scores.claps', {'value': 42});
    await preferences.setString('theme', 'dark');
    await preferences.setString('interfaceStyle', 'modern');
  });
  tearDown(() => database.close());

  test('Full backup restores personal data and preserves local settings and sync date', () async {
    final AppBackup backup = await AppBackup.create(database, preferences);
    await database.customQuestionDao.deleteDeck(id);
    await database.delete(database.memorizationLevelTable).go();
    await preferences.clear();
    await preferences.setBool('enableRevisionReminders', true);
    await preferences.setJson('stats', {'lastSynchronizationDate': 345});
    await AppBackup.decode(backup.encode()).restore(database, preferences);
    final CustomDeck deck = (await database.customQuestionDao.watchDecks().first).single;
    expect(deck.questionCount, 4);
    final List<CustomQuestion> questions = await database.customQuestionDao.listQuestions(deck.id);
    expect(questions.first.question.text, r'\frac{{x+1}}{2}');
    expect(questions.map((q) => q.question.chapterId).toSet(), {deck.chapterId});
    expect((await database.memorizationLevelDao.listMemorizationLevels('seconde')).single.newRevisionDueDate, DateTime(2026, 12, 8));
    expect(preferences.getJson('scores.claps')?['value'], 42);
    expect(preferences.getString('theme'), 'dark');
    expect(preferences.getString('interfaceStyle'), 'modern');
    expect(preferences.getBool('enableRevisionReminders'), isTrue);
    expect(preferences.getJson('stats')?['lastSynchronizationDate'], 345);
    expect((await AppBackup.create(database, preferences)).encode(), backup.encode());
  });

  test('A backup written before the style selector preserves the local preference', () async {
    final data = jsonDecode(utf8.decode((await AppBackup.create(database, preferences)).encode())) as Map<String, dynamic>;
    data['preferences'].remove('interfaceStyle');
    await AppBackup.decode(utf8.encode(jsonEncode(data))).restore(database, preferences);
    expect(preferences.getString('interfaceStyle'), 'modern');
  });

  test('Sharing a deck does not disclose or overwrite progress or existing decks', () async {
    final Uint8List bytes = (await AppBackup.create(database, preferences, deckId: id)).encode();
    expect(jsonDecode(utf8.decode(bytes)).keys, unorderedEquals(['format', 'version', 'type', 'decks']));
    await preferences.setString('theme', 'light');
    await AppBackup.decode(bytes).restore(database, preferences);
    expect(await database.customQuestionDao.watchDecks().first, hasLength(2));
    expect(preferences.getString('theme'), 'light');
  });

  test('Unsupported or malformed data is rejected before restoration', () async {
    final Uint8List bytes = (await AppBackup.create(database, preferences)).encode();
    for (final change in <void Function(dynamic)>[
      (data) => data['version'] = 999,
      (data) => data['decks'][0]['questions'][0]['variables'] = {'x': '1'},
      (data) => data['decks'][0]['questions'][1]['answers'] = [0],
      (data) => data['decks'][0]['questions'][1]['choices'] = ['0', '1', '1'],
      (data) => data['decks'][0]['questions'][1]['choices'] = List.generate(9, (i) => '$i'),
      (data) => data['preferences']['theme'] = 'green',
      (data) => data['preferences']['interfaceStyle'] = 'unrecognized',
      (data) => data['preferences']['scores.flames'] = null,
      (data) => data['preferences']['scores.claps'] = {'value': -1},
      (data) => data['preferences']['revisionReminderHour'] = 3,
      (data) => data['preferences'].remove('enableScores'),
      (data) => data['revisions'].add(data['revisions'].first),
    ]) {
      final data = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      change(data);
      expect(() => AppBackup.decode(utf8.encode(jsonEncode(data))), throwsFormatException);
    }
  });

  test('An interrupted restoration keeps the previous decks and progress', () async {
    final AppBackup backup = await AppBackup.create(database, preferences);
    await database.customQuestionDao.createDeck('À conserver');
    await preferences.setString('theme', 'light');
    await database.customStatement("CREATE TRIGGER stop_restore BEFORE INSERT ON custom_question_table BEGIN SELECT RAISE(ABORT, 'stop'); END");
    await expectLater(backup.restore(database, preferences), throwsA(anything));
    expect(await database.customQuestionDao.watchDecks().first, hasLength(2));
    expect(preferences.getString('theme'), 'light');
  });
}
