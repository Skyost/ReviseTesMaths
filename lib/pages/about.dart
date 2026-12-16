import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:jovial_svg/jovial_svg.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/widgets/app_card.dart';
import 'package:revise_tes_maths/widgets/animations/fade_in.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/image_with_halftone_background.dart';
import 'package:url_launcher/url_launcher.dart';

/// The about page.
class AboutPage extends ConsumerWidget {
  /// The route name.
  static const String routeName = '/about';

  /// Creates a new about page instance.
  const AboutPage({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    header: FHeader.nested(
      title: const Text('À propos'),
      prefixes: [
        FHeaderAction.back(
          onPress: () => Navigator.pop(context),
        ),
      ],
    ),
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
        child: ImageWithHalftoneBackground(
          readImage: () => ScalableImage.fromSIAsset(rootBundle, 'assets/images/about.si'),
          backgroundColor: const Color(0xff518e93),
        ),
      ),
      const Padding(
        padding: EdgeInsets.only(bottom: kSeparatorSize),
        child: Text(
          'Cette application a été imaginée, conçue et développée avec 💙 par Hugo Delaunay, professeur agrégé de mathématiques.',
          textAlign: TextAlign.center,
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize * 3),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: kSeparatorSize,
          runSpacing: kSeparatorSize,
          children: [
            IntrinsicWidth(
              child: FutureBuilder(
                future: canLaunchUrl(_issuesUrl),
                builder: (context, asyncSnapshot) => FButton(
                  prefix: const Icon(FLucideIcons.bug),
                  onPress: asyncSnapshot.data == true ? () => launchUrl(_issuesUrl) : null,
                  variant: .secondary,
                  child: Text(
                    'Bugs et suggestions',
                    style: context.theme.typography.body.sm,
                  ),
                ),
              ),
            ),
            IntrinsicWidth(
              child: FutureBuilder(
                future: canLaunchUrl(_contactUrl),
                builder: (context, asyncSnapshot) => FButton(
                  prefix: const Icon(FLucideIcons.mail),
                  onPress: asyncSnapshot.data == true ? () => launchUrl(_contactUrl) : null,
                  variant: .secondary,
                  child: Text(
                    'Contact',
                    style: context.theme.typography.body.sm.copyWith(color: context.theme.colors.foreground),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      AppCard(
        title: Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize),
          child: Icon(
            FLucideIcons.quote,
            color: context.theme.typography.body.md.color,
          ),
        ),
        subtitle: LayoutBuilder(
          builder: (context, constraints) {
            String text = 'J\'en ai découvert une démonstration véritablement merveilleuse que cette marge est trop étroite pour contenir.';
            TextStyle textStyle = context.theme.typography.body.sm;
            TextPainter textPainter = TextPainter(
              text: TextSpan(
                text: text,
                style: textStyle,
              ),
              textDirection: TextDirection.ltr,
            );
            textPainter.layout(maxWidth: constraints.maxWidth);
            return ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: textPainter.height,
              ),
              child: AnimatedTextKit(
                isRepeatingAnimation: false,
                animatedTexts: [
                  TyperAnimatedText(
                    text,
                    textStyle: textStyle,
                  ),
                ],
              ),
            );
          },
        ),
        child: FadeInWidget(
          delay: const Duration(milliseconds: 4600),
          child: Text.rich(
            TextSpan(
              text: '— Pierre de Fermat, à propos de son ',
              children: [
                TextSpan(
                  text: 'dernier théorème',
                  style: const TextStyle(decoration: TextDecoration.underline),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () => launchUrl(
                      Uri.https('fr.wikipedia.org', '/wiki/Dernier_théorème_de_Fermat'),
                    ),
                ),
              ],
            ),
            textAlign: TextAlign.right,
            style: context.theme.typography.body.xs,
          ),
        ),
      ),
    ],
  );

  /// The issues URL.
  Uri get _issuesUrl => Uri.parse('$kGithubUrl/issues');

  /// The contact URL.
  Uri get _contactUrl => Uri.parse(kContactUrl);
}
