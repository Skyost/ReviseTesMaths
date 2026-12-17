import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/legacy_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The preferences of the app: settings, statistics and scores.
final sharedPreferencesProvider = FutureProvider<SharedPreferencesWithCache>(
  (ref) async {
    LegacyStorage? storage = ref.watch(legacyStorageProvider);
    SharedPreferencesWithCache preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    await storage?.importPreferences(preferences);
    return preferences;
  },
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
