import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../app/theme/resonia_theme.dart';
import '../../app/ui/jelly.dart';
import '../../app/ui/stage_tone.dart';
import '../../domain/lang.dart';

enum JellyMode { idle, listening, answering, finished }

/// How one beat was answered: on time (or the start), early/late, missed.
enum JellyVerdict { caught, shifted, missed }

/// A ball bounces over one jelly per beat; the wider the jelly, the longer
/// the wait to the next beat. A touched jelly squashes, wobbles and nudges
/// its neighbours.
///
/// Display only: it never times or judges anything. The ball follows the
/// reference while it sounds ([started]) and the learner's own taps after.
/// [hidden] is for the levels played by ear: one jelly, which keeps still
/// while the reference plays, so the rhythm cannot be read off the screen.
///
/// The ticker stops once everything has come to rest.
class JellyScene extends StatefulWidget {
  const JellyScene({
    super.key,
    required this.onsetsMs,
    required this.lastBeatMs,
    required this.mode,
    this.started = false,
    this.taps = 0,
    this.hidden = false,
    this.verdicts,
    this.extrasMs = const [],
    this.passed = false,
    this.leadInMs = 0,
    this.lengthsMs,
    this.counts = const [],
    this.label,
    this.bandHeight = 62,
  });

  final List<int> onsetsMs;

  /// Silence the reference clip starts with, before the first onset.
  final int leadInMs;

  /// How long each beat sounds, where a rest may follow it: the jelly is
  /// that wide and the rest stays an empty space.
  final List<double>? lengthsMs;

  /// The beat number under each jelly (1 2 3 1 2 3); each 1 is marked.
  final List<int> counts;

  /// Read by a screen reader instead of the beat counts. Needed where the
  /// count itself would give the answer away.
  final String? label;

  /// The dark band under the jellies; the default has room for the verdict
  /// marks or a note.
  final double bandHeight;

  /// Drawn width of the last beat, which has no following onset.
  final double lastBeatMs;
  final JellyMode mode;
  final bool started;
  final int taps;
  final bool hidden;

  /// One per onset after a measured round.
  final List<JellyVerdict>? verdicts;
  final List<int> extrasMs;
  final bool passed;

  @override
  State<JellyScene> createState() => _JellySceneState();
}

class _Hit {
  const _Hit(this.at, this.index);
  final double at;
  final int index;
}

class _Ball {
  const _Ball(this.x, this.h, {this.vx = 0, this.vy = 0, this.press = false});

  /// Centre x; height above the jelly tops (negative: pressed in).
  final double x, h, vx, vy;
  final bool press;
}

