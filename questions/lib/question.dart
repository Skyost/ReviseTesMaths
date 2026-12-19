/// The questions of the bank, shared by the compiler, which checks them,
/// and the app, which displays them.
library;

import 'package:revise_tes_maths_questions/expression.dart';
import 'package:revise_tes_maths_questions/template.dart';

/// Represents a question category.
enum QuestionCategory {
  /// Quick questions.
  quick,

  /// Normal / classic questions.
  normal,
}

/// A vector figure downloaded with the question and available offline.
class QuestionFigure {
  /// The compiled vector graphic encoded in Base64.
  final String data;

  /// A textual description of the information shown in the figure.
  final String description;

  /// Creates a new question figure instance.
  const QuestionFigure({required this.data, required this.description});

  /// Reads the optional compiled figure.
  static QuestionFigure? fromJson(Object? json) => switch (json) {
    null => null,
    {'data': String data, 'description': String description} => QuestionFigure(
      data: data,
      description: description,
    ),
    _ => throw const FormatException('Expected a compiled figure'),
  };

  /// Converts the figure to a JSON map.
  Map<String, String> toJson() => {'data': data, 'description': description};
}

typedef _QuestionReader = ChapterQuestion Function(String chapterId, Map<String, dynamic> json);

/// A question attached to a chapter, written in the format of the question bank.
///
/// Each type reads its own fields, checks them with [validate] and checks each
/// draw of its variable data with [checkDraw].
sealed class ChapterQuestion {
  /// The fields shared by all question types.
  static const Set<String> _commonFields = {
    'type',
    'category',
    'text',
    'explanation',
    'figure',
    'variables',
    'conditions',
    'parameters',
  };

  /// The chapter id.
  final String chapterId;

  /// The question text.
  final String text;

  /// The optional figure accompanying the prompt.
  final QuestionFigure? figure;

  /// A worked solution, shown only during the review.
  final String? explanation;

  /// The question category.
  final QuestionCategory category;

  /// The variable data, drawn each time the question is shown.
  final QuestionTemplate template;

  /// Creates a new chapter question instance.
  const ChapterQuestion({
    required this.chapterId,
    this.category = QuestionCategory.normal,
    required this.text,
    this.explanation,
    this.figure,
    this.template = QuestionTemplate.empty,
  });

  /// Reads the fields shared by all question types.
  ChapterQuestion._fromJson(this.chapterId, Map<String, dynamic> json)
    : text = _field(json, 'text'),
      category = switch (json['category']) {
        null => QuestionCategory.normal,
        String name when QuestionCategory.values.asNameMap().containsKey(name) => QuestionCategory.values.byName(name),
        _ => throw const FormatException('Unknown category'),
      },
      explanation = _field(json, 'explanation'),
      figure = QuestionFigure.fromJson(json['figure']),
      template = QuestionTemplate.fromJson(json);

  /// Reads a question of the given chapter. Returns `null` for a question
  /// of an unknown type.
  static ChapterQuestion? fromJson(
    String chapterId,
    Map<String, dynamic> json,
  ) {
    if (!_types.containsKey(json['type'])) {
      return null;
    }
    return parse(chapterId, json);
  }

  /// Reads a question and throws a [FormatException] when a field is missing or
  /// has the wrong type. With [strict], unknown fields are rejected too.
  static ChapterQuestion parse(
    String chapterId,
    Map<String, dynamic> json, {
    bool strict = false,
  }) {
    final (Set<String> fields, _QuestionReader read) = _types[json['type']] ?? (throw const FormatException('Unknown question type'));
    if (strict) {
      for (final String key in json.keys) {
        if (!_commonFields.contains(key) && !fields.contains(key)) {
          throw FormatException(
            'The $key field is not supported by ${json['type']} questions',
          );
        }
      }
    }
    return read(chapterId, json);
  }

