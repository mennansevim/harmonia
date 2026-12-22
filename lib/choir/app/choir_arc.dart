import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../trainer/ui/kit.dart';
import '../domain/choir.dart';

/// How one place in the arc looks. The shape tells states apart, never the
/// colour alone.
enum SeatLook {
  /// Someone's place, nothing known (no answer): a pale disc.
  quiet,

  /// Coming: a full disc.
  full,

  /// Maybe: a half-filled ring.
  half,

  /// Not coming: a thin ring.
  out,

  /// My place, open: a thick ring.
  open,

  /// My place, asked for and waiting: a thick ring with a dot.
  asked,
}

/// Where [count] singers stand: rows of a half circle, read from the left.
/// Positions are in units of the outer radius, the origin at the
/// conductor's stand; the y axis points up.
List<Offset> arcSeats(int count) {
  if (count <= 0) return const [];
  final rows = arcRows(count);
  final radii = [
    for (var r = 0; r < rows; r++)
      rows == 1 ? 0.8 : 0.48 + 0.52 * r / (rows - 1),
  ];
  final total = radii.reduce((a, b) => a + b);
  // Seats per row follow the row's length; the outer row takes what is left.
  final perRow = [for (final r in radii) (count * r / total).round()];
  perRow[rows - 1] = 0;
  perRow[rows - 1] = count - perRow.reduce((a, b) => a + b);
  const edge = 0.16;
  final seats = <(double, double)>[
    for (var r = 0; r < rows; r++)
      for (var i = 0; i < perRow[r]; i++)
        (
          perRow[r] == 1
              ? math.pi / 2
              : math.pi - edge - i * (math.pi - 2 * edge) / (perRow[r] - 1),
          radii[r],
        ),
  ];
  // Left to right by angle, so a section is a wedge as on a real stage.
  seats.sort((a, b) {
    final byAngle = b.$1.compareTo(a.$1);
    return byAngle != 0 ? byAngle : a.$2.compareTo(b.$2);
  });
  return [
    for (final (angle, r) in seats)
      Offset(math.cos(angle) * r, math.sin(angle) * r),
  ];
}

int arcRows(int count) => count <= 5
    ? 1
    : count <= 12
    ? 2
    : count <= 28
    ? 3
    : count <= 55
    ? 4
    : 5;

/// The choir as it stands: one disc per singer around the conductor's stand,
/// sections side by side (S, A, T, B). It shows real people and their
/// answers; before a choir it is a drawing with one place open. A still
/// picture: a changed answer is redrawn, nothing moves on its own.
class ChoirArc extends StatelessWidget {
  const ChoirArc({
    super.key,
    required this.seats,
    this.height = 132,
    this.semanticLabel,
  }) : _tinted = false;

  const ChoirArc._drawing({
    super.key,
    required this.seats,
    required this.height,
  }) : semanticLabel = null,
       _tinted = true;

  /// A choir nobody has joined yet: every place is empty.
  factory ChoirArc.empty({Key? key, double height = 132}) => ChoirArc(
    key: key,
    height: height,
    seats: [
      for (var i = 0; i < 24; i++)
        (ChoirPart.values[i * 4 ~/ 24], SeatLook.out),
    ],
  );

  /// The front door's drawing: a choir with my place in the front row, open
  /// ([SeatLook.open]), asked for, or mine ([SeatLook.full]) in [part].
  factory ChoirArc.place({
    Key? key,
    SeatLook mine = SeatLook.open,
    ChoirPart? part,
    double height = 164,
  }) {
    const count = 24;
    ChoirPart partOf(int i) => ChoirPart.values[i * 4 ~/ count];
    final at = arcSeats(count);
    final own = [
      for (var i = 0; i < count; i++)
        if (part == null || partOf(i) == part) i,
    ];
    final middle = at[own[own.length ~/ 2]].direction;
    // The front row first, then the middle of the section.
    double cost(int i) =>
        at[i].distance * 4 +
        (at[i].direction - (part == null ? math.pi / 2 : middle)).abs();
    final seat = own.reduce((a, b) => cost(b) < cost(a) ? b : a);
    return ChoirArc._drawing(
      key: key,
      height: height,
      seats: [
        for (var i = 0; i < count; i++)
          (partOf(i), i == seat ? mine : SeatLook.quiet),
      ],
    );
  }

  /// In stage order; [arrange] sorts a roster.
  final List<(ChoirPart?, SeatLook)> seats;
  final double height;

  /// Sections alternate between two pale tones in a drawing only: where the
  /// discs are answers, every "no answer" looks the same.
  final bool _tinted;

  /// Null hides the drawing from a screen reader: the words beside it say
  /// the same.
  final String? semanticLabel;

