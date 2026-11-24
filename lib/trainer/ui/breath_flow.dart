import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widget_previews.dart';

import '../koro/particle_flow.dart' show flowColor;
import 'audio_reactive_orb.dart' show emaStep;
import 'kit.dart';
import 'thinking_orb.dart';

/// What the breath is doing in one step of a guide.
enum BreathKind { inhale, hold, exhale }

typedef BreathStep = ({BreathKind kind, double seconds});

/// Where a looping guide of [steps] is [t] seconds in: the step, how far
/// through it (0–1), and how full the breath is drawn (0 empty, 1 full).
/// Breathing in and out follow a sine ease, so the turn at either end is
/// soft; a hold keeps whatever the step before it reached.
({int index, double progress, double fullness}) breathAt(
  List<BreathStep> steps,
  double t,
) {
  final cycle = steps.fold(0.0, (s, p) => s + p.seconds);
  if (cycle <= 0) return (index: 0, progress: 0, fullness: 0);
  var at = t <= 0 ? 0.0 : t % cycle;
  for (var i = 0; i < steps.length; i++) {
    final len = steps[i].seconds;
    if (at < len || i == steps.length - 1) {
      final p = len <= 0 ? 1.0 : (at / len).clamp(0.0, 1.0);
      final e = 0.5 - 0.5 * math.cos(math.pi * p);
      final full = switch (steps[i].kind) {
        BreathKind.inhale => e,
        BreathKind.exhale => 1 - e,
        BreathKind.hold => _heldFullness(steps, i),
      };
      return (index: i, progress: p, fullness: full);
    }
    at -= len;
  }
  return (index: 0, progress: 0, fullness: 0);
}

double _heldFullness(List<BreathStep> steps, int i) {
  for (var k = 1; k <= steps.length; k++) {
    final prev = steps[(i - k + steps.length) % steps.length].kind;
    if (prev == BreathKind.inhale) return 1;
    if (prev == BreathKind.exhale) return 0;
  }
  return 1;
}

/// The breath guide as rings of light dots, in the spirit of the voice
/// orb's travelling rings and a watch face's dotted dial. Breathing in, the
/// rings open and drift inward, gathering at the centre; holding, they
/// settle and shimmer with a small, natural tremor; breathing out, they
/// close and stream outward, fading as they leave. An outer dial of dots
/// lights up with time through the current step. Purple while drawing in,
/// a soft green while letting go, and the colour always blends, never
/// snaps.
///
/// A guide only: it follows the clock in [elapsedMs], never a microphone,
/// and measures nothing. With reduced motion the rings stand still and
/// only open and close; paused, they slow to a stop and hold still.
class BreathFlow extends StatefulWidget {
  const BreathFlow({
    super.key,
    required this.steps,
    required this.elapsedMs,
    this.running = true,
    this.done = false,
    this.size = 220,
    this.child,
  });
  final List<BreathStep> steps;

  /// The guide's own clock; the rings move smoothly between its ticks.
  final int elapsedMs;
  final bool running;
  final bool done;
  final double size;

  /// Shown in the middle of the rings (the count and the step's verb).
  final Widget? child;

  @override
  State<BreathFlow> createState() => _BreathFlowState();
}

