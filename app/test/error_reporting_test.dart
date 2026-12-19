import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/backup.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/model/error_reporting.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/preferences.dart';
import 'package:revise_tes_maths/model/settings/settings.dart';
import 'package:revise_tes_maths/pages/settings.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _dsn = 'https://public@example.org/7';

void main() {
  setUp(() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty());

  test('Missing or invalid build configuration never initializes Sentry', () async {
    int calls = 0;
    for (final dsn in ['', ' ', 'invalid', 'https://example.org/7', 'https://abc:secret@example.org/7', 'https://abc@example.org/']) {
      final reporting = ErrorReporting(dsn, initialize: (_) async => calls++);
      expect(reporting.isConfigured, isFalse);
      await reporting.setEnabled(true);
    }
    expect(calls, 0);
  });

  test('Reports keep the stack trace but omit input, user details and Flutter diagnostics', () async {
    final options = SentryFlutterOptions();
    final reporting = ErrorReporting(_dsn, initialize: (configure) async => configure(options), close: () async {});
    await reporting.setEnabled(true);
    expect(options.dsn, _dsn);
    expect(options.sendDefaultPii, isFalse);
    expect(options.enableAutoSessionTracking, isFalse);
    expect(options.attachScreenshot, isFalse);
    final event = SentryEvent(
      user: SentryUser(username: 'private'),
      contexts: Contexts()..['flutter_error_details'] = {'context': 'private'},
      message: SentryMessage('private'),
      breadcrumbs: [Breadcrumb(message: 'private')],
      exceptions: [
        SentryException(
          type: 'FormatException',
          value: 'private',
          mechanism: Mechanism(type: 'FlutterError', handled: false, data: {'message': 'private'}),
          stackTrace: SentryStackTrace(frames: [SentryStackFrame(fileName: 'main.dart', lineNo: 20)]),
        ),
      ],
    );
    final SentryEvent? report = await options.beforeSend!(event, Hint());
    expect(report!.exceptions!.single.type, 'FormatException');
    expect(report.exceptions!.single.mechanism!.handled, isFalse);
    expect(report.exceptions!.single.stackTrace!.frames.single.lineNo, 20);
    expect(jsonEncode(report.toJson()), isNot(contains('private')));
    final Future<void> closing = reporting.setEnabled(false);
    expect(await options.beforeSend!(event, Hint()), isNull);
    await closing;
  });

  test('A change during startup or shutdown is applied in order', () async {
    final start = Completer<void>();
    final stop = Completer<void>();
    final calls = <String>[];
    final reporting = ErrorReporting(
      _dsn,
      initialize: (_) {
        calls.add('start');
        return start.future;
      },
      close: () {
        calls.add('stop');
        return stop.future;
      },
    );
    final Future<void> starting = reporting.setEnabled(true);
    await Future<void>.delayed(Duration.zero);
    final Future<void> stopping = reporting.setEnabled(false);
    expect(calls, ['start']);
    start.complete();
    await starting;
    await Future<void>.delayed(Duration.zero);
    final Future<void> restarting = reporting.setEnabled(true);
    expect(calls, ['start', 'stop']);
    stop.complete();
    await Future.wait([stopping, restarting]);
    expect(calls, ['start', 'stop', 'start']);
  });

  test('Restoring a backup never changes the local error reporting preference', () async {
    final database = AppDatabase(executor: NativeDatabase.memory());
    addTearDown(database.close);
    final SharedPreferencesWithCache preferences = await ProviderContainer.test().read(sharedPreferencesProvider.future);
    await preferences.setBool('enableErrorReporting', false);
    final Uint8List bytes = (await AppBackup.create(database, preferences)).encode();
    final data = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    expect(data['preferences'], isNot(contains('enableErrorReporting')));
    data['preferences']['enableErrorReporting'] = true;
    await AppBackup.decode(utf8.encode(jsonEncode(data))).restore(database, preferences);
    expect(preferences.getBool('enableErrorReporting'), isFalse);
  });

  testWidgets('The settings switch stops reporting and stays off after restart', (tester) async {
    final calls = <String>[];
    ProviderContainer createContainer() {
      final reporting = ErrorReporting(_dsn, initialize: (_) async => calls.add('start'), close: () async => calls.add('stop'));
      final container = ProviderContainer.test(
        overrides: [
          currentGradeProvider.overrideWithBuild((_, _) => null),
          errorReportingProvider.overrideWithValue(reporting),
        ],
      );
      container.read(errorReportingSettingsProvider);
      return container;
    }

    final ProviderContainer container = createContainer();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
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
    expect(calls, ['start']);
    final Finder tile = find.text('Rapports d’erreurs');
    await tester.scrollUntilVisible(tile, 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(calls, ['start', 'stop']);
    final SharedPreferencesWithCache preferences = container.read(sharedPreferencesProvider).requireValue;
    expect(preferences.getBool('enableErrorReporting'), isFalse);
    final ProviderContainer restarted = createContainer();
    await tester.pumpAndSettle();
    expect(restarted.read(enableErrorReportingSettingsEntryProvider).requireValue, isFalse);
    expect(calls, ['start', 'stop']);
    await restarted.read(enableErrorReportingSettingsEntryProvider.notifier).changeValue(true);
    await tester.pumpAndSettle();
    expect(calls, ['start', 'stop', 'start']);
  });
}
