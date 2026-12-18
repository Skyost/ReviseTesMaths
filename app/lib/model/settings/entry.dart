import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/preferences.dart';
import 'package:revise_tes_maths/utils/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The provider of a settings entry.
typedef SettingsEntryProvider<T> = AsyncNotifierProvider<SettingsEntry<T>, T>;

/// Creates the provider of a setting saved under [key], worth [defaultValue] until changed.
/// [T] is a type supported by the preferences: `bool`, `int`, `double`, `String` or `List<String>`.
SettingsEntryProvider<T> settingsEntry<T>(String key, T defaultValue) => AsyncNotifierProvider.autoDispose(() => SettingsEntry<T>(key: key, defaultValue: defaultValue));

/// Represents a settings entry, which can be user configured (directly or not).
class SettingsEntry<T> extends AsyncNotifier<T> {
  /// The preferences key.
  @protected
  final String key;

  /// The default value.
  @protected
  final T defaultValue;

  /// Creates a new settings entry instance.
  SettingsEntry({
    required this.key,
    required this.defaultValue,
  });

  @override
  FutureOr<T> build() async {
    SharedPreferencesWithCache preferences = await ref.watch(sharedPreferencesProvider.future);
    if (preferences.containsKey(key)) {
      return await loadFromPreferences(preferences);
    }
    return defaultValue;
  }

  /// Changes the entry value.
  Future<void> changeValue(T value) async {
    if (value != state.value) {
      state = AsyncData(value);
      SharedPreferencesWithCache preferences = await ref.read(sharedPreferencesProvider.future);
      await saveToPreferences(preferences, value);
    }
  }

  /// Loads the value from preferences.
  Future<T> loadFromPreferences(SharedPreferencesWithCache preferences) async {
    assert(T == String || T == bool || T == int || T == double || T == List<String>);
    return preferences.get(key) as T;
  }

  /// Saves the value to preferences.
  Future<void> saveToPreferences(SharedPreferencesWithCache preferences, T value) async {
    assert(T == String || T == bool || T == int || T == double || T == List<String>);
    if (T == String) {
      await preferences.setString(key, value as String);
    } else if (T == bool) {
      await preferences.setBool(key, value as bool);
    } else if (T == int) {
      await preferences.setInt(key, value as int);
    } else if (T == double) {
      await preferences.setDouble(key, value as double);
    } else if (T == List<String>) {
      await preferences.setStringList(key, value as List<String>);
    }
  }
}

/// Enum preferences store names so reordering the menu does not change a saved choice.
SettingsEntryProvider<T> enumSettingsEntry<T extends Enum>(String key, T defaultValue, List<T> values) => AsyncNotifierProvider.autoDispose(() => EnumSettingsEntry<T>(key: key, defaultValue: defaultValue, values: values));

class EnumSettingsEntry<T extends Enum> extends SettingsEntry<T> {
  final List<T> values;

  /// Creates a new enum settings entry instance.
  EnumSettingsEntry({
    required super.key,
    required super.defaultValue,
    required this.values,
  });

  @override
  Future<T> loadFromPreferences(SharedPreferencesWithCache preferences) async {
    String? value = preferences.getString(key);
    return values.firstWhereOrNull((option) => option.name == value) ?? defaultValue;
  }

  @override
  Future<void> saveToPreferences(SharedPreferencesWithCache preferences, T value) async {
    await preferences.setString(key, value.name);
  }
}
