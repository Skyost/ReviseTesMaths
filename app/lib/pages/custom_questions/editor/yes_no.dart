import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/pages/custom_questions/editor/draft.dart';

/// Whether the statement of a question being written is true.
class YesNoDraft extends AnswerDraft {
  /// Whether the statement is true.
  bool answer;

  /// Creates a new true or false draft, from the [question] being edited if any.
  YesNoDraft([YesNoQuestion? question]) : answer = question?.answer != 'false';

  /// Changes the expected answer.
  void change(bool value) {
    answer = value;
    notifyListeners();
  }

  @override
  String? validate() => null;

  @override
  ChapterQuestion toQuestion({required String chapterId, required String text, String? explanation}) => YesNoQuestion(
    chapterId: chapterId,
    text: text,
    explanation: explanation,
    answer: answer.toString(),
  );

  @override
  Widget buildFields() => FTileGroup(
    label: const Text('Cette affirmation est…'),
    children: [
      for (bool value in [true, false])
        FTile(
          prefix: FRadio(
            value: answer == value,
            onChange: (_) => change(value),
          ),
          title: Text(value ? 'Vraie' : 'Fausse'),
          onPress: () => change(value),
        ),
    ],
  );
}
