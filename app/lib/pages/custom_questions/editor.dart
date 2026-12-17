import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/custom_questions/custom_questions.dart';
import 'package:revise_tes_maths/model/custom_questions/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/pages/custom_questions/deck.dart';
import 'package:revise_tes_maths/pages/questions/page.dart';
import 'package:revise_tes_maths/widgets/app_dialog.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/questions/text.dart';

/// Allows the student to write or edit a question.
class CustomQuestionEditorPage extends ConsumerStatefulWidget {
  /// The route name.
  static const String routeName = '/custom/question';

  /// The deck id argument.
  static const String deckIdArgument = 'deckId';

  /// The edited question argument.
  static const String questionArgument = 'question';

  /// The maximum number of choices or associations.
  static const int kMaxItems = 8;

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
  late final TextEditingController text = TextEditingController(text: widget.question?.question.text);

  /// The optional worked solution.
  late final TextEditingController explanation = TextEditingController(text: widget.question?.question.explanation);

  /// The choices, with whether each one is correct.
  final List<({TextEditingController controller, bool correct})> choices = [];

  /// The expected typed answer.
  final TextEditingController answer = TextEditingController();

  /// The expected true or false answer.
  bool yesNoAnswer = true;

  /// The items to match with their answers.
  final List<({TextEditingController item, TextEditingController answer})> associations = [];

  /// The last validation error.
  String? error;

  /// The JSON of the question when the page was opened, to detect unsaved changes.
  Map<String, dynamic>? initialJson;

