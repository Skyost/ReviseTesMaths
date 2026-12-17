import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/custom_questions/custom_questions.dart';
import 'package:revise_tes_maths/model/custom_questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/pages/custom_questions/editor/draft.dart';
import 'package:revise_tes_maths/pages/custom_questions/question_type.dart';
import 'package:revise_tes_maths/pages/questions/page.dart';
import 'package:revise_tes_maths/widgets/app_dialog.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/hint_text.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';

/// Allows the student to write or edit a question.
class CustomQuestionEditorPage extends ConsumerStatefulWidget {
  /// The route name.
  static const String routeName = '/custom/question';

  /// The deck id.
  final int deckId;

  /// The edited question, `null` to write a new one.
  final CustomQuestion? question;

  /// Creates a new custom question editor page instance.
  const CustomQuestionEditorPage({
    super.key,
    required this.deckId,
    this.question,
  });

  /// Opens the editor to write a question in the deck [deckId], or to change [question].
  static Future<void> push(BuildContext context, {required int deckId, CustomQuestion? question}) => Navigator.pushNamed(
    context,
    routeName,
    arguments: CustomQuestionEditorPage(deckId: deckId, question: question),
  );

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CustomQuestionEditorPageState();
}

/// The custom question editor page state.
class _CustomQuestionEditorPageState extends ConsumerState<CustomQuestionEditorPage> {
  /// The question type.
  late CustomQuestionType type = widget.question == null ? CustomQuestionType.choice : CustomQuestionType.of(widget.question!.question);

  /// The statement.
  late final TextEditingController text = TextEditingController(text: widget.question?.question.text)..addListener(onChanged);

  /// The optional worked solution.
  late final TextEditingController explanation = TextEditingController(text: widget.question?.question.explanation)..addListener(onChanged);

  /// The answer of each type. Switching types keeps what was written.
  late final Map<CustomQuestionType, AnswerDraft> drafts = {
    for (CustomQuestionType type in CustomQuestionType.values) type: type.createDraft(widget.question?.question)..addListener(onChanged),
  };

  /// The last validation error.
  String? error;

  /// The JSON of the question when the page was opened, to detect unsaved changes.
  late final Map<String, dynamic> initialJson;

