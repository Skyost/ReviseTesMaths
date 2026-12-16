import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'artwork.dart';
import 'campaign.dart';
import 'capture.dart';
import 'demo.dart';

/// Runs in the Flutter test engine so no simulator or display server is needed.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  String? arguments = Platform.environment['RTM_SCREENSHOTS'];
  if (arguments == null) {
    throw StateError('Utilise dart run tool/screenshots/screenshots.dart.');
  }
  Campaign campaign = Campaign(Campaign.parser.parse(List<String>.from(jsonDecode(arguments))));
  Demo demo = Demo();
  setUpAll(loadFonts);

  for (Shot shot in campaign.shots) {
    testWidgets('${shot.device.name} ${shot.theme} ${shot.scene.id}', (tester) async {
      File source = campaign.file(shot.source);
      if (campaign.capture) {
        final bytes = await capture(tester, shot, demo);
        source.parent.createSync(recursive: true);
        source.writeAsBytesSync(bytes);
      }
      if (campaign.compose) {
        await tester.runAsync(() => compose(shot, source, campaign.file(shot.poster)));
      }
    });
  }

  if (campaign.play) {
    test('Google Play', () => createPlayAssets(campaign));
  }
}
