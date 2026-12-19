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
          _orientBrackets(tex),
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
              label: toSpeech(parseLatex(tex), language: .french),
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
        if (match[1] != null) {
          tex = '\\text{(}$tex';
        }
        if (match[3]!.isNotEmpty) {
          tex += '\\text{${match[3]}}';
        }
        return '\$$tex\$';
      },
      // French punctuation never starts a line.
      onNonMatch: (plain) => plain.replaceAll(RegExp(r' (?=[?!:;»](\s|$))'), '\u00A0'),
    );
    // Tiles default to single-line titles. Keep the text legible even when
    // a choice spans multiple lines or contains inline formulas.
    final content = DefaultTextStyle(
      style: DefaultTextStyle.of(context).style,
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
        ),
        inlineLatexBuilder: (formula) => formula.asWidgetSpan(buildFormula(formula.tex)),
        blockLatexBuilder: (formula) => buildFormula(formula.tex),
      ),
    );
    // A short prompt does not fill the width, so the text alignment alone would leave it on the left.
    return _prompt ? Center(heightFactor: 1, child: content) : content;
  }

  /// Spaces French intervals such as `]-3;1[` properly. TeX takes `]` for a closing bracket,
  /// and would read the minus sign that follows as a subtraction.
  static String _orientBrackets(String tex) => tex
      .replaceAllMapped(RegExp(r'(^|=|\\in|\\cup|\\cap)((?:\s|\\ )*)\]'), (match) => '${match[1]}${match[2]}\\mathopen{]}')
      .replaceAllMapped(RegExp(r'\[(?=(?:\s|\\ )*\\c[ua]p)'), (match) => r'\mathclose{[}');
}
