import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../app/theme/resonia_theme.dart';
import '../../app/ui/jelly.dart';
import '../../app/ui/stage_tone.dart';
import '../ui/audio_reactive_orb.dart' show emaStep, orbAmplitude;
import '../ui/kit.dart';

/// Where the single-note round stands, as the dots show it.
enum DotTurn {
  /// Nothing runs, or the room is measured: a still grid.
  rest,

  /// The piano plays: the grid gathers into a sphere.
  listen,

  /// The short pause after it: the sphere is whole and the stage darkens.
  ready,

  /// The microphone is open for the singer.
  sing,
}

/// The single-note stage: a grid of dots that gathers into a sphere while the
/// piano plays, and swells and lights up with the singer's level (the "dots"
/// study the user chose on 2026-12-24).
///
/// It says two things only: the microphone is open, and how loud the input
/// is. It never shows pitch, right or wrong. It lights up once when the
/// microphone opens and does not pulse by itself in silence. With reduced
/// motion nothing flies or turns; at rest no frame is asked for.
class DotSphere extends StatefulWidget {
  const DotSphere({
    super.key,
    this.turn = DotTurn.rest,
    this.gather = const Duration(milliseconds: 1800),
    this.level,
    this.center,
  });
  final DotTurn turn;

  /// How long the piano note lasts: the sphere is whole when it ends.
  final Duration gather;

  /// Live input level in dBFS; read only in [DotTurn.sing].
  final ValueListenable<double>? level;

  /// White content in the middle. The dots behind it fade out.
  final Widget? center;

  @override
  State<DotSphere> createState() => _DotSphereState();
}

class _DotSphereState extends State<DotSphere>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _frame = ValueNotifier<int>(0);
  Duration _last = Duration.zero;
  bool _reduced = false;

  /// Seconds run (the turning), and seconds since the microphone opened.
  double _time = 0, _open = 0;

  /// 0 grid … 1 sphere; the light; the level, each 0–1.
  double _gathered = 0, _light = 0, _amp = 0;

  bool get _singing => widget.turn == DotTurn.sing;
  double get _heard => _singing ? orbAmplitude(widget.level?.value ?? -60) : 0;

  /// The one flash as the microphone opens.
  double get _flash => _singing && !_reduced ? math.exp(-_open / 0.22) : 0;

  @override
  void initState() {
    super.initState();
    // Not lazily: a scene that never moved would create it in dispose.
    _ticker = createTicker(_tick);
    widget.level?.addListener(_onLevel);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = ResoniaMotion.reduced(context);
    _sync();
  }

  @override
  void didUpdateWidget(DotSphere old) {
    super.didUpdateWidget(old);
    if (old.level != widget.level) {
      old.level?.removeListener(_onLevel);
      widget.level?.addListener(_onLevel);
    }
    if (old.turn != widget.turn) {
      _open = 0;
      _sync();
    }
  }

  @override
  void dispose() {
    widget.level?.removeListener(_onLevel);
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  /// Three steps are enough to show the level without motion.
  double get _steppedLevel => (_heard * 3).round() / 3;

  void _onLevel() {
    if (!_reduced || _amp == _steppedLevel) return;
    _amp = _steppedLevel;
    _frame.value++;
  }

  void _sync() {
    if (_reduced) {
      _ticker.stop();
      _time = 0;
      _gathered = widget.turn == DotTurn.rest ? 0 : 1;
      _light = _singing ? 1 : 0;
      _amp = _steppedLevel;
    } else if (!_settled && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  bool get _settled =>
      widget.turn == DotTurn.rest && _gathered == 0 && _light == 0 && _amp == 0;

  void _tick(Duration now) {
    final dt = math.min(0.25, (now - _last).inMicroseconds / 1e6);
    _last = now;
    _time += dt;
    _open += dt;
    final gather = math.max(0.1, widget.gather.inMicroseconds / 1e6);
    _gathered = switch (widget.turn) {
      DotTurn.listen => _gathered + dt / gather,
      // The note ended sooner than expected: catch up, do not jump.
      DotTurn.ready || DotTurn.sing => _gathered + dt / 0.25,
      DotTurn.rest => _gathered - dt / 0.8,
    }.clamp(0.0, 1.0);
    _light = (_light + (_singing ? dt / 0.16 : -dt / 0.25)).clamp(0.0, 1.0);
    _amp = emaStep(_amp, _heard, dt, attack: 0.08, release: 0.2);
    if (!_singing && _amp < 0.02) _amp = 0;
    if (_settled) _ticker.stop();
    _frame.value++;
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Positioned.fill(
        child: ExcludeSemantics(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _DotPainter(
                this,
                StageTheme.of(context),
                SingerLight.of(dark: TC.isDark),
              ),
            ),
          ),
        ),
      ),
      if (widget.center case final center?)
        // A positioned child, so the page may still ask for its height.
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, box) => Center(
              child: SizedBox.square(
                dimension: _hole(_radius(box.biggest)) * 1.55,
                child: FittedBox(fit: BoxFit.scaleDown, child: center),
              ),
            ),
          ),
        ),
    ],
  );
}

/// Room left under the dots, over the dark band.
const _foot = 14.0;
const _count = 420, _columns = 20, _rows = _count ~/ _columns;

/// The sphere's radius on a scene of [size], and the clear middle's.
double _radius(Size size) =>
    math.max(20, math.min(size.width * 0.33, (size.height - _foot) / 2 - 8));
double _hole(double radius) => math.min(62, radius * 0.6);

