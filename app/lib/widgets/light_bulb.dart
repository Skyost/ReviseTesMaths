import 'package:flutter/widgets.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// The logo, lit by default or animated on the welcome screen.
class LightBulb extends StatelessWidget {
  final Animation<double>? light;

  const LightBulb({super.key, this.light});

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const VectorGraphic(loader: AssetBytesLoader('assets/images/intro/lightbulb-empty.svg')),
      FadeTransition(
        opacity: light ?? const AlwaysStoppedAnimation(1),
        child: const VectorGraphic(loader: AssetBytesLoader('assets/images/intro/lightbulb-light.svg')),
      ),
    ],
  );
}
