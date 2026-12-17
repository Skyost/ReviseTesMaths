import 'dart:async';
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/question.dart';
import 'package:revise_tes_maths/model/preferences.dart';
import 'package:revise_tes_maths/model/settings/auto_refresh_current_grade.dart';
import 'package:revise_tes_maths/model/settings/enable_memorization_chips.dart';
import 'package:revise_tes_maths/model/settings/enable_scores.dart';
import 'package:revise_tes_maths/model/settings/theme.dart';
import 'package:revise_tes_maths/model/stats.dart';
import 'package:revise_tes_maths/pages/grades.dart';
import 'package:revise_tes_maths/pages/settings.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Simulates an older local selection, made before any chapters were published.
const _grade = Grade(id: 'sixieme', name: 'Sixième', short: '6ème', chapters: []);

/// Builds a minimal API response with a single chapter and a single question.
http.Response _bundle(Grade grade, String chapter, {String chapterId = 'calcul'}) => http.Response.bytes(
  utf8.encode(
    jsonEncode({
      ...grade.toJson(),
      'chapters': ['/${grade.id}/$chapterId'],
      'content': [
        {
          'id': chapterId,
          'name': chapter,
          'icon': 1,
          'questions': ['/${grade.id}/$chapterId/1.json'],
          'content': [
            {'type': 'input', 'category': 'quick', 'text': 'Calculer 7 + 4.', 'answer': '11', 'explanation': 'On obtient 11.'},
          ],
        },
      ],
    }),
  ),
  200,
);

/// The fluency exercises, downloaded with every grade.
http.Response _fluency() => _bundle(
  const Grade(id: kFluencyGradeId, name: 'Automatismes', short: 'Auto', chapters: []),
  'Sixième',
  chapterId: 'sixieme',
);

/// The mental calculation exercises, downloaded with every grade.
http.Response _mentalCalculation({int divisionVersion = 4}) {
  const chapters = {'plus': 'Additions', 'minus': 'Soustractions', 'multiply': 'Multiplications', 'divide': 'Divisions'};
  return http.Response.bytes(
    utf8.encode(
      jsonEncode({
        'id': kMentalCalculationGradeId,
        'name': 'Calcul mental',
        'short': 'Calcul',
        'chapters': [for (String id in chapters.keys) '/$kMentalCalculationGradeId/$id'],
        'content': [
          for (final entry in chapters.entries)
            {
              'id': entry.key,
              'name': entry.value,
              'icon': 1,
              'questions': ['/$kMentalCalculationGradeId/${entry.key}/1.json'],
              'content': [
                {'type': 'input', 'text': '1 + 1 ?', 'answer': '2', 'version': entry.key == 'divide' ? divisionVersion : 4},
              ],
            },
        ],
      }),
    ),
    200,
  );
}

/// Answers the requests for the exercises shared by all grades, and the other ones with [response].
MockClient _api(FutureOr<http.Response> Function(http.Request request) response) => MockClient(
  (request) async => request.url.path.contains(kFluencyGradeId)
      ? _fluency()
      : request.url.path.contains(kMentalCalculationGradeId)
      ? _mentalCalculation()
      : await response(request),
);

/// Stores preferences in memory and questions in an isolated database.
Future<ProviderContainer> _storage() async {
  SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
  final database = AppDatabase(executor: NativeDatabase.memory());
  addTearDown(database.close);
  final container = ProviderContainer.test(overrides: [appDatabaseProvider.overrideWithValue(database)]);
  await container.read(currentGradeProvider.future);
  return container;
}

/// Reads the chapters of the current grade. A stream that nobody listens to is paused.
Future<List<Chapter>> _chapters(ProviderContainer container) async {
  final subscription = container.listen(chapterListProvider.future, (_, _) {});
  addTearDown(subscription.close);
  // Let the database emit the chapters saved by the last synchronization.
  await Future<void>.delayed(Duration.zero);
  return subscription.read();
}

/// Controls the completion of a download without using the network in widget tests.
class _TestGradeNotifier extends CurrentGradeNotifier {
  /// Pending download, completed by the test.
  Completer<bool> _pending = Completer<bool>();