/// Fixed scatter, so every run looks the same.
final _scatter = Float32List.fromList([
  for (var i = 0; i < 4096; i++)
    _fraction(math.sin(i * 127.1 + 311.7) * 43758.5453),
]);
double _fraction(double v) => v - v.floorToDouble();
double _at(int x, int y) => _scatter[(x & 63) + (y & 63) * 64];

/// Smooth noise between the scattered values.
double _noise(double x, double y) {
  final a = x.floor(), b = y.floor();
  final u = _smooth(0, 1, x - a), v = _smooth(0, 1, y - b);
  return _mix(
    _mix(_at(a, b), _at(a + 1, b), u),
    _mix(_at(a, b + 1), _at(a + 1, b + 1), u),
    v,
  );
}

double _mix(double a, double b, double t) => a + (b - a) * t;
double _smooth(double a, double b, double v) {
  final t = ((v - a) / (b - a)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

/// Each dot's place on the unit sphere and its cell in the grid.
final List<(double, double, double)> _sphere = [
  for (var i = 0; i < _count; i++)
    () {
      final y = 1 - 2 * (i + 0.5) / _count, r = math.sqrt(1 - y * y);
      final a = i * 2.39996;
      return (math.cos(a) * r, y, math.sin(a) * r);
    }(),
];
final List<int> _cell = () {
  final order = [for (var i = 0; i < _count; i++) i]
    ..sort((a, b) {
      final by = _at(a, 3).compareTo(_at(b, 3));
      return by != 0 ? by : a - b;
    });
  final cell = List.filled(_count, 0);
  for (final (place, dot) in order.indexed) {
    cell[dot] = place;
  }
  return cell;
}();

class _DotPainter extends CustomPainter {
  _DotPainter(this.s, this.stage, this.light) : super(repaint: s._frame);
  final _DotSphereState s;
  final StageColors stage;
  final SingerLight light;

  static final _tiltCos = math.cos(0.38), _tiltSin = math.sin(0.38);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width, foot = size.height - _foot;
    JellyInk.ground(canvas, size, size.height, stage);
    final center = size.center(Offset.zero);
    final radius = _radius(size), hole = _hole(radius);
    final still = s._reduced, on = s._light, amp = s._amp;
    final loud = math.min(1.0, amp + s._flash * 0.45);
    if (on > 0.01) {
      final glow = Rect.fromCircle(
        center: center,
        radius: radius * _mix(1.25, 1.6, loud),
      );
      canvas.drawOval(
        glow,
        Paint()
          ..shader = RadialGradient(
            colors: [
              light.glow.withValues(alpha: _mix(0.2, 0.5, loud) * on),
              light.glow.withValues(alpha: 0),
            ],
          ).createShader(glow),
      );
    }
    final turn = still ? 0.4 : s._time * 0.22;
    final cos = math.cos(turn), sin = math.sin(turn);
    final paint = Paint();
    // A small sphere has finer dots, or they close up when it is loud.
    final fine = (radius / 110).clamp(0.7, 1.0);
    for (var i = 0; i < _count; i++) {
      final (a, b, z) = _sphere[i];
      final gridX = 20 + (w - 40) * (_cell[i] % _columns + 0.5) / _columns;
      final gridY = 6 + (foot - 6) * (_cell[i] ~/ _columns + 0.5) / _rows;
      final x = a * cos + z * sin, back = z * cos - a * sin;
      final y = b * _tiltCos - back * _tiltSin;
      final front = (b * _tiltSin + back * _tiltCos + 1) / 2;
      // Every dot leaves in its own moment and arrives with the others.
      final p = still
          ? s._gathered
          : Curves.easeInOutCubic.transform(
              (s._gathered * 1.7 - _at(i, 11) * 0.7).clamp(0.0, 1.0),
            );
      final swell = still || amp == 0
          ? 0.0
          : (_noise(a * 1.6 + 7 + s._time * 0.5, b * 1.6 + z) - 0.5) *
                0.5 *
                amp;
      final r = radius * (1 + amp * 0.06 + swell);
      final stray = still
          ? 0.0
          : math.sin(p * math.pi) * (_at(i, 17) - 0.5) * 70;
      final at = Offset(
        _mix(gridX, center.dx + x * r, p) + stray,
        _mix(gridY, center.dy + y * r, p) + stray * 0.4,
      );
      // Clear behind the note's name, on the grid as on the sphere.
      final clear = s.widget.center == null
          ? 1.0
          : _smooth(hole * 0.7, hole, (at - center).distance);
      final alpha =
          _mix(0.3, _mix(0.22, 0.8, front) + 0.3 * on * front, p) * clear;
      if (alpha < 0.01) continue;
      canvas.drawCircle(
        at,
        _mix(1.15, _mix(0.8, 1.9, front) * (1 + 0.75 * loud * on) * fine, p),
        paint..color = light.dot.withValues(alpha: math.min(1, alpha)),
      );
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) =>
      old.stage != stage ||
      old.light != light ||
      // Reduced motion changes with the turn, without a running clock.
      s._reduced;
}

/// Darkens the stage in [child] while [on]: the singer's turn. Only the
/// stage's own colours change, so nothing on it moves.
class SingerNight extends StatelessWidget {
  const SingerNight({super.key, required this.on, required this.child});
  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final day = StageTheme.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: on ? 1 : 0),
      duration: ResoniaMotion.reduced(context)
          ? Duration.zero
          : const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      builder: (context, t, child) => StageTheme(
        colors: t == 0 ? day : day.towards(SingerLight.night, 0.74 * t),
        child: child!,
      ),
      child: child,
    );
  }
}