  /// Section by section, those without a part last.
  static List<(ChoirPart?, SeatLook)> arrange(
    Iterable<(ChoirPart?, SeatLook)> seats,
  ) => [
    for (final p in [...ChoirPart.values, null])
      for (final s in seats)
        if (s.$1 == p) s,
  ];

  /// Clearly paler than a full disc; the dark palette's own line blue is
  /// too close to its accent.
  static Color get _quiet =>
      TC.isDark ? Color.lerp(TC.pillLine, TC.canvas, 0.55)! : TC.pillLine;

  @override
  Widget build(BuildContext context) {
    final picture = Center(
      child: SizedBox(
        height: height,
        width: height * 2.05,
        child: CustomPaint(
          painter: _ArcPainter(
            seats: seats,
            quiet: _quiet,
            quietAlt: _tinted ? Color.lerp(_quiet, TC.canvas, 0.42)! : _quiet,
            accent: TC.primary,
            label: DefaultTextStyle.of(context).style
                .merge(TT.small)
                .copyWith(color: TC.muted, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: picture)
        : Semantics(image: true, label: semanticLabel, child: picture);
  }
}

void _paintSeat(
  Canvas canvas,
  Offset c,
  double dot,
  SeatLook look, {
  required Color pale,
  required Color accent,
}) {
  final fill = Paint()..color = look == SeatLook.quiet ? pale : accent;
  Paint ring(double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = accent;
  switch (look) {
    case SeatLook.quiet || SeatLook.full:
      canvas.drawCircle(c, dot, fill);
    case SeatLook.half:
      canvas
        ..drawArc(
          Rect.fromCircle(center: c, radius: dot),
          math.pi / 2,
          math.pi,
          true,
          fill,
        )
        ..drawCircle(c, dot - 0.75, ring(1.5));
    case SeatLook.out:
      canvas.drawCircle(c, dot - 0.75, ring(1.5));
    case SeatLook.open:
      canvas.drawCircle(c, dot + 1, ring(3));
    case SeatLook.asked:
      canvas
        ..drawCircle(c, dot + 1, ring(3))
        ..drawCircle(c, dot * 0.38, fill);
  }
}

/// One seat beside its words: the arc's legend.
class SeatMark extends StatelessWidget {
  const SeatMark(this.look, {super.key});
  final SeatLook look;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size.square(12),
      painter: _MarkPainter(look, ChoirArc._quiet, TC.primary),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.look, this.pale, this.accent);
  final SeatLook look;
  final Color pale, accent;

  @override
  void paint(Canvas canvas, Size size) => _paintSeat(
    canvas,
    size.center(Offset.zero),
    size.width / 2,
    look,
    pale: pale,
    accent: accent,
  );

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.look != look || old.pale != pale || old.accent != accent;
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({
    required this.seats,
    required this.quiet,
    required this.quietAlt,
    required this.accent,
    required this.label,
  });
  final List<(ChoirPart?, SeatLook)> seats;

  /// The pale tones of neighbouring sections.
  final Color quiet, quietAlt;
  final Color accent;
  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    if (seats.isEmpty) return;
    const labels = 20.0;
    final radius = math.min(size.width / 2 - labels - 6, size.height - 38);
    final stand = Offset(size.width / 2, size.height - 8);
    final at = arcSeats(seats.length);
    var gap = double.infinity;
    for (var i = 0; i < at.length; i++) {
      for (var j = i + 1; j < at.length; j++) {
        gap = math.min(gap, (at[i] - at[j]).distance);
      }
    }
    final dot = math.min(8.5, gap * radius * 0.36);
    for (final (i, seat) in seats.indexed) {
      _paintSeat(
        canvas,
        stand + Offset(at[i].dx, -at[i].dy) * radius,
        dot,
        seat.$2,
        pale: (seat.$1?.index ?? 0).isEven ? quiet : quietAlt,
        accent: accent,
      );
    }
    // The conductor's stand.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: stand, width: 30, height: 7),
        const Radius.circular(4),
      ),
      Paint()..color = accent,
    );
    for (final part in ChoirPart.values) {
      final own = [
        for (final (i, s) in seats.indexed)
          if (s.$1 == part) at[i].direction,
      ];
      if (own.isEmpty) continue;
      final angle = (own.reduce(math.min) + own.reduce(math.max)) / 2;
      final words = TextPainter(
        text: TextSpan(text: 'SATB'[part.index], style: label),
        textDirection: TextDirection.ltr,
      )..layout();
      final c =
          stand +
          Offset(math.cos(angle), -math.sin(angle)) * (radius + dot + 13);
      words.paint(canvas, c - Offset(words.width / 2, words.height / 2));
      words.dispose();
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.seats != seats ||
      old.quiet != quiet ||
      old.quietAlt != quietAlt ||
      old.accent != accent;
}
