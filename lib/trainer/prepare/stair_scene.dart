import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../app/theme/resonia_theme.dart';
import '../../app/ui/jelly.dart';
import '../../app/ui/stage_tone.dart';
import '../../domain/lang.dart';
import 'sung_pattern.dart';

/// Who has the pattern now.
enum StairMode { idle, listen, sing }

/// The pattern on the stage, with what it is for a screen reader.
class SungScene extends StatelessWidget {
  const SungScene({
    super.key,
    required this.pattern,
    this.mode = StairMode.idle,
    this.seconds,
    this.onTouch,
  });
  final SungPattern pattern;
  final StairMode mode;
  final double? seconds;
  final ValueChanged<int>? onTouch;

  @override
  Widget build(BuildContext context) {
    final p = pattern;
    final words = p.syllables.isEmpty ? p.syllable : p.syllables.join(', ');
    return Semantics(
      label: p.glide
          ? tr('Kayarak: $words', 'Sliding: $words')
          : tr(
              '${p.steps.length} nota: $words',
              '${p.steps.length} notes: $words',
            ),
      child: StairScene(
        pattern: p,
        mode: mode,
        seconds: seconds,
        onTouch: onTouch,
      ),
    );
  }
}

/// A sung pattern as jellies: height is the pitch, width the time. One rule
/// (KORO-JOLE-01): what is filled sounds, what is hollow is the singer's.
/// While the piano plays a filled ball hops over filled jellies; when it is
/// the singer's turn every jelly is hollow, a ring moves over them and the
/// one being sung shows the vowel with its mouth.
///
/// Display only: it follows [seconds] and never listens, times or judges.
/// The ticker stops once everything has come to rest.
class StairScene extends StatefulWidget {
  const StairScene({
    super.key,
    required this.pattern,
    this.mode = StairMode.idle,
    this.seconds,
    this.onTouch,
  });
  final SungPattern pattern;
  final StairMode mode;

  /// Into the key being played or sung back; null while waiting for it.
  final double? seconds;

  /// A jelly was touched (its note index). Null while touching is off.
  final ValueChanged<int>? onTouch;

  @override
  State<StairScene> createState() => _StairSceneState();

  /// The note under the ball and whether the turn is over.
  @visibleForTesting
  static (int, bool) positionOf(State<StairScene> state) => switch (state) {
    _StairSceneState(:final _step, :final _ended) => (_step, _ended),
    _ => throw ArgumentError.value(state),
  };
}

