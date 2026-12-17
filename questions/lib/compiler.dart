/// Reads, validates and compiles the YAML question bank.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as path;
import 'package:revise_tes_maths_questions/question.dart';
import 'package:revise_tes_maths_questions/template.dart';
import 'package:vector_graphics_compiler/vector_graphics_compiler.dart' as vg;
import 'package:yaml/yaml.dart';

/// The number of draws checked for each question with variable data.
const int kCheckedDraws = 200;

/// Compiles the grades found in the [sources] folders into the API documents, keyed by path.
///
/// Each grade gives an `index.json` and a complete `bundle.json`. The grades
/// whose `grade.yaml` sets `listed: false`, such as the fluency exercises,
/// are not listed in the main `index.json`.
Map<String, String> compileQuestionBank(List<Directory> sources) {
  final documents = <String, String>{};
  final order = <String, int>{};

  /// Sorts grades and chapters by course order, then by path.
  int compare(String a, String b) {
    final result = (order[a] ?? 1000).compareTo(order[b] ?? 1000);
    return result != 0 ? result : a.compareTo(b);
  }

  final grades = <String>[];
  final gradeIds = <String>{};
  // The app stores the questions of a grade and the unlisted exercises together.
  final listedChapters = <String>{};
  final unlistedChapters = <String>{};
  for (final grade in [
    for (final source in sources) ..._entries<Directory>(source),
  ]) {
    final gradeFile = File(path.join(grade.path, 'grade.yaml'));
    if (!gradeFile.existsSync()) {
      continue;
    }

    final gradeId = path.basename(grade.path);
    if (!gradeIds.add(gradeId)) {
      throw FormatException('The grade $gradeId appears twice.');
    }
    final chapters = <String, Map<String, Object>>{};
    for (final chapter in _entries<Directory>(grade)) {
      final chapterFile = File(path.join(chapter.path, 'chapter.yaml'));
      if (!chapterFile.existsSync()) {
        continue;
      }

      final chapterId = path.basename(chapter.path);
      final chapterPath = '$gradeId/$chapterId';
      final questions = <String, Map<String, dynamic>>{};
      final prompts = <String>{};
      for (final file in _entries<File>(chapter)) {
        if (file.path == chapterFile.path || !file.path.endsWith('.yaml')) {
          continue;
        }
        final name = path.basenameWithoutExtension(file.path);
        if (name == 'index') {
          throw FormatException('Reserved question name: ${file.path}');
        }
        final question = readQuestion(file);
        if (!prompts.add(question['text'])) {
          throw FormatException('Duplicate prompt in ${file.path}');
        }
        final questionPath = '$chapterPath/$name.json';
        documents[questionPath] = jsonEncode(question);
        questions['/$questionPath'] = question;
      }

      if (questions.isEmpty) {
        throw FormatException('No questions found in ${chapter.path}');
      }
      final data = _readYaml(chapterFile);
      if (data['name'] is! String ||
          data['icon'] is! int ||
          (data.containsKey('description') && data['description'] is! String)) {
        throw FormatException(
          'Expected a chapter name and icon in ${chapterFile.path}',
        );
      }
      final chapterData = <String, Object>{
        'id': chapterId,
        'name': data['name'],
        'icon': data['icon'],
        if (data['description'] case final String description)
          'description': description,
        'questions': questions.keys.toList(),
      };
      documents['$chapterPath/index.json'] = jsonEncode(chapterData);
      order['/$chapterPath'] = data['order'] ?? 1000;
      chapters['/$chapterPath'] = {
        ...chapterData,
        'content': questions.values.toList(),
      };
    }

    if (chapters.isEmpty) {
      throw FormatException('No chapters found in ${grade.path}');
    }
    final data = _readYaml(gradeFile);
    if (data['name'] is! String ||
        data['short'] is! String ||
        (data.containsKey('listed') && data['listed'] is! bool)) {
      throw FormatException(
        'Expected a grade name and short name in ${gradeFile.path}',
      );
    }
    final chapterPaths = chapters.keys.toList()..sort(compare);
    final gradeData = {
      'id': gradeId,
      'name': data['name'],
      'short': data['short'],
      'chapters': chapterPaths,
    };
    documents['$gradeId/index.json'] = jsonEncode(gradeData);
    // Keep individual v1 documents for existing clients. The application can
    // fetch a complete, consistent grade in a single request.
    documents['$gradeId/bundle.json'] = jsonEncode({
      ...gradeData,
      'content': [for (final key in chapterPaths) chapters[key]],
    });
    order['/$gradeId'] = data['order'] ?? 1000;
    if (data['listed'] == false) {
      unlistedChapters.addAll(
        chapters.values.map((chapter) => chapter['id'] as String),
      );
    } else {
      listedChapters.addAll(
        chapters.values.map((chapter) => chapter['id'] as String),
      );
      grades.add('/$gradeId');
    }
  }

  if (grades.isEmpty) {
    throw FormatException(
      'No grades found in ${sources.map((source) => source.path).join(', ')}',
    );
  }
  final shared = listedChapters.intersection(unlistedChapters);
  if (shared.isNotEmpty) {
    throw FormatException('Unlisted chapters reuse the ids $shared');
  }
  documents['index.json'] = jsonEncode(grades..sort(compare));
  return documents;
}

