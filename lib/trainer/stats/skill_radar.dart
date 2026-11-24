import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../domain/skill_axes.dart';
import '../ui/kit.dart';

/// PROGRESS-RADAR: the top card of the Progress tab, "Ses kasların".
///
/// The four ADR-047 axes are drawn as muscle fibres growing out of one
/// point on sound-ripple rings. A fibre's length is that axis's own 0–1
/// value; the gap between the weakest fibre's tip and the outer ring is
/// drawn as its room to grow. Fibres stand apart: no shape joins two axes,
/// so nothing suggests a value between them, and there is no composite
/// score anywhere on the card.
///
/// An axis without a 0–1 value (no data, practice ladder only, or the
/// voice range, a semitone span with no agreed scale) is a dashed ghost
/// fibre to the outer ring with its own text, never a fibre of length zero.
class SkillRadarCard extends StatelessWidget {
  const SkillRadarCard({
    super.key,
    required this.axes,
    this.onAxisTap,
    this.animate = true,
  });

  final List<AxisSummary> axes;

  /// Opens the screen behind an axis, when it has one.
  final VoidCallback? Function(SkillAxis axis)? onAxisTap;

  /// Off in tests that want a still frame; reduced motion also stops it.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final focus = radarFocus(axes);
    final hasIndicator = axes.any(
      (a) => radarValue(a) != null && a.status == AxisStatus.indicator,
    );
    return HeroCard(
      key: const Key('skill_radar'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('Ses kasların', 'Your vocal muscles'),
            style: TT.display.copyWith(color: TC.onHero),
          ),
          const SizedBox(height: 6),
          _Lead(
            focus: focus,
            alone: axes.where((a) => radarValue(a) != null).length == 1,
          ),
          const SizedBox(height: 8),
          AspectRatio(
            aspectRatio: 1,
            child: SkillRadar(
              axes: axes,
              focus: focus?.axis,
              onAxisTap: onAxisTap,
              animate: animate,
            ),
          ),
          if (hasIndicator) ...[
            const SizedBox(height: 4),
            Text(
              tr(
                'Sarı değerler mikrofon göstergesi; cihazda henüz '
                    'doğrulanmadı.',
                'Amber values are microphone indicators, not yet '
                    'verified on a device.',
              ),
              style: TT.small.copyWith(color: TC.heroMuted),
            ),
          ],
        ],
      ),
    );
  }
}

/// The 0–1 value an axis is drawn at, or null when it has none.
///
/// Kulak: measured first-try accuracy. Ritim/Hafıza: the microphone match
/// rate (an indicator). Ses: null, a semitone span is not a 0–1 score.
@visibleForTesting
double? radarValue(AxisSummary a) => switch (a.status) {
  AxisStatus.measured => a.accuracy,
  AxisStatus.indicator when a.rangeSemitones == null => a.accuracy,
  _ => null,
};

/// The axis with the lowest value of its own: the one to work on next.
/// A pick, not a score; null while no axis has a value.
@visibleForTesting
({SkillAxis axis, double value, AxisSummary summary})? radarFocus(
  List<AxisSummary> axes,
) {
  ({SkillAxis axis, double value, AxisSummary summary})? pick;
  for (final a in axes) {
    final v = radarValue(a);
    if (v == null) continue;
    if (pick == null || v < pick.value) {
      pick = (axis: a.axis, value: v, summary: a);
    }
  }
  return pick;
}

IconData _icon(SkillAxis a) => switch (a) {
  SkillAxis.voice => Ic.mic,
  SkillAxis.rhythm => Ic.hand,
  SkillAxis.ear => Ic.ear,
  SkillAxis.memory => Ic.repeat,
};

/// Short value under a fibre's name: its own number and unit, or why
/// there is none.
String _value(AxisSummary a) {
  if (a.rangeSemitones case final n?) {
    return tr('$n yarım ses', '$n semitones');
  }
  if (radarValue(a) case final v?) return percent(v);
  return tr('ölçülmedi', 'not measured');
}

/// The sentence under the title: which muscle has the most room, in that
/// axis's own terms and source.
class _Lead extends StatelessWidget {
  const _Lead({required this.focus, required this.alone});
  final ({SkillAxis axis, double value, AxisSummary summary})? focus;