  @override
  Grade build() => _grade;

  @override
  Future<bool> changeGrade(Grade grade) => _pending.future;
}

/// Checks the real grade cache, the grade picker and manual synchronization.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('One request updates the chapter list and questions, and a failed refresh preserves both', () async {
    final container = await _storage();
    final notifier = container.read(currentGradeProvider.notifier);
    final database = container.read(questionDaoProvider);
    final requests = <String>[];
    http.Response response = _bundle(_grade, 'Calcul');
    await http.runWithClient(
      () async {
        expect(await notifier.changeGrade(_grade), isTrue);
        expect(requests, ['/api/v1/sixieme/bundle.json']);
        expect((await database.watchChapters(kFluencyGradeId).first).single.name, 'Sixième');
        expect((await database.watchChapters(kMentalCalculationGradeId).first).first.name, 'Additions');
        expect((await container.read(currentGradeProvider.future))?.chapterCount, 1);
        expect((await _chapters(container)).single.name, 'Calcul');

        // Renaming a chapter does not change the URLs in grade.json.
        response = _bundle(_grade, 'Calcul mental et écrit');
        expect(await notifier.refreshGrade(), isTrue);
        expect((await _chapters(container)).single.name, 'Calcul mental et écrit');
        final lastSync = (await container.read(statsProvider.future)).lastSynchronizationDate;
        expect(lastSync, isNotNull);
        response = http.Response('', 503);
        expect(await notifier.refreshGrade(), isFalse);
        expect((await container.read(statsProvider.future)).lastSynchronizationDate, lastSync);

        // Read the files again as on a new launch, without a network connection.
        container.invalidate(currentGradeProvider);
        expect((await container.read(currentGradeProvider.future))?.id, _grade.id);
        expect((await _chapters(container)).single.name, 'Calcul mental et écrit');
        expect((await database.listQuestions(chapterId: 'calcul')).single.explanation, 'On obtient 11.');
        expect(requests, hasLength(3));
      },
      () => _api((request) {
        requests.add(request.url.path);
        return response;
      }),
    );
  });

  test('An incompatible operation cannot replace the last usable grade', () async {
    final container = await _storage();
    final notifier = container.read(currentGradeProvider.notifier);
    int divisionVersion = 4;
    await http.runWithClient(
      () async {
        expect(await notifier.changeGrade(_grade), isTrue);
        divisionVersion = 5;
        expect(await notifier.refreshGrade(), isFalse);
        final questions = await container.read(questionDaoProvider).listQuestions(chapterId: 'divide');
        expect(questions, hasLength(1));
      },
      () => MockClient((request) async {
        if (request.url.path.contains(kMentalCalculationGradeId)) {
          return _mentalCalculation(divisionVersion: divisionVersion);
        }
        return request.url.path.contains(kFluencyGradeId) ? _fluency() : _bundle(_grade, 'Calcul');
      }),
    );
  });

  test('A failed database write rolls back the grade, chapters and questions together', () async {
    final container = await _storage();
    final notifier = container.read(currentGradeProvider.notifier);
    final app = container.read(appDatabaseProvider);
    const second = Grade(id: 'seconde', name: 'Seconde', short: '2nde', chapters: []);
    await http.runWithClient(() async {
      expect(await notifier.changeGrade(_grade), isTrue);
      await app.customStatement("CREATE TRIGGER fail_insert BEFORE INSERT ON question_table BEGIN SELECT RAISE(ABORT, 'write failed'); END");
      expect(await notifier.changeGrade(second), isFalse);
      container.invalidate(currentGradeProvider);
      expect((await container.read(currentGradeProvider.future))?.id, _grade.id);
      expect((await _chapters(container)).single.name, 'Calcul');
      expect(await app.questionDao.listQuestions(chapterId: 'calcul'), hasLength(1));
      expect(await app.questionDao.listQuestions(chapterId: 'equations'), isEmpty);
    }, () => _api((request) => request.url.path.contains(_grade.id) ? _bundle(_grade, 'Calcul') : _bundle(second, 'Équations', chapterId: 'equations')));
  });

  test('A version 1 database imports the grade once and keeps working offline', () async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({'grade': jsonEncode(_grade.toJson())});
    final database = AppDatabase(
      executor: NativeDatabase.memory(
        setup: (db) {
          db.execute('PRAGMA user_version = 1');
          db.execute('CREATE TABLE chapter_table (grade_id TEXT, id TEXT)');
          db.execute("INSERT INTO chapter_table VALUES ('sixieme', 'calcul')");
        },
      ),
    );
    addTearDown(database.close);
    final container = ProviderContainer.test(overrides: [appDatabaseProvider.overrideWithValue(database)]);
    expect(await container.read(currentGradeProvider.future), _grade);
    await (await container.read(sharedPreferencesProvider.future)).remove('grade');
    container.invalidate(currentGradeProvider);
    expect(await container.read(currentGradeProvider.future), _grade);
  });

  test('A delayed download cannot overwrite a more recent selection', () async {
    final container = await _storage();
    final notifier = container.read(currentGradeProvider.notifier);
    const second = Grade(id: 'seconde', name: 'Seconde', short: '2nde', chapters: []);
    final firstResponse = Completer<http.Response>();
    await http.runWithClient(() async {
      final first = notifier.changeGrade(_grade);
      expect(await notifier.changeGrade(second), isTrue);
      firstResponse.complete(_bundle(_grade, 'Calcul'));
      expect(await first, isFalse);
      expect((await container.read(currentGradeProvider.future))?.id, second.id);
      expect((await _chapters(container)).single.name, 'Calcul littéral');
    }, () => _api((request) => request.url.path.contains(_grade.id) ? firstResponse.future : _bundle(second, 'Calcul littéral')));
  });

  testWidgets('The picker waits for storage, offers a retry and returns the selected grade once', (tester) async {
    final notifier = _TestGradeNotifier();
    Grade? selected;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentGradeProvider.overrideWith(() => notifier),
          gradeListProvider.overrideWithBuild((_, _) => [_grade]),
        ],
        child: MaterialApp(
          localizationsDelegates: FLocalizations.localizationsDelegates,
          supportedLocales: FLocalizations.supportedLocales,
          theme: appThemes.light.toApproximateMaterialTheme(),
          builder: (context, child) => FTheme(data: appThemes.light, child: child!),
          routes: {GradePickerPage.routeName: (_) => const GradePickerPage()},
          home: Builder(
            builder: (context) => FButton(
              onPress: () async => selected = await Navigator.pushNamed<Grade>(context, GradePickerPage.routeName),
              child: const Text('Classes'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Classes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choisir'));
    await tester.pump();
    expect(find.text('Téléchargement…'), findsOneWidget);
    notifier._pending.complete(false);
    await tester.pumpAndSettle();
    expect(selected, isNull);
    notifier._pending = Completer<bool>();
    await tester.tap(find.text('Réessayer'));
    await tester.pump();
    notifier._pending.complete(true);
    await tester.pumpAndSettle();
    expect(selected, _grade);
    expect(find.byType(GradePickerPage), findsNothing);
  });

  testWidgets('Manual updates remain available with automatic refresh disabled', (tester) async {
    final notifier = _TestGradeNotifier();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentGradeProvider.overrideWith(() => notifier),
          themeSettingsEntryProvider.overrideWithBuild((_, _) => ThemeMode.system),
          enableScoresSettingsEntryProvider.overrideWithBuild((_, _) => false),
          enableMemorizationChipsSettingsEntryProvider.overrideWithBuild((_, _) => false),
          autoRefreshCurrentGradeSettingsEntryProvider.overrideWithBuild((_, _) => false),
        ],
        child: MaterialApp(
          localizationsDelegates: FLocalizations.localizationsDelegates,
          supportedLocales: FLocalizations.supportedLocales,
          theme: appThemes.light.toApproximateMaterialTheme(),
          builder: (context, child) => FTheme(data: appThemes.light, child: child!),
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Synchroniser maintenant'));
    await tester.tap(find.text('Synchroniser maintenant'));
    await tester.pump();
    notifier._pending.complete(true);
    await tester.pumpAndSettle();
    expect(find.text('Les questions sont à jour.'), findsOneWidget);
  });
}
