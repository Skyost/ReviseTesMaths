import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The preferences of the app: settings, the selected grade, statistics and scores.
final sharedPreferencesProvider = FutureProvider<SharedPreferencesWithCache>(
  (ref) => SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  ),
);

/// Stores small documents as JSON.
extension JsonPreferences on SharedPreferencesWithCache {
  /// Reads the document saved under [key], if any.
  Map<String, dynamic>? getJson(String key) {
    String? value = getString(key);
    return value == null ? null : jsonDecode(value);
  }

  /// Saves the document [value] under [key].
  Future<void> setJson(String key, Map<String, dynamic> value) => setString(key, jsonEncode(value));
}
