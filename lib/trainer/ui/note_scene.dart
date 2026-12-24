import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../app/theme/resonia_theme.dart';
import '../../app/ui/jelly.dart';
import '../../app/ui/stage_tone.dart';

/// What a note is on the stage: a balloon asks which way, a lantern asks
/// how far.
enum NoteObject { balloon, lantern }

/// What the objects say about the answer: nothing yet, right, what was
/// played, or what the learner picked instead.
enum NoteMood { waiting, right, played, chosen }

/// Notes as balloons on strings or hanging lanterns (TEMA-01).
///
/// One rule keeps the answer in the sound: until [heights] is given every
/// object has the same size and height, and the caller passes a [count] that
/// does not depend on the item. After the answer they rise to their pitch.
///
/// Display only: it follows a sound that has already started and never
/// times or judges anything. The ticker stops once all has come to rest.
class NoteScene extends StatefulWidget {
  const NoteScene({
    super.key,
    required this.object,
    required this.count,
    this.heights,
    this.onsets = const [],
    this.together,
    this.sound,
    this.mood = NoteMood.waiting,
    this.names = const [],
    this.focus,
    this.dots = 0,
    this.bandHeight = 12,
  });
  final NoteObject object;

  /// How many objects wait before the answer.
  final int count;

  /// After the answer: one height per object, -1 (low) to 1 (high).
  final List<double>? heights;

  /// Seconds into the sound at which each object sounds; null = never.
  /// Objects with the same moment sound as one chord.
  final List<double?> onsets;

  /// Seconds at which all of them sound once more, after their own turns.
  final double? together;

  /// Changes with every sound that starts; null while nothing plays.
  final int? sound;
  final NoteMood mood;

  /// Words on the band under the objects.
  final List<String> names;

  /// The only object the answer is about: the others stay pale.
  final int? focus;

  /// Marks between the first two objects (the half steps they skip).
  final int dots;
  final double bandHeight;

  @override
  State<NoteScene> createState() => NoteSceneState();
}

class _Lift {
  double at = 0, speed = 0;
}

class NoteSceneState extends State<NoteScene>
    with SingleTickerProviderStateMixin {
  /// An object answers a moment after its note is asked for, close to the
  /// output latency.
  static const _lead = 0.06, _calm = 3.0;

  late final Ticker _ticker = createTicker(_tick);
  final _frame = ValueNotifier<int>(0);
  double _base = 0, _now = 0, _changedAt = 0;
  double? _soundAt;
  bool _reduced = false;
  late List<_Lift> _lifts = _fresh();
  final _labels = <String, TextPainter>{};
  TextScaler _scaler = TextScaler.noScaling;

  List<_Lift> _fresh() => [
    for (var i = 0; i < (widget.heights?.length ?? widget.count); i++) _Lift(),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.sound != null) _soundAt = 0;
    _ticker.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = ResoniaMotion.reduced(context);
    // A long row has no room for the learner's largest text here; the same
    // words stand full size on the answers.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    if (scaler != _scaler) _clearLabels();
    _scaler = scaler;
  }

  @override
  void didUpdateWidget(NoteScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget;
    final n = widget.heights?.length ?? widget.count;
    if (n != _lifts.length) _lifts = _fresh();
    if (widget.sound != old.sound) {
      _soundAt = widget.sound == null ? null : _now;
    }
    if (widget.sound != old.sound ||
        widget.mood != old.mood ||
        widget.count != old.count ||
        !_same(widget.heights, old.heights)) {
      _changedAt = _now;
      if (!_ticker.isActive) {
        _base = _now;
        _ticker.start();
      }
    }
  }

  static bool _same(List<double>? a, List<double>? b) {
    if (a == null || b == null) return a == b;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  double _goal(int i) => widget.heights?[i] ?? 0;

  void _tick(Duration elapsed) {
    final before = _now;
    _now = _base + elapsed.inMicroseconds / 1e6;
    final dt = math.min(0.5, _now - before);
    final steps = math.max(1, (dt / 0.008).ceil()), h = dt / steps;
    for (final (i, l) in _lifts.indexed) {
      final goal = _goal(i);
      if (_reduced) {
        l
          ..at = goal
          ..speed = 0;
        continue;
      }
      for (var q = 0; q < steps; q++) {
        l.speed += ((goal - l.at) * 130 - l.speed * 15) * h;
        l.at += l.speed * h;
      }
    }
    _frame.value++;
    if (atRest) _ticker.stop();
  }

  /// Nothing moves any more; a sound still playing has lit its last object.
  bool get atRest {
    final last = widget.onsets.fold(
      widget.together ?? 0.0,
      (m, o) => math.max(m, o ?? 0),
    );
    final sound = _soundAt;
    return _now > _changedAt + _calm &&
        (sound == null || _now > sound + last + 1.5) &&
        [
          for (final (i, l) in _lifts.indexed)
            (l.at - _goal(i)).abs() < 0.004 && l.speed.abs() < 0.02,
        ].every((still) => still);
  }

  /// The objects sounding now and for how long; the last ones stay lit
  /// until the sound ends.
  (Set<int>, double) get lit {
    final sound = _soundAt;
    if (sound == null) return (const {}, 0);
    double since(double onset) => _now - sound - onset - _lead;
    if (widget.together case final all? when since(all) >= 0) {
      return ({for (var i = 0; i < _lifts.length; i++) i}, since(all));
    }
    double? latest;
    for (final o in widget.onsets) {
      if (o != null && since(o) >= 0 && o >= (latest ?? o)) latest = o;
    }
    if (latest == null) return (const {}, 0);
    return (
      {
        for (final (i, o) in widget.onsets.indexed)
          if (o == latest) i,
      },
      since(latest),
    );
  }

  /// How high each object is now, in the units of [NoteScene.heights].
  @visibleForTesting
  List<double> get lifts => [for (final l in _lifts) l.at];

  TextPainter _label(String text) => _labels[text] ??= TextPainter(
    text: TextSpan(
      text: text,
      style: const TextStyle(
        fontFamily: 'Inter',
        color: Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    ),
    textScaler: _scaler,
    textDirection: TextDirection.ltr,
  )..layout();

  void _clearLabels() {
    for (final p in _labels.values) {
      p.dispose();
    }
    _labels.clear();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    _clearLabels();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _NotePainter(this, StageTheme.of(context), _frame),
      ),
    ),
  );
}

