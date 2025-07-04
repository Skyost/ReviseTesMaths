import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/settings/entry.dart';

/// The automatically refresh current grade settings entry provider.
final autoRefreshCurrentGradeSettingsEntryProvider = AsyncNotifierProvider.autoDispose<AutoRefreshCurrentGradeSettingsEntry, bool>(AutoRefreshCurrentGradeSettingsEntry.new);

/// A settings entry that allows to enable or disable the automatically refreshing current grade.
class AutoRefreshCurrentGradeSettingsEntry extends SettingsEntry<bool> {
  /// Creates a new automatically refresh current grade settings entry instance.
  AutoRefreshCurrentGradeSettingsEntry()
    : super(
        key: 'autoRefreshCurrentGrade',
        defaultValue: true,
      );
}