  /// The fields and the reader of each question type.
  static final Map<String, (Set<String>, _QuestionReader)> _types = {
    ChoiceQuestion.type: (
      const {'choices', 'answers', 'fillBlank'},
      ChoiceQuestion.fromJson,
    ),
    AssociationQuestion.type: (
      const {'associations'},
      AssociationQuestion.fromJson,
    ),
    InputQuestion.type: (
      const {'answer', 'decimalOnly'},
      InputQuestion.fromJson,
    ),
    YesNoQuestion.type: (const {'answer'}, YesNoQuestion.fromJson),
    ExpressionQuestion.type: (
      const {'answer', 'form'},
      ExpressionQuestion.fromJson,
    ),
    FieldsQuestion.type: (const {'fields'}, FieldsQuestion.fromJson),
    OrderQuestion.type: (const {'items', 'separator'}, OrderQuestion.fromJson),
  };

  /// Returns the question type.
  String get questionType;

  /// Checks that the question can be displayed and graded, before publishing it.
  /// Throws a [FormatException] explaining the first problem found.
  void validate() {
    if (!_isText(text) || (explanation != null && !_isText(explanation))) {
      throw const FormatException(
        'Expected nonempty text with balanced math delimiters',
      );
    }
  }

  /// Checks a draw of the variable data, given the function that renders a field with it.
  /// Throws a [FormatException] when the expected answers become ambiguous.
  void checkDraw(String Function(String text) render) {
    render(text);
    if (explanation != null) {
      render(explanation!);
    }
  }

  /// Converts the question to the format of the question bank.
  Map<String, dynamic> toJson() => {
    'type': questionType,
    'category': category.name,
    ...template.toJson(),
    'text': text,
    if (explanation != null) 'explanation': explanation,
    if (figure != null) 'figure': figure!.toJson(),
    ..._answerJson,
  };

  /// The fields specific to the question type.
  Map<String, dynamic> get _answerJson;
}

/// Represents a question with one or more choices.
class ChoiceQuestion extends ChapterQuestion {
  /// The choice question type.
  static const String type = 'choice';

  /// Whether to insert the selected choice into a gap in the question.
  final bool fillBlank;

  /// The choices.
  final List<String> choices;

  /// The correct answers, numbered from 1.
  final Set<int> answers;

  /// Creates a new choice question instance.
  const ChoiceQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.explanation,
    super.figure,
    super.template,
    required this.choices,
    this.fillBlank = false,
    required this.answers,
  });

  /// Creates a new choice question instance from a given JSON map.
  ChoiceQuestion.fromJson(super.chapterId, super.json) : choices = _list(json, 'choices'), fillBlank = _field(json, 'fillBlank') ?? false, answers = _set(json, 'answers'), super._fromJson();

  @override
  String get questionType => type;

  @override
  void validate() {
    super.validate();
    if (choices.length < 2 || !choices.every(_isText)) {
      throw const FormatException('Expected at least two choices');
    }
    if (answers.isEmpty || answers.any((answer) => answer < 1 || answer > choices.length)) {
      throw const FormatException('Invalid choice indices (starting at 1)');
    }
    if (fillBlank && (answers.length != 1 || RegExp(r'…|\\dots').allMatches(text).length != 1)) {
      throw const FormatException('Expected a single gap and answer');
    }
  }

  @override
  void checkDraw(String Function(String text) render) {
    super.checkDraw(render);
    final List<String> rendered = [for (final String choice in choices) render(choice)];
    if (rendered.toSet().length != rendered.length) {
      throw FormatException('Two choices are identical ($rendered)');
    }
  }

  @override
  Map<String, dynamic> get _answerJson => {
    'choices': choices,
    if (fillBlank) 'fillBlank': true,
    'answers': answers.toList(),
  };
}

/// Represents a question that allows to have multiple answers that map to each others.
class AssociationQuestion extends ChapterQuestion {
  /// The association question type.
  static const String type = 'association';

  /// The associations.
  final Map<String, String> associations;

