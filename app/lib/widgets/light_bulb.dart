import 'package:flutter/widgets.dart';
import 'package:revise_tes_maths/widgets/animations/scale_in.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// The logo, lit by default or animated on the welcome screen.
class LightBulb extends StatelessWidget {
  final Animation<double>? light;

  const LightBulb({super.key, this.light});

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      VectorGraphic(
        loader: const AssetBytesLoader('assets/images/intro/lightbulb-empty.svg'),
        imageBuilder: light == null
            ? null
            : (context, child) => ScaleInWidget(
                curve: Curves.ease,
                duration: const Duration(milliseconds: 300),
                child: child,
              ),
      ),
      FadeTransition(
        opacity: light ?? const AlwaysStoppedAnimation(1),
        child: const VectorGraphic(loader: AssetBytesLoader('assets/images/intro/lightbulb-light.svg')),
      ),
    ],
  );
}
