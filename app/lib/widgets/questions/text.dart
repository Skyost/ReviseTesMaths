import 'package:flutter/widgets.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:forui/forui.dart';
import 'package:gpt_markdown/gpt_markdown.dart';

/// A widget that displays the question text.
class QuestionTextWidget extends StatelessWidget {
  /// The parsed question text.
  final String text;

  /// The text align.
  final TextAlign? textAlign;

  /// The text color.
  final Color? textColor;

  /// Creates a new question text widget instance.
  const QuestionTextWidget({
    super.key,
    required this.text,
    this.textAlign,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    // Markdown may interpret isolated operators such as $<$ as punctuation.
    // Send standalone math answers directly to the formula renderer.
    RegExpMatch? formula = RegExp(r'^\$([^$]+)\$$').firstMatch(text);
    if (formula != null) {
      return _buildFormula(context, formula[1]!, DefaultTextStyle.of(context).style);
    }
    return GptMarkdown(
      text,
      textAlign: textAlign,
      useDollarSignsForLatex: true,
      style: textColor == null ? null : context.theme.typography.body.md.copyWith(color: textColor),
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
    );
  }

  /// Renders TeX in the current theme and allows long expressions to wrap at operators.
  Widget _buildFormula(BuildContext context, String tex, TextStyle textStyle) {
    Math math = Math.tex(
      tex,
      textStyle: textStyle,
      mathStyle: MathStyle.script,
      textScaleFactor: 1,
      options: MathOptions(
        sizeUnderTextStyle: MathSize.large,
        color: textColor ?? context.theme.colors.foreground,
        fontSize: context.theme.typography.body.md.fontSize,
      ),
    );
    List<Math> parts = math.texBreak().parts;
    return Text.rich(
      TextSpan(
        children: [
          for (int i = 0; i < parts.length; i++) ...[
            if (i > 0) const TextSpan(text: ' '),
            WidgetSpan(
              // flutter_math cannot measure a dry baseline during table layout.
              // Allow for rounding when a cell is slightly narrower than its formula.
              alignment: PlaceholderAlignment.middle,
              child: FittedBox(fit: BoxFit.scaleDown, child: parts[i]),
            ),
          ],
        ],
      ),
    );
  }
}
