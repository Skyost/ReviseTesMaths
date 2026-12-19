import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/question.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/settings/settings.dart';
import 'package:revise_tes_maths/model/stats.dart';
import 'package:revise_tes_maths/pages/grades.dart';
import 'package:revise_tes_maths/pages/home.dart';
import 'package:revise_tes_maths/pages/questions/end.dart';
import 'package:revise_tes_maths/pages/questions/question_display.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:revise_tes_maths_questions/compiler.dart';
import 'package:revise_tes_maths_questions/question.dart';
import 'package:yaml/yaml.dart';

import 'campaign.dart';

/// Reads the local question bank without publishing it or opening a database.
class Demo {
  /// The available classes.
  late final List<Grade> grades = [
    for (final item in _metadata('../questions/donnees/classes', 'grade.yaml'))
      if (item.data['listed'] != false)
        Grade(
          id: item.id,
          name: item.data['name'] as String,
          short: item.data['short'] as String,
          chapters: [for (final chapter in _metadata(_folder(item.id), 'chapter.yaml')) chapter.id],
        ),
  ];

  /// The class selected on the home page.
  late final Grade grade = grades.singleWhere((grade) => grade.id == 'seconde');

  /// The chapters in course order.
  late final List<Chapter> chapters = _chapters(grade.id);

  /// The fluency levels.
  late final List<Chapter> fluencyLevels = _chapters(kFluencyGradeId);

  /// The mental calculation exercises.
  late final List<ChapterQuestion> mentalCalculation = [
    for (final String chapterId in [for (final Operation operation in Operation.values) operation.name, 'chains']) _question('$kMentalCalculationGradeId/$chapterId/1'),
  ];

  /// The real exercises used for the screenshots.
  late final InputQuestionContext figure = _context('troisieme/fonctions/29');
  late final ChoiceQuestionContext choice = _choice();
  late final AssociationQuestionContext pairs = _pairs();

  /// The result of a ten-question session with a single mistake.
  late final List<QuestionContext<Object?>> questions = [
    choice,
    ...generateFluencyQuestions(
      [
        for (final File file in Directory('${_folder(kFluencyGradeId)}/seconde').listSync().whereType<File>().toList()..sort((a, b) => a.path.compareTo(b.path)))
          if (path.extension(file.path) == '.yaml' && path.basename(file.path) != 'chapter.yaml') _question('$kFluencyGradeId/seconde/${path.basenameWithoutExtension(file.path)}'),
        // The answers below are typed numbers.
      ].whereType<InputQuestion>().toList(),
      count: 9,
      random: Random(17),
    ),
  ];

  /// The first answer is incorrect. All others use the expected result.
  late final List<Answer<Object?>> answers = [
    Answer<Set<int>>(object: {choice.parsedChoices.asMap().keys.firstWhere((index) => !choice.targetChoices.contains(index))}),
    for (final TypedAnswerContext context in questions.whereType<TypedAnswerContext>()) Answer<String>(object: context.expectedAnswer, isCorrect: true),
  ];

  /// Reads and sorts a collection of grade or chapter files.
  static List<({String id, YamlMap data})> _metadata(String directory, String filename) {
    final List<({YamlMap data, String id})> items = [
      for (final Directory entry in Directory(directory).listSync(followLinks: false).whereType<Directory>())
        if (File(path.join(entry.path, filename)).existsSync()) (id: path.basename(entry.path), data: loadYaml(File(path.join(entry.path, filename)).readAsStringSync()) as YamlMap),
    ];
    items.sort((a, b) {
      final int order = (a.data['order'] as int? ?? 999).compareTo(b.data['order'] as int? ?? 999);
      return order == 0 ? a.id.compareTo(b.id) : order;
    });
    return items;
  }

  /// Reads the chapters of a grade in course order.
  static List<Chapter> _chapters(String gradeId) => [
    for (final item in _metadata(_folder(gradeId), 'chapter.yaml'))
      Chapter(
        gradeId: gradeId,
        id: item.id,
        name: item.data['name'] as String,
        iconCodePoint: item.data['icon'] as int,
        description: item.data['description'] as String?,
      ),
  ];

  /// Returns the folder of a grade, or of the exercises shared by all grades.
  static String _folder(String gradeId) => Directory('../questions/donnees/classes/$gradeId').existsSync() ? '../questions/donnees/classes/$gradeId' : '../questions/donnees/entrainement/$gradeId';

