import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';
import 'package:revise_tes_maths/model/scores/score.dart';

/// The last synchronization date provider.
final lastSynchronizationDateProvider = FutureProvider<DateTime?>((ref) => ref.watch(questionDatabaseProvider.select((database) => database.getLastModificationDate())));

/// The last revision date provider.
final lastRevisionDateProvider = FutureProvider<DateTime?>((ref) async {
  FlameScoreData scoreData = await ref.watch(flameScoreProvider.future);
  return scoreData.lastDate;
});
