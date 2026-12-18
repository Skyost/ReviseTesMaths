import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show showLicensePage;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/widgets/app_card.dart';
import 'package:revise_tes_maths/widgets/animations/fade_in.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/hint_text.dart';
import 'package:revise_tes_maths/widgets/image_with_halftone_background.dart';
import 'package:revise_tes_maths/widgets/link_button.dart';
import 'package:revise_tes_maths/widgets/tiles.dart';
import 'package:revise_tes_maths/widgets/animations/typewriter_text.dart';
import 'package:url_launcher/url_launcher.dart';

/// The version of the installed application.
final packageInfoProvider = FutureProvider<PackageInfo>((ref) => PackageInfo.fromPlatform());

/// The about page.
class AboutPage extends ConsumerWidget {
  /// The route name.
  static const String routeName = '/about';

  /// Creates a new about page instance.
  const AboutPage({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(packageInfoProvider).value;
    final version = info == null ? null : '${info.version} (${info.buildNumber})';
    return AppScaffold(
      header: FHeader.nested(
        title: const Text('À propos'),
        prefixes: [
          FHeaderAction.back(
            onPress: () => Navigator.pop(context),
          ),
        ],
      ),
      children: [
        const ImageWithHalftoneBackground(
          asset: 'assets/images/about.svg',
          backgroundColor: Color(0xff518e93),
        ),
        Column(
          spacing: kSeparatorSize,
          children: [
            const Text(
              'Cette application a été imaginée, conçue et développée avec 💙 par Hugo Delaunay, professeur agrégé de mathématiques.',
              textAlign: TextAlign.center,
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: kSeparatorSize,
              runSpacing: kSeparatorSize,
              children: [
                IntrinsicWidth(
                  child: LinkButton(
                    url: Uri.parse('$kGithubUrl/issues'),
                    icon: FLucideIcons.bug,
                    variant: .secondary,
                    child: Flexible(
                      child: Text(
                        'Bugs et suggestions',
                        style: context.theme.typography.body.sm,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
                IntrinsicWidth(
                  child: LinkButton(
                    url: Uri.parse(kContactUrl),
                    icon: FLucideIcons.mail,
                    variant: .secondary,
                    child: Flexible(
                      child: Text(
                        'Contact',
                        style: context.theme.typography.body.sm.copyWith(color: context.theme.colors.foreground),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        AppCard(
          title: Padding(
            padding: const EdgeInsets.only(bottom: kSeparatorSize),
            child: Icon(
              FLucideIcons.quote,
              color: context.theme.typography.body.md.color,
            ),
          ),
          subtitle: TypewriterText(
            'J\'en ai découvert une démonstration véritablement merveilleuse que cette marge est trop étroite pour contenir.',
            style: context.theme.typography.body.sm,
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
        FTileGroup(
          children: [
            NavigationTile(
              prefix: const Icon(FLucideIcons.shieldCheck),
              title: const Text('Politique de confidentialité', maxLines: 2),
              onPress: () => launchUrl(Uri.parse(kPrivacyUrl)),
            ),
            NavigationTile(
              prefix: const Icon(FLucideIcons.scale),
              title: const Text('Licences', maxLines: 2),
              subtitle: const Text('Bibliothèques et polices utilisées', maxLines: 3),
              onPress: () => showLicensePage(
                context: context,
                applicationName: 'Révise tes maths !',
                applicationVersion: version,
                applicationLegalese: 'Application libre sous licence GNU GPL v3.',
              ),
            ),
          ],
        ),
        if (version != null) HintText('Version $version', small: true, textAlign: TextAlign.center),
      ],
    );
  }
}
