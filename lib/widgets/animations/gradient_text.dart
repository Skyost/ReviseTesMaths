import 'package:material_ui/material_ui.dart';

/// The gradient animation text widget.
class AnimatedGradientText extends StatefulWidget {
  /// Text to display.
  final String text;

  /// Text style for the text.
  final TextStyle textStyle;

  /// List of colors for the gradient.
  final List<Color> colors;

  /// Duration of the gradient animation.
  final Duration duration;

  /// Whether to reverse the gradient animation.
  final bool? reverse;

  /// Transform for the gradient.
  final GradientTransform? transform;

  /// Creates a new gradient animation text widget.
  const AnimatedGradientText({
    required this.text,
    required this.textStyle,
    required this.colors,
    required this.duration,
    this.reverse,
    this.transform,
    super.key,
  });

  @override
  State<AnimatedGradientText> createState() => _AnimatedGradientTextState();
}

class _AnimatedGradientTextState extends State<AnimatedGradientText> with SingleTickerProviderStateMixin {
  /// Animation controller for the gradient.
  late AnimationController animationController = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  /// Animation for the gradient.
  late Animation animation = Tween(begin: 0.0, end: 1.0).animate(animationController)..addListener(updateStops);

  /// List of colors for the gradient.
  late List<Color> colors = [
    widget.colors.last,
    ...widget.colors,
    ...widget.colors,
  ];

  /// List of stops for the gradient.
  late List<double> stops = buildStopsList();

  @override
  void initState() {
    super.initState();
    animationController.repeat(reverse: widget.reverse ?? false);
  }

  /// Updates the stops list based on the animation value.
  void updateStops() {
    setState(() => stops = buildStopsList());
  }

  /// Creates stops dynamically based on the animation value.
  List<double> buildStopsList() {
    int n = widget.colors.length;
    double diff = 1 / n;
    int multiplier = -1 * n;
    List<double> stops = [];

    while (multiplier <= n) {
      stops.add(animation.value + (multiplier * diff));
      multiplier++;
    }

    return stops;
  }

  @override
  Widget build(BuildContext context) {
    LinearGradient gradient = LinearGradient(
      tileMode: TileMode.clamp,
      transform: widget.transform,
      stops: stops,
      colors: colors,
    );
    return ShaderMask(
      shaderCallback: (bounds) => gradient.createShader(Offset.zero & bounds.size),
      child: Text(
        widget.text,
        style: widget.textStyle.copyWith(color: Colors.white),
      ),
    );
  }

  @override
  void dispose() {
    animation.removeListener(updateStops);
    animationController.dispose();
    super.dispose();
  }
}
