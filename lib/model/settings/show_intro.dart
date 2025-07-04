import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/settings/entry.dart';

/// The show intro settings entry provider.
final showIntroSettingsEntryProvider = AsyncNotifierProvider.autoDispose<ShowIntroSettingsEntry, bool>(ShowIntroSettingsEntry.new);

/// A settings entry that allows to toggle the intro page.
class ShowIntroSettingsEntry extends SettingsEntry<bool> {
  /// Creates a new theme settings entry instance.
  ShowIntroSettingsEntry()
    : super(
        key: 'showIntro',
        defaultValue: true,
      );
}
