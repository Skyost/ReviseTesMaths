import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/settings/settings.dart';
import 'package:revise_tes_maths/pages/grades.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/app_title.dart';
import 'package:revise_tes_maths/widgets/light_bulb.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// The intro page.
class IntroPage extends ConsumerWidget {
  /// The route name.
  static const String routeName = '/intro';

  /// Creates a new intro page.
  const IntroPage({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) => _GradeListEagerInitialization(
    child: AppScaffold(
      children: [
        const Center(child: _LightBulb()),
        const AppTitle(),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: const Text(
              'Révise à ton rythme, chapitre par chapitre. Les exercices ont été conçus par un professeur de maths et suivent le programme de ta classe.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        FButton(
          prefix: const Icon(FLucideIcons.cornerDownRight),
          onPress: () async {
            Grade? grade = await Navigator.pushNamed(context, GradePickerPage.routeName) as Grade?;
            if (grade != null && context.mounted) {
              ref.read(showIntroSettingsEntryProvider.notifier).changeValue(false);
              Navigator.pop(context);
            }
          },
          child: const Text('Choisis ta classe'),
        ),
      ],
    ),
  );
}

/// The light bulb widget.
class _LightBulb extends StatefulWidget {
  const _LightBulb();

  @override
  State<StatefulWidget> createState() => _LightBulbState();
}

/// The light bulb widget state.
class _LightBulbState extends State<_LightBulb> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.value = 1;
    } else if (controller.isDismissed) {
      controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final entrance = controller.drive(CurveTween(curve: const Interval(0, 0.6, curve: Curves.easeOutBack)));
    final light = controller.drive(CurveTween(curve: const Interval(0.3, 0.7, curve: Curves.easeInOut)));
    final rays = controller.drive(CurveTween(curve: const Interval(0.55, 1, curve: Curves.easeOut)));
    AppPalette palette = context.palette;
    final screen = MediaQuery.sizeOf(context);
    final size = math.min(screen.height * 0.34, (screen.width - kListPadding.horizontal).clamp(0.0, 280.0));
    final circle = size * 0.78;
    final bulb = size * 0.62;
    Widget dots(Color color) => VectorGraphic(
      loader: const AssetBytesLoader('assets/images/halftone-background.svg'),
      width: circle * 1.3,
      height: circle * 1.3,
      fit: BoxFit.cover,
      colorFilter: ColorFilter.mode(color, BlendMode.srcATop),
    );
    // The top ray extends above the circular illustration.
    return Padding(
      padding: EdgeInsets.only(top: size * 0.075),
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (palette.original)
              FadeTransition(opacity: light, child: dots(AppPalette.sun))
            else ...[
              Container(
                width: circle,
                height: circle,
                decoration: ShapeDecoration(
                  color: context.theme.colors.card,
                  shape: CircleBorder(side: BorderSide(color: palette.line, width: 2.5)),
                  shadows: palette.shadow(5),
                ),
                child: ClipOval(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // The light glows behind the dots, which stay aqua.
                      FadeTransition(
                        opacity: light,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: Alignment(0, -0.2),
                              colors: [AppPalette.sun, AppPalette.sun, Color(0x00FFDA47)],
                              stops: [0, 0.45, 1],
                            ),
                          ),
                          child: SizedBox.expand(),
                        ),
                      ),
                      OverflowBox(maxWidth: circle * 1.3, maxHeight: circle * 1.3, child: dots(palette.modern ? context.theme.colors.primary : AppPalette.aqua)),
                    ],
                  ),
                ),
              ),
              // Comic rays and glints appear once the bulb is lit.
              FadeTransition(
                opacity: rays,
                child: ScaleTransition(
                  scale: Tween(begin: 0.85, end: 1.0).animate(rays),
                  child: CustomPaint(
                    size: Size.square(size),
                    painter: _RaysPainter(ink: palette.modern ? context.theme.colors.primary : palette.line, glint: context.theme.colors.card),
                  ),
                ),
              ),
            ],
            SizedBox.square(
              dimension: bulb,
              child: ScaleTransition(
                scale: Tween(begin: 0.75, end: 1.0).animate(entrance),
                child: RotationTransition(
                  turns: Tween(begin: -0.035, end: 0.0).animate(entrance),
                  child: LightBulb(light: light),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

/// Eager initialization of the grade list.
class _GradeListEagerInitialization extends ConsumerWidget {
  /// The child widget.
  final Widget child;

  /// Creates a new eager initialization widget instance.
  const _GradeListEagerInitialization({
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(gradeListProvider);
    return child;
  }
}

/// Draws comic rays around the top of the bulb, and two glints.
class _RaysPainter extends CustomPainter {
  /// The color of the strokes.
  final Color ink;

  /// The fill of the glints.
  final Color glint;

  const _RaysPainter({
    required this.ink,
    required this.glint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Offset center = Offset(size.width / 2, size.height * 0.42);
    Paint stroke = Paint()
      ..color = ink
      ..strokeWidth = size.width * 0.022
      ..strokeCap = StrokeCap.round;
    for (double angle in [-150.0, -120.0, -90.0, -60.0, -30.0]) {
      double radians = angle * math.pi / 180;
      Offset direction = Offset(math.cos(radians), math.sin(radians));
      canvas.drawLine(center + direction * size.width * 0.4, center + direction * size.width * 0.48, stroke);
    }
    _star(canvas, Offset(size.width * 0.07, size.height * 0.30), size.width * 0.06);
    _star(canvas, Offset(size.width * 0.93, size.height * 0.70), size.width * 0.045);
  }

  /// Draws a four-point glint with an ink outline.
  void _star(Canvas canvas, Offset center, double radius) {
    Path shape = Path()..moveTo(center.dx, center.dy - radius);
    for (int i = 1; i <= 8; i++) {
      double angle = i * math.pi / 4;
      double length = i.isOdd ? radius * 0.32 : radius;
      shape.lineTo(center.dx + math.sin(angle) * length, center.dy - math.cos(angle) * length);
    }
    canvas.drawPath(shape, Paint()..color = glint);
    canvas.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = ink
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = radius * 0.18,
    );
  }

  @override
  bool shouldRepaint(_RaysPainter oldDelegate) => ink != oldDelegate.ink || glint != oldDelegate.glint;
}
