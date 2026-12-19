import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Contains some stats about the app usage.
class Stats extends Equatable {
  /// The JSON key of the last synchronization date.
  static const String lastSynchronizationDateKey = 'lastSynchronizationDate';

  /// The JSON key of the last revision date.
  static const String lastRevisionDateKey = 'lastRevisionDate';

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
        lastSynchronizationDate: _date(json[lastSynchronizationDateKey] as int?),
        lastRevisionDate: _date(json[lastRevisionDateKey] as int?),
      );

  static DateTime? _date(int? milliseconds) => milliseconds == null ? null : DateTime.fromMillisecondsSinceEpoch(milliseconds);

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
    lastSynchronizationDateKey: lastSynchronizationDate?.millisecondsSinceEpoch,
    lastRevisionDateKey: lastRevisionDate?.millisecondsSinceEpoch,
  };

  @override
  List<Object?> get props => [lastSynchronizationDate, lastRevisionDate];
}

/// The stats provider.
final statsProvider = AsyncNotifierProvider<StatsNotifier, Stats>(StatsNotifier.new);

/// The stats notifier.
class StatsNotifier extends AsyncNotifier<Stats> {
  /// The preferences key.
  static const String key = 'stats';

  @override
  FutureOr<Stats> build() async {
    final SharedPreferencesWithCache preferences = await ref.watch(sharedPreferencesProvider.future);
    final Map<String, dynamic>? json = preferences.getJson(key);
    return json == null ? const Stats() : Stats.fromJson(json);
  }

  /// Should be called when the questions are synchronized.
  Future<void> onQuestionsSynchronized() async => _save((await future).copyWith(lastSynchronizationDate: DateTime.now()));

  /// Should be called when the student finishes a series.
  Future<void> onQuestionsFinished() async => _save((await future).copyWith(lastRevisionDate: DateTime.now()));

  /// Saves the stats and updates the state.
  Future<void> _save(Stats stats) async {
    state = AsyncData(stats);
    final SharedPreferencesWithCache preferences = await ref.read(sharedPreferencesProvider.future);
    await preferences.setJson(key, stats.toJson());
  }
}
