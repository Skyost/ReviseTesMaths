import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:image/image.dart' as img;

import 'campaign.dart';

/// The paper, ink and flat colours of the original π logo.
const Color _paper = Color(0xffffebbe);
const Color _ink = Color(0xff141820);
const Color _coral = Color(0xffed574a);
const Color _teal = Color(0xff428e8e);
const Color _gold = Color(0xffffc83d);
const Color _white = Color(0xfffffcf0);

/// Decodes the original at its full resolution.
Future<ui.Image> _read(File file) async {
  final ui.Codec codec = await ui.instantiateImageCodec(file.readAsBytesSync());
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}

/// Rasterizes artwork directly at its final size and encodes an opaque RGB PNG.
Future<void> _write(File file, int width, int height, void Function(Canvas) paint) async {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  paint(Canvas(recorder));
  final ui.Picture picture = recorder.endRecording();
  final ui.Image rendered = await picture.toImage(width, height);
  picture.dispose();
  try {
    final Uint8List rgba = (await rendered.toByteData())!.buffer.asUint8List();
    final img.Image rgb = img.Image(width: width, height: height, numChannels: 3);
    final Uint8List bytes = rgb.buffer.asUint8List();
    for (int i = 0, j = 0; i < rgba.length; i += 4) {
      bytes[j++] = rgba[i];
      bytes[j++] = rgba[i + 1];
      bytes[j++] = rgba[i + 2];
    }
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(img.encodePng(rgb, filter: img.PngFilter.sub));
  } finally {
    rendered.dispose();
  }
}

/// Places the complete capture in a portrait frame without stretching it.
Future<void> compose(Shot shot, File source, File output) async {
  final Device device = shot.device;
  final ui.Image screen = await _read(source);
  try {
    if (screen.width != (device.width * device.ratio).round() || screen.height != (device.height * device.ratio).round()) {
      throw FormatException('Dimensions inattendues pour ${source.path}. Régénère cette capture.');
    }
    await _write(output, device.posterWidth, device.posterHeight, (canvas) {
      // Draw in units of one thousandth of the poster width.
      canvas.scale(device.posterWidth / 1000);
      final double height = 1000 * device.posterHeight / device.posterWidth;
      final bool alternate = shot.scene.index.isOdd;
      _background(canvas, height, alternate);
      _headline(canvas, shot.scene.title, shot.scene.highlight, Offset(500, height * 0.134), math.min(162, height * 0.108), 850, alternate);
      _ornaments(canvas, height, alternate);
      _device(canvas, shot, screen, height);
    });
  } finally {
    screen.dispose();
  }
}

/// Generates the two Google Play assets shared by all themes.
Future<void> createPlayAssets(Campaign campaign) async {
  final ui.Image logo = await _read(File('tool/screenshots/assets/logo.png'));
  try {
    await _write(campaign.file('store/icon.png'), 512, 512, (canvas) {
      canvas.drawColor(_paper, BlendMode.src);
      canvas.drawImage(logo, Offset.zero, Paint());
    });
  } finally {
    logo.dispose();
  }

  // The banner already has its own diagonal and halftone dots.
  final ui.Image foreground = await _read(File('assets/icon/foreground.png'));
  try {
    final source = Rect.fromLTWH(0, 0, foreground.width.toDouble(), foreground.height.toDouble());
    await _write(campaign.file('store/feature_graphic.png'), 1024, 500, (canvas) {
      canvas.scale(1.024);
      _background(canvas, 500 / 1.024, false);
      canvas.save();
      canvas.translate(219, 244);
      canvas.rotate(-0.075);
      canvas.drawImageRect(foreground, source, const Rect.fromLTWH(-168, -168, 336, 336), Paint()..filterQuality = FilterQuality.high);
      canvas.restore();
      _headline(canvas, 'Révise', 'tes maths !', const Offset(677, 240), 126, 490, false);
      _star(canvas, const Offset(868, 90), 34);
      _star(canvas, const Offset(472, 382), 24);
    });
  } finally {
    foreground.dispose();
  }
}

/// Repeats the diagonal split and the fading halftone screen of the app icon.
void _background(Canvas canvas, double height, bool alternate) {
  canvas.drawColor(_paper, BlendMode.src);
  final double left = height * (alternate ? 0.38 : 0.59);
  final double right = height * (alternate ? 0.59 : 0.38);
  final Path area = Path()
    ..moveTo(0, left)
    ..lineTo(1000, right)
    ..lineTo(1000, height)
    ..lineTo(0, height)
    ..close();
  canvas.drawPath(area, Paint()..color = alternate ? _coral : _teal);
  final Paint dot = Paint();
  for (int row = 0; row * 14 < height + 10; row++) {
    final double y = row * 14;
    for (double x = row.isEven ? 0 : 7; x <= 1007; x += 14) {
      final double distance = y - (left + (right - left) * x / 1000);
      dot.color = distance > 0 ? const Color(0x4011242e) : const Color(0xa6ffffff);
      final double radius = 1.2 + 3.8 * (1 - (distance.abs() / (height * 0.48)).clamp(0, 1));
      canvas.drawCircle(Offset(x, y), radius, dot);
    }
  }
}

/// Two hand-lettered lines with rounded outlines and an offset ink shadow.
void _headline(Canvas canvas, String title, String highlight, Offset center, double size, double maxWidth, bool alternate) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(-0.035);
  // Accents in Luckiest Guy extend beyond the cap height of the second line.
  final double accent = RegExp('[ÀÂÉÈÊËÎÏÔÙÛÜ]').hasMatch(highlight.toUpperCase()) ? 0.14 : 0;
  _line(canvas, title, -size * (0.43 + accent), size * 0.90, maxWidth, _white);
  _line(canvas, highlight, size * (0.45 + accent), size, maxWidth, alternate ? _gold : _coral);
  canvas.restore();
}

