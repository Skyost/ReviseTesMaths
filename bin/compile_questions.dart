import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:yaml/yaml.dart' as yaml;

void main() {
  Directory questionsDirectory = Directory('questions');
  if (!questionsDirectory.existsSync()) {
    stderr.writeln('Questions directory not found at ${questionsDirectory.path}.');
    return;
  }
  Directory distDirectory = Directory(path.join(questionsDirectory.path, 'dist/api/v1'));
  List<String> grades = [];
  for (FileSystemEntity gradeEntity in questionsDirectory.listSync()) {
    if (gradeEntity is! Directory) {
      continue;
    }
    File gradeFile = File(path.join(gradeEntity.path, 'grade.yaml'));
    if (!gradeFile.existsSync()) {
      continue;
    }
    stdout.writeln('Found grade at ${gradeFile.path}.');
    Directory gradeDistDirectory = Directory(path.join(distDirectory.path, path.basename(gradeEntity.path)));
    if (!gradeDistDirectory.existsSync()) {
      gradeDistDirectory.createSync(recursive: true);
    }
    List<String> chapters = [];
    for (FileSystemEntity chapterEntity in gradeEntity.listSync()) {
      if (chapterEntity is! Directory) {
        continue;
      }
      File chapterFile = File(path.join(chapterEntity.path, 'chapter.yaml'));
      if (!chapterFile.existsSync()) {
        continue;
      }
      stdout.writeln('Found chapter at ${chapterFile.path}.');
      Directory chapterDistDirectory = Directory(path.join(gradeDistDirectory.path, path.basename(chapterEntity.path)));
      if (!chapterDistDirectory.existsSync()) {
        chapterDistDirectory.createSync(recursive: true);
      }
      List<String> questions = [];
      for (FileSystemEntity questionEntity in chapterEntity.listSync()) {
        if (questionEntity is! File || !questionEntity.path.endsWith('yaml') || questionEntity.path == chapterFile.path) {
          continue;
        }
        stdout.writeln('Found question at ${questionEntity.path}.');
        questions.add(_compileQuestion(questionEntity, chapterDistDirectory));
      }
      chapters.add(_compileChapter(chapterFile, chapterDistDirectory, questions));
    }
    if (chapters.isNotEmpty) {
      grades.add(_compileGrade(gradeFile, gradeDistDirectory, chapters));
    }
  }
  File indexFile = File(path.join(distDirectory.path, 'index.json'));
  indexFile.writeAsStringSync(jsonEncode(grades));
}

/// Compiles a grade.
String _compileGrade(File gradeFile, Directory destinationDirectory, List<String> chaptersUrl) {
  stdout.writeln('Compiling grade ${gradeFile.path} to ${destinationDirectory.path}...');
  String grade = path.basename(destinationDirectory.path);

  yaml.YamlMap gradeData = yaml.loadYaml(gradeFile.readAsStringSync());
  File targetGradeFile = File(path.join(destinationDirectory.path, 'index.json'));
  targetGradeFile.writeAsStringSync(jsonEncode({
    'id': path.basename(destinationDirectory.path),
    'name': gradeData['name'],
    'short': gradeData['short'],
    'chapters': chaptersUrl,
  }));

  stdout.writeln('Done.');

  return '/$grade';
}

/// Compiles a chapter.
String _compileChapter(File chapterFile, Directory destinationDirectory, List<String> questions) {
  stdout.writeln('Compiling chapter ${chapterFile.path} to ${destinationDirectory.path}...');

  yaml.YamlMap chapterData = yaml.loadYaml(chapterFile.readAsStringSync());
  File targetChapterFile = File(path.join(destinationDirectory.path, 'index.json'));
  targetChapterFile.writeAsStringSync(jsonEncode({
    'id': path.basename(destinationDirectory.path),
    'name': chapterData['name'],
    'icon': chapterData['icon'],
    'questions': questions,
  }));

  stdout.writeln('Done.');

  String chapter = path.basename(destinationDirectory.path);
  String grade = path.basename(path.dirname(destinationDirectory.path));
  return '/$grade/$chapter';
}

/// Compiles a question.
String _compileQuestion(File questionFile, Directory destinationDirectory) {
  stdout.writeln('Compiling question ${questionFile.path} to ${destinationDirectory.path}...');

  yaml.YamlMap questionData = yaml.loadYaml(questionFile.readAsStringSync());
  File targetQuestionFile = File(path.join(destinationDirectory.path, '${path.basenameWithoutExtension(questionFile.path)}.json'));
  targetQuestionFile.writeAsStringSync(jsonEncode(questionData));

  stdout.writeln('Done.');

  String question = path.basename(questionFile.path);
  String chapter = path.basename(path.dirname(destinationDirectory.path));
  String grade = path.basename(path.dirname(path.dirname(destinationDirectory.path)));
  return '/$grade/$chapter/$question';
}
