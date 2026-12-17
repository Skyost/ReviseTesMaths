import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/settings/show_intro.dart';
import 'package:revise_tes_maths/pages/grades.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/animations/scale_in.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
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
      spacing: kSeparatorSize,
      children: [
        Center(child: _LightBulb()),
        const _Title(),
        const Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Bienvenue ! ',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextSpan(
                text: 'Cette petite application, conçue et développée intégralement par un professeur de mathématiques sur son temps libre, te permettra de réviser tes mathématiques, quelle que soit ta classe ou ton niveau.\n',
              ),
              TextSpan(text: 'Les exercices sont regroupés par chapitre et sont en accord avec les programmes de l\'Éducation Nationale.\n'),
            ],
          ),
        ),
        Text(
          'Choisis ta classe pour commencer 👇',
          style: context.theme.typography.display.lg.copyWith(fontWeight: FontWeight.bold, color: context.theme.colors.primary),
          textAlign: TextAlign.center,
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
  @override
  State<StatefulWidget> createState() => _LightBulbState();
}

/// The light bulb widget state.
class _LightBulbState extends State<_LightBulb> with AutomaticKeepAliveClientMixin<_LightBulb>, TickerProviderStateMixin {
  /// The wink animation controller.
  late final AnimationController winkAnimationController = AnimationController(vsync: this);

  /// The light animation controller.
  late final AnimationController lightAnimationController = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    startWinkAnimation();
    startLightAnimation();
  }

  /// Starts the wink animation.
  Future<void> startWinkAnimation() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) {
      return;
    }
    await winkAnimationController.animateTo(0.5, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    await winkAnimationController.animateTo(0, duration: const Duration(milliseconds: 200), curve: Curves.easeInOut);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) {
      return;
    }
    await winkAnimationController.animateTo(1, duration: const Duration(milliseconds: 800), curve: Curves.easeInOut);
  }

  /// Starts the light animation.
  Future<void> startLightAnimation() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) {
      return;
    }
    await lightAnimationController.animateTo(1, duration: const Duration(milliseconds: 2000));
    lightAnimationController.repeat(min: 0.25, max: 1, period: const Duration(milliseconds: 1500), reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    AppPalette palette = context.palette;
    final size = math.min(MediaQuery.sizeOf(context).width, 280.0);
    final circle = size * 0.78;
    final bulb = size * 0.62;
    Widget dots(Color color) => VectorGraphic(
      loader: const AssetBytesLoader('assets/images/halftone-background.svg'),
      width: circle * 1.3,
      height: circle * 1.3,
      fit: BoxFit.cover,
      colorFilter: ColorFilter.mode(color, BlendMode.srcATop),
    );
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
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
                    opacity: lightAnimationController,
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
                  OverflowBox(maxWidth: circle * 1.3, maxHeight: circle * 1.3, child: dots(AppPalette.aqua)),
                ],
              ),
            ),
          ),
          // Comic rays and glints appear once the bulb is lit.
          FadeTransition(
            opacity: winkAnimationController,
            child: ScaleTransition(
              scale: Tween(begin: 0.85, end: 1.0).animate(winkAnimationController),
              child: CustomPaint(
                size: Size.square(size),
                painter: _RaysPainter(ink: palette.line, glint: context.theme.colors.card),
              ),
            ),
          ),
          SizedBox.square(
            dimension: bulb,
            child: VectorGraphic(
              loader: const AssetBytesLoader('assets/images/intro/lightbulb-empty.svg'),
              height: bulb,
              imageBuilder: (context, child) => ScaleInWidget(
                curve: Curves.ease,
                duration: const Duration(milliseconds: 300),
                child: child,
              ),
            ),
          ),
          SizedBox.square(
            dimension: bulb,
            child: FadeTransition(
              opacity: winkAnimationController,
              child: VectorGraphic(
                loader: const AssetBytesLoader('assets/images/intro/lightbulb-light.svg'),
                height: bulb,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    winkAnimationController.dispose();
    lightAnimationController.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;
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

/// The name of the app, with "maths" highlighted in yellow like on the website.
class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    TextStyle style = TextStyle(
      fontFamily: kDisplayFontFamily,
      fontSize: 44,
      height: 1.15,
      letterSpacing: 0.5,
      color: context.theme.colors.foreground,
    );
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Révise tes '),
          // A yellow sticker, readable in both themes.
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Transform.rotate(
              angle: -0.04,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: AppPalette.sun,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: context.palette.line, width: 2.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  shadows: context.palette.shadow(4),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
                  child: Text('maths', style: style.copyWith(color: AppPalette.ink)),
                ),
              ),
            ),
          ),
          const TextSpan(text: ' !'),
        ],
      ),
      style: style,
      textAlign: TextAlign.center,
    );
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
    _star(canvas, Offset(size.width * 0.17, size.height * 0.2), size.width * 0.06);
    _star(canvas, Offset(size.width * 0.86, size.height * 0.62), size.width * 0.045);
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