class _JellySceneState extends State<JellyScene>
    with SingleTickerProviderStateMixin {
  /// The ball touches a moment after the clip starts, so the first beat (at
  /// 0 ms) still has a fall to be seen, close to the output latency.
  static const _lead = 0.06;
  static const _touch = 0.09, _idleBounces = 4, _idleStep = 1.1;

  late final Ticker _ticker = createTicker(_tick);
  final _frame = ValueNotifier<int>(0);
  double _base = 0, _now = 0, _modeAt = 0;
  double? _startedAt;
  bool _reduced = false;
  List<_Hit> _hits = const [];
  late List<JellyBody> _jellies;

  @override
  void initState() {
    super.initState();
    _jellies = [for (final _ in widget.onsetsMs) JellyBody()];
    _enterMode();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = ResoniaMotion.reduced(context);
  }

  @override
  void didUpdateWidget(JellyScene old) {
    super.didUpdateWidget(old);
    final w = widget;
    final sameRhythm =
        old.onsetsMs.length == w.onsetsMs.length &&
        old.hidden == w.hidden &&
        [
          for (var i = 0; i < w.onsetsMs.length; i++)
            old.onsetsMs[i] == w.onsetsMs[i],
        ].every((same) => same);
    if (!sameRhythm) _jellies = [for (final _ in w.onsetsMs) JellyBody()];
    if (old.mode != w.mode || !sameRhythm) {
      _enterMode();
    } else if (w.mode == JellyMode.answering && w.taps != old.taps) {
      if (w.taps < old.taps) _hits = const [];
      if (w.taps > 0) {
        _hits = [..._hits, _Hit(_now, math.min(w.taps, _count) - 1)];
        _strike(_hits.last.index);
      }
      _wake();
    }
    if (w.mode == JellyMode.listening && w.started && _startedAt == null) {
      _startedAt = _now;
      if (!w.hidden) {
        _hits = [
          for (final (i, ms) in w.onsetsMs.indexed)
            _Hit(_now + _lead + (w.leadInMs + ms) / 1000, i),
        ];
      }
      _wake();
    }
  }

  int get _count => widget.onsetsMs.length;

  void _enterMode() {
    _modeAt = _now;
    _startedAt = null;
    _hits = const [];
    final w = widget;
    if (w.mode == JellyMode.idle && !w.hidden) {
      _hits = [
        for (var i = 0; i < _idleBounces; i++)
          _Hit(_now + 0.5 + i * _idleStep, 0),
      ];
    } else if (w.mode == JellyMode.answering && w.taps > 0) {
      _hits = [_Hit(_now, math.min(w.taps, _count) - 1)];
      _strike(_hits.last.index);
    } else if (w.mode == JellyMode.finished && w.passed) {
      _hits = [
        for (final (i, ms) in w.onsetsMs.indexed)
          _Hit(_now + 0.7 + ms / 1000, i),
      ];
    }
    _wake();
  }

  void _wake() {
    if (_ticker.isActive) return;
    _base = _now;
    _ticker.start();
  }

  void _strike(int i) => JellyBody.strike(_jellies, i);

  void _tick(Duration elapsed) {
    final before = _now;
    _now = _base + elapsed.inMicroseconds / 1e6;
    // Taps strike as they arrive; the planned bounces strike here.
    if (widget.mode != JellyMode.answering) {
      for (final h in _hits) {
        if (h.at > before && h.at <= _now) _strike(h.index);
      }
    }
    if (_reduced) {
      for (final j in _jellies) {
        j.stop();
      }
    } else {
      JellyBody.advance(_jellies, _now - before);
    }
    _frame.value++;
    if (_atRest) _ticker.stop();
  }

  bool get _atRest {
    final last = _hits.isEmpty ? _modeAt : _hits.last.at;
    return _now > last + 3.2 && _jellies.every((j) => j.still);
  }

  /// Where the ball is at [t]. [xs] are the jelly centres, [room] scales the
  /// flight to the space above them.
  _Ball ballAt(double t, List<double> xs, double room) {
    final mode = widget.mode;
    final first = xs.first;
    double hop(double gap) => (34 + gap * 165).clamp(60.0, 218.0) * room;
    var i = -1;
    while (i + 1 < _hits.length && _hits[i + 1].at <= t) {
      i++;
    }
    if (_reduced) {
      return _Ball(xs[i < 0 ? 0 : _hits[i].index], 0);
    }
    if (mode == JellyMode.finished && !widget.passed) {
      final v = widget.verdicts;
      final at = v == null
          ? 0
          : math.max(0, v.indexWhere((e) => e != JellyVerdict.caught));
      final u = t - _modeAt;
      return _Ball(xs[at], 40 * math.exp(-u * 3) * math.cos(u * 7).abs());
    }
    if (widget.hidden && mode != JellyMode.answering) return _Ball(first, 0);
    if (i < 0) {
      final u = t - _modeAt;
      if (_hits.isEmpty) {
        // Waiting above the first jelly for the sound or the first tap.
        final up = Curves.easeOutCubic.transform((u / 0.3).clamp(0.0, 1.0));
        return _Ball(first, (62 * up + _bob(u) * up) * math.min(1, room + 0.2));
      }
      final to = _hits.first.at - t;
      final fall = mode == JellyMode.listening
          ? _lead + widget.leadInMs / 1000
          : 0.45;
      final d = 1 - (to / fall).clamp(0.0, 1.0);
      return _Ball(first, 62 * room * (1 - d * d), vy: -400 * d);
    }
    final hit = _hits[i];
    final from = xs[hit.index];
    final d = t - hit.at;
    if (d < _touch) {
      return _Ball(from, -26 * math.sin(math.pi * d / _touch), press: true);
    }
    if (mode == JellyMode.answering) {
      final done = !widget.hidden && i + 1 >= _count;
      final to = done || widget.hidden
          ? from
          : xs[math.min(hit.index + 1, xs.length - 1)];
      final rise = ((d - _touch) / 0.3).clamp(0.0, 1.0);
      final sink = ((d - _touch - 0.3) / 0.4).clamp(0.0, 1.0);
      final e = Curves.easeOutCubic.transform(rise);
      final top = (done ? 55.0 : 138.0) * room, wait = done ? 0.0 : 62 * room;
      final h = rise < 1
          ? top * e
          : top +
                (wait - top) * sink * sink * (3 - 2 * sink) +
                (done ? 0 : _bob(d) * sink);
      return _Ball(
        from + (to - from) * e,
        h,
        vx: (to - from) * (1 - rise) * 2,
        vy: (1 - rise) * 240,
      );
    }
    if (i + 1 >= _hits.length) {
      const settle = 0.4;
      if (d >= settle) return _Ball(from, 0);
      final u = (d - _touch) / (settle - _touch);
      return _Ball(from, 24 * room * 4 * u * (1 - u));
    }
    final next = _hits[i + 1];
    final gap = next.at - hit.at;
    final u = ((d - _touch) / math.max(0.05, gap - _touch)).clamp(0.0, 1.0);
    final height = mode == JellyMode.idle ? 68 * room : hop(gap);
    final to = xs[next.index];
    return _Ball(
      from + (to - from) * u,
      height * 4 * u * (1 - u),
      vx: (to - from) / gap,
      vy: (1 - 2 * u) * height / gap,
    );
  }

  /// A small float that dies away, so a waiting ball comes to rest.
  double _bob(double t) => math.sin(t * 5) * 4 * math.exp(-t / 1.1);

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final v = w.verdicts;
    return Semantics(
      container: true,
      label:
          w.label ??
          (v == null
              ? tr(
                  'Referans $_count vuruş, sen ${w.taps} vuruş',
                  'Reference $_count beats, you ${w.taps} beats',
                )
              : tr(
                  '$_count vuruşun ${v.where((e) => e != JellyVerdict.missed).length} tanesi eşleşti',
                  '${v.where((e) => e != JellyVerdict.missed).length} of $_count beats matched',
                )),
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _JellyPainter(this, StageTheme.of(context), _frame),
          ),
        ),
      ),
    );
  }
}

