import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as path;

/// The physical dimensions of the Flutter capture and the final artwork.
enum Device {
  /// Android phone.
  phone(pixelWidth: 1170, pixelHeight: 2532, ratio: 2.7, posterWidth: 1080, posterHeight: 1920),

  /// Android tablet.
  tablet(pixelWidth: 1600, pixelHeight: 2560, ratio: 2, posterWidth: 1600, posterHeight: 2560),

  /// iPhone in portrait orientation.
  iphone(pixelWidth: 1290, pixelHeight: 2796, ratio: 3, posterWidth: 1290, posterHeight: 2796),

  /// iPad in portrait orientation.
  ipad(pixelWidth: 2064, pixelHeight: 2752, ratio: 8 / 3, posterWidth: 2064, posterHeight: 2752);

  /// The size of the raw screenshot in pixels.
  final int pixelWidth;
  final int pixelHeight;

  /// Number of physical pixels per logical pixel.
  final double ratio;

  /// The width and height of a store screenshot.
  final int posterWidth;
  final int posterHeight;

  /// Creates a device profile.
  const Device({
    required this.pixelWidth,
    required this.pixelHeight,
    required this.ratio,
    required this.posterWidth,
    required this.posterHeight,
  });

  /// The width of the Flutter viewport in logical pixels.
  double get width => pixelWidth / ratio;

  /// The height of the Flutter viewport in logical pixels.
  double get height => pixelHeight / ratio;

  /// Whether to use the iOS platform and frame.
  bool get apple => this == iphone || this == ipad;

  /// Whether this device is a tablet.
  bool get isTablet => this == tablet || this == ipad;
}

/// The order, filenames and two lines of each caption.
enum Scene {
  home(id: '01-home', title: 'Révise à', highlight: 'ton rythme'),
  figure(id: '02-figure', title: 'Lis les', highlight: 'graphiques'),
  pairs(id: '03-pairs', title: 'Trouve les', highlight: 'bonnes paires'),
  mental(id: '04-mental', title: 'Muscle ton', highlight: 'calcul mental'),
  fluency(id: '05-fluency', title: 'Travaille tes', highlight: 'automatismes'),
  correction(id: '06-correction', title: 'Comprends', highlight: 'tes erreurs'),
  score(id: '07-score', title: 'Suis tes', highlight: 'progrès'),
  grades(id: '08-grades', title: 'Choisis', highlight: 'ta classe');

  /// The filename without extension.
  final String id;

  /// The first line of the caption.
  final String title;

  /// The second line of the caption.
  final String highlight;

  /// Creates a new screenshot scene.
  const Scene({
    required this.id,
    required this.title,
    required this.highlight,
  });
}

/// A unique application state and its presentation image.
typedef Shot = ({Device device, String theme, Scene scene});

/// Relative paths shared by the generator and the gallery.
extension ShotPaths on Shot {
  /// The raw application capture.
  String get source => 'sources/${device.name}/$theme/${scene.id}.png';

  /// The captioned store image.
  String get poster => 'store/${device.name}/$theme/${scene.id}.png';
}

/// The selection shared by the Dart launcher and the Flutter renderer.
class Campaign {
  /// The output directory.
  final Directory output;

  /// The selected captures, in display order.
  final List<Shot> shots;

  /// Whether to render the Google Play banner and icon.
  final bool play;

  /// Whether to render the application.
  final bool capture;

  /// Whether to compose the final artwork.
  final bool compose;

  /// Creates a campaign from the validated CLI options.
  Campaign(ArgResults options)
    : output = Directory(options.option('output')!).absolute,
      capture = !options.flag('compose-only'),
      compose = !options.flag('capture-only'),
      play = !options.flag('capture-only') && (options.option('format') == null || options.option('format') == 'play') && options.option('scene') == null && options.option('theme') == null,
      shots = [
        for (final Device device in Device.values)
          if (options.option('format') == null || device.name == options.option('format'))
            for (final String theme in ['light', 'dark'])
              if (options.option('theme') == null || theme == options.option('theme'))
                for (final Scene scene in Scene.values)
                  if (options.option('scene') == null || scene.id == options.option('scene')) (device: device, theme: theme, scene: scene),
      ] {
    if (options.rest.isNotEmpty) {
      throw FormatException('Arguments inattendus ${options.rest.join(' ')}');
    }
    if (!capture && !compose) {
      throw const FormatException('Les options --capture-only et --compose-only sont incompatibles.');
    }
    if (shots.isEmpty && !play) {
      throw const FormatException('Le format play ne prend ni scène, ni thème, ni --capture-only.');
    }
  }

  /// Command-line options. Paths are resolved relative to the Flutter project.
  static ArgParser get parser => ArgParser()
    ..addOption('format', allowed: [...Device.values.map((device) => device.name), 'play'], help: 'Format de sortie. Le format play produit la bannière et l’icône.')
    ..addOption('theme', allowed: ['light', 'dark'], help: 'Thème de l’application.')
    ..addOption('scene', allowed: Scene.values.map((scene) => scene.id), help: 'Écran à générer.')
    ..addOption('output', defaultsTo: 'build/screenshots', help: 'Répertoire de destination.')
    ..addFlag('capture-only', negatable: false, help: 'Générer uniquement les captures brutes.')
    ..addFlag('compose-only', negatable: false, help: 'Réutiliser les captures brutes déjà présentes.')
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Afficher cette aide.');

  /// Resolves an output file without platform-dependent separators in the gallery.
  File file(String relativePath) => File(path.join(output.path, path.fromUri(relativePath)));
}
