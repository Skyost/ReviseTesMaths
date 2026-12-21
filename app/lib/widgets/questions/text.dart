import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:val_latex_flutter/val_latex_flutter.dart';

/// A widget that displays the question text.
class QuestionTextWidget extends StatelessWidget {
  /// The parsed question text.
  final String text;

  /// The text align.
  final TextAlign? textAlign;

  /// The text color.
  final Color? textColor;

  /// Whether the text labels a button or a choice. Screen readers then read each formula
  /// as a whole, along with the control, instead of moving through its parts.
  final bool isLabel;

  final bool _prompt;

  /// Creates a new question text widget instance.
  const QuestionTextWidget({
    super.key,
    required this.text,
    this.textAlign,
    this.textColor,
    this.isLabel = false,
  }) : _prompt = false;

  /// Centers the exercise prompt using the current style's heading size.
  const QuestionTextWidget.prompt(this.text, {super.key}) : textColor = null, textAlign = TextAlign.center, isLabel = false, _prompt = true;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = _prompt && context.palette.modern
        ? context.theme.typography.body.lg.copyWith(fontSize: MediaQuery.sizeOf(context).width < 360 ? 18 : 20, fontWeight: .w700, height: 1.35, letterSpacing: -0.5)
        : textColor == null
        ? null
        : context.theme.typography.body.md.copyWith(color: textColor);
    // Keep full-size fractions inside a sentence. The extra pixel on each side
    // allows for rounding when Markdown clips the top of a tall formula.
    Widget buildFormula(String tex) {
      final formula = Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: Math.tex(
          _prepare(tex),
          displayMode: true,
          block: false,
          wrap: true,
          overflow: .shrink,
          speechLanguage: .french,
          textStyle: (style ?? context.theme.typography.body.md).copyWith(color: textColor ?? context.theme.colors.foreground),
        ),
      );
      return isLabel
          ? Semantics(
              label: _speak(tex),
              excludeSemantics: true,
              child: formula,
            )
          : formula;
    }

    // Markdown may interpret isolated operators such as $<$ as punctuation.
    // Send standalone math answers directly to the formula renderer.
    final RegExpMatch? formula = RegExp(r'^\$([^$]+)\$$').firstMatch(text);
    if (formula != null) {
      final Widget math = buildFormula(formula[1]!);
      return textAlign == TextAlign.center ? Center(widthFactor: 1, heightFactor: 1, child: math) : math;
    }
    // Tables and emphasis need Markdown. Formulas then sit in the text as widgets.
    if (_markdown.hasMatch(text)) {
      final String markdown = text.splitMapJoin(
        RegExp(r'(\()?\$([^$]*)\$(\)?(?:[.,]| [?:;])?)'),
        onMatch: (match) {
          // Keep isolated operators from being read as Markdown punctuation.
          String tex = match[2]!;
          if (const {'=', '+', '<', '>', '-'}.contains(tex)) {
            tex = '\\mathord{$tex}';
          }
          // Flutter can wrap immediately before or after an inline widget, even
          // inside parentheses or before a full stop. Keep these marks on the same
          // line as the formula.
          // After the parenthesis, a leading minus must stay a sign.
          if (match[1] != null) {
            tex = '\\text{(}${tex.replaceFirst(RegExp(r'^-'), '{-}')}';
          }
          if (match[3]!.isNotEmpty) {
            tex += '\\text{${match[3]}}';
          }
          return '\$$tex\$';
        },
        onNonMatch: _bindPunctuation,
      );
      // Tiles default to single-line titles. Keep the text legible even when
      // a choice spans multiple lines or contains inline formulas.
      final content = DefaultTextStyle(
        // Code inherits this style. Its font would otherwise draw `!=` as `≠`, `<=` as `⩽`, …
        style: DefaultTextStyle.of(context).style.copyWith(fontFeatures: const [FontFeature.disable('calt')]),
        child: GptMarkdown(
          markdown,
          textAlign: textAlign,
          useDollarSignsForLatex: true,
          style: style,
          // Let each column take only the space needed by its numbers and arrows.
          // Longer tables remain scrollable without splitting signs from their values.
          styleSheet: GptMarkdownStyleSheet(
            table: TableStyle(
              borderColor: context.theme.colors.mutedForeground,
              headerBackground: context.theme.colors.muted,
              cellPadding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
              columnWidth: const IntrinsicColumnWidth(),
            ),
            // A program is read, not copied: no header, whose icons the app does not bundle anyway.
            codeBlock: const CodeBlockStyle(showLanguageLabel: false, showCopyButton: false),
          ),
          inlineLatexBuilder: (formula) => formula.asWidgetSpan(buildFormula(formula.tex)),
          blockLatexBuilder: (formula) => buildFormula(formula.tex),
        ),
      );
      return _prompt ? Center(heightFactor: 1, child: content) : content;
    }
    // Otherwise, break the lines of text and formulas together, as TeX does: a long formula
    // breaks after a relation or an operator, and the text goes on after its last line.
    final TextStyle ambient = DefaultTextStyle.of(context).style.merge(style);
    final String prepared = text.splitMapJoin(
      _formulaWithMarks,
      onMatch: (match) {
        // MathText reads `$ x $` as text, like Pandoc.
        String tex = _prepare(match[2]!.trim());
        // A symbol on its own, such as `$\perp$`, is named rather than used: no spacing around it.
        tex = RegExp(r'^(\\[a-zA-Z]+|[=+<>-])$').hasMatch(tex) ? '\\mathord{$tex}' : '\\displaystyle $tex';
        // A line can break right after a formula. Punctuation is part of the
        // formula, so that it stays with it.
        if (match[3]!.isNotEmpty) {
          // A fraction ends with a little space of its own: the punctuation would seem detached.
          if (match[3]!.startsWith(RegExp('[.,]')) && RegExp(r'\\[dt]?frac\{(?:[^{}]|\{[^{}]*\})*\}\{(?:[^{}]|\{[^{}]*\})*\}$').hasMatch(tex)) {
            tex += r'\kern-0.12em';
          }
          tex += '\\text{${match[3]}}';
        }
        // After the parenthesis, a leading minus must stay a sign.
        if (match[1] != null) {
          tex = '\\text{(}${tex.replaceFirst(RegExp(r'^\\displaystyle -'), r'\displaystyle {-}')}';
        }
        return '\$$tex\$';
      },
      onNonMatch: _bindPunctuation,
    );
    // Tiles default to single-line titles. Keep the text legible even when
    // a choice spans multiple lines or contains inline formulas.
    final content = DefaultTextStyle(
      style: ambient,
      child: Semantics(
        // Formulas are read in French, as part of the sentence.
        label: text.splitMapJoin(
          RegExp(r'\$([^$]+)\$'),
          onMatch: (match) => _speak(match[1]!),
          onNonMatch: (plain) => plain,
        ),
        excludeSemantics: true,
        child: MathText(
          prepared,
          textAlign: textAlign,
          markdown: false,
          // TeX would break lines at any space, French spaces before punctuation included.
          balanceLines: false,
          // Text inside formulas (units, punctuation, words) matches the surrounding text.
          textFonts: MathTextFonts(roman: ambient.fontFamily ?? kTextFontFamily, fallback: ambient.fontFamilyFallback ?? const []),
        ),
      ),
    );
    // A short prompt does not fill the width, so the text alignment alone would leave it on the left.
    return _prompt ? Center(heightFactor: 1, child: content) : content;
  }

  /// Text that needs Markdown: a table, emphasis, or code.
  static final RegExp _markdown = RegExp(r'^\s*\||\*\*|(?<![\w*\\])\*\S|`', multiLine: true);

  /// A formula, with an opening parenthesis before it and the punctuation after it.
  static final RegExp _formulaWithMarks = RegExp(r'(\()?\$([^$]+)\$((?:\)|[.,]|[ \u00A0][?!:;])*)');

  /// French settings for numbers and units, written `\qty{5{,}89}{km}` or `\unit{cm}`.
  static const String _frenchUnits = r'\sisetup{output-decimal-marker={,}, group-separator={\,}, group-minimum-digits=4}';

  /// Commands of the units package.
  static final RegExp _unitCommand = RegExp(r'\\(?:qty|unit|num)\b');

  /// Applies the French conventions to a formula.
  static String _prepare(String tex) {
    // French typesetting slants inequality signs: ⩽ and ⩾.
    final String french = _orientBrackets(tex).replaceAllMapped(RegExp(r'\\([gl])eq?(?![a-zA-Z])'), (match) => '\\${match[1]}eqslant');
    return _unitCommand.hasMatch(french) ? '$_frenchUnits $french' : french;
  }

  /// Reads a formula in French. Units are left to the screen reader, which knows how to say
  /// « cm² », and the digits of a number are read together.
  static String _speak(String tex) => toSpeech(
    parseLatex(
      tex
          .replaceAllMapped(RegExp(r'\\qty\{((?:[^{}]|\{[^{}]*\})*)\}\{([^{}]*)\}'), (match) => '${match[1]}\\text{ ${_unitText(match[2]!)}}')
          .replaceAllMapped(RegExp(r'\\unit\{([^{}]*)\}'), (match) => '\\text{ ${_unitText(match[1]!)}}'),
    ),
    language: .french,
  ).replaceAll(RegExp(r'(?<=\d) (?=\d)'), '');

  /// A unit as plain text, such as `cm^2` for « cm² ».
  static String _unitText(String unit) => unit.replaceAll('^2', '²').replaceAll('^3', '³').replaceAll(r'\percent', '%').replaceAll(r'\euro', '€').replaceAll(r'\degreeCelsius', '°C');

  /// Keeps French punctuation and closing quotes from starting a line.
  static String _bindPunctuation(String plain) => plain.replaceAll(RegExp(r' (?=[?!:;»](\s|$))'), '\u00A0').replaceAll('« ', '«\u00A0');

  /// Spaces French intervals such as `]-3;1[` properly. TeX takes `]` for a closing bracket,
  /// and would read the minus sign that follows as a subtraction.
  static String _orientBrackets(String tex) => tex
      .replaceAllMapped(RegExp(r'(^|=|\\in|\\cup|\\cap)((?:\s|\\ )*)\]'), (match) => '${match[1]}${match[2]}\\mathopen{]}')
      .replaceAllMapped(RegExp(r'\[(?=(?:\s|\\ )*(?:\\c[ua]p|=))'), (match) => r'\mathclose{[}');
}