class _StairSceneState extends State<StairScene>
    with SingleTickerProviderStateMixin {
  /// The ball lands a moment after the note is asked for, close to the
  /// output latency.
  static const _lead = 0.06;
  static const _idleHops = 3, _hopSeconds = 1.1;

  late final Ticker _ticker = createTicker(_tick);
  final _frame = ValueNotifier<int>(0);
  double _base = 0, _now = 0, _modeAt = 0;
  bool _reduced = false;

  /// The note under the ball; -1 before the first.
  var _step = -1;

  /// This turn has been played or sung to its end.
  var _ended = false;
  late List<JellyBody> _bodies;
  final _labels = <(String, double, bool), TextPainter>{};
  TextScaler _scaler = TextScaler.noScaling;

  SungPattern get _p => widget.pattern;

  @override
  void initState() {
    super.initState();
    _bodies = [for (final _ in _p.steps) JellyBody()];
    _follow();
    _wake();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = ResoniaMotion.reduced(context);
    final scaler = MediaQuery.textScalerOf(context);
    if (scaler != _scaler) _clearLabels();
    _scaler = scaler;
  }

  @override
  void didUpdateWidget(StairScene old) {
    super.didUpdateWidget(old);
    final before = old.seconds, now = widget.seconds;
    if (old.pattern.steps.length != _p.steps.length) {
      _bodies = [for (final _ in _p.steps) JellyBody()];
    }
    // Patterns are rebuilt with every frame, so they are not compared whole.
    if (old.mode != widget.mode ||
        old.pattern.steps.length != _p.steps.length ||
        old.pattern.silentStep != _p.silentStep ||
        before != null && now != null && now < before - 0.05) {
      _step = -1;
      _ended = false;
      _modeAt = _now;
    } else if (before == null && now != null) {
      // The same turn from its beginning (a key played again).
      _step = -1;
      _ended = false;
    } else if (before != null && now == null) {
      _ended = _p.glide || _step >= 0;
    }
    _follow();
    if (old.mode != widget.mode || old.seconds != widget.seconds) _wake();
  }

  /// Seconds as the scene shows them.
  double? get _shown => switch (widget.seconds) {
    final s? when widget.mode == StairMode.listen => s - _lead,
    final s => s,
  };

  void _follow() {
    final singing = widget.mode == StairMode.sing;
    final t = _shown;
    if (t != null && widget.mode != StairMode.idle && !_p.glide) {
      final at = math.min(_p.steps.length - 1, (t / _p.stride).floor());
      if (at > _step) {
        _step = at;
        if (!singing && !_p.isSilent(at)) JellyBody.strike(_bodies, at);
      }
    }
    for (final (i, b) in _bodies.indexed) {
      b.rest = singing && t != null && i == _step && !_p.isSilent(i) ? 0.09 : 0;
    }
  }

  void _wake() {
    if (_ticker.isActive) return;
    _base = _now;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final before = _now;
    _now = _base + elapsed.inMicroseconds / 1e6;
    if (_reduced) {
      for (final b in _bodies) {
        b.stop();
      }
    } else {
      final hop = (_now - _modeAt) / _hopSeconds;
      final was = (before - _modeAt) / _hopSeconds;
      if (widget.mode == StairMode.idle &&
          !_p.glide &&
          hop <= _idleHops &&
          hop.floor() > was.floor()) {
        JellyBody.strike(_bodies, 0, 0.6);
      }
      JellyBody.advance(_bodies, _now - before);
    }
    _frame.value++;
    if (_atRest) _ticker.stop();
  }

  bool get _atRest =>
      widget.seconds == null &&
      _now > _modeAt + _idleHops * _hopSeconds + 0.4 &&
      (_reduced || _bodies.every((b) => b.still));

  void _touch(Offset at, Size size) {
    final onTouch = widget.onTouch;
    if (onTouch == null) return;
    final box = _StairLayout(_p, size);
    if (_p.glide) return onTouch(0);
    for (final (i, (x0, x1)) in box.boxes.indexed) {
      if (at.dx < x0 - 2 || at.dx > x1 + 2 || at.dy < box.top(i) - 24) continue;
      if (_p.isSilent(i)) return;
      JellyBody.strike(_bodies, i);
      _wake();
      return onTouch(i);
    }
  }

  TextPainter _label(String text, double size, bool lit) => _labels.putIfAbsent(
    (text, size, lit),
    () => TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: size,
          fontWeight: lit ? FontWeight.w800 : FontWeight.w600,
          color: Colors.white.withValues(alpha: lit ? 1 : 0.8),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(),
  );

  void _clearLabels() {
    for (final p in _labels.values) {
      p.dispose();
    }
    _labels.clear();
  }

  @override
  void dispose() {
    _clearLabels();
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTouch == null
            ? null
            : (d) => _touch(d.localPosition, context.size!),
        child: CustomPaint(
          size: Size.infinite,
          painter: _StairPainter(this, StageTheme.of(context), _frame),
        ),
      ),
    ),
  );
}

/// Where the jellies stand: one time axis, heights by pitch.
class _StairLayout {
  _StairLayout(this.p, this.size) {
    final n = p.steps.length;
    final gap = n > 7 ? 1.5 : 3.0;
    final each = (size.width - 24) / n;
    boxes = [
      for (var i = 0; i < n; i++)
        (12 + i * each + gap, 12 + (i + 1) * each - gap),
    ];
    narrow = each - gap * 2;
    radius = (narrow * 0.5).clamp(9.0, 18.0);
  }
  static const band = 50.0;

  final SungPattern p;
  final Size size;
  late final List<(double, double)> boxes;
  late final double narrow, radius;