/// Counts the individual question documents among compiled [documents].
int countQuestions(Map<String, String> documents) => documents.keys
    .where((key) => key.split('/').length == 3 && !key.endsWith('/index.json'))
    .length;

/// Reads a question, checks it and embeds its figure.
/// The version tells older apps which questions they can display.
Map<String, dynamic> readQuestion(File file) {
  final yaml = _readYaml(file);
  for (final field in const ['version', 'verifyScript']) {
    if (yaml.containsKey(field)) {
      throw FormatException(
        'The $field field is not supported in ${file.path}',
      );
    }
  }
  final question = Map<String, dynamic>.from(jsonDecode(jsonEncode(yaml)));
  if (yaml.containsKey('figure')) {
    question['figure'] = _compileFigure(yaml['figure'], file);
  }
  try {
    _checkQuestion(
      ChapterQuestion.parse(
        path.basename(file.parent.path),
        question,
        strict: true,
      ),
    );
  } on FormatException catch (exception) {
    throw FormatException('${exception.message} in ${file.path}');
  } on QuestionTemplateException catch (exception) {
    throw FormatException('${exception.message} in ${file.path}');
  }
  if (const ['variables', 'conditions', 'parameters'].any(yaml.containsKey)) {
    question['version'] = QuestionVersion.template;
  } else if (yaml.containsKey('figure')) {
    question['version'] = QuestionVersion.figure;
  }
  return question;
}

/// Lists the entries of type [T] in a stable order.
List<T> _entries<T extends FileSystemEntity>(Directory directory) =>
    directory.listSync(followLinks: false).whereType<T>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));

/// Reads a YAML mapping and includes its file path in parsing errors.
YamlMap _readYaml(File file) {
  final data = loadYaml(file.readAsStringSync(), sourceUrl: file.uri);
  if (data is! YamlMap) {
    throw FormatException('Expected a YAML map in ${file.path}');
  }
  return data;
}

/// Embeds a chapter's local SVG in both the standalone question and its
/// grade bundle. Compiling it here avoids parsing XML on the student's phone.
Map<String, String> _compileFigure(Object? figure, File question) {
  if (figure is! YamlMap) {
    throw FormatException('Expected a figure in ${question.path}');
  }
  final file = figure['file'];
  final description = figure['description'];
  if (file is! String ||
      !RegExp(r'^[a-z0-9_-]+\.svg$').hasMatch(file) ||
      description is! String ||
      description.trim().isEmpty) {
    throw FormatException('Invalid figure or description in ${question.path}');
  }
  final svg = File(path.join(question.parent.path, file));
  if (FileSystemEntity.typeSync(svg.path, followLinks: false) !=
      FileSystemEntityType.file) {
    throw FormatException('Missing local figure $file in ${question.path}');
  }
  final bytes = vg.encodeSvg(
    xml: svg.readAsStringSync(),
    debugName: svg.path,
    warningsAsErrors: true,
    // Basic paths and labels need no native path operations in the Dart CLI.
    enableMaskingOptimizer: false,
    enableClippingOptimizer: false,
    enableOverdrawOptimizer: false,
  );
  return {'data': base64Encode(bytes), 'description': description};
}

/// Checks a question before publishing it, then checks its variable names and
/// enough draws of its variable data to catch ambiguous or invalid values.
void _checkQuestion(ChapterQuestion question) {
  question.validate();
  final template = question.template;
  for (final name in [
    ...template.parameters.keys,
    ...template.variables.keys,
  ]) {
    if (!RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$').hasMatch(name) ||
        const {'e', 'pi'}.contains(name)) {
      throw FormatException('Invalid variable name $name');
    }
  }
  for (final name in template.variables.keys) {
    if (template.parameters.containsKey(name)) {
      throw FormatException('The variable $name hides a parameter');
    }
  }
  // Every combination of parameters is checked, with fewer draws when there are many.
  final combinations = template.parameterCombinations.toList();
  final draws = template.isEmpty
      ? 1
      : max(20, kCheckedDraws ~/ combinations.length);
  final random = Random(0);
  for (final values in combinations) {
    for (var i = 0; i < draws; i++) {
      try {
        final draw = template.draw(random: random, values: values);
        question.checkDraw((text) {
          final result = draw.render(text);
          if (RegExp(r'\b(null|NaN|Infinity)\b').hasMatch(result)) {
            throw FormatException('Unexpected value in "$result"');
          }
          return result;
        });
      } on QuestionTemplateException catch (exception) {
        throw FormatException('${exception.message} With $values.');
      }
    }
  }
}
