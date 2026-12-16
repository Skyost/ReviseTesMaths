import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/custom_questions/custom_questions.dart';
import 'package:revise_tes_maths/model/custom_questions/database.dart';
import 'package:revise_tes_maths/pages/custom_questions/deck.dart';
import 'package:revise_tes_maths/widgets/app_dialog.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';

/// Lists the decks of questions written by the student.
class CustomDecksPage extends ConsumerWidget {
  /// The route name.
  static const String routeName = '/custom';

  /// Creates a new custom decks page instance.
  const CustomDecksPage({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    header: FHeader.nested(
      prefixes: [
        FHeaderAction.back(
          onPress: () => Navigator.pop(context),
        ),
      ],
      title: const Text('Questions personnalisées'),
    ),
    center: false,
    children: buildAppScaffoldChildrenFromAsyncValue(
      context: context,
      value: ref.watch(customDeckListProvider),
      builder: (context, decks) => [
        Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
          child: Text(
            decks.isEmpty
                ? 'Écris tes propres questions pour réviser ce que tu veux : une leçon, un contrôle à préparer, des formules à retenir… Commence par créer une série, puis ajoutes-y des questions.'
                : 'Choisis une série pour t\'entraîner ou pour modifier ses questions. Elles restent enregistrées sur cet appareil.',
            style: context.theme.typography.body.sm.copyWith(color: context.theme.colors.mutedForeground),
          ),
        ),
        if (decks.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
            child: FTileGroup(
              label: const Text('Mes séries'),
              children: [
                for (CustomDeck deck in decks)
                  FTile(
                    prefix: const Icon(FLucideIcons.folder),
                    title: Text(deck.name, softWrap: true, maxLines: 3),
                    subtitle: Text(questionCountText(deck.questionCount)),
                    suffix: const Icon(FLucideIcons.chevronRight),
                    onPress: () => Navigator.pushNamed(
                      context,
                      CustomDeckPage.routeName,
                      arguments: {CustomDeckPage.deckIdArgument: deck.id},
                    ),
                  ),
              ],
            ),
          ),
        FButton(
          prefix: const Icon(FLucideIcons.folderPlus),
          onPress: () => createDeck(context, ref),
          child: const Text('Nouvelle série'),
        ),
      ],
    ),
  );

  /// Asks for a name, creates the deck and opens it.
  Future<void> createDeck(BuildContext context, WidgetRef ref) async {
    String? name = await showTextInputDialog(
      context: context,
      title: const Text('Nouvelle série'),
      label: 'Nom de la série',
      confirmLabel: 'Créer',
      maxLength: CustomDeck.kMaxNameLength,
    );
    if (name == null) {
      return;
    }
    int id = await ref.read(customQuestionDatabaseProvider).createDeck(name);
    if (context.mounted) {
      Navigator.pushNamed(
        context,
        CustomDeckPage.routeName,
        arguments: {CustomDeckPage.deckIdArgument: id},
      );
    }
  }
}

/// Returns the number of questions in French, e.g. « 1 question ».
String questionCountText(int count) => switch (count) {
  0 => 'Aucune question',
  1 => '1 question',
  _ => '$count questions',
};
