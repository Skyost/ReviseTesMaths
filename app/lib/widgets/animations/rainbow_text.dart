import 'package:material_ui/material_ui.dart';

/// A text whose rainbow slowly scrolls, unless the animations are disabled.
class RainbowText extends StatefulWidget {
  /// The text.
  final String text;

  /// Creates a new rainbow text instance.
  const RainbowText(this.text, {super.key});

  @override
  State<RainbowText> createState() => _RainbowTextState();
}

/// Moves the rainbow by the width of the text at each turn.
class _RainbowTextState extends State<RainbowText> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(vsync: this, duration: const Duration(seconds: 10));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.stop();
    } else if (!controller.isAnimating) {
      controller.repeat();
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, child) => ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => LinearGradient(
        // The first color is repeated at the end, so that the loop has no seam.
        colors: const [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.purple, Colors.red],
        tileMode: TileMode.repeated,
        transform: _Slide(controller.value),
      ).createShader(Offset.zero & bounds.size),
      child: child,
    ),
    child: Text(widget.text),
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

/// Moves a gradient by a [fraction] of its width.
class _Slide extends GradientTransform {
  final double fraction;

  const _Slide(this.fraction);

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) => Matrix4.translationValues(bounds.width * fraction, 0, 0);
}
