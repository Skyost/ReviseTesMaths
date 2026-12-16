import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:jovial_svg/jovial_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/widgets/animations/fade_in.dart';
import 'package:revise_tes_maths/widgets/animations/scale_in.dart';

/// Allows to display an image with a halftone background.
class ImageWithHalftoneBackground extends StatefulWidget {
  /// The read image function.
  final Future<ScalableImage> Function() readImage;

  /// The background max width.
  final double backgroundMaxWidth;

  /// The image max width.
  final double imageMaxWidth;

  /// The background color.
  final Color backgroundColor;

  /// Creates a new image with halftone background instance.
  const ImageWithHalftoneBackground({
    super.key,
    required this.readImage,
    this.backgroundMaxWidth = 400,
    this.imageMaxWidth = 200,
    this.backgroundColor = Colors.red,
  });

  @override
  State<StatefulWidget> createState() => _ImageWithHalftoneBackgroundState();
}

/// The image with halftone background state.
class _ImageWithHalftoneBackgroundState extends State<ImageWithHalftoneBackground> with AutomaticKeepAliveClientMixin<ImageWithHalftoneBackground> {
  /// The image background.
  ScalableImage? imageBackground;

  /// The image.
  ScalableImage? image;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ScalableImage imageBackground = await ScalableImage.fromSIAsset(rootBundle, 'assets/images/halftone-background.si');
      ScalableImage image = await widget.readImage();
      if (mounted) {
        setState(() {
          this.imageBackground = imageBackground;
          this.image = image;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    double backgroundSize = math.min(MediaQuery.sizeOf(context).width, widget.backgroundMaxWidth);
    double size = math.min(MediaQuery.sizeOf(context).width, widget.imageMaxWidth);
    if (imageBackground == null || image == null) {
      return SizedBox(
        width: backgroundSize,
        height: backgroundSize,
      );
    }
    return Stack(
      alignment: Alignment.center,
      children: [
        Center(
          child: SizedBox(
            height: backgroundSize,
            width: backgroundSize,
            child: FadeInWidget(
              delay: const Duration(milliseconds: 500),
              duration: const Duration(milliseconds: 2000),
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(widget.backgroundColor, BlendMode.srcATop),
                child: ScalableImageWidget(
                  si: imageBackground!,
                ),
              ),
            ),
          ),
        ),
        Center(
          child: SizedBox(
            height: size,
            width: size,
            child: ScaleInWidget(
              curve: Curves.bounceInOut,
              child: ScalableImageWidget(
                si: image!,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  bool get wantKeepAlive => imageBackground != null && image != null;
}
