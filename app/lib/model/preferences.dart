import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The preferences of the app: settings, statistics and scores.
final sharedPreferencesProvider = FutureProvider<SharedPreferencesWithCache>(
  (ref) => SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  ),
);

/// Stores small documents as JSON, and values whose type is only known at runtime.
extension PreferenceValues on SharedPreferencesWithCache {
  /// Reads the document saved under [key], if any.
  Map<String, dynamic>? getJson(String key) {
    final String? value = getString(key);
    return value == null ? null : jsonDecode(value) as Map<String, dynamic>?;
  }

  /// Saves the document [value] under [key].
  Future<void> setJson(String key, Map<String, dynamic> value) => setString(key, jsonEncode(value));

  /// Saves a [value] under [key], according to its type.
  Future<void> setValue(String key, Object value) => switch (value) {
    bool value => setBool(key, value),
    int value => setInt(key, value),
    String value => setString(key, value),
    Map<String, dynamic> value => setJson(key, value),
    _ => throw ArgumentError.value(value, key, 'Unsupported preference type'),
  };
}