  /// Creates a new association question instance.
  const AssociationQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.explanation,
    super.figure,
    super.template,
    required this.associations,
  });

  /// Creates a new association question instance from a given JSON map.
  AssociationQuestion.fromJson(super.chapterId, super.json)
    : associations = switch (json['associations']) {
        Map<String, dynamic> pairs when pairs.values.every((answer) => answer is String) => pairs.cast<String, String>(),
        _ => throw const FormatException('Expected text associations'),
      },
      super._fromJson();

  @override
  String get questionType => type;

  @override
  void validate() {
    super.validate();
    if (associations.length < 2 || !associations.keys.every(_isText) || !associations.values.every(_isText)) {
      throw const FormatException('Expected at least two pairs');
    }
  }

  @override
  void checkDraw(String Function(String text) render) {
    super.checkDraw(render);
    final List<String> prompts = [
      for (final String prompt in associations.keys) render(prompt),
    ];
    final List<String> answers = [
      for (final String answer in associations.values) render(answer),
    ];
    if (prompts.toSet().length != prompts.length || answers.toSet().length != answers.length) {
      throw FormatException(
        'Two associations are identical ($prompts, $answers)',
      );
    }
  }

  @override
  Map<String, dynamic> get _answerJson => {'associations': associations};
}

/// Represents a question that allows to enter an answer.
class InputQuestion extends ChapterQuestion {
  /// The input question type.
  static const String type = 'input';

  /// Matches a number written with a decimal point or comma.
  static final RegExp _decimal = RegExp(r'^[+-]?\d+([.,]\d+)?$');

  /// The answer.
  final String answer;

  /// Whether the exercise specifically requires decimal notation.
  final bool decimalOnly;

  /// Creates a new input question instance.
  const InputQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.explanation,
    super.figure,
    super.template,
    required this.answer,
    this.decimalOnly = false,
  });

  /// Creates a new input question instance from a given JSON map.
  InputQuestion.fromJson(super.chapterId, super.json)
    : answer = switch (json['answer']) {
        num number => number.toString(),
        String text => text,
        _ => throw const FormatException('Missing answer'),
      },
      decimalOnly = _field(json, 'decimalOnly') ?? false,
      super._fromJson();

  @override
  String get questionType => type;

  @override
  void validate() {
    super.validate();
    if (!_isText(answer)) {
      throw const FormatException('Missing answer');
    }
  }

  @override
  void checkDraw(String Function(String text) render) {
    super.checkDraw(render);
    final String rendered = render(answer);
    if (decimalOnly && !_decimal.hasMatch(rendered)) {
      throw FormatException('Expected a decimal answer, got $rendered');
    }
  }

  @override
  Map<String, dynamic> get _answerJson => {
    'answer': answer,
    if (decimalOnly) 'decimalOnly': true,
  };
}

/// Represents a question that allows to answer with a yes or no.
class YesNoQuestion extends ChapterQuestion {
  /// The yes no question type.
  static const String type = 'yesNo';

  /// The answer, `true`, `false` or a value to evaluate such as `{{a > b}}`.
  final String answer;

  /// Creates a new yes no question instance.
  const YesNoQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.explanation,
    super.figure,
    super.template,
    required this.answer,
  });

  /// Creates a new yes no question instance from a given JSON map.
  YesNoQuestion.fromJson(super.chapterId, super.json)
    : answer = switch (json['answer']) {
        bool value => value.toString(),
        String value when value == 'true' || value == 'false' || QuestionTemplate.hasMustaches(value) => value,
        _ => throw const FormatException('Expected a boolean answer'),
      },
      super._fromJson();

  @override
  String get questionType => type;

  @override
  void checkDraw(String Function(String text) render) {
    super.checkDraw(render);
    if (!const {'true', 'false'}.contains(render(answer))) {
      throw const FormatException('Expected a boolean answer');
    }
  }

  @override
  Map<String, dynamic> get _answerJson => {'answer': answer};
}

