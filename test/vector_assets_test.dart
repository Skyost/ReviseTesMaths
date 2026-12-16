import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:vector_graphics/vector_graphics.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Every SVG illustration is bundled as a decodable vector graphic', () async {
    final illustrations = Directory('assets/images').listSync(recursive: true).whereType<File>().where((file) => file.path.endsWith('.svg'));
    expect(illustrations, isNotEmpty);

    for (final file in illustrations) {
      final asset = path.split(file.path).join('/');
      final info = await vg.loadPicture(AssetBytesLoader(asset), null);
      try {
        expect(info.size.isEmpty, isFalse, reason: asset);
      } finally {
        info.picture.dispose();
      }
    }
  });
}