  /// Whether an operation is in progress.
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    initialJson = _currentJson;
  }

  @override
  void dispose() {
    text.dispose();
    explanation.dispose();
    for (AnswerDraft draft in drafts.values) {
      draft.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !hasUnsavedChanges,
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop) {
        return;
      }
      bool discard = await showConfirmationDialog(
        context: context,
        title: const Text('Modifications non enregistrées'),
        body: const Text('Veux-tu quitter sans enregistrer cette question ?'),
        confirmLabel: 'Quitter',
        destructive: true,
      );
      if (discard && mounted) {
        setState(() => isLoading = true);
        Navigator.pop(this.context);
      }
    },
    child: AppScaffold(
      header: FHeader.nested(
        prefixes: [
          FHeaderAction.back(
            onPress: () => Navigator.maybePop(context),
          ),
        ],
        title: Text(widget.question == null ? 'Nouvelle question' : 'Modifier la question'),
        suffixes: [
          if (widget.question != null)
            FHeaderAction(
              icon: const Icon(FLucideIcons.trash2),
              semanticsLabel: 'Supprimer la question',
              onPress: isLoading ? null : delete,
            ),
        ],
      ),
      center: false,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
          child: FTileGroup(
            label: const Text('Type de question'),
            children: [
              for (CustomQuestionType value in CustomQuestionType.values)
                FTile(
                  prefix: FRadio(
                    value: type == value,
                    onChange: (_) => changeType(value),
                  ),
                  title: Text(value.label),
                  subtitle: Text(value.description, maxLines: 3),
                  suffix: Icon(value.icon),
                  onPress: () => changeType(value),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize),
          child: FTextField.multiline(
            control: .managed(controller: text),
            label: Text(type == CustomQuestionType.yesNo ? 'Affirmation' : 'Énoncé'),
            hint: type == CustomQuestionType.yesNo ? r'Ex. : $\sqrt{2}$ est un nombre rationnel.' : r'Ex. : Combien vaut $3^2$ ?',
            description: const Text(r'Écris les formules entre deux signes $, par exemple $\frac{1}{2}$.'),
            minLines: 2,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
          child: _Preview(text: text.text),
        ),
        drafts[type]!.buildFields(),
        Padding(
          padding: const EdgeInsets.only(top: kSeparatorSize, bottom: kSeparatorSize * 2),
          child: FTextField.multiline(
            control: .managed(controller: explanation),
            label: const Text('Correction (facultative)'),
            hint: 'Elle sera affichée avec la correction de la série.',
            minLines: 2,
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: kSeparatorSize),
            child: FAlert(
              title: const Text('Question incomplète'),
              subtitle: Text(error!),
              variant: .destructive,
            ),
          ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: kSeparatorSize,
          runSpacing: kSeparatorSize,
          children: [
            IntrinsicWidth(
              child: FButton(
                variant: .outline,
                prefix: const Icon(FLucideIcons.eye),
                onPress: isLoading ? null : tryQuestion,
                child: const Text('Essayer'),
              ),
            ),
            IntrinsicWidth(
              child: FButton(
                prefix: const Icon(FLucideIcons.check),
                onPress: isLoading ? null : save,
                child: const Text('Enregistrer'),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  /// Changes the question type. The fields of the other types are kept.
  void changeType(CustomQuestionType value) => setState(() {
    type = value;
    error = null;
  });

  /// Refreshes the preview and the unsaved changes state.
  void onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  /// Whether the question differs from the saved one.
  bool get hasUnsavedChanges => !isLoading && jsonEncode(_currentJson) != jsonEncode(initialJson);

  /// The JSON of the question being written, valid or not.
  Map<String, dynamic> get _currentJson => _toQuestion().toJson();

  /// Builds the question being written, valid or not.
  ChapterQuestion _toQuestion() => drafts[type]!.toQuestion(
    chapterId: CustomDeck.chapterIdOf(widget.deckId),
    text: text.text.trim(),
    explanation: explanation.text.trim().isEmpty ? null : explanation.text.trim(),
  );

  /// Validates the question and shows what is missing, if anything.
  ChapterQuestion? validate() {
    String? error = text.text.trim().isEmpty ? (type == CustomQuestionType.yesNo ? 'Écris l\'affirmation à juger.' : 'Écris l\'énoncé de la question.') : drafts[type]!.validate();
    setState(() => this.error = error);
    return error == null ? _toQuestion() : null;
  }

  /// Opens the question as in a real series, without saving it.
  void tryQuestion() {
    ChapterQuestion? question = validate();
    if (question == null) {
      return;
    }
    QuestionsPage.push(
      context,
      questions: [ChapterQuestionContext.custom(question)],
      preview: true,
      returnRouteName: CustomQuestionEditorPage.routeName,
    );
  }

  /// Saves the question and goes back to the deck.
  Future<void> save() async {
    ChapterQuestion? question = validate();
    if (question == null) {
      return;
    }
    setState(() => isLoading = true);
    CustomQuestionDao database = ref.read(customQuestionDaoProvider);
    if (widget.question == null) {
      await database.addQuestion(widget.deckId, question);
    } else {
      await database.updateQuestion(widget.question!.id, question);
    }
    if (mounted) {
      Navigator.pop(context);
    }
  }

  /// Deletes the question after confirmation.
  Future<void> delete() async {
    bool confirmed = await showConfirmationDialog(
      context: context,
      title: const Text('Supprimer la question ?'),
      body: const Text('Elle sera définitivement retirée de la série.'),
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    setState(() => isLoading = true);
    await ref.read(customQuestionDaoProvider).deleteQuestion(widget.question!.id);
    if (mounted) {
      Navigator.pop(context);
    }
  }
}

/// Shows the statement as it will appear, formulas included.
class _Preview extends StatelessWidget {
  /// The statement.
  final String text;

  /// Creates a new preview instance.
  const _Preview({
    required this.text,
  });

  @override
  Widget build(BuildContext context) => text.trim().isEmpty
      ? const SizedBox.shrink()
      : DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: context.theme.colors.border),
            borderRadius: context.theme.style.borderRadius.md,
            color: context.theme.colors.muted,
          ),
          child: Padding(
            padding: const EdgeInsets.all(kSeparatorSize),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: kSeparatorSize / 2,
              children: [
                const HintText(
                  'Aperçu',
                  small: true,
                ),
                QuestionTextWidget(text: text.trim(), textAlign: TextAlign.center),
              ],
            ),
          ),
        );
}