class _BreathFlowState extends State<BreathFlow>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _model = _BreathModel();
  Duration? _last;
  double _clock = 0;

  @override
  void initState() {
    super.initState();
    _clock = widget.elapsedMs / 1000;
    final at = widget.done
        ? (index: 0, progress: 1.0, fullness: _restFullness)
        : breathAt(widget.steps, _clock);
    _model
      ..fullness = at.fullness
      ..progress = at.progress
      ..tone = widget.done ? 1 : _toneOf(widget.steps[at.index].kind)
      ..motion = widget.running && !widget.done ? 1 : 0;
    _ticker.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _model.reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  @override
  void didUpdateWidget(BreathFlow old) {
    super.didUpdateWidget(old);
    if (!_ticker.isActive) {
      _last = null;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _model.dispose();
    super.dispose();
  }

  static const _restFullness = 0.3;

  static double _toneOf(BreathKind k) => switch (k) {
    BreathKind.inhale => 0,
    BreathKind.hold => 0.45,
    BreathKind.exhale => 1,
  };

  /// Ring travel per second: inward breathing in, outward breathing out,
  /// almost still while holding.
  static double _flowOf(BreathKind? k) => switch (k) {
    BreathKind.inhale => -0.32,
    BreathKind.hold => 0.03,
    BreathKind.exhale => 0.26,
    null => 0,
  };

  void _tick(Duration now) {
    final dt = _last == null
        ? 1 / 60
        : ((now - _last!).inMicroseconds / 1e6).clamp(0.0, 0.1);
    _last = now;
    final m = _model..t += dt;
    // Run a little ahead of the guide's coarse ticks, never far from it.
    final target = widget.elapsedMs / 1000;
    final live = widget.running && !widget.done;
    if (live) {
      _clock += dt;
      _clock = (_clock - target).abs() > 0.3
          ? target
          : _clock.clamp(target, target + 0.12);
    } else {
      _clock = target;
    }
    final BreathKind? kind;
    if (widget.done) {
      kind = null;
      m.fullness = emaStep(m.fullness, _restFullness, dt, release: 0.7);
      m.progress = emaStep(m.progress, 1, dt, attack: 0.2);
      m.tone = emaStep(m.tone, 1, dt, attack: 0.5);
    } else {
      final at = breathAt(widget.steps, _clock);
      kind = widget.steps[at.index].kind;
      m.fullness = emaStep(
        m.fullness,
        at.fullness,
        dt,
        attack: 0.06,
        release: 0.06,
      );
      // A new step starts its dial from zero without sweeping back.
      m.progress = at.progress;
      m.tone = emaStep(m.tone, _toneOf(kind), dt, attack: 0.7, release: 0.7);
    }
    final holding = kind == BreathKind.hold && widget.running;
    m.holding = emaStep(m.holding, holding ? 1 : 0, dt, attack: 0.3);
    // Paused or finished, the rings glide to a stop instead of freezing.
    m.motion = emaStep(m.motion, live ? 1 : 0, dt, attack: 0.3, release: 0.35);
    m.flow = emaStep(
      m.flow,
      _flowOf(live ? kind : null),
      dt,
      attack: 0.45,
      release: 0.45,
    );
    m.step(dt);
    // Nothing left to move: rest until the guide changes.
    if (!live && m.settled) _ticker.stop();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    key: const Key('breath_flow'),
    width: widget.size,
    height: widget.size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: _BreathPainter(_model)),
          ),
        ),
        ?widget.child,
      ],
    ),
  );
}

class _BreathModel extends ChangeNotifier {
  bool reduced = false;
  double t = 0, fullness = 0, progress = 0, tone = 0, holding = 0;

  /// 1 while the guide runs, easing to 0 when paused or done.
  double motion = 0;

  /// Signed ring travel speed (share of the span per second).
  double flow = 0;

  /// Where the rings are along their path, 0–1, and the dots' slow turn.
  double travel = 0, turn = 0;

  /// Outer reach of the rings as a share of the half size.
  static double reach(double fullness) => 0.6 + 0.24 * fullness;

  /// Inner edge, kept clear so the count stays legible.
  static const inner = 0.42;

  bool get settled => motion < 0.01 && holding < 0.01 && flow.abs() < 0.002;

  void step(double dt) {
    if (!reduced) {
      travel = (travel + flow * dt) % 1;
      turn += dt * 0.12 * motion;
    }
    notifyListeners();
  }
}

class _BreathPainter extends CustomPainter {
  _BreathPainter(this.m) : super(repaint: m);
  final _BreathModel m;

  static const _rings = 4;
  static const _ringDots = 44;
  static const _dialDots = 60;
  static final _dot = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final half = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    final color = flowColor(m.tone);
    final scale = half / 110;

