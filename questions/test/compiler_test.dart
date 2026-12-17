import 'dart:io';

import 'package:revise_tes_maths_questions/compiler.dart';
import 'package:test/test.dart';

void main() {
  test('Named templates require version 4 even with a figure', () async {
    final directory = await Directory.systemTemp.createTemp('compiler');
    addTearDown(() => directory.delete(recursive: true));
    File('${directory.path}/figure.svg').writeAsStringSync(
      '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"><circle cx="5" cy="5" r="3"/></svg>',
    );

    int? version(String fields) {
      final file = File('${directory.path}/question.yaml');
      file.writeAsStringSync(
        "type: input\ntext: '1 + 1 ?'\nanswer: '2'\n$fields",
      );
      return readQuestion(file)['version'];
    }

    const figure = 'figure: {file: figure.svg, description: Cercle}\n';
    const variables = 'variables: {x: 2}\n';
    expect(version(''), isNull);
    expect(version(figure), 3);
    expect(version(variables), 4);
    expect(version('$figure$variables'), 4);
    expect(version("conditions: ['1 == 1']"), 4);
    expect(version('parameters: {size: [1, 2]}'), 4);
  });
}
