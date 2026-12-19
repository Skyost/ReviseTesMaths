import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/preferences.dart';
import 'package:revise_tes_maths/utils/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A setting saved in the preferences.
/// [T] is an enum or a type supported by [PreferenceValues.setValue].
class Setting<T extends Object> {
  /// The preferences key.
  final String key;

  /// The value until the setting is changed.
  final T defaultValue;

  /// The allowed values, or `null` to accept any [T].
  final List<T>? values;

  /// Creates a new setting instance.
  const Setting(this.key, this.defaultValue, {this.values});

  /// Reads the saved value.
  T read(SharedPreferencesWithCache preferences) => fromPreference(preferences.get(key)) ?? defaultValue;

  /// Converts a saved value, or returns `null` if it is missing or not allowed.
  T? fromPreference(Object? saved) {
    if (values == null) {
      return saved is T ? saved : null;
    }
    return values!.firstWhereOrNull((value) => toPreference(value) == saved);
  }

  /// Enums are saved by name, so reordering the menu does not change a saved choice.
  Object toPreference(T value) => value is Enum ? value.name : value;
}

/// The provider of a settings entry.
typedef SettingsEntryProvider<T extends Object> = AsyncNotifierProvider<SettingsEntry<T>, T>;

/// Creates the provider of a [setting].
SettingsEntryProvider<T> settingsEntry<T extends Object>(Setting<T> setting) => AsyncNotifierProvider.autoDispose(() => SettingsEntry<T>(setting));

/// The current value of a setting, which can be user configured (directly or not).
class SettingsEntry<T extends Object> extends AsyncNotifier<T> {
  /// The setting.
  final Setting<T> setting;

  /// Creates a new settings entry instance.
  SettingsEntry(this.setting);

  @override
  Future<T> build() async => setting.read(await ref.watch(sharedPreferencesProvider.future));

  /// Changes the entry value.
  Future<void> changeValue(T value) async {
    if (value != state.value) {
      state = AsyncData(value);
      final SharedPreferencesWithCache preferences = await ref.read(sharedPreferencesProvider.future);
      await preferences.setValue(setting.key, setting.toPreference(value));
    }
  }
}