/// Fits one line as a unit, preserving the width of each letter and its outline.
void _line(Canvas canvas, String text, double y, double size, double maxWidth, Color fill) {
  TextPainter layout(Paint paint) => TextPainter(
    text: TextSpan(
      text: text.toUpperCase(),
      style: TextStyle(fontFamily: 'LuckiestGuy', fontSize: size, letterSpacing: size * 0.025, foreground: paint),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final TextPainter outline = layout(
    Paint()
      ..color = _ink
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.085,
  );
  final TextPainter letters = layout(Paint()..color = fill);
  canvas.save();
  canvas.translate(0, y);
  canvas.scale(math.min(1, maxWidth / letters.width));
  final Offset origin = Offset(-letters.width / 2, -letters.height / 2);
  outline.paint(canvas, origin.translate(size * 0.025, size * 0.055));
  outline.paint(canvas, origin);
  letters.paint(canvas, origin);
  canvas.restore();
  outline.dispose();
  letters.dispose();
}

/// Adds small arithmetic symbols in the margins of the frame.
void _ornaments(Canvas canvas, double height, bool alternate) {
  _star(canvas, Offset(103, height * 0.32), 40);
  _star(canvas, Offset(910, height * 0.66), 47);
  _star(canvas, Offset(87, height * 0.83), 24);
  for (final (String symbol, Offset center, double angle) in [
    ('+', Offset(890, height * 0.36), 0.25),
    ('×', Offset(105, height * 0.59), -0.15),
    ('÷', Offset(889, height * 0.88), -0.28),
  ]) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    _line(canvas, symbol, 0, 120, 100, alternate ? _paper : _gold);
    canvas.restore();
  }
}

/// Draws a four-point glint with the same ink outline as the title.
void _star(Canvas canvas, Offset center, double radius) {
  final Path shape = Path()..moveTo(center.dx, center.dy - radius);
  for (int i = 1; i <= 8; i++) {
    final double angle = i * math.pi / 4;
    final double length = i.isOdd ? radius * 0.32 : radius;
    shape.lineTo(center.dx + math.sin(angle) * length, center.dy - math.cos(angle) * length);
  }
  canvas.drawPath(shape, Paint()..color = _white);
  canvas.drawPath(
    shape,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = _ink
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 6,
  );
}

/// Draws a bezel, a status bar and the gesture indicator outside the raw image.
void _device(Canvas canvas, Shot shot, ui.Image screen, double height) {
  final Device device = shot.device;
  final double width = device.width.toDouble();
  final double top = device.apple && !device.isTablet ? 48 : 28;
  final double bottom = device.isTablet ? 18 : 24;
  final double bezel = device.isTablet ? 17 : 10;
  final double radius = device.isTablet ? 25 : 39;
  final double total = device.height + top + bottom;
  final double scale = math.min(740 / (width + 2 * bezel), height * 0.71 / (total + 2 * bezel));
  final bool dark = shot.theme == 'dark';
  canvas.save();
  canvas.translate(500, height * 0.61);
  canvas.scale(scale);
  canvas.translate(-width / 2, -total / 2);
  final Rect bounds = Rect.fromLTWH(0, 0, width, total);
  final RRect outer = RRect.fromRectAndRadius(bounds.inflate(bezel), Radius.circular(radius + bezel));
  final RRect inner = RRect.fromRectAndRadius(bounds, Radius.circular(radius));
  canvas.drawRRect(outer.shift(Offset(bezel, bezel * 1.35)), Paint()..color = const Color(0x7312222d));
  canvas.drawRRect(outer, Paint()..color = const Color(0xff0a0c11));
  canvas.drawRRect(
    outer.deflate(2),
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xff52525b)
      ..strokeWidth = 2,
  );
  final Color fg = dark ? const Color(0xffffffff) : const Color(0xff09090b);
  canvas.clipRRect(inner);
  canvas.drawRRect(inner, Paint()..color = dark ? const Color(0xff09090b) : const Color(0xffffffff));
  final Rect source = Rect.fromLTWH(0, 0, screen.width.toDouble(), screen.height.toDouble());
  canvas.drawImageRect(screen, source, Rect.fromLTWH(0, top, width, device.height.toDouble()), Paint()..filterQuality = FilterQuality.high);
  _status(canvas, device, top, fg);
  canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(width / 2, total - 9), width: width * 0.32, height: 4), const Radius.circular(4)), Paint()..color = fg);
  canvas.restore();
}

/// The status bar is drawn only in the store artwork.
void _status(Canvas canvas, Device device, double height, Color foreground) {
  final double width = device.width.toDouble();
  final double y = height * 0.56;
  final Paint paint = Paint()..color = foreground;
  final TextPainter clock = TextPainter(
    text: TextSpan(
      text: '9:41',
      style: TextStyle(fontFamily: 'packages/forui/Inter', fontWeight: FontWeight.w600, fontSize: 13, color: foreground),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  clock.paint(canvas, Offset(32, y - clock.height / 2));
  clock.dispose();
  if (!device.isTablet) {
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(width / 2, y), width: device.apple ? 114 : 10, height: device.apple ? 30 : 10), const Radius.circular(16)), Paint());
  }
  for (int i = 0; i < 4; i++) {
    canvas.drawRect(Rect.fromLTWH(width - 76 + i * 4, y + 2 - i * 2, 3, 3 + i * 2), paint);
  }
  canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(width - 55, y - 5, 21, 10), const Radius.circular(2)), paint);
  canvas.drawRect(Rect.fromLTWH(width - 33, y - 2, 2, 4), paint);
}
