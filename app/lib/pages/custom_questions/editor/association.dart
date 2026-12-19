import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/pages/custom_questions/editor/draft.dart';
import 'package:revise_tes_maths/widgets/titled_section.dart';
import 'package:revise_tes_maths_questions/question.dart';

/// The items of a question being written, with their answers.
class AssociationDraft extends AnswerDraft {
  /// The items and their answers.
  final List<({TextEditingController item, TextEditingController answer})> associations = [];

  /// Creates a new association draft, from the [question] being edited if any.
  AssociationDraft([AssociationQuestion? question]) {
    for (final MapEntry<String, String> entry in question?.associations.entries ?? const <MapEntry<String, String>>[]) {
      associations.add((item: textController(entry.key), answer: textController(entry.value)));
    }
    while (associations.length < 2) {
      add();
    }
  }

  /// The rows that are not empty.
  List<({String item, String answer})> get _filled => [
    for (final association in associations)
      if (association.item.text.trim().isNotEmpty || association.answer.text.trim().isNotEmpty) (item: association.item.text.trim(), answer: association.answer.text.trim()),
  ];

  /// Adds an empty row.
  void add() {
    associations.add((item: textController(), answer: textController()));
    notifyListeners();
  }

  /// Removes the row at [index].
  void removeAt(int index) {
    final ({TextEditingController answer, TextEditingController item}) removed = associations.removeAt(index);
    disposeTextController(removed.item);
    disposeTextController(removed.answer);
    notifyListeners();
  }

  @override
  String? validate() {
    final List<({String item, String answer})> filled = _filled;
    if (filled.any((association) => association.item.isEmpty || association.answer.isEmpty)) {
      return 'Chaque élément doit avoir sa réponse.';
    }
    if (filled.length < 2) {
      return 'Écris au moins deux associations.';
    }
    if (filled.map((association) => association.item).toSet().length != filled.length) {
      return 'Deux éléments sont identiques.';
    }
    if (filled.map((association) => association.answer).toSet().length != filled.length) {
      return 'Chaque élément doit avoir une réponse différente.';
    }
    return null;
  }

  @override
  ChapterQuestion toQuestion({required String chapterId, required String text, String? explanation}) => AssociationQuestion(
    chapterId: chapterId,
    text: text,
    explanation: explanation,
    associations: {
      for (final association in _filled) association.item: association.answer,
    },
  );

  @override
  Widget buildFields() => _AssociationFields(draft: this);
}

/// The fields of an association question.
class _AssociationFields extends StatelessWidget {
  /// The draft.
  final AssociationDraft draft;

  /// Creates a new association fields instance.
  const _AssociationFields({
    required this.draft,
  });

  @override
  Widget build(BuildContext context) {
    final List<({TextEditingController item, TextEditingController answer})> associations = draft.associations;
    return TitledSection(
      title: 'Associations',
      hint: 'Écris chaque élément et la réponse qui lui correspond. Les deux colonnes seront mélangées.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < associations.length; i++)
            Padding(
              key: ObjectKey(associations[i].item),
              padding: const EdgeInsets.only(bottom: kSeparatorSize),
              child: Row(
                spacing: kSeparatorSize / 2,
                children: [
                  Expanded(
                    child: FTextField(
                      control: .managed(controller: associations[i].item),
                      hint: 'Élément ${i + 1}',
                    ),
                  ),
                  const Icon(FLucideIcons.arrowRight),
                  Expanded(
                    child: FTextField(
                      control: .managed(controller: associations[i].answer),
                      hint: 'Réponse ${i + 1}',
                    ),
                  ),
                  RemoveRowButton(
                    semanticsLabel: 'Retirer l\'association ${i + 1}',
                    onPress: associations.length <= 2 ? null : () => draft.removeAt(i),
                  ),
                ],
              ),
            ),
          if (associations.length < AnswerDraft.kMaxRows)
            AddRowButton(
              label: 'Ajouter une association',
              onPress: draft.add,
            ),
        ],
      ),
    );
  }
}
