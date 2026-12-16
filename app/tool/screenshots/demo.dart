import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency/question.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/practice.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/settings/auto_refresh_current_grade.dart';
import 'package:revise_tes_maths/model/settings/enable_memorization_chips.dart';
import 'package:revise_tes_maths/model/settings/enable_scores.dart';
import 'package:revise_tes_maths/model/settings/show_intro.dart';
import 'package:revise_tes_maths/model/stats.dart';
import 'package:revise_tes_maths/pages/grades.dart';
import 'package:revise_tes_maths/pages/home.dart';
import 'package:revise_tes_maths/pages/questions/end.dart';
import 'package:revise_tes_maths/pages/questions/question_display.dart';
import 'package:revise_tes_maths/widgets/questions/answer.dart';
import 'package:vector_graphics_compiler/vector_graphics_compiler.dart' as vg;
import 'package:yaml/yaml.dart';

import 'campaign.dart';

/// Reads the local question bank without publishing it or opening a database.
class Demo {
  /// The available classes.
  late final List<Grade> grades = [
    for (final item in _metadata('../questions', 'grade.yaml'))
      Grade(
        id: item.id,
        name: item.data['name'],
        short: item.data['short'],
        chapters: [for (final chapter in _metadata('../questions/${item.id}', 'chapter.yaml')) chapter.id],
      ),
  ];

  /// The class selected on the home page.
  late final Grade grade = grades.singleWhere((grade) => grade.id == 'seconde');

  /// The chapters in course order.
  late final List<Chapter> chapters = [
    for (final item in _metadata('../questions/${grade.id}', 'chapter.yaml'))
      Chapter(
        gradeId: grade.id,
        id: item.id,
        name: item.data['name'],
        iconCodePoint: item.data['icon'],
        questions: const [],
      ),
  ];

  /// The real exercises used for the screenshots.
  late final InputQuestionContext figure = ChapterQuestionContext(_question('troisieme/fonctions/29')) as InputQuestionContext;
  late final AssociationQuestionContext pairs = _pairs();

  /// The result of a ten-question session with a single mistake.
  late final List<QuestionContext> questions = [
    _choice(),
    for (FluencyQuestion question in generateFluencyQuestions(const FluencyQuestionListSettings(count: 9, level: FluencyLevel.seconde), random: Random(17))) question.toContext(),
  ];

  /// The first answer is incorrect. All others use the expected result.
  late final List<Answer> answers = [
    const Answer<Set<int>>(object: {1}),
    for (NumericQuestionContext context in questions.whereType<NumericQuestionContext>()) Answer<String>(object: context.formattedAnswer, isCorrect: true),
  ];

  /// Reads and sorts a collection of grade or chapter files.
  static List<({String id, YamlMap data})> _metadata(String directory, String filename) {
    final items = [
      for (Directory entry in Directory(directory).listSync(followLinks: false).whereType<Directory>())
        if (File(path.join(entry.path, filename)).existsSync()) (id: path.basename(entry.path), data: loadYaml(File(path.join(entry.path, filename)).readAsStringSync()) as YamlMap),
    ];
    items.sort((a, b) {
      int order = (a.data['order'] as int? ?? 999).compareTo(b.data['order'] as int? ?? 999);
      return order == 0 ? a.id.compareTo(b.id) : order;
    });
    return items;
  }

  /// Compiles just the figure required by a prompt, using the same codec as the app.
  static ChapterQuestion _question(String id) {
    File file = File('../questions/$id.yaml');
    Map<String, dynamic> data = jsonDecode(jsonEncode(loadYaml(file.readAsStringSync())));
    if (data['figure'] case Map<String, dynamic> figure) {
      File svg = File(path.join(file.parent.path, figure['file']));
      figure['data'] = base64Encode(
        vg.encodeSvg(
          xml: svg.readAsStringSync(),
          debugName: svg.path,
          warningsAsErrors: true,
          enableMaskingOptimizer: false,
          enableClippingOptimizer: false,
          enableOverdrawOptimizer: false,
        ),
      );
    }
    YamlMap metadata = loadYaml(File(path.join(file.parent.path, 'chapter.yaml')).readAsStringSync());
    Chapter chapter = Chapter(
      gradeId: path.basename(file.parent.parent.path),
      id: path.basename(file.parent.path),
      name: metadata['name'],
      iconCodePoint: metadata['icon'],
      questions: [id],
    );
    return ChapterQuestion.fromJson(chapter, data)!;
  }

  /// Restores a fixed order after the normal random shuffle.
  static ChoiceQuestionContext _choice() {
    ChoiceQuestionContext context = ChapterQuestionContext(_question('seconde/calcul-litteral-equations/1')) as ChoiceQuestionContext;
    context.parsedChoices.setAll(0, context.question.choices);
    context.targetChoices!
      ..clear()
      ..addAll(context.question.answers!.map((index) => index - 1));
    return context;
  }

  /// Keeps the first match visible and the two remaining choices in reverse order.
  static AssociationQuestionContext _pairs() {
    AssociationQuestionContext context = ChapterQuestionContext(_question('quatrieme/probabilites/15')) as AssociationQuestionContext;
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
      chapterListProvider.overrideWithBuild((_, _) => chapters),
      statsProvider.overrideWithBuild((_, _) => Stats(lastSynchronizationDate: DateTime(2026, 9, 14), lastRevisionDate: DateTime(2026, 9, 15))),
      autoRefreshCurrentGradeSettingsEntryProvider.overrideWithBuild((_, _) => false),
      showIntroSettingsEntryProvider.overrideWithBuild((_, _) => false),
      enableScoresSettingsEntryProvider.overrideWithBuild((_, _) => true),
      enableMemorizationChipsSettingsEntryProvider.overrideWithBuild((_, _) => true),
      flameScoreProvider.overrideWithBuild((_, _) => const FlameScoreData(value: 7)),
      clapScoreProvider.overrideWithBuild((_, _) => const ClapScoreData(value: 128)),
      currentGradeMemorizationLevelProvider.overrideWithBuild(
        (_, _) => {
          for (int i = 0; i < chapters.length; i++)
            chapters[i].id: MemorizationLevel(
              gradeId: grade.id,
              chapterId: chapters[i].id,
              newRevisionDueDate: DateTime(i % 3 == 1 ? 2000 : 2100),
            ),
        },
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
        scene == Scene.figure ? figure : pairs,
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
