import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/pages/custom_questions/editor/draft.dart';
import 'package:revise_tes_maths/widgets/titled_section.dart';
import 'package:revise_tes_maths_questions/question.dart';

/// The choices of a question being written, with whether each one is correct.
class ChoiceDraft extends AnswerDraft {
  /// The choices.
  final List<({TextEditingController controller, bool correct})> choices = [];

  /// Creates a new choice draft, from the [question] being edited if any.
  ChoiceDraft([ChoiceQuestion? question]) {
    if (question != null) {
      for (int i = 0; i < question.choices.length; i++) {
        choices.add((controller: textController(question.choices[i]), correct: question.answers.contains(i + 1)));
      }
    }
    while (choices.length < 2) {
      choices.add((controller: textController(), correct: choices.isEmpty));
    }
  }

  /// The choices that are not empty.
  List<({String text, bool correct})> get _filled => [
    for (final choice in choices)
      if (choice.controller.text.trim().isNotEmpty) (text: choice.controller.text.trim(), correct: choice.correct),
  ];

  /// Marks the choice at [index] as correct or not.
  void setCorrect(int index, bool correct) {
    choices[index] = (controller: choices[index].controller, correct: correct);
    notifyListeners();
  }

  /// Adds an empty choice.
  void add() {
    choices.add((controller: textController(), correct: false));
    notifyListeners();
  }

  /// Removes the choice at [index].
  void removeAt(int index) {
    disposeTextController(choices.removeAt(index).controller);
    notifyListeners();
  }

  @override
  String? validate() {
    final List<({String text, bool correct})> filled = _filled;
    if (filled.length < 2) {
      return 'Écris au moins deux propositions.';
    }
    if (!filled.any((choice) => choice.correct)) {
      return 'Coche au moins une bonne réponse.';
    }
    if (filled.map((choice) => choice.text).toSet().length != filled.length) {
      return 'Deux propositions sont identiques.';
    }
    return null;
  }

  @override
  ChapterQuestion toQuestion({required String chapterId, required String text, String? explanation}) {
    final List<({String text, bool correct})> filled = _filled;
    return ChoiceQuestion(
      chapterId: chapterId,
      text: text,
      explanation: explanation,
      choices: [for (final choice in filled) choice.text],
      answers: {
        for (int i = 0; i < filled.length; i++)
          if (filled[i].correct) i + 1,
      },
    );
  }

  @override
  Widget buildFields() => _ChoiceFields(draft: this);
}

/// The fields of a choice question.
class _ChoiceFields extends StatelessWidget {
  /// The draft.
  final ChoiceDraft draft;

  /// Creates a new choice fields instance.
  const _ChoiceFields({
    required this.draft,
  });

  @override
  Widget build(BuildContext context) {
    final List<({TextEditingController controller, bool correct})> choices = draft.choices;
    return TitledSection(
      title: 'Propositions',
      hint: 'Coche la ou les bonnes réponses. Les propositions seront mélangées.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < choices.length; i++)
            Padding(
              key: ObjectKey(choices[i].controller),
              padding: const EdgeInsets.only(bottom: kSeparatorSize),
              child: Row(
                spacing: kSeparatorSize,
                children: [
                  FCheckbox(
                    value: choices[i].correct,
                    semanticsLabel: 'Bonne réponse',
                    onChange: (value) => draft.setCorrect(i, value),
                  ),
                  Expanded(
                    child: FTextField(
                      control: .managed(controller: choices[i].controller),
                      hint: 'Proposition ${i + 1}',
                    ),
                  ),
                  RemoveRowButton(
                    semanticsLabel: 'Retirer la proposition ${i + 1}',
                    onPress: choices.length <= 2 ? null : () => draft.removeAt(i),
                  ),
                ],
              ),
            ),
          if (choices.length < AnswerDraft.kMaxRows)
            AddRowButton(
              label: 'Ajouter une proposition',
              onPress: draft.add,
            ),
        ],
      ),
    );
  }
}
