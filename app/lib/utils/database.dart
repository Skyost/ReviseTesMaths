import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

/// Contains some useful functions to use alongside SQLite.
class SqliteUtils {
  /// Returns the databases directory.
  static Future<Directory> getDatabasesDirectory({bool create = true}) async {
    Directory directory = await getApplicationSupportDirectory();
    directory = Directory(path.join(directory.path, 'databases'));
    if (create && !directory.existsSync()) {
      directory.createSync(recursive: true);
    }
    return directory;
  }

  /// Returns the databases filename.
  static String getDatabaseFilename(String dbFileName, {bool addDebugModeSuffix = true}) {
    if (addDebugModeSuffix && kDebugMode) {
      dbFileName += '_debug';
    }
    return dbFileName;
  }

  /// Opens a connection to a local database.
  static QueryExecutor openConnection(String dbFileName, {bool addDebugModeSuffix = true}) => driftDatabase(
    name: getDatabaseFilename(
      dbFileName,
      addDebugModeSuffix: addDebugModeSuffix,
    ),
    native: const DriftNativeOptions(
      databaseDirectory: getDatabasesDirectory,
    ),
  );
}

/// Stores a JSON map in a text column.
class JsonMapConverter extends TypeConverter<Map<String, dynamic>, String> {
  /// Creates a new JSON map converter instance.
  const JsonMapConverter();

  @override
  Map<String, dynamic> fromSql(String fromDb) => jsonDecode(fromDb);

  @override
  String toSql(Map<String, dynamic> value) => jsonEncode(value);
}
