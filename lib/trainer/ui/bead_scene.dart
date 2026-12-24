import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../app/ui/jelly.dart';
import '../../app/ui/stage_tone.dart';
import 'kit.dart';
import 'note_motion.dart';

/// What a bead says: nothing yet, a note the learner wrote, then right,
/// something else was there, or left out.
enum BeadMood { calm, written, right, shifted, missed }

/// The sign on a bead once it is judged: colour never says it alone.
enum BeadMark { check, cross, none }

/// One note on the string.
@immutable
class Bead {
  const Bead({
    required this.spoken,
    this.text = '',
    this.mood = BeadMood.calm,
    this.height = 0,
    this.ghost,
    this.ring = false,
    this.next = false,
    this.live = true,
    this.mark = BeadMark.none,
    this.under = '',
  });

  /// What a screen reader says for it.
  final String spoken;

  /// On the bead; empty shows a face.
  final String text;
  final BeadMood mood;

  /// Its pitch once the string takes the tune's shape, -1 (low) to 1 (high).
  final double height;

  /// Where the other version of this note lies: an empty ring.
  final double? ghost;

  /// Picked by the learner, and the one to write next.
  final bool ring, next;

  /// False: tapping it does nothing, so it is not offered as a button.
  final bool live;

  final BeadMark mark;

  /// A word on the dark band below it, once the string has its shape. For a
  /// tune short enough to stand in one row.
  final String under;
}

/// A tune as beads on a string (TEMA-01).
///
/// Until [shaped] every bead has the same size and hangs level, so the
/// string shows how many notes there are and nothing about them. Then it
/// takes the shape of the tune. Each bead is its own button.
///
/// Display only; see [NoteMotion].
class BeadScene extends StatefulWidget {
  const BeadScene({
    super.key,
    required this.beads,
    this.shaped = false,
    this.onsets = const [],
    this.sound,
    this.onTap,
    this.keyOf,
    this.bandHeight = 24,
    this.cell = 46,
  });
  final List<Bead> beads;
  final bool shaped;
  final List<double?> onsets;

  /// Changes with every sound that starts; null while nothing plays.
  final int? sound;
  final ValueChanged<int>? onTap;
  final Key Function(int)? keyOf;
  final double bandHeight;

  /// The least width a bead gets while the string hangs level. Beads that
  /// are the answer need a finger's width.
  final double cell;

  static const _row = 54.0;

  /// The height [count] beads need on a stage [width] wide.
  static double heightFor(
    double width,
    int count, {
    double bandHeight = 24,
    double cell = 46,
  }) => _Grid(width, count, cell).rows * _row + bandHeight;

  @override
  State<BeadScene> createState() => BeadSceneState();
}

/// Beads in as few rows as [least] points a bead allow, evenly filled.
class _Grid {
  factory _Grid(double width, int count, double least) {
    final per = math.max(1, (width * 0.96 / least).floor());
    final rows = math.max(1, (count / per).ceil());
    return _Grid._(width, count, rows, math.max(1, (count / rows).ceil()));
  }
  const _Grid._(this.width, this.count, this.rows, this.columns);
  final double width;
  final int count, rows, columns;

  double get cell => width * 0.96 / columns;
  int row(int i) => i ~/ columns;

  /// The middle of bead [i]; a short last row stands in the middle.
  double x(int i) {
    final inRow = math.min(columns, count - row(i) * columns);
    return width / 2 + (i % columns - (inRow - 1) / 2) * cell;
  }
}

class BeadSceneState extends State<BeadScene>
    with SingleTickerProviderStateMixin, NoteMotion {
  final _labels = <String, TextPainter>{};
  double _scale = 1;

  @override
  int get objects => widget.beads.length;

  /// Two springs a bead: from level to shaped, and its height.
  @override
  List<double> get goals => [
    for (final b in widget.beads) ...[
      widget.shaped ? 1 : 0,
      widget.shaped ? b.height : 0,
    ],
  ];
  @override
  List<double?> get onsets => widget.onsets;
  @override
  int? get sound => widget.sound;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scale = math.min(1.3, MediaQuery.textScalerOf(context).scale(10) / 10);
  }

  @override
  void didUpdateWidget(BeadScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget;
    List<Object> look(BeadScene w) => [
      w.shaped,
      for (final b in w.beads) ...[b.height, b.mood, b.text, b.ring],
    ];
    follow(
      newSound: widget.sound != old.sound,
      changed: !listEquals(look(widget), look(old)),
    );
  }

  /// Set large and drawn to size, so one layout serves every radius.
  TextPainter _label(String text, Color color) =>
      _labels['$text/${color.toARGB32()}'] ??= TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'Inter',
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  void dispose() {
    for (final p in _labels.values) {
      p.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _BeadPainter(this, StageTheme.of(context), frame),
      child: CustomMultiChildLayout(
        delegate: _Cells(widget),
        children: [
          for (final (i, b) in widget.beads.indexed)
            LayoutId(id: i, child: _cell(i, b, widget.onTap != null && b.live)),
        ],
      ),
    ),
  );

  Widget _cell(int i, Bead b, bool open) => Semantics(
    container: true,
    button: true,
    enabled: open,
    selected: b.ring,
    label: b.spoken,
    onTap: open ? () => _tap(i) : null,
    child: GestureDetector(
      key: widget.keyOf?.call(i),
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: open ? () => _tap(i) : null,
    ),
  );

  void _tap(int i) {
    tapHaptic(context);
    widget.onTap?.call(i);
  }
}

