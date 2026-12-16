import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:jovial_svg/jovial_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/settings/show_intro.dart';
import 'package:revise_tes_maths/pages/grades.dart';
import 'package:revise_tes_maths/widgets/animations/gradient_text.dart';
import 'package:revise_tes_maths/widgets/animations/scale_in.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';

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
        Center(child: _LightBulb()),
        Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize),
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Révise tes '),
                WidgetSpan(
                  baseline: TextBaseline.alphabetic,
                  alignment: PlaceholderAlignment.baseline,
                  child: AnimatedGradientText(
                    text: 'maths',
                    duration: const Duration(seconds: 10),
                    textStyle: context.theme.typography.display.xl4.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    colors: [
                      Colors.red,
                      Colors.orange,
                      Colors.yellow,
                      Colors.green,
                      Colors.blue,
                      Colors.purple,
                    ],
                  ),
                ),
                const TextSpan(text: ' !'),
              ],
            ),
            style: context.theme.typography.display.xl4.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Bienvenue ! ',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextSpan(
                text: 'Cette petite application, conçue et développée intégralement par un professeur de mathématiques sur son temps libre, te permettra de réviser tes mathématiques, quelque soit ta classe ou ton niveau.\n',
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
        Padding(
          padding: const EdgeInsets.only(top: kSeparatorSize),
          child: FButton(
            prefix: const Icon(FLucideIcons.cornerDownRight),
            onPress: () async {
              Grade? grade = await Navigator.pushNamed(context, GradePickerPage.routeName) as Grade?;
              if (grade != null && context.mounted) {
                ref.read(showIntroSettingsEntryProvider.notifier).changeValue(false);
                ref.read(currentGradeProvider.notifier).changeGrade(grade);
                Navigator.pop(context);
              }
            },
            child: const Text('Choisis ta classe'),
          ),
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
  /// The light bulb image background.
  ScalableImage? lightBulbBackground;

  /// The empty light bulb image.
  ScalableImage? emptyLightBulb;

  /// The filled light bulb image.
  ScalableImage? filledLightBulb;

  /// The wink animation controller.
  late final AnimationController winkAnimationController = AnimationController(vsync: this);

  /// The light animation controller.
  late final AnimationController lightAnimationController = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ScalableImage lightBulbBackground = await ScalableImage.fromSIAsset(rootBundle, 'assets/images/halftone-background.si');
      ScalableImage emptyLightBulb = await ScalableImage.fromSIAsset(rootBundle, 'assets/images/intro/lightbulb-empty.si');
      ScalableImage filledLightBulb = await ScalableImage.fromSIAsset(rootBundle, 'assets/images/intro/lightbulb-light.si');
      if (mounted) {
        setState(() {
          this.lightBulbBackground = lightBulbBackground;
          this.emptyLightBulb = emptyLightBulb;
          this.filledLightBulb = filledLightBulb;
        });
        startWinkAnimation();
        startLightAnimation();
      }
    });
  }

  /// Starts the wink animation.
  Future<void> startWinkAnimation() async {
    await Future.delayed(const Duration(milliseconds: 500));
    await winkAnimationController.animateTo(0.5, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    await winkAnimationController.animateTo(0, duration: const Duration(milliseconds: 200), curve: Curves.easeInOut);
    await Future.delayed(const Duration(milliseconds: 500));
    await winkAnimationController.animateTo(1, duration: const Duration(milliseconds: 800), curve: Curves.easeInOut);
  }

  /// Starts the wink animation.
  Future<void> startLightAnimation() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    await lightAnimationController.animateTo(1, duration: const Duration(milliseconds: 2000));
    lightAnimationController.repeat(min: 0.25, max: 1, period: const Duration(milliseconds: 1500), reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    double backgroundSize = math.min(MediaQuery.sizeOf(context).width, 400);
    double size = math.min(MediaQuery.sizeOf(context).width, 200);
    if (lightBulbBackground == null || emptyLightBulb == null || filledLightBulb == null) {
      return SizedBox(
        width: backgroundSize,
        height: backgroundSize,
      );
    }
    return Stack(
      alignment: Alignment.center,
      children: [
        Center(
          child: SizedBox(
            height: backgroundSize,
            width: backgroundSize,
            child: FadeTransition(
              opacity: lightAnimationController,
              child: ColorFiltered(
                colorFilter: const ColorFilter.mode(Color(0xfffed94f), BlendMode.srcATop),
                child: ScalableImageWidget(
                  si: lightBulbBackground!,
                ),
              ),
            ),
          ),
        ),
        Center(
          child: SizedBox(
            height: size,
            width: size,
            child: ScaleInWidget(
              curve: Curves.ease,
              duration: const Duration(milliseconds: 300),
              child: ScalableImageWidget(
                si: emptyLightBulb!,
              ),
            ),
          ),
        ),
        Center(
          child: SizedBox(
            height: size,
            width: size,
            child: FadeTransition(
              opacity: winkAnimationController,
              child: ScalableImageWidget(
                si: filledLightBulb!,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    winkAnimationController.dispose();
    lightAnimationController.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => emptyLightBulb != null || filledLightBulb != null;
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