  /// Only one muscle has a value: "the most room" would compare nothing.
  final bool alone;

  @override
  Widget build(BuildContext context) {
    final f = focus;
    final tap = f?.summary.source == AxisSource.tap;
    final text = f == null
        ? tr(
            'Ders ve mikrofonlu turlar yaptıkça her kasın boyu burada '
                'görünür.',
            'As you do lessons and microphone rounds, each muscle '
                'grows here.',
          )
        : alone
        ? tr(
            'Şimdilik yalnız ${f.axis.title} ölçüldü: '
                '${tap ? 'ilk denemede ${percent(f.value)} doğru' : 'mikrofon turlarında eşleşmen ${percent(f.value)}'}.',
            'Only ${f.axis.title} is measured so far: '
                '${tap ? '${percent(f.value)} right first try' : '${percent(f.value)} match in microphone rounds'}.',
          )
        : switch (f.summary.source) {
            AxisSource.tap => tr(
              'En çok gelişebilecek kasın ${f.axis.title}. İlk denemede '
                  '${percent(f.value)} doğru.',
              'The muscle with the most room is ${f.axis.title}: '
                  '${percent(f.value)} right first try.',
            ),
            _ => tr(
              'En çok gelişebilecek kasın ${f.axis.title}. Mikrofon '
                  'turlarında eşleşmen ${percent(f.value)}.',
              'The muscle with the most room is ${f.axis.title}: '
                  '${percent(f.value)} match in microphone rounds.',
            ),
          };
    return Text(
      text,
      key: const Key('radar_focus'),
      style: TT.body.copyWith(color: TC.heroMuted),
    );
  }
}

/// The animated fibres, rings and beads.
class SkillRadar extends StatefulWidget {
  const SkillRadar({
    super.key,
    required this.axes,
    this.focus,
    this.onAxisTap,
    this.animate = true,
  });

  final List<AxisSummary> axes;
  final SkillAxis? focus;
  final VoidCallback? Function(SkillAxis axis)? onAxisTap;
  final bool animate;

  @override
  State<SkillRadar> createState() => _SkillRadarState();
}

/// Breaths after the intro. Finite on purpose: the breath ends at rest (a
/// whole number of sine periods) so tests that settle still settle.
const _breaths = 6;
const _breathPeriod = Duration(milliseconds: 4000);

class _SkillRadarState extends State<SkillRadar> with TickerProviderStateMixin {
  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  late final _breath = AnimationController(
    vsync: this,
    duration: _breathPeriod * _breaths,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final still =
        !widget.animate || MediaQuery.maybeDisableAnimationsOf(context) == true;
    if (still) {
      _intro.value = 1;
      return;
    }
    _intro.forward().whenComplete(() {
      if (mounted) _breath.forward();
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: LayoutBuilder(
      builder: (context, box) => AnimatedBuilder(
        animation: Listenable.merge([_intro, _breath]),
        builder: (context, _) {
          final t = _intro.value;
          final geo = _Geometry(
            size: Size(box.maxWidth, box.maxHeight),
            axes: widget.axes,
            // Fibres grow first; the room-to-grow line follows them.
            grow: Curves.easeOutBack.transform(
              const Interval(0, 0.7).transform(t),
            ),
            reveal: Curves.easeOutCubic.transform(
              const Interval(0.6, 1).transform(t),
            ),
            fade: Curves.easeOut.transform(const Interval(0, 0.4).transform(t)),
            breath: math.sin(_breath.value * _breaths * 2 * math.pi),
          );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _FibrePainter(geo, widget.focus)),
              ),
              for (final (i, a) in widget.axes.indexed) ...[
                _Label(
                  summary: a,
                  at: geo.label(i),
                  below: geo.labelBelow(i),
                  focused: a.axis == widget.focus,
                  opacity: geo.fade,
                ),
                _Bead(
                  key: Key('radar_${a.axis.name}'),
                  summary: a,
                  at: geo.tip(i),
                  focused: a.axis == widget.focus,
                  opacity: geo.fade,
                  onTap: widget.onAxisTap?.call(a.axis),
                ),
              ],
            ],
          );
        },
      ),
    ),
  );
}

