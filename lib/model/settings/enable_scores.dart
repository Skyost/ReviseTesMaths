import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/settings/entry.dart';

/// The enable scores settings entry provider.
final enableScoresSettingsEntryProvider = AsyncNotifierProvider.autoDispose<EnableScoresSettingsEntry, bool>(EnableScoresSettingsEntry.new);

/// A settings entry that allows to enable or disable scores.
class EnableScoresSettingsEntry extends SettingsEntry<bool> {
  /// Creates a new enable scores settings entry instance.
  EnableScoresSettingsEntry()
    : super(
        key: 'enableScores',
        defaultValue: true,
      );
}