class _JellyPainter extends CustomPainter {
  _JellyPainter(this.s, this.stage, Listenable frame) : super(repaint: frame);
  final _JellySceneState s;
  final StageColors stage;

  @override
  void paint(Canvas canvas, Size size) {
    final w = s.widget;
    final n = w.onsetsMs.length;
    if (n == 0 || size.isEmpty) return;
    final t = s._now;
    final reduced = s._reduced;
    final width = size.width;
    final tall = (size.height * 0.36).clamp(56.0, 118.0);
    final floor = size.height - w.bandHeight;
    final surface = floor - tall;

    JellyInk.ground(canvas, size, floor, stage);

    // One time axis: a beat's jelly runs from its onset to the next one.
    final total = math.max(1.0, w.onsetsMs.last + w.lastBeatMs);
    double x(num ms) => 14 + ms / total * (width - 28);
    final gap = n > 10 ? 1.5 : 3.0;
    final boxes = w.hidden
        ? [(width / 2 - 62, width / 2 + 62)]
        : [
            for (var i = 0; i < n; i++)
              (
                x(w.onsetsMs[i]) + gap,
                x(
                      w.lengthsMs != null
                          ? w.onsetsMs[i] + w.lengthsMs![i]
                          : i + 1 < n
                          ? w.onsetsMs[i + 1]
                          : total,
                    ) -
                    gap,
              ),
          ];
    final xs = [
      for (var i = 0; i < n; i++)
        w.hidden ? width / 2 : (boxes[i].$1 + boxes[i].$2) / 2,
    ];
    final narrow = boxes.map((b) => b.$2 - b.$1).reduce(math.min);
    final radius = (narrow * 0.62).clamp(9.0, 19.0);
    final room = ((surface - radius * 2 - 6) / 204).clamp(0.25, 0.95);
    final ball = s.ballAt(t, xs, room);

    final heard = s._hits.where((h) => h.at <= t).length;
    final lit = switch (w.mode) {
      JellyMode.listening => heard,
      JellyMode.answering => w.taps,
      _ => 0,
    };
    final v = w.verdicts;
    var ballTop = surface;
    for (final (b, box) in boxes.indexed) {
      final j = w.hidden
          ? s._jellies.reduce((a, c) => a.s.abs() >= c.s.abs() ? a : c)
          : s._jellies[b];
      final verdict = v == null || w.hidden ? null : v[b];
      final on = w.hidden ? lit > 0 : b < lit;
      final near = (ball.x - xs[b]).abs() < 4;
      final top = _jelly(
        canvas,
        box.$1,
        box.$2,
        floor,
        tall,
        j,
        color: switch (verdict) {
          JellyVerdict.caught => JellyColors.caught,
          JellyVerdict.shifted => JellyColors.shifted,
          JellyVerdict.missed => stage.lift,
          null => on ? Colors.white : JellyColors.ice.withValues(alpha: 0.8),
        },
        sad: verdict == JellyVerdict.missed,
        happy: w.mode == JellyMode.finished && w.passed,
        wide: on || verdict == JellyVerdict.caught,
        shut:
            (ball.press && near) ||
            (w.hidden && w.mode == JellyMode.listening) ||
            // Never at rest: the last frame would keep the eyes shut.
            (!reduced && !s._atRest && (t * 0.7 + b * 1.7) % 4 < 0.09),
        round: ball.press && near,
        dent: ball.press && near ? -ball.h * 0.55 : 0,
        look: Offset(ball.x, surface - ball.h),
      );
      if (near) ballTop = top;
    }

    if (!reduced) {
      final color = JellyInk.line(Colors.white, 3);
      for (final h in s._hits) {
        final u = (t - h.at) / 0.3;
        if (u < 0 || u >= 1) continue;
        color
          ..color = Colors.white.withValues(alpha: 1 - u)
          ..strokeWidth = 4 * (1 - u) + 1;
        for (final q in const [-1.0, -0.55, 0.55, 1.0]) {
          final a = -math.pi / 2 + q * 0.95;
          final dir = Offset(math.cos(a), math.sin(a));
          final from = Offset(xs[h.index], surface + 6) + dir * (30 + u * 26);
          canvas.drawLine(from, from + dir * 12 * (1 - u), color);
        }
      }
    }
    if (v != null && !w.hidden) {
      _marks(canvas, v, xs, x, floor + 18, narrow, width);
    }

    if (!w.hidden) {
      for (final (i, count) in w.counts.take(n).indexed) {
        _count(canvas, count, Offset(xs[i], floor + 17), narrow);
      }
    }

    _paintBall(
      canvas,
      ball,
      radius,
      ball.h < 0
          ? math.max(ballTop, surface - ball.h * 0.7)
          : ball.h < 4
          ? ballTop
          : surface - ball.h,
    );
  }

