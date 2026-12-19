import 'dart:io';

import 'package:revise_tes_maths_questions/compiler.dart';
import 'package:test/test.dart';

void main() {
  test('Malformed questions are rejected with their file', () async {
    final Directory directory = await Directory.systemTemp.createTemp('compiler');
    addTearDown(() => directory.delete(recursive: true));

    Map<String, dynamic> read(String yaml) {
      final file = File('${directory.path}/question.yaml')..writeAsStringSync(yaml);
      return readQuestion(file);
    }

    expect(read("type: yesNo\ntext: 'Vrai ?'\nanswer: true")['answer'], true);
    for (final yaml in [
      "type: essay\ntext: 'A ?'",
      "type: input\ntext: 'A ?'\nanswer: '1'\nfillBlank: true",
      "type: input\ntext: 'A ?'\nanswer: '1'\nversion: 2",
      "type: input\ntext: 'A \$x ?'\nanswer: '1'",
      "type: input\ntext: 'A ?'\ncategory: long\nanswer: '1'",
      "type: input\ntext: 'A ?'\nanswer: 'x'\ndecimalOnly: true",
      "type: choice\ntext: 'A ?'\nchoices: ['1']\nanswers: [1]",
      "type: choice\ntext: 'A ?'\nchoices: ['1', '2']\nanswers: [1, 1]",
      "type: choice\ntext: 'A ?'\nchoices: ['1', '2']\nanswers: [3]",
      "type: choice\ntext: 'A ?'\nchoices: ['1', '1']\nanswers: [1]",
      "type: association\ntext: 'A ?'\nassociations: {a: '1'}",
      "type: yesNo\ntext: 'A ?'\nanswer: 'peut-être'",
      "type: input\ntext: 'A ?'\nvariables: {pi: 3}\nanswer: '{{pi}}'",
    ]) {
      expect(
        () => read(yaml),
        throwsA(
          isA<FormatException>().having(
            (exception) => exception.message,
            'message',
            endsWith('question.yaml'),
          ),
        ),
        reason: yaml,
      );
    }
  });
}
