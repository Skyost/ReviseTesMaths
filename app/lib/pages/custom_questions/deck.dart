import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/custom_questions/custom_questions.dart';
import 'package:revise_tes_maths/model/custom_questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/pool.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/settings.dart';
import 'package:revise_tes_maths/pages/custom_questions/decks.dart';
import 'package:revise_tes_maths/pages/custom_questions/editor.dart';
import 'package:revise_tes_maths/pages/questions/page.dart';
import 'package:revise_tes_maths/pages/questions/settings.dart';
import 'package:revise_tes_maths/widgets/app_dialog.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';

/// Shows the questions of a deck and allows to train on them.
class CustomDeckPage extends ConsumerWidget {
  /// The route name.
  static const String routeName = '/custom/deck';

  /// The deck id argument.
  static const String deckIdArgument = 'deckId';

  /// The deck id.
  final int deckId;

  /// Creates a new custom deck page instance.
  const CustomDeckPage({
    super.key,
    required this.deckId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    CustomDeck? deck = ref.watch(customDeckProvider(deckId)).value;
    return AppScaffold(
      header: FHeader.nested(
        prefixes: [
          FHeaderAction.back(
            onPress: () => Navigator.pop(context),
          ),
        ],
        title: Text(deck?.name ?? 'Série', maxLines: 2),
        suffixes: [
          if (deck != null) ...[
            FHeaderAction(
              icon: const Icon(FLucideIcons.pencil),
              semanticsLabel: 'Renommer la série',
              onPress: () => renameDeck(context, ref, deck),
            ),
            FHeaderAction(
              icon: const Icon(FLucideIcons.trash2),
              semanticsLabel: 'Supprimer la série',
              onPress: () => deleteDeck(context, ref, deck),
            ),
          ],
        ],
      ),
      center: false,
      children: buildAppScaffoldChildrenFromAsyncValue(
        context: context,
        value: ref.watch(customQuestionListProvider(deckId)),
        builder: (context, questions) => [
          Padding(
            padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
            child: Wrap(
              spacing: kSeparatorSize,
              runSpacing: kSeparatorSize,
              alignment: WrapAlignment.center,
              children: [
                IntrinsicWidth(
                  child: FButton(
                    prefix: const Icon(FLucideIcons.play),
                    onPress: questions.isEmpty ? null : () => train(context, questions),
                    child: const Text('S\'entraîner'),
                  ),
                ),
                IntrinsicWidth(
                  child: FButton(
                    variant: .outline,
                    prefix: const Icon(FLucideIcons.plus),
                    onPress: () => Navigator.pushNamed(
                      context,
                      CustomQuestionEditorPage.routeName,
                      arguments: {CustomQuestionEditorPage.deckIdArgument: deckId},
                    ),
                    child: const Text('Ajouter une question'),
                  ),
                ),
              ],
            ),
          ),
          if (questions.isEmpty)
            Text(
              'Cette série ne contient pas encore de question. Ajoutes-en une pour commencer : questions à choix, réponse à saisir, vrai ou faux et associations sont possibles.',
              style: context.theme.typography.body.sm.copyWith(color: context.theme.colors.mutedForeground),
              textAlign: TextAlign.center,
            )
          else
            FTileGroup(
              label: Text(questionCountText(questions.length)),
              children: [
                for (CustomQuestion question in questions)
                  FTile(
                    prefix: Icon(CustomQuestionType.of(question.question).icon),
                    title: QuestionTextWidget(text: question.question.text),
                    subtitle: Text(CustomQuestionType.of(question.question).label),
                    suffix: const Icon(FLucideIcons.chevronRight),
                    onPress: () => Navigator.pushNamed(
                      context,
                      CustomQuestionEditorPage.routeName,
                      arguments: {
                        CustomQuestionEditorPage.deckIdArgument: deckId,
                        CustomQuestionEditorPage.questionArgument: question,
                      },
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  /// Configures a series and starts it. Students come back here once it is over.
  Future<void> train(BuildContext context, List<CustomQuestion> questions) async {
    QuestionListSettings? settings = await QuestionListSettingsSheet.configure<QuestionListSettings>(
      context,
      maxQuestionCount: questions.length,
      settings: QuestionListSettings(count: math.min(questions.length, QuestionListSettings.kDefaultCount)),
    );
    if (settings == null || !context.mounted) {
      return;
    }
    Navigator.pushNamed(
      context,
      QuestionsPage.routeName,
      arguments: {
        QuestionsPage.questionsArgument: [for (CustomQuestion question in questions) question.question].prepare(count: settings.count),
        QuestionsPage.enableCounterArgument: settings.chronometer,
        QuestionsPage.returnRouteNameArgument: routeName,
      },
    );
  }

  /// Asks for a new name.
  Future<void> renameDeck(BuildContext context, WidgetRef ref, CustomDeck deck) async {
    String? name = await showTextInputDialog(
      context: context,
      title: const Text('Renommer la série'),
      label: 'Nom de la série',
      initialValue: deck.name,
      confirmLabel: 'Renommer',
      maxLength: CustomDeck.kMaxNameLength,
    );
    if (name != null) {
      await ref.read(customQuestionDatabaseProvider).renameDeck(deck.id, name);
    }
  }

  /// Deletes the deck after confirmation.
  Future<void> deleteDeck(BuildContext context, WidgetRef ref, CustomDeck deck) async {
    bool confirmed = await showConfirmationDialog(
      context: context,
      title: const Text('Supprimer la série ?'),
      body: Text('« ${deck.name} » et ses ${questionCountText(deck.questionCount).toLowerCase()} seront définitivement supprimées.'),
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    Navigator.pop(context);
    await ref.read(customQuestionDatabaseProvider).deleteDeck(deck.id);
  }
}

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

  /// Returns the type of a question.
  static CustomQuestionType of(ChapterQuestion question) => switch (question) {
    ChoiceQuestion() => choice,
    InputQuestion() => input,
    YesNoQuestion() => yesNo,
    AssociationQuestion() => association,
  };
}