  double _jelly(
    Canvas c,
    double x0,
    double x1,
    double floor,
    double tall,
    JellyBody j, {
    required Color color,
    required bool sad,
    required bool happy,
    required bool wide,
    required bool shut,
    required bool round,
    required double dent,
    required Offset look,
  }) {
    final w = x1 - x0;
    final cx = (x0 + x1) / 2;
    final height = tall * (sad ? 0.84 : 1);
    final shape = JellyShape(x0, x1, floor, height, j, dent: dent);
    final lean = shape.lean, y = shape.top, h = floor - y;
    c.drawPath(shape.path, JellyInk.fill(color));
    if (w > 24) JellyInk.shine(c, shape, h * 0.24);

    // The face shrinks with a narrow jelly and follows the ball; on the
    // narrowest there is no room for one.
    if (w < 16) return y + dent;
    final k = (w / 34).clamp(0.45, 1.0);
    final fx = cx + lean * 0.7, fy = y + h * 0.4 + dent;
    final eye = math.min(13.0, w * 0.2);
    final pen = JellyInk.line(JellyColors.face, 2.8 * k);
    final to = Offset(
      ((look.dx - cx) / 90).clamp(-1.0, 1.0) * 2.6 * k,
      ((look.dy - fy) / 90).clamp(-1.0, 1.0) * 2.4 * k,
    );
    for (final q in const [-1, 1]) {
      final at = Offset(fx + q * eye, fy);
      if (shut || happy) {
        c.drawArc(
          Rect.fromCircle(center: at + Offset(0, 3 * k), radius: 3.8 * k),
          math.pi,
          math.pi,
          false,
          pen,
        );
      } else {
        JellyInk.disc(
          c,
          at.dx + to.dx,
          at.dy + to.dy,
          3.5 * k,
          JellyColors.face,
        );
      }
    }
    void mouth(double dy, double radius, double from, double sweep) =>
        c.drawArc(
          Rect.fromCircle(center: Offset(fx, fy + dy * k), radius: radius * k),
          from,
          sweep,
          false,
          pen,
        );
    if (sad) {
      mouth(19, 5, math.pi * 1.15, math.pi * 0.7);
    } else if (round) {
      mouth(13, 3.4, 0, math.pi * 2);
    } else {
      mouth(9, wide || happy ? 6 : 4, 0.15, math.pi - 0.3);
    }
    return y + dent;
  }