  /// Whether an operation is in progress.
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    switch (widget.question?.question) {
      case ChoiceQuestion(choices: final questionChoices, :final answers):
        for (int i = 0; i < questionChoices.length; i++) {
          choices.add((controller: TextEditingController(text: questionChoices[i]), correct: answers.contains(i + 1)));
        }
      case InputQuestion(answer: final questionAnswer):
        answer.text = questionAnswer;
      case YesNoQuestion(answer: final questionAnswer):
        yesNoAnswer = questionAnswer != 'false';
      case AssociationQuestion(associations: final questionAssociations):
        for (MapEntry<String, String> entry in questionAssociations.entries) {
          associations.add((item: TextEditingController(text: entry.key), answer: TextEditingController(text: entry.value)));
        }
      case null:
        break;
    }
    while (choices.length < 2) {
      choices.add((controller: TextEditingController(), correct: choices.isEmpty));
    }
    while (associations.length < 2) {
      associations.add((item: TextEditingController(), answer: TextEditingController()));
    }
    initialJson = _currentJson;
  }

  @override
  void dispose() {
    text.dispose();
    explanation.dispose();
    answer.dispose();
    for (final choice in choices) {
      choice.controller.dispose();
    }
    for (final association in associations) {
      association.item.dispose();
      association.answer.dispose();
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
            control: .managed(controller: text, onChange: (_) => onChanged()),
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
        ...buildAnswerFields(),
        Padding(
          padding: const EdgeInsets.only(top: kSeparatorSize, bottom: kSeparatorSize * 2),
          child: FTextField.multiline(
            control: .managed(controller: explanation, onChange: (_) => onChanged()),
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

  /// Builds the fields specific to the question type.
  List<Widget> buildAnswerFields() => switch (type) {
    CustomQuestionType.choice => [
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize),
        child: Text(
          'Propositions',
          style: context.theme.typography.body.md.copyWith(fontWeight: FontWeight.w600, color: context.theme.colors.foreground),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize),
        child: Text(
          'Coche la ou les bonnes réponses. Les propositions seront mélangées.',
          style: context.theme.typography.body.sm.copyWith(color: context.theme.colors.mutedForeground),
        ),
      ),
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
                onChange: (value) => setState(() {
                  choices[i] = (controller: choices[i].controller, correct: value);
                  onChanged();
                }),
              ),
              Expanded(
                child: FTextField(
                  control: .managed(controller: choices[i].controller, onChange: (_) => onChanged()),
                  hint: 'Proposition ${i + 1}',
                ),
              ),
              _RemoveButton(
                semanticsLabel: 'Retirer la proposition ${i + 1}',
                onPress: choices.length <= 2
                    ? null
                    : () => setState(() {
                        choices.removeAt(i).controller.dispose();
                        onChanged();
                      }),
              ),
            ],
          ),
        ),
      if (choices.length < CustomQuestionEditorPage.kMaxItems)
        _AddButton(
          label: 'Ajouter une proposition',
          onPress: () => setState(() => choices.add((controller: TextEditingController(), correct: false))),
        ),
    ],
    CustomQuestionType.input => [
      FTextField(
        control: .managed(controller: answer, onChange: (_) => onChanged()),
        label: const Text('Réponse attendue'),
        hint: 'Ex. : 9',
        description: const Text('Pour un nombre, les écritures équivalentes sont acceptées : 0,5 ; 0.5 ou 1/2. Sinon, la réponse doit être écrite exactement de la même façon.'),
      ),
    ],
    CustomQuestionType.yesNo => [
      FTileGroup(
        label: const Text('Cette affirmation est…'),
        children: [
          for (bool value in [true, false])
            FTile(
              prefix: FRadio(
                value: yesNoAnswer == value,
                onChange: (_) => setState(() {
                  yesNoAnswer = value;
                  onChanged();
                }),
              ),
              title: Text(value ? 'Vraie' : 'Fausse'),
              onPress: () => setState(() {
                yesNoAnswer = value;
                onChanged();
              }),
            ),
        ],
      ),
    ],
    CustomQuestionType.association => [
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize),
        child: Text(
          'Associations',
          style: context.theme.typography.body.md.copyWith(fontWeight: FontWeight.w600, color: context.theme.colors.foreground),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize),
        child: Text(
          'Écris chaque élément et la réponse qui lui correspond. Les deux colonnes seront mélangées.',
          style: context.theme.typography.body.sm.copyWith(color: context.theme.colors.mutedForeground),
        ),
      ),
      for (int i = 0; i < associations.length; i++)
        Padding(
          key: ObjectKey(associations[i].item),
          padding: const EdgeInsets.only(bottom: kSeparatorSize),
          child: Row(
            spacing: kSeparatorSize / 2,
            children: [
              Expanded(
                child: FTextField(
                  control: .managed(controller: associations[i].item, onChange: (_) => onChanged()),
                  hint: 'Élément ${i + 1}',
                ),
              ),
              const Icon(FLucideIcons.arrowRight),
              Expanded(
                child: FTextField(
                  control: .managed(controller: associations[i].answer, onChange: (_) => onChanged()),
                  hint: 'Réponse ${i + 1}',
                ),
              ),
              _RemoveButton(
                semanticsLabel: 'Retirer l\'association ${i + 1}',
                onPress: associations.length <= 2
                    ? null
                    : () => setState(() {
                        final removed = associations.removeAt(i);
                        removed.item.dispose();
                        removed.answer.dispose();
                        onChanged();
                      }),
              ),
            ],
          ),
        ),
      if (associations.length < CustomQuestionEditorPage.kMaxItems)
        _AddButton(
          label: 'Ajouter une association',
          onPress: () => setState(() => associations.add((item: TextEditingController(), answer: TextEditingController()))),
        ),
    ],
  };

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
  bool get hasUnsavedChanges => !isLoading && !mapEquals(_jsonEncodable(_currentJson), _jsonEncodable(initialJson));

  /// The JSON of the question being written, valid or not.
  Map<String, dynamic>? get _currentJson => buildQuestion(validate: false).question?.toJson();

  /// Flattens the nested lists and maps so that [mapEquals] can compare them.
  Map<String, String>? _jsonEncodable(Map<String, dynamic>? json) => json?.map((key, value) => MapEntry(key, value.toString()));

  /// Builds the question, or explains what is missing.
  ({ChapterQuestion? question, String? error}) buildQuestion({bool validate = true}) {
    String chapterId = CustomDeck.chapterIdOf(widget.deckId);
    String statement = text.text.trim();
    String? solution = explanation.text.trim().isEmpty ? null : explanation.text.trim();
    if (validate && statement.isEmpty) {
      return (question: null, error: type == CustomQuestionType.yesNo ? 'Écris l\'affirmation à juger.' : 'Écris l\'énoncé de la question.');
    }
    switch (type) {
      case CustomQuestionType.choice:
        List<({String text, bool correct})> filled = [
          for (final choice in choices)
            if (choice.controller.text.trim().isNotEmpty) (text: choice.controller.text.trim(), correct: choice.correct),
        ];
        if (validate) {
          if (filled.length < 2) {
            return (question: null, error: 'Écris au moins deux propositions.');
          }
          if (!filled.any((choice) => choice.correct)) {
            return (question: null, error: 'Coche au moins une bonne réponse.');
          }
          if (filled.map((choice) => choice.text).toSet().length != filled.length) {
            return (question: null, error: 'Deux propositions sont identiques.');
          }
        }
        return (
          question: ChoiceQuestion(
            chapterId: chapterId,
            text: statement,
            explanation: solution,
            choices: [for (final choice in filled) choice.text],
            answers: {
              for (int i = 0; i < filled.length; i++)
                if (filled[i].correct) i + 1,
            },
          ),
          error: null,
        );
      case CustomQuestionType.input:
        if (validate && answer.text.trim().isEmpty) {
          return (question: null, error: 'Écris la réponse attendue.');
        }
        return (
          question: InputQuestion(
            chapterId: chapterId,
            text: statement,
            explanation: solution,
            answer: answer.text.trim(),
          ),
          error: null,
        );
      case CustomQuestionType.yesNo:
        return (
          question: YesNoQuestion(
            chapterId: chapterId,
            text: statement,
            explanation: solution,
            answer: yesNoAnswer.toString(),
          ),
          error: null,
        );
      case CustomQuestionType.association:
        List<({String item, String answer})> filled = [
          for (final association in associations)
            if (association.item.text.trim().isNotEmpty || association.answer.text.trim().isNotEmpty) (item: association.item.text.trim(), answer: association.answer.text.trim()),
        ];
        if (validate) {
          if (filled.any((association) => association.item.isEmpty || association.answer.isEmpty)) {
            return (question: null, error: 'Chaque élément doit avoir sa réponse.');
          }
          if (filled.length < 2) {
            return (question: null, error: 'Écris au moins deux associations.');
          }
          if (filled.map((association) => association.item).toSet().length != filled.length) {
            return (question: null, error: 'Deux éléments sont identiques.');
          }
          if (filled.map((association) => association.answer).toSet().length != filled.length) {
            return (question: null, error: 'Chaque élément doit avoir une réponse différente.');
          }
        }
        return (
          question: AssociationQuestion(
            chapterId: chapterId,
            text: statement,
            explanation: solution,
            associations: {
              for (final association in filled) association.item: association.answer,
            },
          ),
          error: null,
        );
    }
  }

  /// Validates the question and shows what is missing, if anything.
  ChapterQuestion? validate() {
    final result = buildQuestion();
    setState(() => error = result.error);
    return result.question;
  }

  /// Opens the question as in a real series, without saving it.
  void tryQuestion() {
    ChapterQuestion? question = validate();
    if (question == null) {
      return;
    }
    QuestionsPage.push(
      context,
      questions: [ChapterQuestionContext(question)],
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
                Text(
                  'Aperçu',
                  style: context.theme.typography.body.xs.copyWith(color: context.theme.colors.mutedForeground),
                ),
                QuestionTextWidget(text: text.trim(), textAlign: TextAlign.center),
              ],
            ),
          ),
        );
}

/// A button that removes a row.
class _RemoveButton extends StatelessWidget {
  /// The accessibility label.
  final String semanticsLabel;

  /// Triggered when pressed, `null` to disable.
  final VoidCallback? onPress;

  /// Creates a new remove button instance.
  const _RemoveButton({
    required this.semanticsLabel,
    required this.onPress,
  });

  @override
  Widget build(BuildContext context) => FButton.icon(
    variant: .ghost,
    semanticsLabel: semanticsLabel,
    onPress: onPress,
    child: const Icon(FLucideIcons.x),
  );
}

/// A button that adds a row.
class _AddButton extends StatelessWidget {
  /// The button label.
  final String label;

  /// Triggered when pressed.
  final VoidCallback onPress;

  /// Creates a new add button instance.
  const _AddButton({
    required this.label,
    required this.onPress,
  });

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: IntrinsicWidth(
      child: FButton(
        variant: .ghost,
        prefix: const Icon(FLucideIcons.plus),
        onPress: onPress,
        child: Text(label),
      ),
    ),
  );
}
