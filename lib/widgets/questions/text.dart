import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:forui/forui.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';

/// A widget that displays the question text.
class QuestionTextWidget extends StatelessWidget {
  /// The parsed question text.
  final ParseResult text;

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
  Widget build(BuildContext context) => GptMarkdown(
    text.unwrappedString,
    textAlign: textAlign,
    useDollarSignsForLatex: true,
    style: textColor == null ? null : context.theme.typography.base.copyWith(color: textColor),
    latexBuilder: (context, tex, textStyle, inline) {
      Math math = Math.tex(
        tex,
        textStyle: textStyle,
        mathStyle: MathStyle.script,
        textScaleFactor: 1,
        options: MathOptions(
          sizeUnderTextStyle: MathSize.large,
          color: textColor ?? context.theme.colors.foreground,
          fontSize: context.theme.typography.base.fontSize,
        ),
      );
      List<Math> parts = math.texBreak().parts;
      List<InlineSpan> children = [];
      for (Math part in parts) {
        children.add(
          WidgetSpan(
            baseline: TextBaseline.alphabetic,
            alignment: PlaceholderAlignment.baseline,
            child: part,
          ),
        );
        children.add(const TextSpan(text: ' '));
      }
      children.removeLast();
      return Text.rich(
        TextSpan(
          children: children,
        ),
      );
    },
  );
}
