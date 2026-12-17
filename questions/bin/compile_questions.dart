import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:revise_tes_maths_questions/compiler.dart';

/// Compiles the YAML sources into the individual API documents and the grade bundles.
void main() {
  final source = File.fromUri(Platform.script).parent.parent;
  final destination = Directory(
    path.join(source.parent.path, 'website', 'public', 'api', 'v1'),
  );
  final documents = compileQuestionBank(source);

  // Replace the generated API only after all YAML documents have compiled.
  if (destination.existsSync()) {
    destination.deleteSync(recursive: true);
  }
  for (final entry in documents.entries) {
    final file = File(path.join(destination.path, entry.key));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(entry.value);
  }
  stdout.writeln(
    'Compiled ${countQuestions(documents)} questions to ${destination.path}.',
  );
}
