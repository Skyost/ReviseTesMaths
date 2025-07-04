import 'package:flutter/material.dart';

/// A widget that scales in.
class ScaleInWidget extends StatefulWidget {
  /// The child widget.
  final Widget child;

  /// The delay of the animation.
  final Duration delay;

  /// The duration of the animation.
  final Duration duration;

  /// The curve of the animation.
  final Curve curve;

  /// Creates a new scale in widget.
  const ScaleInWidget({
    super.key,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 500),
    this.curve = Curves.linear,
    required this.child,
  });

  @override
  State<StatefulWidget> createState() => _ScaleInWidgetState();
}

/// The scale in widget state.
class _ScaleInWidgetState extends State<ScaleInWidget> with AutomaticKeepAliveClientMixin<ScaleInWidget> {
  /// The current scale.
  double scale = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(widget.delay);
      if (mounted) {
        setState(() => scale = 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return AnimatedScale(
      scale: scale,
      duration: widget.duration,
      curve: widget.curve,
      child: widget.child,
    );
  }

  @override
  bool get wantKeepAlive => scale != 0;
}
