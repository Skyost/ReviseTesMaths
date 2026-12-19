import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as path;

import 'campaign.dart';
import 'gallery.dart';

/// Launches the renderer explicitly, outside the regular Flutter test suite.
Future<void> main(List<String> arguments) async {
  try {
    Directory.current = File.fromUri(Platform.script).parent.parent.parent;
    final ArgParser parser = Campaign.parser;
    final ArgResults options = parser.parse(arguments);
    if (options.flag('help')) {
      stdout.writeln('dart run tool/screenshots/screenshots.dart [options]\n\n${parser.usage}');
      return;
    }
    final Campaign campaign = Campaign(options);
    if (!campaign.capture) {
      for (final Shot shot in campaign.shots) {
        if (!campaign.file(shot.source).existsSync()) {
          throw FormatException('Capture absente (${shot.source}). Relance la commande sans --compose-only.');
        }
      }
    }
    String flutter = Platform.isWindows ? 'flutter.bat' : 'flutter';
    if (Platform.environment['FLUTTER_ROOT'] case final String root) {
      flutter = path.join(root, 'bin', flutter);
    }
    final Process process = await Process.start(
      flutter,
      ['test', '--no-pub', '--reporter', 'expanded', '--timeout', '15m', 'tool/screenshots/generate.dart'],
      environment: {'RTM_SCREENSHOTS': jsonEncode(arguments)},
      mode: ProcessStartMode.inheritStdio,
      runInShell: Platform.isWindows,
    );
    exitCode = await process.exitCode;
    if (exitCode == 0) {
      writeGallery(campaign);
      stdout.writeln('Galerie disponible dans ${campaign.file('index.html').path}');
    }
  } on FormatException catch (error) {
    stderr.writeln('${error.message}\nUtilise --help pour afficher les options.');
    exitCode = 64;
  } on FileSystemException catch (error) {
    stderr.writeln(error);
    exitCode = 1;
  }
}
