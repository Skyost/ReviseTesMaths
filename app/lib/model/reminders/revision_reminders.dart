import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/settings/settings.dart';
import 'package:revise_tes_maths/utils/platform.dart';
import 'package:revise_tes_maths/utils/utils.dart';
import 'package:timezone/timezone.dart' as tz;

/// The revision reminders provider.
final revisionRemindersProvider = Provider<RevisionReminders>((ref) => RevisionReminders());

/// Keeps the scheduled notifications in line with the memorization chips.
/// Listen to it from the root widget so that it stays alive.
final FutureProvider<void> revisionRemindersSchedulerProvider = FutureProvider.autoDispose<void>((ref) async {
  final RevisionReminders reminders = ref.watch(revisionRemindersProvider);
  if (!RevisionReminders.isSupported) {
    return;
  }
  final bool enabled = await ref.watch(enableRevisionRemindersSettingsEntryProvider.future);
  if (!enabled) {
    await reminders.cancel();
    return;
  }
  final int hour = await ref.watch(revisionReminderHourSettingsEntryProvider.future);
  final List<Chapter> chapters = await ref.watch(chapterListProvider.future);
  final Map<String, MemorizationLevel> levels = await ref.watch(currentGradeMemorizationLevelProvider.future);
  await reminders.schedule(
    planRevisionReminders(
      chapters: chapters,
      levels: levels,
      hour: hour,
      now: DateTime.now(),
    ),
  );
});

/// A notification announcing the chapters to revise on a given day.
class RevisionReminder {
  /// When to show the notification, in local time.
  final DateTime date;

  /// The chapters that should be revised.
  final List<Chapter> chapters;

  /// Creates a new revision reminder instance.
  const RevisionReminder({
    required this.date,
    required this.chapters,
  });

  /// The notification title.
  String get title => 'C\'est l\'heure de réviser !';

  /// The notification body.
  String get body {
    if (chapters.length == 1) {
      return 'Une petite série sur « ${chapters.single.name} » pour ne pas oublier ?';
    }
    final List<String> names = [for (final Chapter chapter in chapters.take(3)) '« ${chapter.name} »'];
    final String list = chapters.length > 3 ? '${names.join(', ')}…' : '${names.sublist(0, names.length - 1).join(', ')} et ${names.last}';
    return '${chapters.length} chapitres sont à réviser : $list';
  }
}

/// Groups chapters by reminder time. Opening the app between the due date
/// and the chosen hour must not cancel a pending reminder.
@visibleForTesting
List<RevisionReminder> planRevisionReminders({
  required List<Chapter> chapters,
  required Map<String, MemorizationLevel> levels,
  required int hour,
  required DateTime now,
  int limit = RevisionReminders.kMaxScheduled,
}) {
  final Map<DateTime, List<Chapter>> days = {};
  for (final Chapter chapter in chapters) {
    final DateTime? due = levels.of(chapter)?.newRevisionDueDate.toLocal();
    if (due == null) {
      continue;
    }
    DateTime date = DateTime(due.year, due.month, due.day, hour);
    // A chapter that becomes due after the reminder hour is announced the next day.
    if (date.isBefore(due)) {
      date = DateTime(due.year, due.month, due.day + 1, hour);
    }
    if (date.isAfter(now)) {
      days.putIfAbsent(date, () => []).add(chapter);
    }
  }
  final List<DateTime> dates = days.keys.toList()..sort();
  return [
    for (final DateTime date in dates.take(limit)) RevisionReminder(date: date, chapters: days[date]!),
  ];
}

/// Schedules local notifications. Nothing is sent to a server.
class RevisionReminders {
  /// iOS keeps at most 64 pending notifications.
  static const int kMaxScheduled = 60;

  /// The Android notification channel.
  static const String _kChannelId = 'revision_reminders';

  /// Linux and the web cannot schedule notifications, and Windows can only
  /// cancel them from a packaged app.
  static bool get isSupported => currentPlatform == Platform.android || currentPlatform == Platform.iOS || currentPlatform == Platform.macOS;

  /// The plugin instance.
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  /// Completes once the plugin is initialized.
  Future<void>? _ready;

  /// Serializes the updates so that two schedules never interleave.
  Future<void> _queue = Future.value();

  /// Initializes the plugin without asking for any permission.
  Future<void> _initialize() async {
    const DarwinInitializationSettings darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: darwin,
        macOS: darwin,
      ),
    );
  }

  /// Asks the student to allow notifications. Returns whether they are allowed.
  Future<bool> requestPermission() async {
    if (!isSupported) {
      return false;
    }
    await (_ready ??= _initialize());
    return switch (currentPlatform) {
          Platform.android => await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission(),
          Platform.iOS => await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(alert: true, sound: true),
          Platform.macOS => await _plugin.resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>()?.requestPermissions(alert: true, sound: true),
          _ => false,
        } ==
        true;
  }

  /// Replaces the scheduled notifications.
  Future<void> schedule(List<RevisionReminder> reminders) => _enqueue(() async {
    await _plugin.cancelAll();
    for (int i = 0; i < reminders.length && i < kMaxScheduled; i++) {
      final RevisionReminder reminder = reminders[i];
      await _plugin.zonedSchedule(
        id: i + 1,
        title: reminder.title,
        body: reminder.body,
        // The local time is converted once, so no time zone database is needed.
        scheduledDate: tz.TZDateTime.from(reminder.date.toUtc(), tz.UTC),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _kChannelId,
            'Rappels de révision',
            channelDescription: 'Signale les chapitres à réviser pour bien les mémoriser.',
            styleInformation: BigTextStyleInformation(reminder.body),
          ),
          iOS: const DarwinNotificationDetails(),
          macOS: const DarwinNotificationDetails(),
        ),
        // Reminders do not need to be exact, which avoids the exact alarm permission.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  });

  /// Removes all scheduled notifications.
  Future<void> cancel() => _enqueue(_plugin.cancelAll);

  /// Runs [action] after the previous updates, ignoring their failures.
  Future<void> _enqueue(Future<void> Function() action) {
    final Future<void> result = _queue.then((_) async {
      await (_ready ??= _initialize());
      try {
        await action();
      } catch (ex, stacktrace) {
        printException(ex, stacktrace);
      }
    });
    _queue = result.catchError((_) {});
    return result;
  }
}
