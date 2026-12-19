import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'campaign.dart';

/// Checks every file before indexing the last successful selection.
void writeGallery(Campaign campaign) {
  final List<Map<String, Object>> images = [];
  final Map<String, StringBuffer> sections = {};

  void add(String section, String title, String file, int width, int height, {String? source}) {
    final RandomAccessFile png = campaign.file(file).openSync();
    try {
      final ByteData header = ByteData.sublistView(png.readSync(26));
      if (header.lengthInBytes != 26 || header.getUint32(0) != 0x89504e47 || header.getUint32(16) != width || header.getUint32(20) != height || file.startsWith('store/') && header.getUint8(25) != 2) {
        throw FormatException('Image ou dimensions incorrectes pour $file.');
      }
    } finally {
      png.closeSync();
    }
    images.add({
      'file': file,
      'width': width,
      'height': height,
      'source': ?source,
    });
    final String caption = const HtmlEscape().convert(title);
    sections.putIfAbsent(section, StringBuffer.new).writeln('''
      <figure>
        <a href="$file"><img loading="lazy" src="$file" width="$width" height="$height" alt="$caption"></a>
        <figcaption><strong>$caption</strong><a href="$file">PNG · $width × $height</a>
        ${source == null ? '' : '<a href="$source">Capture brute</a>'}</figcaption>
      </figure>''');
  }

  for (final Shot shot in campaign.shots) {
    final Device device = shot.device;
    final String section = '${device.name} · ${shot.theme == 'dark' ? 'Sombre' : 'Clair'}';
    final String title = '${shot.scene.title} ${shot.scene.highlight}';
    if (campaign.compose) {
      add(section, title, shot.poster, device.posterWidth, device.posterHeight, source: shot.source);
    } else {
      add(section, title, shot.source, (device.width * device.ratio).round(), (device.height * device.ratio).round());
    }
  }
  if (campaign.play) {
    add('Google Play', 'Bannière', 'store/feature_graphic.png', 1024, 500);
    add('Google Play', 'Icône', 'store/icon.png', 512, 512);
  }

  campaign.file('manifest.json').writeAsStringSync(const JsonEncoder.withIndent('  ').convert(images));
  campaign.file('index.html').writeAsStringSync('''<!doctype html>
<html lang="fr">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Captures · Révise tes maths !</title>
<style>
  body{margin:0 auto;padding:2rem 5%;max-width:1450px;background:#fff9ed;color:#142930;font:16px/1.5 system-ui,sans-serif}
  h1{letter-spacing:-.04em;margin:0} h2{margin:2.5rem 0 1rem;border-bottom:2px solid;text-transform:capitalize}
  nav,figcaption{display:flex;flex-wrap:wrap;gap:.25rem 1rem}
  a{color:#136062;text-underline-offset:.18em}
  section{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,260px),1fr));gap:2rem 1rem}
  figure{margin:0;max-width:420px} img{width:100%;height:auto;display:block;border-radius:6px;box-shadow:0 2px 6px #152b331a}
  figcaption{font-size:.875rem;padding:.65rem 0}strong{width:100%;font-size:1rem}
</style>
<h1>Révise tes maths !</h1>
<p>${images.length} visuels · <a href="manifest.json">Manifeste JSON</a></p>
<nav>${[for (final (index, section) in sections.keys.indexed) '<a href="#g$index">$section</a>'].join()}</nav>
${[for (final (index, section) in sections.entries.indexed) '<h2 id="g$index">${section.key}</h2><section>${section.value}</section>'].join('\n')}
</html>
''');
}
