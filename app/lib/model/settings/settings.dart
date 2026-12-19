import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:revise_tes_maths/model/settings/entry.dart';

/// The interface style is independent of the system, light or dark theme.
enum InterfaceStyle {
  /// The comic look of the website: paper, ink outlines and yellow buttons.
  neoBrutalism,

  /// Soft surfaces, with the color of the current grade.
  modern,

  /// The neutral look of the first versions, made of the standard Forui widgets.
  original,
}

/// The hours the student can choose from for the revision reminders.
const List<int> kRevisionReminderHours = [7, 8, 12, 13, 16, 17, 18, 19, 20, 21];

/// The interface style.
const Setting<InterfaceStyle> interfaceStyleSetting = Setting('interfaceStyle', InterfaceStyle.neoBrutalism, values: InterfaceStyle.values);

/// The light, dark or system theme.
const Setting<ThemeMode> themeSetting = Setting('theme', ThemeMode.system, values: ThemeMode.values);

/// Whether the scores are shown.
const Setting<bool> enableScoresSetting = Setting('enableScores', true);

/// Whether the home page shows when each chapter should be revised.
const Setting<bool> enableMemorizationChipsSetting = Setting('enableMemorizationChips', true);

/// Whether the current grade is refreshed when the app starts.
const Setting<bool> autoRefreshCurrentGradeSetting = Setting('autoRefreshCurrentGrade', true);

/// When the revision reminders are shown.
const Setting<int> revisionReminderHourSetting = Setting('revisionReminderHour', 17, values: kRevisionReminderHours);

/// The settings saved in a full backup. The others belong to the device:
/// the introduction, the notifications and the error reports.
const List<Setting> kBackedUpSettings = [
  interfaceStyleSetting,
  themeSetting,
  enableScoresSetting,
  enableMemorizationChipsSetting,
  autoRefreshCurrentGradeSetting,
  revisionReminderHourSetting,
];

/// The saved interface style, independent of screen brightness.
final SettingsEntryProvider<InterfaceStyle> interfaceStyleProvider = settingsEntry(interfaceStyleSetting);

/// The student's choice of light, dark or system brightness.
final SettingsEntryProvider<ThemeMode> themeSettingsEntryProvider = settingsEntry(themeSetting);

/// Whether to display the streak and applause counters.
final SettingsEntryProvider<bool> enableScoresSettingsEntryProvider = settingsEntry(enableScoresSetting);

/// Whether chapter rows show the student's memorization level.
final SettingsEntryProvider<bool> enableMemorizationChipsSettingsEntryProvider = settingsEntry(enableMemorizationChipsSetting);

/// Whether to check for updated exercises on startup.
final SettingsEntryProvider<bool> autoRefreshCurrentGradeSettingsEntryProvider = settingsEntry(autoRefreshCurrentGradeSetting);

/// The local hour at which to send revision reminders.
final SettingsEntryProvider<int> revisionReminderHourSettingsEntryProvider = settingsEntry(revisionReminderHourSetting);

/// Whether the student is notified when a chapter should be revised.
final SettingsEntryProvider<bool> enableRevisionRemindersSettingsEntryProvider = settingsEntry(const Setting('enableRevisionReminders', false));

/// Whether technical reports are sent when the app fails.
final SettingsEntryProvider<bool> enableErrorReportingSettingsEntryProvider = settingsEntry(const Setting('enableErrorReporting', true));

/// Whether the introduction is shown on the next launch.
final SettingsEntryProvider<bool> showIntroSettingsEntryProvider = settingsEntry(const Setting('showIntro', true));
