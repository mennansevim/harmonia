import 'dart:math';

import 'package:flutter/material.dart';

import '../../domain/perception/melodic_contour.dart';

/// An answer's melody shape as a small zigzag with an arrow head: the icon
/// moves the way the tune does (a peak goes up and comes down).
class ContourGlyph extends StatelessWidget {
  const ContourGlyph(
    this.shape, {
    super.key,
    required this.color,
    required this.size,
  });
  final ContourShape shape;
  final Color color;

  /// Height of the glyph; it is a bit wider than tall.
  final double size;

  /// Heights of the line's points, 0 = low, 1 = high.
  static List<double> pointsOf(ContourShape shape) => switch (shape) {
    ContourShape.up => const [0, 0.4, 0.7, 1],
    ContourShape.down => const [1, 0.7, 0.4, 0],
    ContourShape.arch => const [0, 1, 0.1],
    ContourShape.valley => const [1, 0, 0.9],
  };

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(size * 1.35, size),
      painter: _ContourPainter(pointsOf(shape), color),
    ),
  );
}

class _ContourPainter extends CustomPainter {
  _ContourPainter(this.points, this.color);
  final List<double> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.height * 0.09;
    final inset = size.height * 0.1;
    final at = [
      for (var i = 0; i < points.length; i++)
        Offset(
          inset + (size.width - 2 * inset) * i / (points.length - 1),
          size.height - inset - (size.height - 2 * inset) * points[i],
        ),
    ];
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(Path()..addPolygon(at, false), paint);
    // Arrow head along the last stretch.
    final tip = at.last;
    final back = atan2(
      at[at.length - 2].dy - tip.dy,
      at[at.length - 2].dx - tip.dx,
    );
    final head = size.height * 0.28;
    canvas.drawPath(
      Path()..addPolygon([
        for (final turn in [-0.65, 0.0, 0.65])
          turn == 0
              ? tip
              : tip + Offset(cos(back + turn), sin(back + turn)) * head,
      ], false),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ContourPainter old) =>
      old.color != color || old.points != points;
}
