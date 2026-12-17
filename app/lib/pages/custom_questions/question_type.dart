import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/pages/custom_questions/editor/association.dart';
import 'package:revise_tes_maths/pages/custom_questions/editor/choice.dart';
import 'package:revise_tes_maths/pages/custom_questions/editor/draft.dart';
import 'package:revise_tes_maths/pages/custom_questions/editor/input.dart';
import 'package:revise_tes_maths/pages/custom_questions/editor/yes_no.dart';

/// The kinds of questions a student can write.
enum CustomQuestionType {
  /// One or more correct choices.
  choice(
    label: 'Choix',
    description: 'Une ou plusieurs bonnes réponses parmi des propositions.',
    icon: FLucideIcons.listChecks,
  ),

  /// A short answer to type.
  input(
    label: 'Réponse à saisir',
    description: 'Un nombre, une fraction ou un mot à écrire.',
    icon: FLucideIcons.textCursorInput,
  ),

  /// A statement that is true or false.
  yesNo(
    label: 'Vrai ou faux',
    description: 'Une affirmation à juger.',
    icon: FLucideIcons.toggleLeft,
  ),

  /// Items to match with their answers.
  association(
    label: 'Association',
    description: 'Relier chaque élément à sa réponse.',
    icon: FLucideIcons.link,
  );

  /// The type name.
  final String label;

  /// A short explanation.
  final String description;

  /// The type icon.
  final IconData icon;

  /// Creates a new custom question type instance.
  const CustomQuestionType({
    required this.label,
    required this.description,
    required this.icon,
  });

  /// Returns the type of a question. The names match [ChapterQuestion.questionType].
  static CustomQuestionType of(ChapterQuestion question) => values.byName(question.questionType);

  /// Creates the answer fields of this type, filled with the [question] being edited if it has this type.
  AnswerDraft createDraft([ChapterQuestion? question]) => switch (this) {
    choice => ChoiceDraft(question is ChoiceQuestion ? question : null),
    input => InputDraft(question is InputQuestion ? question : null),
    yesNo => YesNoDraft(question is YesNoQuestion ? question : null),
    association => AssociationDraft(question is AssociationQuestion ? question : null),
  };
}