    // A soft glow that swells with the breath.
    final glowR = half * (_BreathModel.reach(m.fullness) + 0.08);
    canvas.drawCircle(
      c,
      glowR,
      Paint()
        ..shader = ui.Gradient.radial(
          c,
          glowR,
          [
            color.withValues(alpha: 0.05 + 0.1 * m.fullness),
            color.withValues(alpha: 0.12 + 0.12 * m.fullness),
            color.withValues(alpha: 0),
          ],
          [0, 0.7, 1],
        ),
    );
    // The middle stays light so the count reads clearly.
    final innerR = half * _BreathModel.inner;
    canvas.drawCircle(
      c,
      innerR,
      Paint()
        ..shader = ui.Gradient.radial(c, innerR, [
          TC.card,
          Color.lerp(TC.card, color, 0.14)!,
        ]),
    );

    _dial(canvas, c, half, color, scale);
    _breathRings(canvas, c, half, color, scale);
  }

  /// The dotted dial: time through the current step, like a watch face.
  void _dial(Canvas canvas, Offset c, double half, Color color, double s) {
    final r = half - 4 * s;
    final lit = m.progress.clamp(0.0, 1.0) * _dialDots;
    for (var i = 0; i < _dialDots; i++) {
      final th = -math.pi / 2 + 2 * math.pi * i / _dialDots;
      final on = (lit - i).clamp(0.0, 1.0);
      // The leading dot is the brightest; lit ones stay full.
      final head = on > 0 && lit - i < 1.6 ? 1.0 : 0.0;
      final major = i % 5 == 0;
      final base = (major ? 1.5 : 1.1) * s;
      final radius = base + (0.7 + 0.6 * head) * s * on;
      _dot.color = Color.lerp(
        TC.line,
        color,
        on,
      )!.withValues(alpha: 0.55 + 0.45 * on);
      canvas.drawCircle(
        Offset(c.dx + r * math.cos(th), c.dy + r * math.sin(th)),
        radius,
        _dot,
      );
    }
  }

  /// Rings of dots travelling between the clear middle and the breath's
  /// reach: born faint at one end, brightest in the middle of their path,
  /// fading at the other end, so the motion never pops.
  void _breathRings(
    Canvas canvas,
    Offset c,
    double half,
    Color color,
    double s,
  ) {
    final from = half * (_BreathModel.inner + 0.06);
    final to = half * _BreathModel.reach(m.fullness);
    // Holding: a small, natural tremor on the rings, nothing more.
    final tremor = m.reduced
        ? 0.0
        : m.holding *
              (0.7 * math.sin(m.t * 2 * math.pi * 4.6) +
                  0.4 * math.sin(m.t * 2 * math.pi * 1.3 + 0.8));
    final light = Color.lerp(color, Colors.white, 0.35)!;
    for (var k = 0; k < _rings; k++) {
      final u = m.reduced ? (k + 0.5) / _rings : (m.travel + k / _rings) % 1;
      final r = from + (to - from) * u + tremor;
      final fade = math.sin(math.pi * u);
      final ringAlpha = fade * (0.35 + 0.65 * (0.4 + 0.6 * m.fullness));
      if (ringAlpha < 0.02) continue;
      // Alternate rings turn the other way, a slow drift, never a whirl.
      final dir = k.isEven ? 1.0 : -1.0;
      final offset = dir * m.turn + k * math.pi / _ringDots;
      for (var i = 0; i < _ringDots; i++) {
        final th = offset + 2 * math.pi * i / _ringDots;
        // A gentle wave of size around the ring keeps it alive.
        final wave = m.reduced
            ? 0.5
            : 0.5 + 0.5 * math.sin(3 * th - m.t * 1.6 * m.motion + k * 1.3);
        final radius = s * (0.9 + 0.9 * u + 0.6 * wave);
        _dot.color = Color.lerp(
          color,
          light,
          wave * 0.5,
        )!.withValues(alpha: (ringAlpha * (0.55 + 0.45 * wave)).clamp(0, 1));
        canvas.drawCircle(
          Offset(c.dx + r * math.cos(th), c.dy + r * math.sin(th)),
          radius,
          _dot,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BreathPainter old) => old.m != m;
}

/// Drives a [BreathFlow] from its own clock for previews (in 4 · hold 2 ·
/// out 6), as the breathing screen does.
class _BreathFlowPreview extends StatefulWidget {
  const _BreathFlowPreview();
  @override
  State<_BreathFlowPreview> createState() => _BreathFlowPreviewState();
}

class _BreathFlowPreviewState extends State<_BreathFlowPreview>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(
    (e) => setState(() => _ms = e.inMilliseconds ~/ 100 * 100),
  );
  int _ms = 0;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: TC.canvas,
    child: Center(
      child: BreathFlow(
        steps: const [
          (kind: BreathKind.inhale, seconds: 4),
          (kind: BreathKind.hold, seconds: 2),
          (kind: BreathKind.exhale, seconds: 6),
        ],
        elapsedMs: _ms,
      ),
    ),
  );
}

