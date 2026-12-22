import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ui/kit.dart';

/// The pattern's note shape: one dot per note at its height, joined by a
/// line. Notes already sung in this repeat fill, the sounding one glows.
class PatternContourPainter extends CustomPainter {
  PatternContourPainter({
    required this.steps,
    required this.line,
    required this.idle,
    required this.lit,
    required this.glow,
    this.current,
    this.dot = 7,
    this.silentStep,
  });

  /// A step drawn faint: its place is kept, its note is not sung.
  final int? silentStep;
  final List<int> steps;
  final int? current;
  final Color line, idle, lit, glow;
  final double dot;

  @override
  void paint(Canvas canvas, Size size) {
    final lo = steps.reduce(math.min), hi = steps.reduce(math.max);
    final pad = dot * 2.2;
    Offset at(int i) {
      final x = steps.length == 1
          ? size.width / 2
          : pad + (size.width - 2 * pad) * i / (steps.length - 1);
      final f = hi == lo ? 0.5 : (steps[i] - lo) / (hi - lo);
      return Offset(x, size.height - pad - (size.height - 2 * pad) * f);
    }

    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < steps.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = current == null && dot < 4
            ? idle.withValues(alpha: 0.5)
            : line
        ..style = PaintingStyle.stroke
        ..strokeWidth = dot < 4 ? 1.5 : 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    if (current != null && current! > 0) {
      final sung = Path()..moveTo(at(0).dx, at(0).dy);
      for (var i = 1; i <= current!; i++) {
        sung.lineTo(at(i).dx, at(i).dy);
      }
      canvas.drawPath(
        sung,
        Paint()
          ..color = lit
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
    for (var i = 0; i < steps.length; i++) {
      final c = at(i);
      if (silentStep != null && steps[i] == silentStep) {
        canvas.drawCircle(c, dot * 0.5, Paint()..color = idle);
      } else if (i == current) {
        canvas.drawCircle(c, dot * 2.2, Paint()..color = glow);
        canvas.drawCircle(c, dot * 1.4, Paint()..color = lit);
      } else if (current != null && i < current!) {
        canvas.drawCircle(c, dot, Paint()..color = lit);
      } else if (dot < 4) {
        canvas.drawCircle(c, dot, Paint()..color = idle);
      } else {
        canvas.drawCircle(c, dot, Paint()..color = TC.card);
        canvas.drawCircle(
          c,
          dot,
          Paint()
            ..color = idle
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PatternContourPainter old) =>
      old.current != current ||
      old.steps != steps ||
      old.silentStep != silentStep ||
      old.lit != lit ||
      old.line != line;
}