  /// A beat's number; the first of a group is dark on white.
  void _count(Canvas c, int count, Offset at, double narrow) {
    final r = (narrow * 0.5).clamp(7.0, 12.0);
    if (count == 1) JellyInk.disc(c, at.dx, at.dy, r, Colors.white);
    final text = TextPainter(
      text: TextSpan(
        text: '$count',
        style: TextStyle(
          fontFamily: 'Inter',
          color: count == 1 ? JellyColors.face : Colors.white,
          fontSize: r * 1.25,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(c, at - Offset(text.width / 2, text.height / 2));
    text.dispose();
  }

  /// Under each jelly: a check, a diamond (early/late) or an empty ring, and
  /// a cross where an extra tap fell. Shapes, so colour is never alone.
  void _marks(
    Canvas c,
    List<JellyVerdict> v,
    List<double> xs,
    double Function(num) x,
    double y,
    double narrow,
    double width,
  ) {
    // Quick beats sit closer than a mark is wide: two rows there.
    final rows = narrow < 13 ? 2 : 1;
    final r = (narrow * 0.42 * rows).clamp(5.0, 11.0);
    for (final (i, e) in v.indexed) {
      final at = Offset(xs[i], y + (i % rows) * (r * 2 + 3));
      switch (e) {
        case JellyVerdict.caught:
          JellyInk.disc(c, at.dx, at.dy, r, Colors.white);
          c.drawPath(
            Path()
              ..moveTo(at.dx - r * 0.42, at.dy + r * 0.04)
              ..lineTo(at.dx - r * 0.1, at.dy + r * 0.36)
              ..lineTo(at.dx + r * 0.46, at.dy - r * 0.32),
            JellyInk.line(const Color(0xFF0F7A4D), r * 0.26),
          );
        case JellyVerdict.shifted:
          c.drawPath(
            Path()..addPolygon([
              at + Offset(0, -r),
              at + Offset(r, 0),
              at + Offset(0, r),
              at + Offset(-r, 0),
            ], true),
            JellyInk.fill(JellyColors.shifted),
          );
        case JellyVerdict.missed:
          c.drawCircle(at, r - 1, JellyInk.line(Colors.white, 2.2));
      }
    }
    final pen = JellyInk.line(const Color(0xFFFFC2CC), 2.6);
    for (final ms in s.widget.extrasMs) {
      final at = Offset(
        x(ms).clamp(10.0, width - 10),
        y + (rows - 1) * (r * 2 + 3) + r + 10,
      );
      c
        ..drawLine(at + const Offset(-4, -4), at + const Offset(4, 4), pen)
        ..drawLine(at + const Offset(4, -4), at + const Offset(-4, 4), pen);
    }
  }

  void _paintBall(Canvas c, _Ball b, double r, double foot) {
    c
      ..save()
      ..translate(b.x, foot - r)
      ..save();
    if (b.press) {
      c
        ..translate(0, r * 0.3)
        ..scale(1.2, 0.74);
    } else {
      final speed = math.sqrt(b.vx * b.vx + b.vy * b.vy);
      final k = math.min(0.24, speed / 2600);
      c
        ..rotate(math.atan2(-b.vy, b.vx == 0 ? 0.001 : b.vx))
        ..scale(1 + k, 1 - k * 0.7);
    }
    JellyInk.disc(c, 0, 0, r, Colors.white);
    // White on a white jelly: a rim keeps the pressed ball readable.
    if (b.press) {
      c.drawCircle(
        Offset.zero,
        r - 1.2,
        JellyInk.line(stage.lift.withValues(alpha: 0.55), 2.4),
      );
    }
    c.restore();
    JellyInk.ballShine(c, r);
    c.restore();
  }

  @override
  bool shouldRepaint(_JellyPainter old) => true;
}
