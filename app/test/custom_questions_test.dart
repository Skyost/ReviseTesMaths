import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revise_tes_maths/model/custom_questions/custom_questions.dart';
import 'package:revise_tes_maths/model/custom_questions/database.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths_questions/question.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase app;
  late CustomQuestionDao database;

  setUp(() {
    app = AppDatabase(executor: NativeDatabase.memory());
    database = app.customQuestionDao;
  });
  tearDown(() => app.close());

  test('decks are sorted and count their questions', () async {
    final int geometry = await database.createDeck('géométrie');
    final int algebra = await database.createDeck('Algèbre');
    await database.addQuestion(
      geometry,
      YesNoQuestion(chapterId: CustomDeck.chapterIdOf(geometry), text: 'Un carré est un rectangle.', answer: 'true'),
    );
    final List<CustomDeck> decks = await database.watchDecks().first;
    expect(decks.map((deck) => deck.name), ['Algèbre', 'géométrie']);
    expect(decks.map((deck) => deck.questionCount), [0, 1]);
    expect((await database.watchDeck(algebra).first)?.name, 'Algèbre');
  });

  test('questions keep every field after a round trip', () async {
    final int deck = await database.createDeck('Fractions');
    final String chapterId = CustomDeck.chapterIdOf(deck);
    final List<ChapterQuestion> written = [
      ChoiceQuestion(
        chapterId: chapterId,
        text: r'Combien vaut $\frac{1}{2} + \frac{1}{4}$ ?',
        choices: [r'$\frac{3}{4}$', r'$\frac{2}{6}$', '1'],
        answers: {1},
        explanation: 'On réduit au même dénominateur.',
      ),
      InputQuestion(chapterId: chapterId, text: 'Écris 0,5 sous forme de fraction.', answer: '1/2'),
      YesNoQuestion(chapterId: chapterId, text: r'$\frac{2}{4} = \frac{1}{2}$', answer: 'false'),
      AssociationQuestion(chapterId: chapterId, text: 'Associe chaque fraction à son écriture décimale.', associations: {'1/2': '0,5', '1/4': '0,25'}),
    ];
    for (final ChapterQuestion question in written) {
      await database.addQuestion(deck, question);
    }
    final List<CustomQuestion> read = await database.listQuestions(deck);
    expect([for (final CustomQuestion question in read) question.question.toJson()], [for (final ChapterQuestion question in written) question.toJson()]);
    expect(read.every((question) => question.question.chapterId == chapterId), isTrue);

    final InputQuestionContext context = ChapterQuestionContext.custom(read[1].question) as InputQuestionContext;
    expect(context.verify('0,5'), isTrue);
    expect(read.map((entry) => ChapterQuestionContext.custom(entry.question).parsedText), written.map((question) => question.text));
  });

  test('LaTeX groups and double braces in a saved question are literal', () async {
    final int deck = await database.createDeck('Calcul littéral');
    const formula = r'$\frac{{x+1}}{2}$';
    await database.addQuestion(deck, InputQuestion(chapterId: CustomDeck.chapterIdOf(deck), text: formula, answer: '{{1+1}}', explanation: formula));
    final context = ChapterQuestionContext.custom((await database.listQuestions(deck)).single.question) as InputQuestionContext;
    expect(context.parsedText, formula);
    expect(context.explanation, formula);
    expect(context.verify('{{1+1}}'), isTrue);
    expect(context.verify('2'), isFalse);
  });

  test('editing and deleting', () async {
    final int deck = await database.createDeck('Brouillon');
    final String chapterId = CustomDeck.chapterIdOf(deck);
    final int id = await database.addQuestion(deck, InputQuestion(chapterId: chapterId, text: '2 + 2 ?', answer: '5'));
    await database.updateQuestion(id, InputQuestion(chapterId: chapterId, text: '2 + 2 ?', answer: '4'));
    expect((await database.getQuestion(id))?.question, isA<InputQuestion>().having((question) => question.answer, 'answer', '4'));
    await database.renameDeck(deck, 'Calculs');
    expect((await database.watchDeck(deck).first)?.name, 'Calculs');
    await database.deleteDeck(deck);
    expect(await database.watchDecks().first, isEmpty);
    expect(await database.getQuestion(id), isNull);
  });
}