  double get floor => size.height - band;
  double get low => math.max(56, size.height * 0.17);
  double get rise => math.max(36, size.height * 0.54 - low);

  /// A flat pattern stands a little higher than the lowest note.
  double height(num step) =>
      low + rise * (p.span == 0 ? 0.35 : step / math.max(5, p.span));
  double top(int i) => floor - height(p.steps[i]);
  double centre(int i) => (boxes[i].$1 + boxes[i].$2) / 2;

  /// Free height above the tallest jelly for the hopping ball.
  double get room => math.max(0, floor - height(p.span) - radius * 2 - 6);
}

class _StairPainter extends CustomPainter {
  _StairPainter(this.s, this.stage, Listenable frame) : super(repaint: frame);
  final _StairSceneState s;
  final StageColors stage;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final box = _StairLayout(s._p, size);
    JellyInk.ground(canvas, size, box.floor, stage);
    if (s._p.glide) return _hill(canvas, box);

    final p = s._p, mode = s.widget.mode, t = s._shown;
    final n = p.steps.length;
    final singing = mode == StairMode.sing;
    final step = s._step;

    // The ball: over the first jelly, on its way between two, or at rest.
    var x = box.centre(0), y = box.top(0), hop = 0.0;
    final u0 = s._now - s._modeAt;
    if (mode == StairMode.idle) {
      final q = u0 / _StairSceneState._hopSeconds;
      if (!s._reduced && q < _StairSceneState._idleHops) {
        final u = q % 1;
        hop = math.min(26.0, box.room) * 4 * u * (1 - u);
      }
    } else if (step < 0) {
      // Waiting for the sound, or a breath before the singer's turn.
      hop = s._reduced
          ? 0
          : math.min(40.0, box.room) *
                Curves.easeOutCubic.transform((u0 / 0.3).clamp(0.0, 1.0));
    } else {
      x = box.centre(step);
      y = box.top(step);
      if (!s._ended && t != null && step + 1 < n && !s._reduced) {
        final u = ((t - step * p.stride) / p.stride).clamp(0.0, 1.0);
        x += (box.centre(step + 1) - x) * u;
        y += (box.top(step + 1) - y) * u;
        hop = math.min(30 + p.stride * 62, box.room) * 4 * u * (1 - u);
      }
    }
    final eyes = Offset(x, y - hop - box.radius);

