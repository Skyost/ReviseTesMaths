import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/utils/grade_colors.dart';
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
    final labelParts = widget.grade.lettering;
    final colors = widget.grade.colors;

    /// Draws both layers of the grade on a single line, including the STMG suffix.
    Widget createText({Color? color, Paint? foreground, List<Shadow>? shadows}) {
      TextStyle textStyle = TextStyle(
        fontFamily: kDisplayFontFamily,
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
              text: labelParts.level,
              children: [
                WidgetSpan(
                  child: Transform.translate(
                    offset: const Offset(6, -60),
                    child: Text(
                      labelParts.ordinal,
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
                if (labelParts.track.isNotEmpty)
                  TextSpan(
                    text: ' ${labelParts.track}',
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
        translation: Offset(0, labelParts.ordinal.contains('è') ? 0.15 : 0.12),
        child: label,
      );
    }

    // The grade name is always written next to this illustration.
    return ExcludeSemantics(
      child: Stack(
        children: [
          Container(
            color: colors.background,
            height: widget.height,
            width: widget.width,
            child: VectorGraphic(
              loader: const AssetBytesLoader('assets/images/grades.svg'),
              height: widget.height,
              colorFilter: ColorFilter.mode(colors.dots, BlendMode.srcATop),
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
                  color: colors.text,
                  shadows: [
                    Shadow(
                      offset: const Offset(-1, -1),
                      color: colors.text.lighten(0.4),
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
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