/// Where the beads stand in [size]: level cells, and the tune's own line.
class _Places {
  _Places(BeadScene w, this.size)
    : floor = size.height - w.bandHeight,
      level = _Grid(size.width, w.beads.length, w.cell),
      line = _Grid(size.width, w.beads.length, 30);
  final Size size;
  final double floor;
  final _Grid level, line;

  // On a tall stage the rows stay together and a tune is not drawn steeper
  // than it is easy to follow.
  double get _levelRow => math.min(floor / level.rows, 124);
  double get _lineRow => math.min(floor / line.rows, 236);
  double get _levelTop => (floor - _levelRow * level.rows) / 2;
  double get _lineTop => (floor - _lineRow * line.rows) / 2;

  double get levelRadius =>
      math.min(level.cell * 0.41, _levelRow * 0.37).clamp(9.0, 34.0);
  double get lineRadius =>
      math.min(line.cell * 0.43, _lineRow * 0.24).clamp(9.0, 27.0);

  double levelY(int row) => _levelTop + _levelRow * (row + 0.5);
  double lineY(int row, double height) =>
      _lineTop +
      _lineRow * (row + 0.5) -
      height * math.max(0.0, _lineRow / 2 - lineRadius - 7);

  /// The part of the stage that answers for bead [i].
  Rect cell(int i, bool shaped) {
    final g = shaped ? line : level;
    final row = shaped ? _lineRow : _levelRow;
    return Rect.fromCenter(
      center: Offset(
        g.x(i),
        (shaped ? _lineTop : _levelTop) + row * (g.row(i) + 0.5),
      ),
      width: g.cell,
      height: row,
    );
  }
}

class _Cells extends MultiChildLayoutDelegate {
  _Cells(this.w);
  final BeadScene w;

  @override
  void performLayout(Size size) {
    final places = _Places(w, size);
    for (var i = 0; i < w.beads.length; i++) {
      final cell = places.cell(i, w.shaped);
      layoutChild(i, BoxConstraints.tight(cell.size));
      positionChild(i, cell.topLeft);
    }
  }

  @override
  bool shouldRelayout(_Cells old) =>
      old.w.beads.length != w.beads.length ||
      old.w.shaped != w.shaped ||
      old.w.cell != w.cell ||
      old.w.bandHeight != w.bandHeight;
}

class _BeadPainter extends CustomPainter {
  _BeadPainter(this.s, this.stage, Listenable frame) : super(repaint: frame);
  final BeadSceneState s;
  final StageColors stage;

