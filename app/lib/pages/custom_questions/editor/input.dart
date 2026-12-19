import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/pages/custom_questions/editor/draft.dart';
import 'package:revise_tes_maths_questions/question.dart';

/// The expected answer of a question being written.
class InputDraft extends AnswerDraft {
  /// The expected answer.
  late final TextEditingController answer;

  /// Creates a new input draft, from the [question] being edited if any.
  InputDraft([InputQuestion? question]) {
    answer = textController(question?.answer);
  }

  @override
  String? validate() => answer.text.trim().isEmpty ? 'Écris la réponse attendue.' : null;

  @override
  ChapterQuestion toQuestion({required String chapterId, required String text, String? explanation}) => InputQuestion(
    chapterId: chapterId,
    text: text,
    explanation: explanation,
    answer: answer.text.trim(),
  );

  @override
  Widget buildFields() => FTextField(
    control: .managed(controller: answer),
    label: const Text('Réponse attendue'),
    hint: 'Ex. : 9',
    description: const Text('Pour un nombre, les écritures équivalentes sont acceptées : 0,5 ; 0.5 ou 1/2. Sinon, la réponse doit être écrite de la même façon, sans tenir compte des majuscules.'),
  );
}
