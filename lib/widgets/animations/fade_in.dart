import 'package:flutter/material.dart';

/// A widget that fades in.
class FadeInWidget extends StatefulWidget {
  /// The child widget.
  final Widget child;

  /// The delay of the animation.
  final Duration delay;

  /// The duration of the animation.
  final Duration duration;

  /// The curve of the animation.
  final Curve curve;

  /// Creates a new fade in widget.
  const FadeInWidget({
    super.key,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 500),
    this.curve = Curves.linear,
    required this.child,
  });

  @override
  State<StatefulWidget> createState() => _FadeInWidgetState();
}

/// The fade in widget state.
class _FadeInWidgetState extends State<FadeInWidget> with AutomaticKeepAliveClientMixin<FadeInWidget> {
  /// The current opacity.
  double opacity = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(widget.delay);
      if (mounted) {
        setState(() => opacity = 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return AnimatedOpacity(
      opacity: opacity,
      duration: widget.duration,
      curve: widget.curve,
      child: widget.child,
    );
  }

  @override
  bool get wantKeepAlive => opacity != 0;
}