/// Represents a question answered with an expression typed on the math keyboard,
/// such as `3x+12`, `2√3` or `3/4`.
class ExpressionQuestion extends ChapterQuestion {
  /// The expression question type.
  static const String type = 'expression';

  /// The expected expression, written as on the math keyboard.
  final String answer;

  /// The form required for the answer.
  final ExpressionForm form;

  /// Creates a new expression question instance.
  const ExpressionQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.explanation,
    super.figure,
    super.template,
    required this.answer,
    this.form = ExpressionForm.simplified,
  });

  /// Creates a new expression question instance from a given JSON map.
  ExpressionQuestion.fromJson(super.chapterId, super.json)
    : answer = switch (json['answer']) {
        num number => number.toString(),
        String text => text,
        _ => throw const FormatException('Missing answer'),
      },
      form = switch (json['form']) {
        null => ExpressionForm.simplified,
        String name when ExpressionForm.values.asNameMap().containsKey(name) => ExpressionForm.values.byName(name),
        _ => throw const FormatException('Unknown expression form'),
      },
      super._fromJson();

  @override
  String get questionType => type;

  @override
  void checkDraw(String Function(String text) render) {
    super.checkDraw(render);
    _checkExpression(render(answer), form);
  }

  @override
  Map<String, dynamic> get _answerJson => {
    'answer': answer,
    if (form != ExpressionForm.simplified) 'form': form.name,
  };
}

/// A part of a line of fields: a text, or a gap with its expected answer.
typedef FieldSegment = ({String text, String? answer});

/// Represents a question answered by filling several fields, in a line such as
/// `$I([[3]];[[-1]])$` or in a table. Each gap `[[…]]` contains its answer.
class FieldsQuestion extends ChapterQuestion {
  /// The fields question type.
  static const String type = 'fields';

  /// Matches a gap and its expected answer.
  static final RegExp _gap = RegExp(r'\[\[(.+?)\]\]');

  /// The rows of the table, or a single line.
  final List<List<String>> rows;

  /// Whether the fields are displayed in a table.
  final bool isTable;

  /// Creates a new fields question instance.
  const FieldsQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.explanation,
    super.figure,
    super.template,
    required this.rows,
    this.isTable = false,
  });

  /// Creates a new fields question instance from a given JSON map.
  FieldsQuestion.fromJson(super.chapterId, super.json)
    : rows = switch (json['fields']) {
        String line => [
          [line],
        ],
        List<Object?> rows
            when rows.every(
              (row) => row is List<Object?> && row.every((cell) => cell is String),
            ) =>
          [for (final row in rows.cast<List<Object?>>()) row.cast<String>()],
        _ => throw const FormatException(
          'Expected a line or a table of fields',
        ),
      },
      isTable = json['fields'] is List<Object?>,
      super._fromJson();

  /// Splits a rendered cell into texts and gaps. A gap inside a formula
  /// closes it and opens it again, so that each text keeps its delimiters.
  static List<FieldSegment> split(String cell) {
    final List<FieldSegment> segments = [];
    void addText(String text) {
      // A gap at the start or at the end of a formula leaves empty delimiters.
      final String content = text.replaceAll(r'$$', '');
      if (content.trim().isNotEmpty) {
        segments.add((text: content, answer: null));
      }
    }

    int start = 0;
    bool math = false;
    String reopen = '';
    for (final RegExpMatch match in _gap.allMatches(cell)) {
      final String before = cell.substring(start, match.start);
      math ^= RegExp(r'(?<!\\)\$').allMatches(before).length.isOdd;
      addText(reopen + before + (math ? r'$' : ''));
      segments.add((text: '', answer: match[1]!.replaceAll(r'\,', '').trim()));
      reopen = math ? r'$' : '';
      start = match.end;
    }
    addText(reopen + cell.substring(start));
    return segments;
  }

  @override
  String get questionType => type;

  @override
  void validate() {
    super.validate();
    if (rows.isEmpty || rows.any((row) => row.isEmpty || row.length != rows.first.length)) {
      throw const FormatException('Expected rows of the same length');
    }
    if (!rows.any((row) => row.any(_gap.hasMatch))) {
      throw const FormatException('Expected at least one gap [[answer]]');
    }
  }

  @override
  void checkDraw(String Function(String text) render) {
    super.checkDraw(render);
    for (final List<String> row in rows) {
      for (final String cell in row) {
        for (final FieldSegment segment in split(render(cell))) {
          if (segment.answer case final String answer) {
            _checkExpression(answer, ExpressionForm.simplified);
          } else if (!_isText(segment.text)) {
            throw FormatException('Unbalanced formula in "${segment.text}"');
          }
        }
      }
    }
  }

  @override
  Map<String, dynamic> get _answerJson => {
    'fields': isTable ? rows : rows.single.single,
  };
}

