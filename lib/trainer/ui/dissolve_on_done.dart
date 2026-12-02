import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import 'kit.dart';

/// DESIGN-45: when [done] turns true while this widget is alive, the row
/// breaks into a drift of dots that blow away left to right, and the done
/// look settles in behind them. It plays once per flip and only while the
/// row's route is on top (a step finished on a pushed page plays when the
/// learner comes back). Nothing plays on first build, under Reduce Motion,
/// or when [done] turns back to false. Decoration only: whether a step is
/// done is decided by the caller from recorded practice.
class DissolveOnDone extends StatefulWidget {
  const DissolveOnDone({
    super.key,
    required this.done,
    required this.child,
    this.duration = const Duration(milliseconds: 900),
    this.seed = 0,
  });

  final bool done;
  final Widget child;
  final Duration duration;

  /// Varies the dot pattern between rows; the pattern is deterministic.
  final int seed;

  @override
  State<DissolveOnDone> createState() => DissolveOnDoneState();
}

@visibleForTesting
class DissolveOnDoneState extends State<DissolveOnDone>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..value = 1;
  bool _pending = false;

  /// True while the dots are on screen.
  bool get playing => _c.isAnimating;

  @override
  void didUpdateWidget(DissolveOnDone oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.done && !oldWidget.done) {
      _pending = true;
    } else if (!widget.done) {
      _pending = false;
      _c.value = 1;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _maybeStart() {
    if (!_pending) return;
    if (ResoniaMotion.reduced(context)) {
      _pending = false;
      return;
    }
    if (ModalRoute.of(context)?.isCurrent == false) return;
    _pending = false;
    _c.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    _maybeStart();
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = _c.value;
        if (t >= 1) return child!;
        // The done look fades in behind the drift.
        final show = Curves.easeOut.transform(((t - 0.25) / 0.75).clamp(0, 1));
        return CustomPaint(
          foregroundPainter: _DriftPainter(
            t: t,
            seed: widget.seed,
            color: TC.heroMuted,
          ),
          child: Opacity(opacity: show, child: child),
        );
      },
    );
  }
}

class _DriftPainter extends CustomPainter {
  _DriftPainter({required this.t, required this.seed, required this.color});
  final double t;
  final int seed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed * 7919 + 17);
    final paint = Paint();
    // Dots sit over the text band: past the icon, through the middle.
    final left = math.min(56.0, size.width * 0.2);
    final width = size.width * 0.78 - left;
    const count = 90;
    for (var i = 0; i < count; i++) {
      final fx = rnd.nextDouble();
      final x0 = left + fx * width;
      final y0 = size.height * (0.28 + 0.44 * rnd.nextDouble());
      final dx = 24 + 56 * rnd.nextDouble();
      final dy = -18 + 30 * rnd.nextDouble();
      final r = 0.9 + 1.4 * rnd.nextDouble();
      // A left-to-right wipe: each dot leaves a little after the one
      // before it.
      final start = fx * 0.35;
      final local = ((t - start) / 0.6).clamp(0.0, 1.0);
      // Not yet gone: the dot holds still where the text was.
      if (local >= 1) continue;
      final e = Curves.easeOutCubic.transform(local);
      paint.color = color.withValues(alpha: (1 - local) * 0.85);
      canvas.drawCircle(Offset(x0 + dx * e, y0 + dy * e), r, paint);
    }
  }

  @override
  bool shouldRepaint(_DriftPainter old) =>
      old.t != t || old.seed != seed || old.color != color;
}