  /// Reads a question with the compiler of the question bank, figure included.
  /// The [id] starts with the grade, such as `troisieme/fonctions/29`.
  static ChapterQuestion _question(String id) {
    final int separator = id.indexOf('/');
    final File file = File('${_folder(id.substring(0, separator))}${id.substring(separator)}.yaml');
    return ChapterQuestion.fromJson(path.basename(file.parent.path), readQuestion(file))!;
  }

  /// Identify the exercise to replace when the bank changes a question type.
  static T _context<T extends ChapterQuestionContext<Object?>>(String id) {
    final ChapterQuestionContext<Object?> context = ChapterQuestionContext(_question(id));
    if (context is! T) {
      throw FormatException('Exercice $id incompatible avec cette capture (${context.runtimeType} au lieu de $T).');
    }
    return context;
  }

  /// Restores a fixed order after the normal random shuffle.
  static ChoiceQuestionContext _choice() {
    final ChoiceQuestionContext context = _context('seconde/calcul-litteral-equations/8');
    context.parsedChoices.setAll(0, context.question.choices);
    context.targetChoices
      ..clear()
      ..addAll(context.question.answers.map((index) => index - 1));
    return context;
  }

  /// Keeps the first match visible and the two remaining choices in reverse order.
  static AssociationQuestionContext _pairs() {
    final AssociationQuestionContext context = _context('quatrieme/probabilites/15');
    context.parsedQuestions.setAll(0, context.question.associations.keys);
    context.parsedAnswers.setAll(0, context.question.associations.values.toList().reversed);
    for (int i = 0; i < context.parsedQuestions.length; i++) {
      context.targetAssociations[i] = context.parsedAnswers.length - 1 - i;
    }
    return context;
  }

  /// Isolates all progress, scores and synchronization settings from the user's data.
  Widget scope(Widget child) => ProviderScope(
    overrides: [
      gradeListProvider.overrideWithBuild((_, _) => grades),
      currentGradeProvider.overrideWithBuild((_, _) => grade),
      chapterListProvider.overrideWith((_) => Stream.value(chapters)),
      fluencyLevelListProvider.overrideWith((_) => Stream.value(fluencyLevels)),
      mentalCalculationExercisesProvider.overrideWith((_) => mentalCalculation),
      statsProvider.overrideWithBuild((_, _) => Stats(lastSynchronizationDate: DateTime(2026, 9, 14), lastRevisionDate: DateTime(2026, 9, 15))),
      autoRefreshCurrentGradeSettingsEntryProvider.overrideWithBuild((_, _) => false),
      showIntroSettingsEntryProvider.overrideWithBuild((_, _) => false),
      enableScoresSettingsEntryProvider.overrideWithBuild((_, _) => true),
      enableMemorizationChipsSettingsEntryProvider.overrideWithBuild((_, _) => true),
      flameScoreProvider.overrideWithBuild((_, _) => const FlameScoreData(value: 7)),
      clapScoreProvider.overrideWithBuild((_, _) => const ClapScoreData(value: 128)),
      currentGradeMemorizationLevelProvider.overrideWithBuild(
        (_, _) => Stream.value({
          for (int i = 0; i < chapters.length; i++)
            chapters[i].id: MemorizationLevel(
              gradeId: grade.id,
              chapterId: chapters[i].id,
              newRevisionDueDate: DateTime(i % 3 == 1 ? 2000 : 2100),
            ),
        }),
      ),
    ],
    child: child,
  );

  /// Builds the real application page associated with a scene.
  Widget page(Scene scene) => switch (scene) {
    Scene.home || Scene.mental || Scene.fluency => const HomePage(),
    Scene.grades => const GradePickerPage(),
    Scene.figure || Scene.pairs => QuestionDisplay(
      questions: [
        ...questions.take(2),
        if (scene == Scene.figure) figure else pairs,
        ...questions.skip(3),
      ],
      answers: answers.take(2).toList(),
      onCancel: () {},
      onAnswerSubmitted: (_) {},
    ),
    Scene.correction || Scene.score => EndOfQuestions(
      questions: questions,
      answers: answers,
      duration: const Duration(minutes: 2, seconds: 18),
      onDone: () {},
    ),
  };
}
