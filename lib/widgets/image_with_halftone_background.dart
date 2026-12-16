import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/widgets/animations/fade_in.dart';
import 'package:revise_tes_maths/widgets/animations/scale_in.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// Allows to display an image with a halftone background.
class ImageWithHalftoneBackground extends StatelessWidget {
  /// The foreground SVG compiled by Flutter.
  final String asset;

  /// The background max width.
  final double backgroundMaxWidth;

  /// The image max width.
  final double imageMaxWidth;

  /// The background color.
  final Color backgroundColor;

  /// Creates a new image with halftone background instance.
  const ImageWithHalftoneBackground({
    super.key,
    required this.asset,
    this.backgroundMaxWidth = 400,
    this.imageMaxWidth = 200,
    this.backgroundColor = Colors.red,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final backgroundSize = math.min(width, backgroundMaxWidth);
    final imageSize = math.min(width, imageMaxWidth);
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox.square(
          dimension: backgroundSize,
          child: VectorGraphic(
            loader: const AssetBytesLoader('assets/images/halftone-background.svg'),
            width: backgroundSize,
            colorFilter: ColorFilter.mode(backgroundColor, BlendMode.srcATop),
            imageBuilder: (context, child) => FadeInWidget(
              delay: const Duration(milliseconds: 500),
              duration: const Duration(milliseconds: 2000),
              child: child,
            ),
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
