import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:yaml/yaml.dart';

void main() {
  final source = File.fromUri(Platform.script).parent.parent;
  final destination = Directory(
    path.join(source.parent.path, 'docs', 'api', 'v1'),
  );
  final documents = <String, String>{};
  final grades = <String>[];
  var questionCount = 0;

  for (final grade in _entries<Directory>(source)) {
    final gradeFile = File(path.join(grade.path, 'grade.yaml'));
    if (!gradeFile.existsSync()) {
      continue;
    }

    final gradeId = path.basename(grade.path);
    final chapters = <String>[];
    for (final chapter in _entries<Directory>(grade)) {
      final chapterFile = File(path.join(chapter.path, 'chapter.yaml'));
      if (!chapterFile.existsSync()) {
        continue;
      }

      final chapterId = path.basename(chapter.path);
      final chapterPath = '$gradeId/$chapterId';
      final questions = <String>[];
      for (final file in _entries<File>(chapter)) {
        if (file.path == chapterFile.path || !file.path.endsWith('.yaml')) {
          continue;
        }
        final name = path.basenameWithoutExtension(file.path);
        if (name == 'index') {
          throw FormatException('Reserved question name: ${file.path}');
        }
        final questionPath = '$chapterPath/$name.json';
        final question = _readYaml(file);
        if (question['type'] is! String || question['text'] is! String) {
          throw FormatException(
            'Expected a question type and text in ${file.path}',
          );
        }
        documents[questionPath] = jsonEncode(question);
        questions.add('/$questionPath');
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
      documents['$chapterPath/index.json'] = jsonEncode({
        'id': chapterId,
        'name': data['name'],
        'icon': data['icon'],
        'questions': questions,
      });
      chapters.add('/$chapterPath');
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
    documents['$gradeId/index.json'] = jsonEncode({
      'id': gradeId,
      'name': data['name'],
      'short': data['short'],
      'chapters': chapters,
    });
    grades.add('/$gradeId');
  }

  if (grades.isEmpty) {
    throw FormatException('No grades found in ${source.path}');
  }
  documents['index.json'] = jsonEncode(grades);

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

List<T> _entries<T extends FileSystemEntity>(Directory directory) =>
    directory.listSync(followLinks: false).whereType<T>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));

YamlMap _readYaml(File file) {
  final data = loadYaml(file.readAsStringSync(), sourceUrl: file.uri);
  if (data is! YamlMap) {
    throw FormatException('Expected a YAML map in ${file.path}');
  }
  return data;
}
