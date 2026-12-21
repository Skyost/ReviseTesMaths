import 'package:revise_tes_maths_questions/expression.dart';
import 'package:revise_tes_maths_questions/question.dart';
import 'package:test/test.dart';

void main() {
  test('Gaps at the edge of a formula leave no delimiter in the text', () {
    List<String> texts(String cell) => [
      for (final FieldSegment segment in FieldsQuestion.split(cell))
        if (segment.answer == null) segment.text else '?',
    ];
    expect(texts(r'$[[-3]]$ et $[[1]]$'), ['?', ' et ', '?']);
    expect(texts(r'Maximum : $[[3]]$, atteint en $x = [[1]]$'), ['Maximum : ', '?', r', atteint en $x = $', '?']);
    expect(texts(r'$I([[3]];[[-1]])$'), [r'$I($', '?', r'$;$', '?', r'$)$']);
  });

  bool accepts(
    String expected,
    String answer, [
    ExpressionForm form = ExpressionForm.simplified,
  ]) => Expression.parse(expected).accepts(Expression.parse(answer), form: form);

  test('Equivalent answers are accepted', () {
    expect(accepts('3x+12', '12+3x'), isTrue);
    expect(accepts('9a-6', '-6+9a'), isTrue);
    expect(accepts('-6+9a', '9a-6'), isTrue);
    expect(accepts('3x+12', '3×x+12'), isTrue);
    expect(accepts('x^2+3x+2', 'x²+3x+2', ExpressionForm.developed), isTrue);
    expect(accepts('2√3', '2sqrt(3)'), isTrue);
    expect(accepts('3/4', '0,75'), isTrue);
    expect(accepts('7,5', '15/2'), isTrue);
    expect(accepts('-3/4', '−3/4'), isTrue);
    expect(accepts('1 000', '1000'), isTrue);
    expect(accepts('3x+12', '3x+13'), isFalse);
    expect(accepts('3x+12', '3y+12'), isFalse);
  });

  test('Unfinished calculations are rejected', () {
    expect(accepts('12', '√144'), isFalse);
    expect(accepts('3', '1+2'), isFalse);
    expect(accepts('3/4', '6/8'), isFalse);
    expect(accepts('2√3', '√12'), isFalse);
    expect(accepts('1', '4/4'), isFalse);
    expect(accepts('-3/4', '3/-4'), isFalse);
  });

  test('Developed and factored forms are checked', () {
    const ExpressionForm developed = ExpressionForm.developed;
    const ExpressionForm factored = ExpressionForm.factored;
    expect(accepts('3x+12', '3(x+4)', developed), isFalse);
    expect(accepts('3x+12', 'x+2x+12', developed), isFalse);
    expect(accepts('3x+12', '3x+12', developed), isTrue);
    expect(accepts('x^2-1', '-1+x^2', developed), isTrue);
    expect(accepts('3(x+4)', '3x+12', factored), isFalse);
    expect(accepts('3(x+4)', '(x+4)×3', factored), isTrue);
    expect(accepts('(x+1)(x-1)', '(x-1)(x+1)', factored), isTrue);
    expect(accepts('(x+1)^2', '(x+1)²', factored), isTrue);
    expect(accepts('x/2+1', '1/2x+1', developed), isTrue);
  });

  test('Drafts are displayed with a caret and completed operands', () {
    String tex(String text) => Expression.tryParseDraft(text)!.toTex(caret: '|');
    expect(tex('3/4$kCaret'), r'\frac{3}{4|}');
    expect(tex('x^(2)$kCaret'), r'{x}^{2}|');
    expect(tex('√(3$kCaret'), r'\sqrt{3|}');
    expect(tex('3+$kCaret'), '3+|');
    expect(tex('3+'), r'3+\square');
    expect(tex('2×3'), r'2\times 3');
    expect(tex('2x'), '2x');
    expect(tex('(x+1)/(2)'), r'\frac{x+1}{2}');
    // A group is an ordinary atom, without the spaces TeX puts around `\left(`…`\right)`.
    expect(tex('x(x-3)(x+3)'), r'x{\left(x-3\right)}{\left(x+3\right)}');
    expect(tex('(x+1)^(2)'), r'{\left(x+1\right)}^{2}');
    expect(tex('3$kCaret x'), '3|x');
    expect(tex('1${kCaret}1'), '1|1');
    expect(tex('${kCaret}11'), '|11');
    expect(tex('11$kCaret'), '11|');
    expect(tex('1$kCaret,5'), '1|{,}5');
    expect(tex('1,${kCaret}5'), '1{,}|5');
    expect(tex('3/(1${kCaret}2)'), r'\frac{3}{1|2}');
    expect(tex(''), r'\square');
    expect(Expression.tryParseDraft('3++)'), isNull);
  });

  test('Gaps split formulas without breaking their delimiters', () {
    expect(FieldsQuestion.split(r'$I([[3]];[[-1]])$'), [
      (text: r'$I($', answer: null),
      (text: '', answer: '3'),
      (text: r'$;$', answer: null),
      (text: '', answer: '-1'),
      (text: r'$)$', answer: null),
    ]);
    expect(FieldsQuestion.split('[[7,5]]'), [(text: '', answer: '7,5')]);
    expect(FieldsQuestion.split(r'$x = $ [[2]] cm'), [
      (text: r'$x = $ ', answer: null),
      (text: '', answer: '2'),
      (text: ' cm', answer: null),
    ]);
  });
}
