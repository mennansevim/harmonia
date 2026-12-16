import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'kit.dart';

/// DESIGN-47 (trial, 2026-12-01): pieces of the soft-glass look taken from a
/// reference shot: soft corner light, half-ring gauges and a glass orb. The
/// blue palette and the one-meaning colours stay; lilac is only a deck tint.

/// Soft blue and lilac light behind a page, drawn under its content.
class SoftHaze extends StatelessWidget {
  const SoftHaze({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: IgnorePointer(
          child: ClipRect(
            child: Stack(
              children: [
                Positioned(
                  top: 40,
                  right: -150,
                  child: _blob(380, TC.deckTints[1]),
                ),
                Positioned(
                  top: 260,
                  left: -180,
                  child: _blob(340, TC.deckTints[2]),
                ),
              ],
            ),
          ),
        ),
      ),
      child,
    ],
  );

  Widget _blob(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
    ),
  );
}

/// A half ring that fills left to right. [value] null draws the track
/// alone: nothing measured, nothing filled.
class ArcGauge extends StatelessWidget {
  const ArcGauge({
    super.key,
    required this.value,
    required this.color,
    this.icon,
    this.width = 112,
  });
  final double? value;
  final Color color;
  final IconData? icon;
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: width / 2 + 4,
    child: CustomPaint(
      painter: _ArcPainter(
        value: value?.clamp(0.0, 1.0),
        color: color,
        track: TC.line,
      ),
      child: icon == null
          ? null
          : Align(
              alignment: const Alignment(0, 0.85),
              child: Icon(icon, color: color, size: 26),
            ),
    ),
  );
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({required this.value, required this.color, required this.track});
  final double? value;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final r = size.width / 2 - stroke / 2;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height - 4),
      radius: r,
    );
    Paint p(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, p(track));
    final v = value;
    if (v != null && v > 0) {
      canvas.drawArc(rect, math.pi, math.pi * v, false, p(color));
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.value != value || old.color != color || old.track != track;
}

/// Glass sphere button: a lilac-to-cyan rim, a deep blue body lit from
/// below, a soft highlight and a white glyph.
class GlassOrb extends StatelessWidget {
  const GlassOrb({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 64,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    // A screen reader activates the node itself: excludeSemantics drops
    // the inner tap (dogfood 2026-12-07).
    onTap: onTap,
    child: GestureDetector(
      onTap: onTap == null
          ? null
          : () {
              tapHaptic(context);
              onTap!();
            },
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const SweepGradient(
            colors: [
              Color(0xFFB9A4F5),
              Color(0xFF7FD8FF),
              Color(0xFF3D6FE0),
              Color(0xFFB9A4F5),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3D8BF0).withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: Alignment(0.1, 0.55),
              radius: 0.95,
              colors: [Color(0xFF8CEBFF), Color(0xFF3B7BE8), Color(0xFF1E2F86)],
              stops: [0, 0.5, 1],
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: const Alignment(0, -0.78),
                child: Container(
                  width: size * 0.56,
                  height: size * 0.3,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(
                      Radius.elliptical(size * 0.28, size * 0.15),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.55),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              Icon(icon, color: Colors.white, size: size * 0.36),
            ],
          ),
        ),
      ),
    ),
  );
}
