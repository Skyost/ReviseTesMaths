import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:revise_tes_maths/model/settings/settings.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:vector_graphics/vector_graphics.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Every interface style has the welcome and result illustrations', () {
    for (final InterfaceStyle style in InterfaceStyle.values) {
      final palette = AppPalette.of(style, Brightness.light);
      for (final name in [
        'pencil',
        'checkmark',
        if (palette.original) ...['lightbulb-empty', 'lightbulb-light'] else 'lightbulb',
      ]) {
        final String asset = palette.illustration(name);
        expect(File(asset).existsSync(), isTrue, reason: '${style.name}: $asset');
      }
    }
  });

  test('Every SVG illustration is bundled as a decodable vector graphic', () async {
    final Iterable<File> illustrations = Directory('assets/images').listSync(recursive: true).whereType<File>().where((file) => file.path.endsWith('.svg'));
    expect(illustrations, isNotEmpty);

    for (final file in illustrations) {
      final String asset = path.split(file.path).join('/');
      final PictureInfo info = await vg.loadPicture(AssetBytesLoader(asset), null);
      try {
        expect(info.size.isEmpty, isFalse, reason: asset);
      } finally {
        info.picture.dispose();
      }
    }
  });
}
