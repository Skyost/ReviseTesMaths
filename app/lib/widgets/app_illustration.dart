import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/animations/fade_in.dart';
import 'package:revise_tes_maths/widgets/animations/scale_in.dart';
import 'package:revise_tes_maths/widgets/halftone.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// An animated illustration over a halftone or a disc tinted by the current grade.
class AppIllustration extends StatelessWidget {
  /// The foreground SVG compiled by Flutter.
  final String asset;

  /// The background max width.
  final double backgroundMaxWidth;

  /// The image max width.
  final double imageMaxWidth;

  /// The ink used for the dots in the original and neo-brutalism styles.
  final Color halftoneColor;

  /// Displays [asset] over the background of the selected style.
  const AppIllustration({
    super.key,
    required this.asset,
    required this.halftoneColor,
    this.backgroundMaxWidth = 400,
    this.imageMaxWidth = 200,
  });

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double backgroundSize = math.min(width, backgroundMaxWidth);
    final double imageSize = math.min(width, imageMaxWidth);
    final AppPalette palette = context.palette;
    final Color? gradeColor = palette.gradeColor;
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox.square(
          dimension: backgroundSize,
          child: FadeInWidget(
            delay: const Duration(milliseconds: 500),
            duration: const Duration(milliseconds: 2000),
            child: gradeColor == null ? CustomPaint(painter: HalftonePainter(halftoneColor, original: palette.original), isComplex: true) : _GradeDisc(color: gradeColor),
          ),
        ),
        SizedBox.square(
          dimension: imageSize,
          child: VectorGraphic(
            loader: AssetBytesLoader(asset),
            width: imageSize,
            imageBuilder: (context, child) => ScaleInWidget(
              curve: Curves.bounceInOut,
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}

/// Keep some breathing room around the disc without changing the layout.
class _GradeDisc extends StatelessWidget {
  final Color color;

  const _GradeDisc({required this.color});

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: 0.84,
    heightFactor: 0.84,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.25, -0.3),
          radius: 0.75,
          colors: [color.withValues(alpha: 0.05), color.withValues(alpha: 0.2)],
        ),
      ),
    ),
  );
}
