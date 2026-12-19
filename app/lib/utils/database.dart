import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Opens the local database [name], in the application support directory.
/// Debug builds use their own file.
QueryExecutor openDatabase(String name) => driftDatabase(
  name: kDebugMode ? '${name}_debug' : name,
  native: const DriftNativeOptions(
    databaseDirectory: getApplicationSupportDirectory,
  ),
);

/// Stores a JSON map in a text column.
class JsonMapConverter extends TypeConverter<Map<String, dynamic>, String> {
  /// Creates a new JSON map converter instance.
  const JsonMapConverter();

  @override
  Map<String, dynamic> fromSql(String fromDb) => jsonDecode(fromDb) as Map<String, dynamic>;

  @override
  String toSql(Map<String, dynamic> value) => jsonEncode(value);
}