@Preview(name: 'Nefes akışı · al 4 · tut 2 · ver 6', size: Size(390, 320))
Widget breathFlowPreview() => const _BreathFlowPreview();

/// The breath guide as a ThinkingOrbs "breathing" ring: the dotted ring
/// opens while breathing in, stays while holding and closes while breathing
/// out, its ink moving from green (empty) to purple (full). Same inputs as
/// [BreathFlow]; [child] (the countdown) sits in the middle. Reduce Motion
/// keeps the ring still but still opens and closes it with the breath.
class OrbBreathFlow extends StatelessWidget {
  const OrbBreathFlow({
    super.key,
    required this.steps,
    required this.elapsedMs,
    required this.running,
    required this.done,
    required this.size,
    this.child,
  });

  final List<BreathStep> steps;
  final int elapsedMs;
  final bool running;
  final bool done;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final fullness = done ? 0.5 : breathAt(steps, elapsedMs / 1000).fullness;
    return SizedBox.square(
      key: const Key('breath_flow'),
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The screen ticks ten times a second; ease between ticks.
          TweenAnimationBuilder<double>(
            tween: Tween(end: fullness),
            duration: const Duration(milliseconds: 120),
            builder: (context, f, _) => ThinkingOrb(
              design: OrbDesign.breathing,
              size: size,
              breath: f,
              color: Color.lerp(TC.green, TC.primary, f),
              running: running && !done,
            ),
          ),
          ?child,
        ],
      ),
    );
  }
}

/// The breath guide as a cloud of glowing dots, in the look of the welcome
/// intro's star dust: soft round dots that twinkle and drift. Breathing in,
/// the cloud opens outward and gathers into a brighter ring; holding, it
/// hangs there with a faint shimmer; breathing out, it loosens and sinks
/// back toward the clear middle. The ink moves from green (empty) to blue
/// (full). Same inputs as [BreathFlow]; [child] (the count) sits in the
/// clear middle.
///
/// A guide only: it follows the clock in [elapsedMs], never a microphone,
/// and measures nothing. With reduced motion the dots stop drifting and
/// twinkling and only open and close with the breath; paused or done, the
/// drift glides to a stop.
class ParticleBreathFlow extends StatefulWidget {
  const ParticleBreathFlow({
    super.key,
    required this.steps,
    required this.elapsedMs,
    required this.running,
    required this.done,
    required this.size,
    this.child,
  });

  final List<BreathStep> steps;
  final int elapsedMs;
  final bool running;
  final bool done;
  final double size;
  final Widget? child;

  /// Dot count of the cloud.
  static const count = 520;

  @override
  State<ParticleBreathFlow> createState() => _ParticleBreathFlowState();
}