class _NotePainter extends CustomPainter {
  _NotePainter(this.s, this.stage, Listenable frame) : super(repaint: frame);
  final NoteSceneState s;
  final StageColors stage;

  static final _string = Colors.white.withValues(alpha: 0.55);

  @override
  void paint(Canvas canvas, Size size) {
    final w = s.widget;
    final floor = size.height - w.bandHeight;
    if (size.isEmpty || floor < 30) return;
    JellyInk.ground(canvas, size, floor, stage);
    final n = s._lifts.length;
    if (n == 0) return;
    final (lit, since) = s.lit;
    final balloon = w.object == NoteObject.balloon;
    final r = balloon
        ? math.min(size.width / n * 0.32, floor * 0.19).clamp(9.0, 46.0)
        : math.min(size.width / n * 0.33, floor * 0.17).clamp(9.0, 42.0);
    final middle = floor * (balloon ? 0.5 : 0.54);
    // The room above and below the middle; the lantern also hangs from a
    // line at the top.
    final reach = math.max(
      0.0,
      math.min(floor * 0.3, floor * 0.46 - r - (balloon ? 8 : 10)),
    );
    // The sway dies away, so a quiet stage comes to rest.
    final sway = s._reduced || s.atRest
        ? 0.0
        : math.exp(-math.max(0.0, s._now - s._changedAt) / 0.9);
    double x(int i) =>
        size.width * 0.06 + size.width * 0.88 * (i + 0.5) / math.max(1, n);

    if (!balloon) {
      canvas.drawLine(
        const Offset(18, 10),
        Offset(size.width - 18, 10),
        JellyInk.line(Colors.white.withValues(alpha: 0.35), 3),
      );
    }
    final centres = <Offset>[];
    for (var i = 0; i < n; i++) {
      final sounding = lit.contains(i);
      final up = (1 - 2 * ((s._lifts[i].at + 1) / 2)) * reach;
      final pale = w.focus != null && i != w.focus && !sounding;
      final color = pale
          ? JellyColors.ice.withValues(alpha: 0.38)
          : switch (w.mood) {
              NoteMood.right => JellyColors.caught,
              NoteMood.chosen => JellyColors.shifted,
              NoteMood.played => Colors.white,
              NoteMood.waiting =>
                sounding
                    ? Colors.white
                    : JellyColors.ice.withValues(alpha: 0.86),
            };
      final at = balloon
          ? _balloon(
              canvas,
              Offset(
                x(i) + math.sin(s._now * 1.6 + i) * 3 * sway,
                middle + up + math.sin(s._now * 2.4 + i * 2) * 4 * sway,
              ),
              Offset(x(i), floor),
              r,
              color,
              sounding ? since : null,
            )
          : _lantern(
              canvas,
              x(i),
              middle + up,
              r,
              color,
              sounding ? since : null,
              math.sin(s._now * 2.2 + i) * 0.03 * sway,
            );
      centres.add(at);
      if (!pale) {
        if (r > 13) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(at.dx - r * 0.68, at.dy - r * 0.45, 5, r * 0.48),
              const Radius.circular(3),
            ),
            JellyInk.fill(Colors.white.withValues(alpha: 0.6)),
          );
        }
        _face(
          canvas,
          at,
          r / 31,
          sings: sounding,
          happy: w.mood == NoteMood.right,
          shut: !s._reduced && !s.atRest && (s._now * 0.7 + i * 1.7) % 4 < 0.09,
        );
      }
      if (i < w.names.length) {
        final label = s._label(w.names[i]);
        label.paint(
          canvas,
          Offset(
            (x(i) - label.width / 2).clamp(
              2.0,
              math.max(2.0, size.width - label.width - 2),
            ),
            floor + (w.bandHeight - label.height) / 2,
          ),
        );
      }
    }
    if (w.dots > 0 && centres.length == 2) {
      final [a, b] = centres;
      final gap = b - a;
      // From edge to edge, so the marks never touch a face.
      final edge = math.min(0.42, (r * 1.45) / gap.distance);
      final dot = math.min(3.6, gap.distance * (1 - 2 * edge) / w.dots / 2.6);
      for (var q = 1; q <= w.dots; q++) {
        final u = edge + (1 - 2 * edge) * q / (w.dots + 1);
        final p = a + gap * u;
        JellyInk.disc(canvas, p.dx, p.dy, dot, Colors.white);
      }
    }
  }

  Offset _balloon(
    Canvas c,
    Offset at,
    Offset foot,
    double r,
    Color color,
    double? since,
  ) {
    final moving = since != null && !s._reduced;
    final shake = moving ? math.sin(since * 18) * 4 * math.exp(-since * 3) : 0;
    c.drawPath(
      Path()
        ..moveTo(at.dx, at.dy + r * 1.15)
        ..quadraticBezierTo(
          foot.dx + 7 + shake,
          (at.dy + foot.dy) / 2,
          foot.dx,
          foot.dy,
        ),
      JellyInk.line(_string, 2),
    );
    if (moving) _waves(c, at, r, since);
    final k = moving ? 1 + 0.1 * math.exp(-since * 4) : 1.0;
    c
      ..drawOval(
        Rect.fromCenter(center: at, width: r * 1.9 * k, height: r * 2.2 * k),
        JellyInk.fill(color),
      )
      ..drawPath(
        Path()..addPolygon([
          Offset(at.dx - r * 0.18, at.dy + r * 1.28 * k),
          Offset(at.dx + r * 0.18, at.dy + r * 1.28 * k),
          Offset(at.dx, at.dy + r * 1.02 * k),
        ], true),
        JellyInk.fill(color),
      );
    return at;
  }

  Offset _lantern(
    Canvas c,
    double x,
    double y,
    double r,
    Color color,
    double? since,
    double sway,
  ) {
    final swing =
        sway +
        (since != null && !s._reduced
            ? math.sin(since * 11) * 0.07 * math.exp(-since * 2)
            : 0);
    final at = Offset(x + math.sin(swing) * (y - 10), y);
    c.drawLine(
      Offset(x, 10),
      Offset(at.dx, at.dy - r),
      JellyInk.line(_string, 2),
    );
    if (since != null) {
      JellyInk.disc(
        c,
        at.dx,
        at.dy,
        r * 1.55,
        Colors.white.withValues(alpha: 0.22),
      );
    }
    c
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(at.dx - r, at.dy - r * 0.95, r * 2, r * 2.05),
          Radius.circular(r * 0.72),
        ),
        JellyInk.fill(color),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(at.dx - r * 0.5, at.dy - r * 1.08, r, r * 0.26),
          const Radius.circular(4),
        ),
        JellyInk.fill(stage.deep),
      );
    return at;
  }

  void _waves(Canvas c, Offset at, double r, double since) {
    // Three waves a note, then only the open mouth says it still sounds.
    for (var q = 0; q < 3; q++) {
      final u = (since - q * 0.22) / 0.6;
      if (u <= 0 || u >= 1) continue;
      c.drawCircle(
        at,
        r + 4 + u * 20,
        JellyInk.line(Colors.white.withValues(alpha: (1 - u) * 0.55), 2.5),
      );
    }
  }

  void _face(
    Canvas c,
    Offset at,
    double k, {
    required bool sings,
    required bool happy,
    required bool shut,
  }) {
    final pen = JellyInk.line(JellyColors.face, 2.6 * k);
    for (final q in const [-1, 1]) {
      final eye = at + Offset(q * 10 * k, -1);
      if (happy || shut) {
        c.drawArc(
          Rect.fromCircle(center: eye + Offset(0, 2 * k), radius: 3.6 * k),
          math.pi,
          math.pi,
          false,
          pen,
        );
      } else {
        JellyInk.disc(c, eye.dx, eye.dy, 3.2 * k, JellyColors.face);
      }
    }
    if (sings) {
      c.drawOval(
        Rect.fromCenter(
          center: at + Offset(0, 10 * k),
          width: 8 * k,
          height: 10 * k,
        ),
        JellyInk.fill(JellyColors.face),
      );
    } else {
      c.drawArc(
        Rect.fromCircle(center: at + Offset(0, 6 * k), radius: 5 * k),
        0.2,
        math.pi - 0.4,
        false,
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(_NotePainter old) => true;
}
