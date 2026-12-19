import 'package:flutter/widgets.dart';

/// Types [text] one character at a time. The text not typed yet stays transparent,
/// so the lines never move while it appears.
class TypewriterText extends StatefulWidget {
  /// The text to type.
  final String text;

  /// The text style.
  final TextStyle? style;

  /// The time needed to type each character.
  final Duration speed;

  /// Creates a new typewriter text instance.
  const TypewriterText(
    this.text, {
    super.key,
    this.style,
    this.speed = const Duration(milliseconds: 40),
  });

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

/// The typewriter text state.
class _TypewriterTextState extends State<TypewriterText> with SingleTickerProviderStateMixin {
  /// Counts the typed characters.
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: widget.speed * widget.text.length,
  )..forward();

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final int typed = (widget.text.length * controller.value).round();
      return Text.rich(
        TextSpan(
          children: [
            TextSpan(text: widget.text.substring(0, typed)),
            TextSpan(
              text: widget.text.substring(typed),
              style: const TextStyle(color: Color(0x00000000)),
            ),
          ],
        ),
        style: widget.style,
      );
    },
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
