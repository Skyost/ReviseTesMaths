import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/utils/utils.dart';
import 'package:revise_tes_maths/widgets/animations/scale_in.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// A widget that displays a grade.
class GradeWidget extends StatefulWidget {
  /// The grade to display.
  final Grade grade;

  /// The height of the widget.
  final double height;

  /// The width of the widget.
  final double? width;

  /// Creates a new grade widget.
  const GradeWidget({
    super.key,
    required this.grade,
    this.height = 200,
    this.width = double.infinity,
  });

  @override
  State<StatefulWidget> createState() => _GradeWidgetState();
}

/// The grade widget state.
class _GradeWidgetState extends State<GradeWidget> with AutomaticKeepAliveClientMixin<GradeWidget> {
  @override
  Widget build(BuildContext context) {
    super.build(context);
    (String, String, String?) gradeParts = this.gradeParts;

    /// Draws both layers of the grade on a single line, including the STMG suffix.
    Widget createText({Color? color, Paint? foreground, List<Shadow>? shadows}) {
      TextStyle textStyle = TextStyle(
        fontFamily: 'LuckiestGuy',
        color: color,
        fontSize: 100,
        height: 1.5,
        fontWeight: FontWeight.bold,
        foreground: foreground,
        shadows: shadows,
        letterSpacing: 3,
      );
      // Fit the whole label, including its outline and shadow, inside the card.
      Widget label = FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text.rich(
            TextSpan(
              text: gradeParts.$1,
              children: [
                WidgetSpan(
                  child: Transform.translate(
                    offset: const Offset(6, -60),
                    child: Text(
                      gradeParts.$2,
                      textScaler: const TextScaler.linear(0.4),
                      style: textStyle.copyWith(
                        shadows: shadows == null
                            ? null
                            : [
                                for (Shadow shadow in shadows)
                                  Shadow(
                                    offset: shadow.offset * 0.6,
                                    color: shadow.color,
                                  ),
                              ],
                      ),
                    ),
                  ),
                ),
                if (gradeParts.$3 != null)
                  TextSpan(
                    text: ' ${gradeParts.$3}',
                    style: const TextStyle(
                      fontSize: 80,
                    ),
                  ),
              ],
            ),
            textAlign: TextAlign.center,
            style: textStyle,
          ),
        ),
      );
      // Center the visible lettering and shadow within the line, allowing for the accent in ème and ère.
      return FractionalTranslation(
        translation: Offset(0, gradeParts.$2.contains('è') ? 0.15 : 0.12),
        child: label,
      );
    }

    return Stack(
      children: [
        Container(
          color: backgroundColor,
          height: widget.height,
          width: widget.width,
          child: VectorGraphic(
            loader: const AssetBytesLoader('assets/images/grades.svg'),
            height: widget.height,
            colorFilter: ColorFilter.mode(dotsColor, BlendMode.srcATop),
            transitionDuration: const Duration(milliseconds: 200),
          ),
        ),
        Positioned.fill(
          child: Center(
            child: ScaleInWidget(
              duration: const Duration(milliseconds: 500),
              child: createText(
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 8
                  ..color = Colors.black,
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: Center(
            child: ScaleInWidget(
              duration: const Duration(milliseconds: 500),
              child: createText(
                color: textColor,
                shadows: [
                  Shadow(
                    offset: const Offset(-1, -1),
                    color: textColor.lighten(0.4),
                  ),
                  const Shadow(
                    offset: Offset(6, 10),
                    color: Colors.black,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;

  /// Returns the background color.
  Color get backgroundColor {
    (String, String, String?) gradeParts = this.gradeParts;
    if (gradeParts.$3 != null) {
      return switch (gradeParts.$1) {
        '1' => const Color(0xffff62c0),
        'T' || _ => const Color(0xfff9b408),
      };
    }
    return switch (gradeParts.$1) {
      '6' => const Color(0xffdd3b21),
      '5' => const Color(0xff26afd1),
      '4' => const Color(0xff30c5c0),
      '3' => const Color(0xfff9e508),
      '1' => const Color(0xff36ba91),
      'T' => const Color(0xffff5df1),
      '2' || _ => const Color(0xff1279c4),
    };
  }

  /// Returns the dots color.
  Color get dotsColor {
    (String, String, String?) gradeParts = this.gradeParts;
    if (gradeParts.$3 != null) {
      return switch (gradeParts.$1) {
        '1' => const Color(0xffff465e),
        'T' || _ => const Color(0xffe97c06),
      };
    }
    return switch (gradeParts.$1) {
      '6' => const Color(0xffb41812),
      '5' => const Color(0xff0a83c2),
      '4' => const Color(0xff0d8f9c),
      '3' => const Color(0xffe9a106),
      '1' => const Color(0xff249b71),
      'T' => const Color(0xffd102c4),
      '2' || _ => const Color(0xff0d61a9),
    };
  }

  /// Returns the text color.
  Color get textColor {
    (String, String, String?) gradeParts = this.gradeParts;
    if (gradeParts.$3 != null) {
      return switch (gradeParts.$1) {
        '1' => const Color(0xffffe062),
        'T' || _ => const Color(0xff1c926c),
      };
    }
    return switch (gradeParts.$1) {
      '6' => const Color(0xff0069cd),
      '5' => const Color(0xfffdcf0a),
      '4' => const Color(0xffe31f0d),
      '3' => const Color(0xffb626a6),
      '1' => const Color(0xffff4bc6),
      'T' => const Color(0xfffb8600),
      '2' || _ => const Color(0xfff99214),
    };
  }

  /// Returns the grade parts.
  (String, String, String?) get gradeParts {
    RegExp regex = RegExp('([0-9A-Z])(ème|nde|ère|ale)[ ]?(.*)');
    RegExpMatch? match = regex.firstMatch(widget.grade.short);
    if (match == null || match.groupCount < 2) {
      return (widget.grade.short.substring(1), '', null);
    }
    String? last = match.group(3);
    return (match.group(1)!, match.group(2)!, last?.isEmpty == true ? null : match.group(3));
  }
}