class _ParticleBreathFlowState extends State<ParticleBreathFlow>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _model = _DustModel();
  Duration? _last;
  double _clock = 0;

  static const _restFullness = 0.5;

  @override
  void initState() {
    super.initState();
    _clock = widget.elapsedMs / 1000;
    _model
      ..fullness = widget.done
          ? _restFullness
          : breathAt(widget.steps, _clock).fullness
      ..motion = widget.running && !widget.done ? 1 : 0;
    _ticker.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _model.reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  @override
  void didUpdateWidget(ParticleBreathFlow old) {
    super.didUpdateWidget(old);
    if (!_ticker.isActive) {
      _last = null;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _model.dispose();
    super.dispose();
  }

  void _tick(Duration now) {
    final dt = _last == null
        ? 1 / 60
        : ((now - _last!).inMicroseconds / 1e6).clamp(0.0, 0.1);
    _last = now;
    final m = _model;
    final live = widget.running && !widget.done;
    final target = widget.elapsedMs / 1000;
    if (live) {
      // Run a little ahead of the screen's coarse ticks, never far from it.
      _clock += dt;
      _clock = (_clock - target).abs() > 0.3
          ? target
          : _clock.clamp(target, target + 0.12);
    } else {
      _clock = target;
    }
    final at = widget.done ? null : breathAt(widget.steps, _clock);
    final full = at?.fullness ?? _restFullness;
    m.fullness = emaStep(m.fullness, full, dt, attack: 0.08, release: 0.08);
    final holding =
        live && at != null && widget.steps[at.index].kind == BreathKind.hold;
    m.holding = emaStep(m.holding, holding ? 1 : 0, dt, attack: 0.3);
    m.motion = emaStep(m.motion, live ? 1 : 0, dt, attack: 0.3, release: 0.5);
    if (!m.reduced) m.t += dt * (0.25 + 0.75 * m.motion);
    m.notify();
    final settled =
        m.motion < 0.01 &&
        m.holding < 0.01 &&
        (m.fullness - full).abs() < 0.002;
    if (!live && settled) _ticker.stop();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    key: const Key('breath_flow'),
    dimension: widget.size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: _DustPainter(_model)),
          ),
        ),
        ?widget.child,
      ],
    ),
  );
}

class _DustModel extends ChangeNotifier {
  bool reduced = false;
  double t = 0, fullness = 0, holding = 0, motion = 0;

  static const _n = ParticleBreathFlow.count;
  static final _rnd = math.Random(11);

  /// Per-dot traits, fixed for the life of the app.
  static final angle = List.generate(
    _n,
    (_) => _rnd.nextDouble() * math.pi * 2,
  );
  static final depth = List.generate(_n, (_) {
    // Denser toward the ring's middle, a few strays inside and out.
    final a = _rnd.nextDouble(), b = _rnd.nextDouble();
    return (a + b) / 2;
  });
  static final phase = List.generate(
    _n,
    (_) => _rnd.nextDouble() * math.pi * 2,
  );
  static final twinkle = List.generate(
    _n,
    (_) => 1.0 + _rnd.nextDouble() * 2.0,
  );
  static final size = List.generate(_n, (_) => 0.8 + _rnd.nextDouble() * 1.0);
  static final spin = List.generate(_n, (_) => (_rnd.nextDouble() - 0.5) * 0.3);
  static final tint = List.generate(_n, (_) => _rnd.nextInt(5));

  void notify() => notifyListeners();
}

class _DustPainter extends CustomPainter {
  _DustPainter(this.m) : super(repaint: m);
  final _DustModel m;

  static const _n = ParticleBreathFlow.count;
  static ui.Image? _sprite;
  static bool _spriteFailed = false;
  static final _dot = Paint();