/// Represents a question whose items must be put in order.
class OrderQuestion extends ChapterQuestion {
  /// The order question type.
  static const String type = 'order';

  /// The items, in the expected order.
  final List<String> items;

  /// The sign shown between two consecutive items, such as `$<$`.
  final String? separator;

  /// Creates a new order question instance.
  const OrderQuestion({
    required super.chapterId,
    super.category,
    required super.text,
    super.explanation,
    super.figure,
    super.template,
    required this.items,
    this.separator,
  });

  /// Creates a new order question instance from a given JSON map.
  OrderQuestion.fromJson(super.chapterId, super.json) : items = _list(json, 'items'), separator = _field(json, 'separator'), super._fromJson();

  @override
  String get questionType => type;

  @override
  void validate() {
    super.validate();
    if (items.length < 3 || !items.every(_isText)) {
      throw const FormatException('Expected at least three items');
    }
    if (separator != null && !_isText(separator)) {
      throw const FormatException('Invalid separator');
    }
  }

  @override
  void checkDraw(String Function(String text) render) {
    super.checkDraw(render);
    final List<String> rendered = [for (final String item in items) render(item)];
    if (rendered.toSet().length != rendered.length) {
      throw FormatException('Two items are identical ($rendered)');
    }
  }

  @override
  Map<String, dynamic> get _answerJson => {
    'items': items,
    if (separator != null) 'separator': separator,
  };
}

/// Checks that an expected expression can be read, is written cleanly and
/// would be accepted in the required [form].
void _checkExpression(String answer, ExpressionForm form) {
  if (RegExp(r'[+-]\s*[+-]').hasMatch(answer)) {
    throw FormatException(
      'Expected an answer without consecutive signs, got $answer',
    );
  }
  Expression expression;
  try {
    expression = Expression.parse(answer);
  } on ExpressionException catch (exception) {
    throw FormatException('Invalid expression $answer (${exception.message})');
  }
  if (!expression.accepts(expression, form: form)) {
    throw FormatException('The answer $answer is not ${form.name}');
  }
}

/// Checks for visible content and paired math delimiters.
bool _isText(String? value) => value != null && value.trim().isNotEmpty && RegExp(r'(?<!\\)\$').allMatches(value).length.isEven;

/// Reads an optional field of type [T], or a required one when [T] is not nullable.
T _field<T>(Map<String, dynamic> json, String key) => switch (json[key]) {
  T value => value,
  _ => throw FormatException(
    'Expected the $key field to be a ${T.toString().replaceAll('?', '')}',
  ),
};

/// Reads a list of [T].
List<T> _list<T>(Map<String, dynamic> json, String key) => switch (json[key]) {
  List<Object?> values when values.every((value) => value is T) => values.cast<T>(),
  _ => throw FormatException('Expected the $key field to be a list'),
};

/// Reads a list of distinct [T].
Set<T> _set<T>(Map<String, dynamic> json, String key) {
  final List<T> values = _list(json, key);
  final Set<T> result = values.toSet();
  if (result.length != values.length) {
    throw FormatException('Expected distinct values in the $key field');
  }
  return result;
}