    for (var i = 0; i < n; i++) {
      final (x0, x1) = box.boxes[i];
      final silent = p.isSilent(i);
      final now = i == step && mode != StairMode.idle && !s._ended;
      final sung = singing && now && !silent;
      final shape = JellyShape(
        x0,
        x1,
        box.floor,
        box.height(p.steps[i]),
        s._bodies[i],
      );
      final hollow = singing || silent;
      if (hollow) {
        canvas
          ..drawPath(
            shape.path,
            JellyInk.fill(Colors.white.withValues(alpha: sung ? 0.3 : 0.1)),
          )
          ..drawPath(
            silent ? JellyInk.dashed(shape.path) : shape.path,
            JellyInk.line(
              Colors.white.withValues(alpha: silent ? 0.7 : 1),
              sung ? 4.5 : 2.8,
            ),
          );
      } else {
        final heard = mode == StairMode.listen && i <= step;
        canvas.drawPath(
          shape.path,
          JellyInk.fill(
            heard ? Colors.white : JellyColors.ice.withValues(alpha: 0.8),
          ),
        );
        if (x1 - x0 > 24) {
          JellyInk.shine(
            canvas,
            shape,
            // Ends above the eyes.
            math.min(
              34,
              math.min((box.floor - shape.top) * 0.4, 40) -
                  shape.radius * 0.9 -
                  7,
            ),
          );
        }
      }
      final w = x1 - x0;
      if (w >= 16) {
        final k = (w / 40).clamp(0.5, 1.15);
        final tall = box.floor - shape.top;
        paintJellyFace(
          canvas,
          Offset(
            (x0 + x1) / 2 + shape.lean * 0.7,
            shape.top + math.min(tall * 0.4, 40 * k),
          ),
          k,
          spread: math.min(15, w * 0.2),
          ink: hollow ? Colors.white : JellyColors.face,
          look: eyes,
          asleep: silent,
          shut:
              !s._reduced && !s._atRest && (s._now * 0.7 + i * 1.7) % 4 < 0.09,
          mouth: sung ? mouthFor(p.syllableAt(i)) : JellyMouth.smile,
          open: sung && t != null
              ? ((t - i * p.stride) / 0.09).clamp(0.15, 1.0)
              : 1,
          time: s._now,
        );
      }
      final word = p.syllableAt(i);
      _floorWord(canvas, box, silent ? '($word)' : word, box.centre(i), now);
    }
    _ball(canvas, Offset(x, y - hop - box.radius), box.radius, ring: singing);
  }

  void _floorWord(Canvas c, _StairLayout box, String word, double x, bool lit) {
    final most = s._p.glide ? box.size.width * 0.4 : box.narrow + 2;
    // As large as the learner's text size asks, but never past the jelly.
    var size = s._scaler.scale(lit ? 17 : 15).clamp(12.0, 26.0);
    var text = s._label(word, size, lit);
    if (text.width > most) {
      size = math.max(8, size * most / text.width);
      text = s._label(word, size, lit);
    }
    text.paint(
      c,
      Offset(
        x - text.width / 2,
        box.floor + (_StairLayout.band - text.height) / 2,
      ),
    );
  }

  /// A glide has no steps to stand on: one long jelly the ring slides over.
  void _hill(Canvas c, _StairLayout box) {
    final p = s._p;
    final singing = s.widget.mode == StairMode.sing;
    final total = sungKeySeconds(p);
    final t = singing
        ? (s._ended ? total : (s._shown ?? 0)).clamp(0.0, total)
        : 0.0;
    double x(double at) => 28 + at / total * (box.size.width - 56);
    double y(double at) {
      final i = math.min(p.steps.length - 1, at ~/ p.stride);
      final a = p.steps[i];
      if (i + 1 >= p.steps.length) return box.floor - box.height(a);
      final u = ((at - i * p.stride) / p.stride).clamp(0.0, 1.0);
      final to = a + (p.steps[i + 1] - a) * u * u * (3 - 2 * u);
      return box.floor - box.height(to);
    }

    final right = box.size.width - 14;
    final path = Path()
      ..moveTo(14, box.floor)
      ..lineTo(14, y(0) + 16)
      ..quadraticBezierTo(14, y(0), 28, y(0));
    for (var q = 1; q <= 60; q++) {
      path.lineTo(x(total * q / 60), y(total * q / 60));
    }
    path
      ..quadraticBezierTo(right, y(total), right, y(total) + 16)
      ..lineTo(right, box.floor)
      ..close();
    if (singing) {
      c
        ..drawPath(path, JellyInk.fill(Colors.white.withValues(alpha: 0.1)))
        ..drawPath(path, JellyInk.line(Colors.white, 3));
    } else {
      c.drawPath(path, JellyInk.fill(JellyColors.ice.withValues(alpha: 0.8)));
    }
    final going = singing && s.widget.seconds != null;
    final hold = Offset(x(t), y(t));
    paintJellyFace(
      c,
      Offset(hold.dx.clamp(64, box.size.width - 64), box.floor - box.low * 0.6),
      1.1,
      spread: 15,
      ink: singing ? Colors.white : JellyColors.face,
      look: hold,
      mouth: going ? mouthFor(p.syllable) : JellyMouth.smile,
      time: s._now,
    );
    _floorWord(c, box, p.syllable, box.size.width / 2, going);
    final u0 = s._now - s._modeAt;
    final wait = singing && s._step < 0 && !going && !s._ended && !s._reduced;
    final lift = wait
        ? math.min(30.0, box.room) *
              Curves.easeOutCubic.transform((u0 / 0.3).clamp(0.0, 1.0))
        : 0.0;
    _ball(c, hold - Offset(0, 17 + lift), 17, ring: singing);
  }

  static void _ball(Canvas c, Offset at, double r, {required bool ring}) {
    if (ring) {
      c.drawCircle(at, r - 1.5, JellyInk.line(Colors.white, 4.5));
      return;
    }
    c
      ..save()
      ..translate(at.dx, at.dy);
    JellyInk.disc(c, 0, 0, r, Colors.white);
    JellyInk.ballShine(c, r);
    c.restore();
  }

  @override
  bool shouldRepaint(_StairPainter old) => true;
}