/// Where everything sits for one frame.
class _Geometry {
  _Geometry({
    required this.size,
    required this.axes,
    required this.grow,
    required this.reveal,
    required this.fade,
    required this.breath,
  });

  final Size size;
  final List<AxisSummary> axes;
  final double grow;
  final double reveal;
  final double fade;

  /// −1…1; every fibre breathes together, one motion for the whole card.
  final double breath;

  Offset get centre => Offset(size.width / 2, size.height / 2);

  /// Outer ring: the full length a fibre can reach. Leaves room for labels.
  double get radius => math.min(size.width / 2 - 48, size.height / 2 - 48);

  double angle(int i) => -math.pi / 2 + i * 2 * math.pi / axes.length;

  Offset dir(int i) => Offset(math.cos(angle(i)), math.sin(angle(i)));

  bool valued(int i) => radarValue(axes[i]) != null;

  /// Fibre length; a ghost fibre (no value) reaches the ring.
  double length(int i) {
    final v = radarValue(axes[i]);
    if (v == null) return radius * fade;
    return radius * math.max(v, 0.06) * grow * (1 + 0.018 * breath);
  }

  Offset tip(int i) => centre + dir(i) * length(i);

  bool _sideways(int i) => dir(i).dx.abs() > dir(i).dy.abs();

  /// Label anchor: past the ring on the top and bottom spokes; under the
  /// ring point on the side spokes, so a label never leaves the card.
  Offset label(int i) => _sideways(i)
      ? centre + dir(i) * radius + const Offset(0, 26)
      : centre + dir(i) * (radius + 20);

  /// The label hangs below its anchor (else it sits above it).
  bool labelBelow(int i) => _sideways(i) || dir(i).dy > 0;
}

class _FibrePainter extends CustomPainter {
  _FibrePainter(this.g, this.focus);
  final _Geometry g;
  final SkillAxis? focus;

  @override
  void paint(Canvas canvas, Size size) {
    final c = g.centre;

    // Sound-ripple rings: quarter steps, the outer one a touch stronger.
    for (final (k, t) in [0.25, 0.5, 0.75, 1.0].indexed) {
      canvas.drawCircle(
        c,
        g.radius * t,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = k == 3 ? 1.4 : 1
          ..color = TC.onHero.withValues(
            alpha: (k == 3 ? 0.16 : 0.08) * g.fade,
          ),
      );
    }

    for (var i = 0; i < g.axes.length; i++) {
      final a = g.axes[i];
      final d = g.dir(i);
      final isFocus = a.axis == focus;
      if (!g.valued(i)) {
        _dashed(
          canvas,
          _fibre(c, d, g.length(i), g.radius * 0.09),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = TC.heroMuted.withValues(alpha: 0.4 * g.fade),
        );
        continue;
      }
      final indicator = a.status == AxisStatus.indicator;
      final tone = indicator ? TC.warn : TC.primary;
      final len = g.length(i);
      final path = _fibre(c, d, len, math.min(len * 0.36, g.radius * 0.2));
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            colors: [
              tone.withValues(alpha: 0.06),
              tone.withValues(alpha: isFocus ? 0.5 : 0.32),
            ],
          ).createShader(Rect.fromPoints(c, c + d * math.max(len, 1))),
      );
      final edge = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isFocus ? 2 : 1.4
        ..color = tone.withValues(alpha: 0.9);
      indicator ? _dashed(canvas, path, edge) : canvas.drawPath(path, edge);

