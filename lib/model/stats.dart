import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

/// Contains some stats about the app usage.
class Stats {
  /// The last time a synchronization was done.
  final DateTime? lastSynchronizationDate;

  /// The last time a revision was done.
  final DateTime? lastRevisionDate;

  /// Creates a new stats instance.
  const Stats({
    this.lastSynchronizationDate,
    this.lastRevisionDate,
  });

  /// Creates a new stats instance from a JSON map.
  Stats.fromJson(Map<String, dynamic> json)
    : this(
        lastSynchronizationDate: json['lastSynchronizationDate'] == null ? null : DateTime.fromMillisecondsSinceEpoch(json['lastSynchronizationDate']),
        lastRevisionDate: json['lastRevisionDate'] == null ? null : DateTime.fromMillisecondsSinceEpoch(json['lastRevisionDate']),
      );

  @override
  bool operator ==(Object other) {
    if (other is! Stats) {
      return super == other;
    }
    return identical(this, other) || (lastSynchronizationDate == other.lastSynchronizationDate && lastRevisionDate == other.lastRevisionDate);
  }

  @override
  int get hashCode => Object.hash(lastSynchronizationDate, lastRevisionDate);

  /// Creates a new stats instance with the given values.
  Stats copyWith({
    DateTime? lastSynchronizationDate,
    DateTime? lastRevisionDate,
  }) => Stats(
    lastSynchronizationDate: lastSynchronizationDate ?? this.lastSynchronizationDate,
    lastRevisionDate: lastRevisionDate ?? this.lastRevisionDate,
  );

  /// Converts the stats instance to a JSON map.
  Map<String, dynamic> toJson() => {
    'lastSynchronizationDate': lastSynchronizationDate?.millisecondsSinceEpoch,
    'lastRevisionDate': lastRevisionDate?.millisecondsSinceEpoch,
  };
}

/// The stats provider.
final statsProvider = AsyncNotifierProvider.autoDispose<StatsNotifier, Stats>(StatsNotifier.new);

/// The stats notifier.
class StatsNotifier extends AsyncNotifier<Stats> {
  @override
  FutureOr<Stats> build() async {
    File file = await _getStatsFile();
    return file.existsSync() ? Stats.fromJson(jsonDecode(file.readAsStringSync())) : const Stats();
  }

  /// Returns the stats data folder.
  Future<Directory> _getStatsDataFolder({bool create = true}) async {
    Directory directory = await getApplicationSupportDirectory();
    if (create && !directory.existsSync()) {
      directory.createSync(recursive: true);
    }
    return directory;
  }

  /// Returns the stats file.
  Future<File> _getStatsFile() async {
    Directory directory = await _getStatsDataFolder();
    return File(path.join(directory.path, 'stats.json'));
  }

  /// Should be called when the questions are synchronized.
  Future<void> onQuestionsSynchronized() async {
    Stats stats = await future;
    _writeAndUpdate(
      stats.copyWith(
        lastSynchronizationDate: DateTime.now(),
      ),
    );
  }

  /// Should be called when the questions are synchronized.
  Future<void> onQuestionsFinished() async {
    Stats stats = await future;
    _writeAndUpdate(
      stats.copyWith(
        lastRevisionDate: DateTime.now(),
      ),
    );
  }

  /// Saves the stats data.
  Future<void> _writeAndUpdate([Stats? stats]) async {
    stats ??= await future;
    if (stats.lastRevisionDate != null || stats.lastSynchronizationDate != null) {
      File file = await _getStatsFile();
      file.writeAsStringSync(jsonEncode(stats.toJson()));
    }
    state = AsyncData(stats);
  }
}
