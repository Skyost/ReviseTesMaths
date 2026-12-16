import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/settings/entry.dart';

/// The revision reminders settings entry provider.
final enableRevisionRemindersSettingsEntryProvider = AsyncNotifierProvider.autoDispose<EnableRevisionRemindersSettingsEntry, bool>(EnableRevisionRemindersSettingsEntry.new);

/// A settings entry that allows to be notified when a chapter should be revised.
class EnableRevisionRemindersSettingsEntry extends SettingsEntry<bool> {
  /// Creates a new revision reminders settings entry instance.
  EnableRevisionRemindersSettingsEntry()
    : super(
        key: 'enableRevisionReminders',
        defaultValue: false,
      );
}

/// The revision reminder hour settings entry provider.
final revisionReminderHourSettingsEntryProvider = AsyncNotifierProvider.autoDispose<RevisionReminderHourSettingsEntry, int>(RevisionReminderHourSettingsEntry.new);

/// A settings entry that allows to choose when the reminders are shown.
class RevisionReminderHourSettingsEntry extends SettingsEntry<int> {
  /// The hours the student can choose from.
  static const List<int> kHours = [7, 8, 12, 13, 16, 17, 18, 19, 20, 21];

  /// Creates a new revision reminder hour settings entry instance.
  RevisionReminderHourSettingsEntry()
    : super(
        key: 'revisionReminderHour',
        defaultValue: 17,
      );
}
