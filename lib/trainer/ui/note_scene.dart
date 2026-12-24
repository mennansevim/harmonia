import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../app/ui/jelly.dart';
import '../../app/ui/stage_tone.dart';
import 'note_motion.dart';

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

class NoteSceneState extends State<NoteScene>
    with SingleTickerProviderStateMixin, NoteMotion {
  final _labels = <String, TextPainter>{};
  TextScaler _scaler = TextScaler.noScaling;

  @override
  int get objects => widget.heights?.length ?? widget.count;
  @override
  List<double> get goals =>
      widget.heights ?? List.filled(math.max(0, widget.count), 0);
  @override
  List<double?> get onsets => widget.onsets;
  @override
  double? get together => widget.together;
  @override
  int? get sound => widget.sound;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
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
    follow(
      newSound: widget.sound != old.sound,
      changed:
          widget.mood != old.mood ||
          widget.count != old.count ||
          !listEquals(widget.heights, old.heights),
    );
  }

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
    _clearLabels();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _NotePainter(this, StageTheme.of(context), frame),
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
    final n = s.objects;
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
    final sway = s.reduced || s.atRest
        ? 0.0
        : math.exp(-math.max(0.0, s.sinceChange) / 0.9);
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
      final up = (1 - 2 * ((s.lift(i) + 1) / 2)) * reach;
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
                x(i) + math.sin(s.now * 1.6 + i) * 3 * sway,
                middle + up + math.sin(s.now * 2.4 + i * 2) * 4 * sway,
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
              math.sin(s.now * 2.2 + i) * 0.03 * sway,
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
        NoteInk.face(
          canvas,
          at,
          r / 31,
          sings: sounding,
          happy: w.mood == NoteMood.right,
          shut: s.blinks(i),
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
    final moving = since != null && !s.reduced;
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
    if (moving) NoteInk.waves(c, at, r, since);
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
        (since != null && !s.reduced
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

  @override
  bool shouldRepaint(_NotePainter old) => true;
}