      // Room to grow: from the focus fibre's tip to the outer ring, then a
      // short arc on the ring where it could reach.
      if (isFocus && g.reveal > 0) {
        final from = c + d * len;
        final to = from + (c + d * g.radius - from) * g.reveal;
        _dashed(
          canvas,
          Path()
            ..moveTo(from.dx, from.dy)
            ..lineTo(to.dx, to.dy),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round
            ..color = TC.primary.withValues(alpha: 0.85),
          dash: 3,
          gap: 5,
        );
        final sweep = 0.3 * g.reveal;
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: g.radius),
          g.angle(i) - sweep / 2,
          sweep,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..strokeCap = StrokeCap.round
            ..color = TC.primary,
        );
      }
    }

    canvas.drawCircle(
      c,
      3,
      Paint()..color = TC.onHero.withValues(alpha: 0.35 * g.fade),
    );
  }

  /// A lens from the centre to the tip: narrow at the root, fullest a
  /// little past the middle, pointed into the bead.
  Path _fibre(Offset c, Offset d, double len, double w) {
    final p = Offset(-d.dy, d.dx);
    final tip = c + d * len;
    final a1 = c + d * (len * 0.3) + p * w;
    final a2 = c + d * (len * 0.8) + p * w * 0.8;
    final b1 = c + d * (len * 0.8) - p * w * 0.8;
    final b2 = c + d * (len * 0.3) - p * w;
    return Path()
      ..moveTo(c.dx, c.dy)
      ..cubicTo(a1.dx, a1.dy, a2.dx, a2.dy, tip.dx, tip.dy)
      ..cubicTo(b1.dx, b1.dy, b2.dx, b2.dy, c.dx, c.dy)
      ..close();
  }

  void _dashed(
    Canvas canvas,
    Path path,
    Paint paint, {
    double dash = 4,
    double gap = 4,
  }) {
    for (final PathMetric m in path.computeMetrics()) {
      for (var s = 0.0; s < m.length; s += dash + gap) {
        canvas.drawPath(m.extractPath(s, math.min(s + dash, m.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_FibrePainter old) => true;
}

/// A fibre's name and value at the outer ring.
class _Label extends StatelessWidget {
  const _Label({
    required this.summary,
    required this.at,
    required this.below,
    required this.focused,
    required this.opacity,
  });

  final AxisSummary summary;
  final Offset at;
  final bool below;
  final bool focused;
  final double opacity;

  static const _w = 104.0;
  static const _h = 38.0;

  @override
  Widget build(BuildContext context) {
    final indicator =
        summary.status == AxisStatus.indicator && radarValue(summary) != null;
    return Positioned(
      left: at.dx - _w / 2,
      top: below ? at.dy - 2 : at.dy - _h + 2,
      width: _w,
      height: _h,
      child: Opacity(
        opacity: opacity.clamp(0, 1),
        child: ExcludeSemantics(
          child: Column(
            mainAxisAlignment: below
                ? MainAxisAlignment.start
                : MainAxisAlignment.end,
            children: [
              Text(
                summary.axis.title,
                maxLines: 1,
                softWrap: false,
                style: TT.title.copyWith(
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                  color: focused ? TC.primary : TC.onHero,
                ),
              ),
              Text(
                _value(summary),
                maxLines: 1,
                softWrap: false,
                style: TT.small.copyWith(
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  color: indicator ? TC.warn : TC.heroMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The bead at a fibre's tip (or on the ring for a ghost fibre): the tap
/// target, 44 pt, around a 28 pt drawn bead.
class _Bead extends StatelessWidget {
  const _Bead({
    super.key,
    required this.summary,
    required this.at,
    required this.focused,
    required this.opacity,
    this.onTap,
  });

  final AxisSummary summary;
  final Offset at;
  final bool focused;
  final double opacity;
  final VoidCallback? onTap;

  static const _hit = 44.0;
  static const _bead = 28.0;

  @override
  Widget build(BuildContext context) {
    final valued = radarValue(summary) != null;
    final indicator = valued && summary.status == AxisStatus.indicator;
    final measured = valued && !indicator;
    final ring = measured
        ? TC.primaryFill
        : indicator
        ? TC.warn
        : TC.heroMuted;
    final fill = measured ? TC.primaryFill : TC.heroFrom;
    return Positioned(
      left: at.dx - _hit / 2,
      top: at.dy - _hit / 2,
      width: _hit,
      height: _hit,
      child: Opacity(
        opacity: opacity.clamp(0, 1),
        child: Semantics(
          button: onTap != null,
          label: '${summary.axis.title}, ${_value(summary)}',
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Center(
              child: Container(
                width: _bead,
                height: _bead,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: fill,
                  border: Border.all(color: ring, width: valued ? 2 : 1.4),
                  boxShadow: [
                    if (focused)
                      BoxShadow(
                        color: TC.primary.withValues(alpha: 0.35),
                        spreadRadius: 4,
                      ),
                  ],
                ),
                child: Icon(
                  _icon(summary.axis),
                  size: 15,
                  color: measured ? TC.contrastOn(fill) : ring,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