  @override
  void paint(Canvas canvas, Size size) {
    final w = s.widget, n = w.beads.length;
    final at = _Places(w, size);
    if (size.isEmpty || at.floor < 30) return;
    JellyInk.ground(canvas, size, at.floor, stage);
    if (n == 0) return;
    final (lit, since) = s.lit;
    final sway = s.reduced || s.atRest
        ? 0.0
        : math.exp(-math.max(0.0, s.sinceChange) / 0.9);

    double mix(double a, double b, double u) => a + (b - a) * u;
    final r = [
      for (var i = 0; i < n; i++)
        mix(at.levelRadius, at.lineRadius, s.lift(2 * i).clamp(0.0, 1.0)),
    ];
    final middle = <Offset>[
      for (var i = 0; i < n; i++)
        () {
          final u = s.lift(2 * i);
          final hop = lit.contains(i) && !s.reduced
              ? math.sin(math.min(1, since / 0.3) * math.pi) * 9
              : 0.0;
          // A string hangs a little between its two ends.
          final g = at.level;
          final sag = g.columns < 2
              ? 0.0
              : 4 * math.sin((i % g.columns) / (g.columns - 1) * math.pi);
          return Offset(
            mix(g.x(i), at.line.x(i), u),
            mix(
                  at.levelY(g.row(i)) + sag,
                  at.lineY(at.line.row(i), s.lift(2 * i + 1)),
                  u,
                ) -
                hop +
                math.sin(s.now * 2.4 + i * 0.8) * 2.5 * sway,
          );
        }(),
    ];

    // The string, one for each row, from edge to edge.
    final rows = w.shaped ? at.line : at.level;
    final string = JellyInk.line(Colors.white.withValues(alpha: 0.5), 3);
    for (var row = 0; row < rows.rows; row++) {
      final first = row * rows.columns;
      final last = math.min(n, first + rows.columns) - 1;
      if (last < first) continue;
      final path = Path()..moveTo(0, middle[first].dy);
      for (var i = first; i <= last; i++) {
        path.lineTo(middle[i].dx, middle[i].dy);
      }
      path.lineTo(size.width, middle[last].dy);
      canvas.drawPath(path, string);
    }

    for (final (i, b) in w.beads.indexed) {
      final p = middle[i];
      final sounding = lit.contains(i);
      final shown = s.lift(2 * i).clamp(0.0, 1.0);
      if (b.ghost case final ghost? when shown > 0.02) {
        final y = at.lineY(at.line.row(i), ghost);
        final pen = JellyInk.line(
          Colors.white.withValues(alpha: 0.9 * shown),
          2.5,
        );
        final gap = y - p.dy;
        if (gap.abs() > 2 * r[i] + 2) {
          final way = gap.sign;
          canvas.drawLine(
            p + Offset(0, way * r[i]),
            Offset(p.dx, y - way * r[i]),
            JellyInk.line(Colors.white.withValues(alpha: 0.6 * shown), 2),
          );
        }
        canvas.drawCircle(Offset(p.dx, y), r[i], pen);
      }
      if (sounding && !s.reduced) NoteInk.waves(canvas, p, r[i], since);
      if (b.ring) {
        canvas.drawCircle(p, r[i] + 5, JellyInk.line(Colors.white, 3));
      } else if (b.next) {
        canvas.drawCircle(
          p,
          r[i] + 4,
          JellyInk.line(Colors.white.withValues(alpha: 0.75), 2),
        );
      }
      final body = r[i] * (sounding ? 1.07 : 1);
      // The string never shows through a pale bead.
      if (b.mood == BeadMood.missed) {
        JellyInk.disc(canvas, p.dx, p.dy, body, stage.field);
      }
      JellyInk.disc(canvas, p.dx, p.dy, body, switch (b.mood) {
        BeadMood.right => JellyColors.caught,
        BeadMood.shifted => JellyColors.shifted,
        BeadMood.missed => JellyColors.ice.withValues(alpha: 0.5),
        BeadMood.written => Colors.white,
        BeadMood.calm => sounding ? Colors.white : JellyColors.ice,
      });
      if (b.text.isEmpty) {
        // Beside a word the light strip would read as a letter.
        if (r[i] > 13) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                p.dx - r[i] * 0.74,
                p.dy - r[i] * 0.4,
                4,
                r[i] * 0.5,
              ),
              const Radius.circular(3),
            ),
            JellyInk.fill(Colors.white.withValues(alpha: 0.6)),
          );
        }
        NoteInk.face(canvas, p, r[i] / 31, sings: sounding, shut: s.blinks(i));
      } else {
        _words(
          canvas,
          b.text,
          JellyColors.face,
          p,
          room: r[i] * 1.56,
          height: r[i] * 0.98 * s._scale,
        );
      }
      if (shown > 0.5) {
        if (b.mark != BeadMark.none) {
          _sign(canvas, b.mark, p + Offset(r[i] * 0.78, -r[i] * 0.78), shown);
        }
        if (b.under.isNotEmpty) {
          _words(
            canvas,
            b.under,
            Colors.white,
            Offset(p.dx, at.floor + w.bandHeight / 2),
            room: at.line.cell - 6,
            height: 18 * s._scale,
          );
        }
      }
    }
  }

  /// [text] centred on [at], as tall as [height] but never wider than [room].
  void _words(
    Canvas canvas,
    String text,
    Color color,
    Offset at, {
    required double room,
    required double height,
  }) {
    final label = s._label(text, color);
    final k = math.min(height / label.height, room / label.width);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(k);
    label.paint(canvas, Offset(-label.width / 2, -label.height / 2));
    canvas.restore();
  }

  /// The sign on the corner of a judged bead.
  void _sign(Canvas canvas, BeadMark mark, Offset at, double shown) {
    final r = 8.5 * shown;
    JellyInk.disc(canvas, at.dx, at.dy, r + 1.5, Colors.white);
    JellyInk.disc(canvas, at.dx, at.dy, r, stage.deep);
    final pen = JellyInk.line(Colors.white, 2.2);
    if (mark == BeadMark.check) {
      canvas.drawPath(
        Path()
          ..moveTo(at.dx - 3.6, at.dy + 0.2)
          ..lineTo(at.dx - 1, at.dy + 2.8)
          ..lineTo(at.dx + 3.8, at.dy - 2.8),
        pen,
      );
    } else {
      canvas
        ..drawLine(at - const Offset(3, 3), at + const Offset(3, 3), pen)
        ..drawLine(at - const Offset(3, -3), at + const Offset(3, -3), pen);
    }
  }

  @override
  bool shouldRepaint(_BeadPainter old) => true;
}
