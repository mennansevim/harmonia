import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'stage_tone.dart';

/// What the jelly scenes share: the rhythm screen's beats, the choir's
/// notes and parts. Colours, the squash and lean physics, the body's
/// outline and the ball. Display only.

/// What the bodies are painted with, the same on every stage and in light
/// and dark mode. The stage's own colours come from [StageColors].
abstract final class JellyColors {
  static const ice = Color(0xFFDCE9FF);
  static const caught = Color(0xFF5FF0C0);
  static const shifted = Color(0xFFFFD27A);
  static const face = Color(0xFF121F3D);
}

class JellyBody {
  /// Squash (s) and sideways lean (w) with their speeds.
  double s = 0, sv = 0, w = 0, wv = 0;

  /// The squash it settles at: above zero while the jelly holds a note.
  double rest = 0;

  bool get still =>
      (s - rest).abs() < 0.002 &&
      sv.abs() < 0.03 &&
      w.abs() < 0.004 &&
      wv.abs() < 0.06;

  void stop() => s = sv = w = wv = 0;

  /// Something lands on [bodies] at [i]: it squashes and nudges the ones
  /// beside it.
  static void strike(List<JellyBody> bodies, int i, [double force = 1]) {
    if (i < 0 || i >= bodies.length) return;
    bodies[i].sv -= 7.5 * force;
    if (i > 0) bodies[i - 1].w -= 2.4 / 3 * force;
    if (i + 1 < bodies.length) bodies[i + 1].w += 2.4 / 3 * force;
  }

  static void advance(List<JellyBody> bodies, double seconds) {
    // A long gap (a paused app) settles instead of being replayed.
    final dt = math.min(0.5, seconds);
    final steps = math.max(1, (dt / 0.004).ceil());
    final h = dt / steps;
    for (var q = 0; q < steps; q++) {
      for (final j in bodies) {
        j.sv += (-(j.s - j.rest) * 520 - j.sv * 9) * h;
        j.s += j.sv * h;
        j.wv += (-j.w * 300 - j.wv * 7) * h;
        j.w += j.wv * h;
      }
    }
  }
}

/// A body's outline and where its top is.
class JellyShape {
  const JellyShape._(this.path, this.top, this.left, this.lean, this.radius);

  /// Between [x0] and [x1], standing on [floor]; [height] is the resting
  /// one, before the squash. [dent] presses the top in.
  factory JellyShape(
    double x0,
    double x1,
    double floor,
    double height,
    JellyBody j, {
    double dent = 0,
    double maxRadius = 22,
  }) {
    final w = x1 - x0;
    final cx = (x0 + x1) / 2;
    final s = j.s.clamp(-0.42, 0.3);
    final h = height * (1 + s);
    final bulge = -math.min(7, w * 0.1) * s * 2.2;
    final y = floor - h;
    final side = math.min(7.0, w * 0.2);
    final lean = (j.w * 7).clamp(-side, side).toDouble();
    final r = math.min(maxRadius, w * 0.36);
    final a = x0 - bulge, z = x1 + bulge;
    final foot = math.min(8.0, w * 0.25);
    final path = Path()
      ..moveTo(a + foot, floor)
      ..quadraticBezierTo(a, floor, a, floor - 10)
      ..cubicTo(
        a - bulge,
        floor - h * 0.4,
        a + lean,
        y + h * 0.35,
        a + lean,
        y + r,
      )
      ..quadraticBezierTo(a + lean, y, a + lean + r, y)
      ..quadraticBezierTo(cx + lean, y + dent * 2, z + lean - r, y)
      ..quadraticBezierTo(z + lean, y, z + lean, y + r)
      ..cubicTo(
        z + lean,
        y + h * 0.35,
        z + bulge,
        floor - h * 0.4,
        z,
        floor - 10,
      )
      ..quadraticBezierTo(z, floor, z - foot, floor)
      ..close();
    return JellyShape._(path, y, a + lean, lean, r);
  }

  final Path path;
  final double top, left, lean, radius;
}

abstract final class JellyInk {
  static final _fill = Paint();

  static Paint fill(Color color) => _fill..color = color;

  static Paint line(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = color;

  static void disc(Canvas c, double x, double y, double r, Color color) =>
      c.drawCircle(Offset(x, y), math.max(0, r), fill(color));

  /// [path] as short dashes: nothing sounds or was measured there.
  static Path dashed(Path path) {
    final out = Path();
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 13) {
        out.addPath(m.extractPath(d, math.min(d + 5, m.length)), Offset.zero);
      }
    }
    return out;
  }

  /// The light strip on a body of drawn height [height].
  static void shine(Canvas c, JellyShape shape, double height) {
    // No room for one on a low body.
    if (height < 5) return;
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          shape.left + 7,
          shape.top + shape.radius * 0.9,
          5,
          height,
        ),
        const Radius.circular(3),
      ),
      fill(Colors.white.withValues(alpha: 0.55)),
    );
  }

  /// The pale half circle behind the bodies and the dark band they stand on.
  static void ground(Canvas c, Size size, double floor, StageColors stage) {
    c
      ..drawCircle(
        Offset(size.width / 2, floor),
        math.min(floor, math.min(250, size.width * 0.72)),
        fill(stage.lift.withValues(alpha: 0.16)),
      )
      ..drawRect(
        Rect.fromLTRB(0, floor, size.width, size.height),
        fill(stage.deep),
      );
  }

  /// Centred on the canvas origin; [ballShine] goes over it.
  static void ballShine(Canvas c, double r) =>
      disc(c, -r * 0.32, -r * 0.32, r * 0.26, JellyColors.ice);
}
