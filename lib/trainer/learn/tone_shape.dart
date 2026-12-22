import 'dart:math';

import 'package:flutter/material.dart';

/// The answered item's tones as dots at their relative heights, joined:
/// up, down, a peak or a dip, made visible.
class ToneShape extends StatelessWidget {
  const ToneShape({super.key, required this.notes, required this.color});
  static const height = 44.0;
  final List<double> notes;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 40.0 + 36 * notes.length,
      height: height,
      child: CustomPaint(painter: _ShapePainter(notes, color)),
    ),
  );
}

class _ShapePainter extends CustomPainter {
  _ShapePainter(this.notes, this.color);
  final List<double> notes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (notes.length < 2) return;
    // Semitone-like scale: log of the frequency.
    final ys = [for (final n in notes) log(n)];
    final lo = ys.reduce(min), hi = ys.reduce(max);
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    const r = 6.0;
    final points = [
      for (var i = 0; i < notes.length; i++)
        Offset(
          r + (size.width - 2 * r) * i / (notes.length - 1),
          size.height - r - (size.height - 2 * r) * (ys[i] - lo) / span,
        ),
    ];
    final line = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(Path()..addPolygon(points, false), line);
    final dot = Paint()..color = color;
    for (final p in points) {
      canvas.drawCircle(p, r, dot);
    }
  }

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.color != color || old.notes != notes;
}
