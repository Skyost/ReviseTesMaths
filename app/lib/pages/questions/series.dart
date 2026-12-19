import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/settings.dart';
import 'package:revise_tes_maths/pages/questions/page.dart';
import 'package:revise_tes_maths/pages/questions/settings.dart';
import 'package:revise_tes_maths/utils/utils.dart';
import 'package:revise_tes_maths/widgets/app_dialog.dart';

/// Keeps the page usable after a failed read or an incompatible exercise.
mixin SeriesLoader<T extends StatefulWidget> on State<T> {
  /// Whether a series is being loaded or configured.
  bool isLoading = false;

  /// Runs one request at a time, including the initial database read.
  Future<void> loadSeries(Future<void> Function() load) async {
    if (isLoading) {
      return;
    }
    setState(() => isLoading = true);
    try {
      await load();
    } catch (error, stackTrace) {
      printException(error, stackTrace);
      if (mounted) {
        await showMessageDialog(
          context: context,
          title: const Text('Série indisponible'),
          body: const Text('Impossible de préparer cette série. Réessaie après avoir synchronisé les questions dans les paramètres.'),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }
}

/// Asks for the settings of a series, then generates and opens it.
/// Students come back to [returnRouteName] once it is over, or to the first page of the app.
Future<void> startSeries<T extends QuestionListSettings>(
  BuildContext context, {
  required T settings,
  required int maxQuestionCount,
  required FutureOr<List<QuestionContext<Object?>>> Function(T settings) generate,
  String? returnRouteName,
}) async {
  final T? selected = await QuestionListSettingsSheet.configure<T>(
    context,
    settings: settings,
    maxQuestionCount: maxQuestionCount,
  );
  if (selected == null) {
    return;
  }
  final List<QuestionContext<Object?>> questions = await generate(selected);
  if (!context.mounted) {
    return;
  }
  if (questions.isEmpty) {
    throw const FormatException('Aucune question disponible.');
  }
  unawaited(
    QuestionsPage.push(
      context,
      questions: questions,
      enableCounter: selected.chronometer,
      returnRouteName: returnRouteName,
    ),
  );
}