  /// A soft round dot: bright core, faint halo (the intro's dot).
  static ui.Image? get sprite {
    if (_sprite != null || _spriteFailed) return _sprite;
    try {
      const d = 24.0;
      final rec = ui.PictureRecorder();
      Canvas(rec).drawCircle(
        const Offset(d / 2, d / 2),
        d / 2,
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(d / 2, d / 2),
            d / 2,
            const [
              Color(0xFFFFFFFF),
              Color(0xEEFFFFFF),
              Color(0x24FFFFFF),
              Color(0x00FFFFFF),
            ],
            const [0, 0.2, 0.42, 1],
          ),
      );
      final pic = rec.endRecording();
      _sprite = pic.toImageSync(d.toInt(), d.toInt());
      pic.dispose();
    } catch (_) {
      _spriteFailed = true;
    }
    return _sprite;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final half = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    final f = m.fullness.clamp(0.0, 1.0);
    final ink = Color.lerp(TC.green, TC.primary, f)!;
    final s = half / 110;

    // A faint glow that swells with the breath.
    final glowR = half * (0.66 + 0.3 * f);
    canvas.drawCircle(
      c,
      glowR,
      Paint()
        ..shader = ui.Gradient.radial(
          c,
          glowR,
          [
            ink.withValues(alpha: 0),
            ink.withValues(alpha: 0.05 + 0.07 * f),
            ink.withValues(alpha: 0),
          ],
          [0.45, 0.8, 1],
        ),
    );

    // Empty: a loose, wide band near the middle. Full: a brighter, tighter
    // ring out at the edge.
    final inner = half * 0.44;
    final outer = half * (0.62 + 0.34 * f);
    final spread = 0.95 - 0.35 * f;
    final mid = (inner + outer) / 2;
    final band = (outer - inner) / 2;
    final tremor = m.reduced
        ? 0.0
        : m.holding * 0.8 * s * math.sin(m.t * 2 * math.pi * 3.2);
    final palette = [
      ink.toARGB32(),
      ink.toARGB32(),
      TC.sky.toARGB32(),
      TC.primary.toARGB32(),
      TC.ink.toARGB32(),
    ];
    final img = sprite;
    final rst = img == null ? null : Float32List(_n * 4);
    final rects = img == null ? null : Float32List(_n * 4);
    final colors = img == null ? null : Int32List(_n);
    final sw = img?.width.toDouble() ?? 24;
    for (var i = 0; i < _n; i++) {
      final ph = _DustModel.phase[i];
      final th = _DustModel.angle[i] + m.t * _DustModel.spin[i];
      final wob = m.reduced ? 0.0 : math.sin(m.t * 0.9 + ph) * 0.12;
      final d = ((_DustModel.depth[i] - 0.5) * 2 + wob) * spread;
      final r = mid + band * d + tremor;
      final x = c.dx + r * math.cos(th);
      final y = c.dy + r * math.sin(th);
      final tw = m.reduced
          ? 0.8
          : 0.7 + 0.3 * math.sin(m.t * _DustModel.twinkle[i] + ph);
      // Dots at the band's edges are fainter, so the cloud has no hard rim.
      final edge = 1 - d.abs().clamp(0.0, 1.0) * 0.6;
      final op = (tw * edge * (0.55 + 0.45 * f)).clamp(0.0, 1.0);
      final base = palette[_DustModel.tint[i]];
      final radius = _DustModel.size[i] * s * (1.2 + 0.4 * f);
      if (img == null) {
        _dot.color = Color(base).withValues(alpha: op);
        canvas.drawCircle(Offset(x, y), radius, _dot);
        continue;
      }
      colors![i] = ((op * 255).round() << 24) | (base & 0x00FFFFFF);
      // Sprite radius = halo radius (2.4 × the core).
      final scale = radius * 2.4 * 2 / sw;
      final j = i * 4;
      rst![j] = scale;
      rst[j + 1] = 0;
      rst[j + 2] = x - sw / 2 * scale;
      rst[j + 3] = y - sw / 2 * scale;
      rects![j] = 0;
      rects[j + 1] = 0;
      rects[j + 2] = sw;
      rects[j + 3] = sw;
    }
    if (img != null) {
      canvas.drawRawAtlas(
        img,
        rst!,
        rects!,
        colors,
        BlendMode.modulate,
        null,
        Paint()..filterQuality = FilterQuality.low,
      );
    }
  }

  @override
  bool shouldRepaint(_DustPainter old) => old.m != m;
}
