import 'package:flutter/widgets.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// The logo, lit by default or animated on the welcome screen.
class LightBulb extends StatelessWidget {
  /// The transition from off to lit. A missing animation leaves the bulb lit.
  final Animation<double>? light;

  /// Creates the bulb for the current interface style.
  const LightBulb({super.key, this.light});

  // The new illustrations use a grayscale copy of the bulb when it is off.
  static const _luminance = [0.2126, 0.7152, 0.0722, 0.0, 0.0];
  static const _unlit = ColorFilter.matrix([..._luminance, ..._luminance, ..._luminance, 0, 0, 0, 1, 0]);

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    Widget image(String name, {ColorFilter? colorFilter}) => VectorGraphic(
      loader: AssetBytesLoader(palette.illustration(name)),
      colorFilter: colorFilter,
    );

    // The original illustration has a separate overlay for the glowing glass.
    final Widget bulb = image(palette.original ? 'lightbulb-light' : 'lightbulb');
    return Stack(
      fit: StackFit.expand,
      children: [
        if (palette.original) image('lightbulb-empty') else if (light != null) image('lightbulb', colorFilter: _unlit),
        FadeTransition(opacity: light ?? const AlwaysStoppedAnimation(1), child: bulb),
      ],
    );
  }
}
