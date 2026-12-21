import 'dart:math';

import 'package:revise_tes_maths_questions/template.dart';
import 'package:test/test.dart';

void main() {
  test('Variables use the previous ones and stay hidden until shown', () {
    const template = QuestionTemplate(variables: {'a': 'randint(2, 9)', 'b': 'a * 3', 'c': 4});
    final QuestionDraw draw = template.draw(random: Random(1));
    expect(draw['b'], (draw['a'] as int) * 3);
    expect(draw.render('{{b}} et {{c + 1}}'), '${draw['b']} et 5');
  });

  test('Conditions start the draw over', () {
    const template = QuestionTemplate(variables: {'a': 'randint(1, 20)'}, conditions: ['a % 7 == 0']);
    for (var i = 0; i < 50; i++) {
      expect(template.draw(random: Random(i))['a'], anyOf(7, 14));
    }
    expect(() => const QuestionTemplate(variables: {'a': '1'}, conditions: ['a == 2']).draw(), throwsA(isA<QuestionTemplateException>()));
  });

  test('Decimals are exact and use a comma, protected inside formulas', () {
    final QuestionDraw draw = const QuestionTemplate(variables: {'x': '0.1 + 0.2', 'y': '6 / 2'}).draw();
    expect(draw['x'], 0.3);
    expect(draw['y'], 3);
    expect(draw.render('{{x}} et \${{x}}\$'), '0,3 et \$0{,}3\$');
    expect(draw.render('{{3 / 10^5}}'), '0,00003');
    expect(draw.render('{{895 / 100 * 10^5}} {{895 / 100 * 10^-3}}'), '895000 0,00895');
    expect(draw.render(r'\$ {{x}} ${{x}}$'), r'\$ 0,3 $0{,}3$');
  });

  test('Thousands are separated inside formulas only', () {
    final QuestionDraw draw = QuestionTemplate.empty.draw();
    expect(draw.render(r'{{1200}} ${{1200}}$ ${{-12345.5}}$ ${{999}}$'), r'1200 $1\,200$ $-12\,345{,}5$ $999$');
  });

  test('Lists can be drawn, shuffled, sorted and joined', () {
    const template = QuestionTemplate(variables: {'t': 'choice([[3, 4, 5], [5, 12, 13]])', 'l': 'shuffle([3, 1, 2])'});
    final QuestionDraw draw = template.draw(random: Random(3));
    expect(draw.render('{{t[0] ^ 2 + t[1] ^ 2 == t[2] ^ 2}}'), 'true');
    expect(draw.render('{{join(sort(l), " ; ")}}'), '1 ; 2 ; 3');
    expect(draw.render('{{a == 1 ? "" : a}}x'.replaceAll('a', 't[0]')), anyOf('3x', '5x'));
  });

  test('randint excludes the given values', () {
    const template = QuestionTemplate(variables: {'a': 'randint(1, 3)', 'b': 'randint(1, 3, [a])', 'c': 'randint(1, 3, [a, b])'});
    for (var i = 0; i < 20; i++) {
      final QuestionDraw draw = template.draw(random: Random(i));
      expect({draw['a'], draw['b'], draw['c']}, {1, 2, 3});
    }
  });

  test('Invalid expressions are reported', () {
    expect(() => const QuestionTemplate(variables: {'a': 'randint(1)'}).draw(), throwsA(isA<QuestionTemplateException>()));
    expect(() => QuestionDraw.fixed().render('{{inconnue + 1}}'), throwsA(isA<QuestionTemplateException>()));
  });

  test('Parameters take their default value or the chosen one, among the allowed values', () {
    final template = QuestionTemplate.fromJson({
      'parameters': {
        'size': [1, 2],
        'negatives': [false, true],
      },
      'variables': {'a': 'negatives ? -size : size'},
    });
    expect(template.draw()['a'], 1);
    expect(template.draw(values: {'size': 2, 'negatives': true})['a'], -2);
    expect(template.parameterCombinations, hasLength(4));
    expect(() => template.draw(values: {'size': 3}), throwsA(isA<QuestionTemplateException>()));
    expect(() => template.draw(values: {'unknown': 1}), throwsA(isA<QuestionTemplateException>()));
    expect(QuestionTemplate.fromJson(template.toJson()).parameters, template.parameters);
  });

  test('gcd keeps only the draws that give irreducible fractions', () {
    const template = QuestionTemplate(
      variables: {'a': 'randint(1, 12)', 'b': 'randint(2, 12)'},
      conditions: ['gcd(a, b) == 1'],
    );
    for (int i = 0; i < 50; i++) {
      final QuestionDraw draw = template.draw();
      expect((draw['a']! as int).gcd(draw['b']! as int), 1);
    }
  });

  test('paren writes negative numbers between parentheses', () {
    final draw = QuestionDraw.fixed();
    expect(draw.render(r'${{paren(5)}} + {{paren(-3)}} + {{paren(-2.5)}}$'), r'$5 + (-3) + (-2{,}5)$');
  });
}
