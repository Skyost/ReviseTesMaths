import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:vector_graphics_compiler/vector_graphics_compiler.dart' as vg;
import 'package:yaml/yaml.dart';

/// Compiles the YAML sources into the individual API documents and the grade bundles.
void main() {
  final source = File.fromUri(Platform.script).parent.parent;
  final destination = Directory(
    path.join(source.parent.path, 'website', 'public', 'api', 'v1'),
  );
  final documents = <String, String>{};
  final order = <String, int>{};

  /// Sorts grades and chapters by course order, then by path.
  int compare(String a, String b) {
    final result = (order[a] ?? 1000).compareTo(order[b] ?? 1000);
    return result != 0 ? result : a.compareTo(b);
  }

  final grades = <String>[];
  var questionCount = 0;

  for (final grade in _entries<Directory>(source)) {
    final gradeFile = File(path.join(grade.path, 'grade.yaml'));
    if (!gradeFile.existsSync()) {
      continue;
    }

    final gradeId = path.basename(grade.path);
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
        final questionPath = '$chapterPath/$name.json';
        final yaml = _readYaml(file);
        _validateQuestion(yaml, file);
        final question = Map<String, dynamic>.from(yaml);
        if (yaml.containsKey('figure')) {
          // Older versions cannot display the data needed to answer the question.
          question['version'] = 3;
          question['figure'] = _compileFigure(yaml['figure'], file);
        }
        if (!prompts.add(question['text'])) {
          throw FormatException('Duplicate prompt in ${file.path}');
        }
        documents[questionPath] = jsonEncode(question);
        questions['/$questionPath'] = question;
      }

      if (questions.isEmpty) {
        throw FormatException('No questions found in ${chapter.path}');
      }
      final data = _readYaml(chapterFile);
      if (data['name'] is! String || data['icon'] is! int) {
        throw FormatException(
          'Expected a chapter name and icon in ${chapterFile.path}',
        );
      }
      final chapterData = <String, Object>{
        'id': chapterId,
        'name': data['name'],
        'icon': data['icon'],
        'questions': questions.keys.toList(),
      };
      documents['$chapterPath/index.json'] = jsonEncode(chapterData);
      order['/$chapterPath'] = data['order'] ?? 1000;
      chapters['/$chapterPath'] = {
        ...chapterData,
        'content': questions.values.toList(),
      };
      questionCount += questions.length;
    }

    if (chapters.isEmpty) {
      throw FormatException('No chapters found in ${grade.path}');
    }
    final data = _readYaml(gradeFile);
    if (data['name'] is! String || data['short'] is! String) {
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
    grades.add('/$gradeId');
  }

  if (grades.isEmpty) {
    throw FormatException('No grades found in ${source.path}');
  }
  documents['index.json'] = jsonEncode(grades..sort(compare));

  // Replace the generated API only after all YAML documents have compiled.
  if (destination.existsSync()) {
    destination.deleteSync(recursive: true);
  }
  for (final entry in documents.entries) {
    final file = File(path.join(destination.path, entry.key));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(entry.value);
  }
  stdout.writeln('Compiled $questionCount questions to ${destination.path}.');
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

/// Checks the fields used for display and grading before publishing a question.
void _validateQuestion(YamlMap question, File file) {
  /// Reports a malformed question with its source file.
  Never invalid(String reason) =>
      throw FormatException('$reason in ${file.path}');

  /// Checks for visible content and paired math delimiters.
  bool text(Object? value) =>
      value is String &&
      value.trim().isNotEmpty &&
      r'$'.allMatches(value).length.isEven;

  /// Ensures a shuffled set of options can be matched unambiguously.
  bool distinctTexts(Iterable values) =>
      values.length >= 2 &&
      values.every(text) &&
      values.toSet().length == values.length;

  if (!text(question['text']) ||
      (question.containsKey('explanation') && !text(question['explanation']))) {
    invalid('Expected nonempty text with balanced math delimiters');
  }
  if (!const {'quick', 'normal'}.contains(question['category'] ?? 'normal')) {
    invalid('Unknown category');
  }
  if (question.containsKey('decimalOnly') &&
      (question['type'] != 'input' || question['decimalOnly'] is! bool)) {
    invalid('Expected a boolean decimalOnly field on an input question');
  }
  if (question.containsKey('fillBlank') &&
      (question['type'] != 'choice' || question['fillBlank'] is! bool)) {
    invalid('Expected a boolean fillBlank field on a choice question');
  }
  final scripted = question['verifyScript'] is String;
  final answer = question['answer'];
  switch (question['type']) {
    case 'choice':
      final choices = question['choices'];
      final answers = question['answers'];
      if (choices is! List || !distinctTexts(choices)) {
        invalid('Expected distinct choices');
      }
      if ((!scripted || answers != null) &&
          (answers is! List ||
              answers.isEmpty ||
              answers.toSet().length != answers.length ||
              answers.any((i) => i is! int || i < 1 || i > choices.length))) {
        invalid('Invalid choice indices (starting at 1)');
      }
      if (question['fillBlank'] == true &&
          (answers is! List ||
              answers.length != 1 ||
              RegExp(r'…|\\dots').allMatches(question['text']).length != 1)) {
        invalid('Expected a single gap and answer');
      }
    case 'association':
      final pairs = question['associations'];
      if (pairs is! Map ||
          !distinctTexts(pairs.keys) ||
          !distinctTexts(pairs.values)) {
        invalid('Expected distinct pairs');
      }
    case 'input':
      if (!scripted && answer is! num && !text(answer)) {
        invalid('Missing answer');
      }
      // A template's result is checked after substitution in the app tests.
      if (question['decimalOnly'] == true &&
          answer != null &&
          !answer.toString().contains('{{') &&
          !RegExp(r'^[+-]?\d+([.,]\d+)?$').hasMatch(answer.toString())) {
        invalid('Expected a decimal answer');
      }
    case 'yesNo':
      if (!scripted &&
          answer is! bool &&
          !(answer is String &&
              (answer == 'true' ||
                  answer == 'false' ||
                  (answer.startsWith('{{') && answer.endsWith('}}'))))) {
        invalid('Expected a boolean answer');
      }
    default:
      invalid('Unknown question type');
  }
}
