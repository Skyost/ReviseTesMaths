import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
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
    native: DriftNativeOptions(
      databaseDirectory: getDatabasesDirectory,
    ),
  );
}

/// Allows to cache a given provider for an amount of time.
extension CacheForExtension on Ref {
  /// Keeps the provider alive for [duration].
  void cacheFor(Duration duration) {
    // Immediately prevent the state from getting destroyed.
    KeepAliveLink link = keepAlive();
    // After duration has elapsed, we re-enable automatic disposal.
    Timer timer = Timer(duration, link.close);
    // Optional: when the provider is recomputed (such as with ref.watch),
    // we cancel the pending timer.
    onDispose(timer.cancel);
  }
}