/// How a mouth looks on a syllable: open for "a", wide for "e" and "i",
/// round for "o" and "u", closed for a hum, fluttering for a lip trill.
enum JellyMouth { smile, a, e, i, o, u, hum, trill }

JellyMouth mouthFor(String syllable) {
  final s = syllable.toLowerCase();
  if (s.startsWith('br') || s.startsWith('v')) return JellyMouth.trill;
  if (RegExp(r'^(ng|m+)$').hasMatch(s)) return JellyMouth.hum;
  for (final c in s.split('').reversed) {
    switch (c) {
      case 'a':
        return JellyMouth.a;
      case 'e':
        return JellyMouth.e;
      case 'i' || 'ı':
        return JellyMouth.i;
      case 'o' || 'ö':
        return JellyMouth.o;
      case 'u' || 'ü':
        return JellyMouth.u;
    }
  }
  return JellyMouth.a;
}

/// Eyes at [at] and the mouth under them; [k] is the size, [open] how far
/// the mouth is (0–1).
void paintJellyFace(
  Canvas c,
  Offset at,
  double k, {
  required double spread,
  Color ink = JellyColors.face,
  Offset? look,
  bool shut = false,
  bool asleep = false,
  JellyMouth mouth = JellyMouth.smile,
  double open = 1,
  double time = 0,
}) {
  final pen = JellyInk.line(ink, 2.8 * k);
  final to = look == null
      ? Offset.zero
      : Offset(
          ((look.dx - at.dx) / 90).clamp(-1.0, 1.0) * 2.6 * k,
          ((look.dy - at.dy) / 90).clamp(-1.0, 1.0) * 2.4 * k,
        );
  for (final q in const [-1, 1]) {
    final eye = at + Offset(q * spread, 0);
    if (shut || asleep) {
      c.drawArc(
        Rect.fromCircle(
          center: eye + Offset(0, (asleep ? -2 : 3) * k),
          radius: 3.8 * k,
        ),
        asleep ? 0 : math.pi,
        math.pi,
        false,
        pen,
      );
    } else {
      JellyInk.disc(c, eye.dx + to.dx, eye.dy + to.dy, 3.5 * k, ink);
    }
  }
  final m = at + Offset(0, 13 * k);
  void hole(double w, double h) => c.drawOval(
    Rect.fromCenter(
      center: m,
      width: w * 2 * k,
      height: math.max(2.4, h * 2 * k * open),
    ),
    JellyInk.fill(ink),
  );
  if (asleep) {
    c.drawCircle(m, 2.6 * k, pen);
    return;
  }
  switch (mouth) {
    case JellyMouth.smile:
      c.drawArc(
        Rect.fromCircle(center: at + Offset(0, 9 * k), radius: 5 * k),
        0.15,
        math.pi - 0.3,
        false,
        pen,
      );
    case JellyMouth.a:
      hole(7, 9);
    case JellyMouth.e:
      hole(9, 5.5);
    case JellyMouth.i:
      hole(10, 3);
    case JellyMouth.o:
      hole(6, 7.5);
    case JellyMouth.u:
      hole(3.8, 4.5);
    case JellyMouth.hum:
      c.drawLine(m - Offset(6 * k, 0), m + Offset(6 * k, 0), pen);
    case JellyMouth.trill:
      final wave = Path();
      for (var i = 0; i <= 12; i++) {
        final p =
            m +
            Offset(
              (i - 6) * 1.7 * k,
              math.sin(i * 1.6 + time * 36) * 2.2 * k * open,
            );
        i == 0 ? wave.moveTo(p.dx, p.dy) : wave.lineTo(p.dx, p.dy);
      }
      c.drawPath(wave, pen);
  }
}
