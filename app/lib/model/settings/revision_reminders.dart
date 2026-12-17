import 'package:revise_tes_maths/model/settings/entry.dart';

/// Whether the student is notified when a chapter should be revised.
final enableRevisionRemindersSettingsEntryProvider = settingsEntry('enableRevisionReminders', false);

/// The hours the student can choose from for the revision reminders.
const List<int> kRevisionReminderHours = [7, 8, 12, 13, 16, 17, 18, 19, 20, 21];

/// When the revision reminders are shown.
final revisionReminderHourSettingsEntryProvider = settingsEntry('revisionReminderHour', 17);
