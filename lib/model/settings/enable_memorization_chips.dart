import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/settings/entry.dart';

/// The enable scores settings entry provider.
final enableMemorizationChipsSettingsEntryProvider = AsyncNotifierProvider.autoDispose<EnableMemorizationChipsSettingsEntry, bool>(EnableMemorizationChipsSettingsEntry.new);

/// A settings entry that allows to enable or disable memorization chips.
class EnableMemorizationChipsSettingsEntry extends SettingsEntry<bool> {
  /// Creates a new enable memorization chips settings entry instance.
  EnableMemorizationChipsSettingsEntry()
    : super(
        key: 'enableMemorizationChips',
        defaultValue: true,
      );
}
