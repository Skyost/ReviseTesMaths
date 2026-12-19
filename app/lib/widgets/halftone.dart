import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A radial screen of dots, denser on the rectangular grade cards.
class HalftonePainter extends CustomPainter {
  static final ({Path neoBrutalism, Path original, Size size}) _illustration = _pattern(25, 25, 14);
  static final ({Path neoBrutalism, Path original, Size size}) _grade = _pattern(43, 30, 21.5);

  /// The ink used to paint the dots.
  final Color color;

  /// Whether to use the stronger variation in dot size of the original style.
  final bool original;
  final bool _isGrade;

  /// Creates a square halftone for an illustration.
  const HalftonePainter(this.color, {required this.original}) : _isGrade = false;

  /// Creates a finer, rectangular halftone for a grade card.
  const HalftonePainter.grade(this.color, {required this.original}) : _isGrade = true;

  /// Build each grid once in dot spacings, with the origin at its center.
  static ({Path neoBrutalism, Path original, Size size}) _pattern(int columns, int rows, double reach) {
    final neoBrutalism = Path();
    final original = Path();
    final random = math.Random(42);
    for (int row = 0; row < rows; row++) {
      for (int column = 0; column < columns; column++) {
        final center = Offset(column - (columns - 1) / 2, row - (rows - 1) / 2);
        final double distance = center.distance / reach;
        if (distance >= 1) {
          continue;
        }
        // Vary the ink on a fixed grid. Some dots disappear near the edges.
        final double radius = 0.65 * (1 - distance) * (1 + distance / 2);
        final double variation = (random.nextDouble() - 0.5) * (1 + distance);
        _dot(neoBrutalism, center, radius + variation * 0.075);
        _dot(original, center, radius + variation * 0.13);
      }
    }
    return (neoBrutalism: neoBrutalism, original: original, size: Size(columns.toDouble(), rows.toDouble()));
  }

  static void _dot(Path path, Offset center, double radius) {
    if (radius > 0) {
      path.addOval(Rect.fromCircle(center: center, radius: radius));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final ({Path neoBrutalism, Path original, Size size}) pattern = _isGrade ? _grade : _illustration;
    final double scale = math.min(size.width / pattern.size.width, size.height / pattern.size.height);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    canvas.drawPath(original ? pattern.original : pattern.neoBrutalism, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(HalftonePainter oldDelegate) => oldDelegate.color != color || oldDelegate.original != original || oldDelegate._isGrade != _isGrade;
}
