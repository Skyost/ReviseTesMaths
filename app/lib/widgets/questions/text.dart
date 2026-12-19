import 'package:flutter/widgets.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:forui/forui.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';

/// A widget that displays the question text.
class QuestionTextWidget extends StatelessWidget {
  /// The parsed question text.
  final String text;

  /// The text align.
  final TextAlign? textAlign;

  /// The text color.
  final Color? textColor;

  /// Keep formulas intact when a table measures the intrinsic width of its cells.
  final bool tableCell;

  final bool _prompt;

  const QuestionTextWidget.prompt(this.text, {super.key}) : textColor = null, textAlign = TextAlign.center, tableCell = false, _prompt = true;

  /// Creates a new question text widget instance.
  const QuestionTextWidget({
    super.key,
    required this.text,
    this.textAlign,
    this.textColor,
    this.tableCell = false,
  }) : _prompt = false;

  @override
  Widget build(BuildContext context) {
    final style = _prompt && context.palette.byGrade
        ? context.theme.typography.body.lg.copyWith(fontSize: MediaQuery.sizeOf(context).width < 360 ? 18 : 20, fontWeight: .w700, height: 1.35, letterSpacing: -0.5)
        : textColor == null
        ? null
        : context.theme.typography.body.md.copyWith(color: textColor);
    // Markdown may interpret isolated operators such as $<$ as punctuation.
    // Send standalone math answers directly to the formula renderer.
    RegExpMatch? formula = RegExp(r'^\$([^$]+)\$$').firstMatch(text);
    if (formula != null) {
      return _buildFormula(context, formula[1]!, style ?? DefaultTextStyle.of(context).style);
    }
    String markdown = text.replaceAllMapped(RegExp(r'(\()?\$([^$]*)\$(\)?(?:[.,]| [?:;])?)'), (match) {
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
    });
    // Tiles default to single-line titles. Keep the text legible even when
    // a choice spans multiple lines or contains inline formulas.
    return DefaultTextStyle(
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
        inlineLatexBuilder: (formula) => formula.asWidgetSpan(_buildFormula(formula.context, formula.tex, formula.style)),
        blockLatexBuilder: (formula) => _buildFormula(formula.context, formula.tex, formula.style),
      ),
    );
  }

  /// Renders TeX in the current theme and allows long expressions to wrap at operators.
  Widget _buildFormula(BuildContext context, String tex, TextStyle textStyle) {
    Math math = Math.tex(
      tex,
      textStyle: textStyle,
      options: MathOptions(
        color: textColor ?? context.theme.colors.foreground,
        fontSize: _prompt && context.palette.byGrade ? textStyle.fontSize : context.theme.typography.body.md.fontSize,
      ),
    );
    // A table can scroll horizontally and its cells should each retain a
    // whole formula. Keep line breaks available for longer explanations.
    final table = tableCell || text.contains('\n|') || text.startsWith('|');
    final parts = table ? [math] : math.texBreak().parts;
    return Text.rich(
      TextSpan(
        children: [
          for (int i = 0; i < parts.length; i++) ...[
            if (i > 0) const TextSpan(text: '\u2009'),
            WidgetSpan(
              // flutter_math cannot measure a dry baseline during table layout.
              // Allow for rounding when a cell is slightly narrower than its formula.
              alignment: table ? PlaceholderAlignment.middle : PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: FittedBox(fit: BoxFit.scaleDown, child: parts[i]),
            ),
          ],
        ],
      ),
      overflow: TextOverflow.clip,
      textAlign: textAlign,
    );
  }
}
