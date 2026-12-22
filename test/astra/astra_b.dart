// ASTRA-01 direction B, "Şerit": every screen is a time lane. The one
// drawn object is a lane (a rounded track with beat ticks, sound dots and
// an amber playhead): it draws while a sound plays, holds the right answer
// and the learner's answer on the same track, lines the claps up under the
// reference, stacks a round's items as small lanes and shows each skill
// axis as a lane. New "studio paper" theme: paper ground, ink actions,
// amber only for position. Prototype: static screens, sample numbers.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:resonia/trainer/ui/app_icons.dart';

import 'astra_scene.dart';

final astraB = AstraDirection(
  id: 'B',
  name: 'Şerit',
  idea:
      'Her ekran bir zaman şeridi: ses çalarken çizilir, cevap ve alkış '
      'aynı şeritte karşılaştırılır.',
  screens: [
    (slug: 'bugun', label: 'Bugün', build: (b) => _Today(_P.of(b))),
    (
      slug: 'egzersizler',
      label: 'Egzersizler',
      build: (b) => _Exercises(_P.of(b)),
    ),
    (slug: 'dinle', label: 'Dinleme turu', build: (b) => _Listen(_P.of(b))),
    (slug: 'alkis', label: 'Alkış turu', build: (b) => _Clap(_P.of(b))),
    (slug: 'sonuc', label: 'Sonuç', build: (b) => _Result(_P.of(b))),
    (slug: 'gelisim', label: 'Gelişim', build: (b) => _Progress(_P.of(b))),
  ],
);

// ---------------------------------------------------------------- theme

/// "Studio paper": every colour has one job. Ink is the action, amber is
/// position in time (playhead, the current item), green is right or done,
/// coral is wrong or the microphone.
class _P {
  const _P({
    required this.bg,
    required this.card,
    required this.ink,
    required this.body,
    required this.muted,
    required this.line,
    required this.track,
    required this.amber,
    required this.amberInk,
    required this.green,
    required this.greenSoft,
    required this.coral,
    required this.coralSoft,
    required this.action,
    required this.onAction,
  });

  final Color bg;
  final Color card;
  final Color ink;
  final Color body;
  final Color muted;
  final Color line;
  final Color track;
  final Color amber;

  /// Amber as text: deep enough for 4.5:1 on paper.
  final Color amberInk;
  final Color green;
  final Color greenSoft;
  final Color coral;
  final Color coralSoft;
  final Color action;
  final Color onAction;

  static _P of(Brightness b) => b == Brightness.dark ? dark : light;

  static const light = _P(
    bg: Color(0xFFF5F2EA),
    card: Color(0xFFFFFDF8),
    ink: Color(0xFF16171B),
    body: Color(0xFF3A3830),
    muted: Color(0xFF66614F),
    line: Color(0xFFDDD6C8),
    track: Color(0xFFECE7DB),
    amber: Color(0xFFE39A2D),
    amberInk: Color(0xFF8F530A),
    green: Color(0xFF1D7348),
    greenSoft: Color(0xFFDDEEE2),
    coral: Color(0xFFC2333D),
    coralSoft: Color(0xFFF8E1DF),
    action: Color(0xFF16171B),
    onAction: Color(0xFFF5F2EA),
  );

  static const dark = _P(
    bg: Color(0xFF121316),
    card: Color(0xFF1C1D22),
    ink: Color(0xFFEDEAE2),
    body: Color(0xFFCFCABF),
    muted: Color(0xFFA29D91),
    line: Color(0xFF34353C),
    track: Color(0xFF26272D),
    amber: Color(0xFFF2B451),
    amberInk: Color(0xFFF2B451),
    green: Color(0xFF63C893),
    greenSoft: Color(0xFF1D3328),
    coral: Color(0xFFFF7D75),
    coralSoft: Color(0xFF3B2326),
    action: Color(0xFFEDEAE2),
    onAction: Color(0xFF121316),
  );
}

TextStyle _inter(
  double size,
  Color color, {
  FontWeight weight = FontWeight.w400,
  double? height,
  double spacing = 0,
}) => TextStyle(
  fontFamily: 'Inter',
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
  letterSpacing: spacing,
  fontFeatures: const [FontFeature.tabularFigures()],
);

TextStyle _display(double size, Color color, {double? height}) => TextStyle(
  fontFamily: 'Manrope',
  fontSize: size,
  fontWeight: FontWeight.w800,
  color: color,
  height: height ?? 1.12,
  letterSpacing: -0.4,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// Turkish capitals: i → İ, ı → I.
String _caps2(String s) =>
    s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

/// Small capitals over a section: the studio's channel label.
Widget _caps(_P p, String text, {Color? color}) => Text(
  _caps2(text),
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  style: _inter(11, color ?? p.muted, weight: FontWeight.w700, spacing: 1.4),
);

// ---------------------------------------------------------------- shared

/// A tab page: paper ground, a scrolling body and the transport bar.
class _TabPage extends StatelessWidget {
  const _TabPage(this.p, {required this.active, required this.children});
  final _P p;
  final int active;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: p.bg,
    body: SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: children,
      ),
    ),
    bottomNavigationBar: _NavBar(p, active: active),
  );
}

/// An exercise page: one header, the round's own strip, the stage and at
/// most one primary action fixed at the bottom.
class _RoundPage extends StatelessWidget {
  const _RoundPage(
    this.p, {
    required this.title,
    required this.trailing,
    required this.strip,
    required this.children,
    required this.bottom,
    this.close = false,
  });
  final _P p;
  final String title;
  final String trailing;
  final Widget strip;
  final List<Widget> children;
  final Widget bottom;
  final bool close;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: p.bg,
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 20, 0),
            child: Row(
              children: [
                _RoundButton(p, close ? Ic.x : Ic.arrowLeft),
                const SizedBox(width: 12),
                Expanded(child: _caps(p, title, color: p.body)),
                const SizedBox(width: 8),
                Text(
                  trailing,
                  style: _inter(15, p.ink, weight: FontWeight.w700),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: strip,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              children: children,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: bottom,
          ),
        ],
      ),
    ),
  );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton(this.p, this.icon);
  final _P p;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: icon == Ic.x ? 'Kapat' : 'Geri',
    child: Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: p.card,
        border: Border.all(color: p.line),
      ),
      child: Icon(icon, size: 20, color: p.ink),
    ),
  );
}

/// The one primary action: an ink slab, like a lacquered key.
class _Primary extends StatelessWidget {
  const _Primary(this.p, this.label, {this.icon});
  final _P p;
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: p.action,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: p.onAction),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: _inter(17, p.onAction, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A secondary action: an outline, never a second slab.
class _Secondary extends StatelessWidget {
  const _Secondary(this.p, this.label, {this.icon, this.dot});
  final _P p;
  final String label;
  final IconData? icon;
  final Color? dot;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.ink.withValues(alpha: 0.55), width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: p.ink),
            const SizedBox(width: 8),
          ],
          if (dot != null) ...[
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              style: _inter(15, p.ink, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A flat card on a hairline: status, never pressable by shadow.
Widget _card(_P p, Widget child, {EdgeInsets? padding, Color? color}) =>
    Container(
      padding: padding ?? const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color ?? p.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.line),
      ),
      child: child,
    );

/// Two day cells: a step is done when it is clean on two separate days.
class _DayCells extends StatelessWidget {
  const _DayCells(this.p, {required this.done, this.today = -1});
  final _P p;
  final int done;

  /// The cell that today's round fills, outlined in amber.
  final int today;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < Scene.cleanDaysNeeded; i++)
        Container(
          width: 12,
          height: 20,
          margin: const EdgeInsets.only(left: 4),
          decoration: BoxDecoration(
            color: i < done ? p.green : p.track,
            borderRadius: BorderRadius.circular(4),
            border: i == today
                ? Border.all(color: p.amber, width: 2)
                : Border.all(color: i < done ? p.green : p.line),
          ),
        ),
    ],
  );
}

/// The bottom bar: four tabs and the transport in the middle, its ring
/// the day's session (0 of 3 steps).
class _NavBar extends StatelessWidget {
  const _NavBar(this.p, {required this.active});
  final _P p;
  final int active;

  @override
  Widget build(BuildContext context) {
    Widget item(int i, IconData icon, String label) {
      final on = i == active;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          label: label,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: on ? p.ink : p.muted),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: _inter(
                    11,
                    on ? p.ink : p.muted,
                    weight: on ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 18,
                height: 2,
                color: on ? p.ink : Colors.transparent,
              ),
            ],
          ),
        ),
      );
    }

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Container(
        decoration: BoxDecoration(
          color: p.card,
          border: Border(top: BorderSide(color: p.line)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                item(0, Ic.house, 'Bugün'),
                item(1, Ic.layoutGrid, 'Egzersizler'),
                Expanded(child: Center(child: _Transport(p))),
                item(2, Ic.chartNoAxesColumn, 'Gelişim'),
                item(3, Ic.user, 'Profil'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Transport extends StatelessWidget {
  const _Transport(this.p);
  final _P p;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Oturumu başlat, ${Scene.todaySteps.length} adımın hiçbiri bitmedi',
    child: SizedBox.square(
      dimension: 60,
      child: CustomPaint(
        painter: _RingPainter(p, steps: Scene.todaySteps.length, done: 0),
        child: Center(
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: p.action, shape: BoxShape.circle),
            child: Icon(Ic.play, size: 22, color: p.onAction),
          ),
        ),
      ),
    ),
  );
}

/// The session ring: one arc per step, done arcs in ink, the next one's
/// start marked by an amber tick.
class _RingPainter extends CustomPainter {
  _RingPainter(this.p, {required this.steps, required this.done});
  final _P p;
  final int steps;
  final int done;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(2);
    const gap = 0.22;
    final sweep = (2 * math.pi - steps * gap) / steps;
    for (var i = 0; i < steps; i++) {
      final start = -math.pi / 2 + gap / 2 + i * (sweep + gap);
      canvas.drawArc(
        r,
        start,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = i < done ? p.ink : p.line,
      );
    }
    final a = -math.pi / 2 + gap / 2 + done * (sweep + gap);
    final c = rect.center;
    final rad = r.width / 2;
    final dir = Offset(math.cos(a), math.sin(a));
    canvas.drawLine(
      c + dir * (rad - 4),
      c + dir * (rad + 3),
      Paint()
        ..color = p.amber
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => false;
}

// ---------------------------------------------------------------- lanes

/// The amber playhead: a thin line with a small flag on top.
void _playhead(Canvas canvas, Size size, double at, _P p) {
  final x = size.width * at;
  canvas.drawLine(
    Offset(x, 0),
    Offset(x, size.height),
    Paint()
      ..color = p.amber
      ..strokeWidth = 2.5,
  );
  final flag = Path()
    ..moveTo(x - 5, 0)
    ..lineTo(x + 5, 0)
    ..lineTo(x, 7)
    ..close();
  canvas.drawPath(flag, Paint()..color = p.amber);
}

/// A pair of notes on a lane. [second]: -1 up (higher), 1 down (lower), 0
/// not shown yet (neutral, same height: never gives the answer away).
/// [ghost]: the learner's other answer, drawn as an empty coral ring.
class _PairLanePainter extends CustomPainter {
  _PairLanePainter(
    this.p, {
    this.second = 0,
    this.ghost,
    this.playhead,
    this.track = true,
    this.ticks = 8,
    this.spread = 0.55,
    this.lineColor,
    this.dot = 5,
    this.firstAt = 0.3,
    this.secondAt = 0.7,
  });
  final _P p;
  final int second;
  final int? ghost;
  final double? playhead;
  final bool track;
  final int ticks;
  final double spread;
  final Color? lineColor;
  final double dot;
  final double firstAt;
  final double secondAt;

  @override
  void paint(Canvas canvas, Size size) {
    if (track) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(math.min(14, size.height / 2)),
        ),
        Paint()..color = p.track,
      );
    }
    final mid = size.height / 2;
    final half = size.height / 2;
    final tick = Paint()
      ..color = p.muted.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    for (var i = 1; i < ticks; i++) {
      final x = size.width * i / ticks;
      canvas.drawLine(
        Offset(x, size.height - math.min(8, size.height * .18)),
        Offset(x, size.height),
        tick,
      );
    }
    final dash = Paint()
      ..color = p.muted.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    for (var x = 8.0; x < size.width - 8; x += 9) {
      canvas.drawLine(Offset(x, mid), Offset(x + 4, mid), dash);
    }
    final a = Offset(size.width * firstAt, mid);
    final b = Offset(size.width * secondAt, mid + second * half * spread);
    if (ghost != null) {
      final g = Offset(size.width * secondAt, mid + ghost! * half * spread);
      final gp = Paint()
        ..color = p.coral
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke;
      _dashedLine(canvas, a, g, gp, gap: dot + 4);
      canvas.drawCircle(g, dot + 4, gp);
      final x = dot * 0.6;
      canvas.drawLine(g + Offset(-x, -x), g + Offset(x, x), gp);
      canvas.drawLine(g + Offset(x, -x), g + Offset(-x, x), gp);
    }
    if (second != 0) {
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = lineColor ?? p.ink
          ..strokeWidth = math.max(2, dot * 0.4)
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawCircle(a, dot, Paint()..color = p.ink);
    canvas.drawCircle(
      b,
      second == 0 ? dot : dot + 1.5,
      Paint()..color = second == 0 ? p.ink : (lineColor ?? p.ink),
    );
    if (playhead != null) _playhead(canvas, size, playhead!, p);
  }

  void _dashedLine(
    Canvas canvas,
    Offset a,
    Offset b,
    Paint paint, {
    double gap = 0,
  }) {
    final d = b - a;
    final len = d.distance;
    final u = d / len;
    for (var t = 0.0; t < len - gap; t += 8) {
      canvas.drawLine(a + u * t, a + u * math.min(t + 4, len - gap), paint);
    }
  }

  @override
  bool shouldRepaint(_PairLanePainter old) => false;
}

/// Beats on a lane: dots for a reference, rings still to come, dots for
/// claps heard (shifted by their offset, with a whisker to their beat).
class _BeatLanePainter extends CustomPainter {
  _BeatLanePainter(
    this.p, {
    required this.beats,
    this.heard = const [],
    this.reference = true,
    this.dot = 7,
    this.track = true,
  });
  final _P p;

  /// Beat positions within the lane, 0..1.
  final List<double> beats;

  /// Offsets of claps heard so far, as a share of the lane's width.
  final List<double> heard;
  final bool reference;
  final double dot;
  final bool track;

  @override
  void paint(Canvas canvas, Size size) {
    if (track) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(math.min(12, size.height / 2)),
        ),
        Paint()..color = p.track,
      );
    }
    final mid = size.height / 2;
    for (var i = 0; i < beats.length; i++) {
      final x = size.width * beats[i];
      if (reference) {
        canvas.drawCircle(Offset(x, mid), dot, Paint()..color = p.ink);
      } else if (i < heard.length) {
        final hx = x + size.width * heard[i];
        canvas.drawLine(
          Offset(x, mid - dot - 5),
          Offset(x, mid + dot + 5),
          Paint()
            ..color = p.muted
            ..strokeWidth = 1,
        );
        canvas.drawLine(
          Offset(x, mid),
          Offset(hx, mid),
          Paint()
            ..color = p.ink
            ..strokeWidth = 2,
        );
        canvas.drawCircle(Offset(hx, mid), dot, Paint()..color = p.ink);
      } else {
        canvas.drawCircle(
          Offset(x, mid),
          dot,
          Paint()
            ..color = p.muted
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BeatLanePainter old) => false;
}

/// What a step sounds like, never what its answer is.
class _SoundGlyph extends StatelessWidget {
  const _SoundGlyph(this.p, this.sound);
  final _P p;
  final StepSound sound;

  @override
  Widget build(BuildContext context) => Container(
    width: 52,
    height: 36,
    decoration: BoxDecoration(
      color: p.track,
      borderRadius: BorderRadius.circular(10),
    ),
    child: switch (sound) {
      StepSound.check => Icon(Ic.flag, size: 18, color: p.ink),
      StepSound.voice => CustomPaint(painter: _WavePainter(p.coral)),
      StepSound.beats => CustomPaint(painter: _TicksPainter(p.ink, 4)),
      StepSound.twoNotes => CustomPaint(
        painter: _PairLanePainter(
          p,
          track: false,
          ticks: 1,
          dot: 3.4,
          firstAt: 0.32,
          secondAt: 0.68,
        ),
      ),
      StepSound.melody => CustomPaint(
        painter: _BeatLanePainter(
          p,
          beats: const [0.28, 0.5, 0.72],
          dot: 3.2,
          track: false,
        ),
      ),
    },
  );
}

/// Even beats: short vertical ticks.
class _TicksPainter extends CustomPainter {
  _TicksPainter(this.color, this.count);
  final Color color;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < count; i++) {
      final x = size.width * (i + 1) / (count + 1);
      canvas.drawLine(
        Offset(x, size.height * 0.3),
        Offset(x, size.height * 0.7),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_TicksPainter old) => false;
}

/// A sung line: the microphone's mark (coral by meaning).
class _WavePainter extends CustomPainter {
  _WavePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    final mid = size.height / 2;
    for (var x = 10.0; x <= size.width - 10; x += 1) {
      final t = (x - 10) / (size.width - 20);
      final y = mid + math.sin(t * math.pi * 3) * size.height * 0.22;
      x == 10 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_WavePainter old) => false;
}

/// A lane that is not measured: dashed and empty, with no number on it.
class _UnmeasuredLanePainter extends CustomPainter {
  _UnmeasuredLanePainter(this.p);
  final _P p;

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    final metric = (Path()..addRRect(rr)).computeMetrics().first;
    final paint = Paint()
      ..color = p.muted.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var d = 0.0; d < metric.length; d += 9) {
      canvas.drawPath(metric.extractPath(d, d + 4.5), paint);
    }
  }

  @override
  bool shouldRepaint(_UnmeasuredLanePainter old) => false;
}

/// The programme as one band: level cells in package groups, the learner's
/// level marked in amber (position).
class _ProgrammeBand extends StatelessWidget {
  const _ProgrammeBand(this.p);
  final _P p;

  @override
  Widget build(BuildContext context) {
    var n = 0;
    final groups = <Widget>[];
    for (final (gi, pack) in Scene.packages.indexed) {
      if (gi > 0) groups.add(const SizedBox(width: 7));
      final cells = <Widget>[];
      for (var li = 0; li < pack.levels.length; li++) {
        final here = n++ == 0;
        if (li > 0) cells.add(const SizedBox(width: 3));
        cells.add(
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: here ? p.amber : p.track,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: here ? p.amber : p.line),
              ),
            ),
          ),
        );
      }
      groups.add(
        Expanded(
          flex: pack.levels.length,
          child: Row(children: cells),
        ),
      );
    }
    return Semantics(
      label: 'Program: ${Scene.levelCount} seviyenin 1. seviyesindesin',
      child: SizedBox(height: 22, child: Row(children: groups)),
    );
  }
}

// ---------------------------------------------------------------- 1 Today

class _Today extends StatelessWidget {
  const _Today(this.p);
  final _P p;

  @override
  Widget build(BuildContext context) {
    final steps = Scene.todaySteps;
    final total = steps.fold<int>(0, (s, e) => s + e.minutes);
    final now = steps.first;
    return _TabPage(
      p,
      active: 0,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _caps(p, Scene.dateLabel),
                  const SizedBox(height: 4),
                  Text('Bugün', style: _display(32, p.ink)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: p.line),
                color: p.card,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Ic.flame, size: 16, color: p.ink),
                  const SizedBox(width: 6),
                  Text(
                    '${Scene.streakBefore} gün',
                    style: _inter(14, p.ink, weight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.track,
                border: Border.all(color: p.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset('assets/mascot/kitap.png', fit: BoxFit.cover),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // The day's session as a tape: one segment per step, as long as its
        // minutes; the playhead waits at the start.
        _card(
          p,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Bugünkü oturum · $total dk',
                      style: _inter(15, p.ink, weight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '0/${steps.length}',
                    style: _inter(15, p.muted, weight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 46,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      top: 8,
                      child: Row(
                        children: [
                          for (final (i, s) in steps.indexed) ...[
                            if (i > 0) const SizedBox(width: 4),
                            Expanded(
                              flex: s.minutes,
                              child: Container(
                                padding: const EdgeInsets.only(left: 12),
                                alignment: Alignment.centerLeft,
                                decoration: BoxDecoration(
                                  color: i == 0 ? p.card : p.track,
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(
                                    color: i == 0 ? p.ink : p.line,
                                    width: i == 0 ? 1.4 : 1,
                                  ),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    s.kind,
                                    style: _inter(
                                      13,
                                      i == 0 ? p.ink : p.body,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: -4,
                      width: 12,
                      child: CustomPaint(painter: _PlayheadOnly(p)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (final (i, s) in steps.indexed) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(
                      flex: s.minutes,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(
                          '${s.minutes} dk',
                          maxLines: 1,
                          overflow: TextOverflow.fade,
                          softWrap: false,
                          style: _inter(12, p.muted, weight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Günlük hedefin ${Scene.dailyMinutes} dk; bu oturum $total dk.',
                style: _inter(13, p.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        // The deck: the step now on top, the next two as edges beneath.
        Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (i, s) in steps.skip(1).toList().reversed.indexed)
              Positioned(
                left: i == 0 ? 20 : 10,
                right: i == 0 ? 20 : 10,
                bottom: i == 0 ? 0 : 36,
                height: 120,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 9),
                  alignment: Alignment.bottomLeft,
                  decoration: BoxDecoration(
                    color: i == 0 ? p.track : p.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: p.line),
                  ),
                  child: SizedBox(
                    height: 18,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${3 - i}. ${s.title} · ${s.minutes} dk',
                        style: _inter(13, p.body, weight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: 72),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: p.card,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: p.ink.withValues(alpha: 0.85)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _caps(
                            p,
                            '${now.kind} · Seviye ${Scene.level.number}',
                            color: p.body,
                          ),
                        ),
                        _caps(p, '1/${steps.length}', color: p.body),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // What the step sounds like: two notes, both at the
                    // same height until you hear them.
                    SizedBox(
                      height: 62,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _PairLanePainter(
                          p,
                          playhead: 0.06,
                          dot: 7,
                          firstAt: 0.34,
                          secondAt: 0.66,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(now.title, style: _display(26, p.ink)),
                    const SizedBox(height: 6),
                    Text(now.note, style: _inter(15, p.body, height: 1.4)),
                    const SizedBox(height: 2),
                    Text(
                      '${Scene.listenItems} soru · yaklaşık ${now.minutes} dk',
                      style: _inter(13, p.muted),
                    ),
                    const SizedBox(height: 18),
                    _Primary(p, 'Başla', icon: Ic.play),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PlayheadOnly extends CustomPainter {
  _PlayheadOnly(this.p);
  final _P p;

  @override
  void paint(Canvas canvas, Size size) => _playhead(canvas, size, 0.5, p);

  @override
  bool shouldRepaint(_PlayheadOnly old) => false;
}

// ---------------------------------------------------------- 2 Exercises

class _Exercises extends StatelessWidget {
  const _Exercises(this.p);
  final _P p;

  @override
  Widget build(BuildContext context) {
    final level = Scene.level;
    return _TabPage(
      p,
      active: 1,
      children: [
        Text('Egzersizler', style: _display(32, p.ink)),
        const SizedBox(height: 14),
        // Programme or free practice: two doors in one bar.
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: p.track,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  selected: true,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.card,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: p.ink, width: 1.2),
                    ),
                    child: Text(
                      'Programım',
                      style: _inter(15, p.ink, weight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Semantics(
                  button: true,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    alignment: Alignment.center,
                    child: Text(
                      'Serbest çalışma',
                      textAlign: TextAlign.center,
                      style: _inter(15, p.body, weight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _card(
          p,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _caps(
                p,
                'Program · ${Scene.packages.length} paket · '
                '${Scene.levelCount} seviye',
              ),
              const SizedBox(height: 12),
              _ProgrammeBand(p),
              const SizedBox(height: 14),
              Text(
                'Seviye ${level.number} · ${level.title}',
                style: _display(20, p.ink),
              ),
              const SizedBox(height: 4),
              Text(
                '${Scene.package.title} · seviye ${level.number}/'
                '${Scene.levelCount}',
                style: _inter(14, p.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _caps(p, 'Seviye ${level.number} adımları'),
        const SizedBox(height: 10),
        _card(
          p,
          padding: EdgeInsets.zero,
          Column(
            children: [
              for (final (i, s) in Scene.steps.indexed) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: p.line),
                _StepRow(p, s, now: i == 0),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Bir adım, iki ayrı günde temiz geçince tamamlanır.',
          style: _inter(13, p.muted, height: 1.4),
        ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow(this.p, this.s, {required this.now});
  final _P p;
  final SceneStep s;
  final bool now;

  @override
  Widget build(BuildContext context) {
    final state = switch (s.state) {
      SceneStepState.cleanOnce => 'Bugün · ikinci gün',
      SceneStepState.next => 'Sıradaki',
      SceneStepState.notStarted => 'Başlanmadı',
      SceneStepState.optional => 'Puansız · isteğe bağlı',
      SceneStepState.locked =>
        'Açılması için ${Scene.checkNeeds} adım · 0/${Scene.checkNeeds}',
    };
    final days = switch (s.state) {
      SceneStepState.cleanOnce => 1,
      SceneStepState.next || SceneStepState.notStarted => 0,
      _ => null,
    };
    return Semantics(
      button: s.state != SceneStepState.locked,
      label: '${s.title}, $state',
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: now ? p.amber : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(13, 12, 14, 12),
        child: Row(
          children: [
            _SoundGlyph(p, s.sound),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.title,
                    style: _inter(
                      15,
                      s.state == SceneStepState.locked ? p.body : p.ink,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    state,
                    style: _inter(
                      13,
                      now ? p.amberInk : p.muted,
                      weight: now ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (days != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _DayCells(p, done: days, today: now ? 1 : -1),
                  const SizedBox(height: 3),
                  Text(
                    '$days/${Scene.cleanDaysNeeded} gün',
                    style: _inter(12, p.muted, weight: FontWeight.w500),
                  ),
                ],
              )
            else if (s.state == SceneStepState.locked)
              Icon(Ic.lock, size: 18, color: p.muted)
            else
              Icon(Ic.chevronRight, size: 18, color: p.muted),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------ 3 Listening round

/// The round as a strip of cells: answered items, the current one (amber
/// underline), the rest to come.
class _ItemStrip extends StatelessWidget {
  const _ItemStrip(this.p, {required this.current, required this.marks});
  final _P p;
  final int current;

  /// true right, false wrong, null not answered.
  final List<bool?> marks;

  @override
  Widget build(BuildContext context) => Semantics(
    label: current > 0
        ? '${marks.length} sorudan $current. soru'
        : '${marks.length} soru bitti',
    child: ExcludeSemantics(
      child: Row(
        children: [
          for (final (i, m) in marks.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 22,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: m == null
                          ? p.track
                          : (m ? p.greenSoft : p.coralSoft),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: m == null
                        ? null
                        : Icon(
                            m ? Ic.check : Ic.x,
                            size: 13,
                            color: m ? p.green : p.coral,
                          ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: i + 1 == current ? p.amber : Colors.transparent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class _Listen extends StatelessWidget {
  const _Listen(this.p);
  final _P p;

  @override
  Widget build(BuildContext context) {
    final marks = <bool?>[
      for (var i = 0; i < Scene.listenItems; i++)
        i < Scene.listenItem ? Scene.items[i].right : null,
    ];
    final up = Scene.answeredUp;
    return _RoundPage(
      p,
      title: Scene.listenTitle,
      trailing: '${Scene.listenItem}/${Scene.listenItems}',
      strip: _ItemStrip(p, current: Scene.listenItem, marks: marks),
      bottom: _Primary(p, 'Sonraki'),
      children: [
        Text(
          Scene.listenPrompt.replaceFirst(', ', ',\n'),
          textAlign: TextAlign.center,
          style: _display(22, p.ink, height: 1.2),
        ),
        const SizedBox(height: 16),
        // The stage: time runs left to right, the first note on the
        // midline; after the answer the second note sits where it really
        // was, and the learner's answer stays as an empty coral ring.
        _card(
          p,
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          SizedBox(
            height: 196,
            child: LayoutBuilder(
              builder: (context, box) {
                final w = box.maxWidth;
                const h = 196.0;
                const spread = 0.62;
                final labelLeft = w * 0.66 + 26;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _PairLanePainter(
                          p,
                          second: Scene.correctUp ? -1 : 1,
                          ghost: up ? -1 : 1,
                          playhead: 0.94,
                          lineColor: p.green,
                          dot: 9,
                          spread: spread,
                          firstAt: 0.3,
                          secondAt: 0.66,
                          ticks: 10,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      top: 10,
                      child: _caps(p, 'tiz ↑', color: p.body),
                    ),
                    Positioned(
                      left: 12,
                      bottom: 14,
                      child: _caps(p, 'pes ↓', color: p.body),
                    ),
                    Positioned(
                      left: labelLeft,
                      right: 18,
                      top: h / 2 - h / 2 * spread - 9,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          up ? 'Seçtiğin' : 'Doğrusu',
                          style: _inter(
                            13,
                            up ? p.coral : p.green,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: labelLeft,
                      right: 18,
                      top: h / 2 + h / 2 * spread - 9,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          up ? 'Doğrusu' : 'Seçtiğin',
                          style: _inter(
                            13,
                            up ? p.green : p.coral,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _Secondary(p, 'Doğrusu', icon: Ic.play, dot: p.green),
            _Secondary(p, 'Seçtiğin', icon: Ic.play, dot: p.coral),
            Text('Karşılaştırma sayılmaz', style: _inter(13, p.muted)),
          ],
        ),
        const SizedBox(height: 16),
        // Answers in space: higher above, lower below.
        _AnswerRow(
          p,
          icon: Ic.arrowUpToLine,
          label: Scene.optionUp,
          state: Scene.correctUp ? _Ans.right : (up ? _Ans.wrong : _Ans.idle),
        ),
        const SizedBox(height: 8),
        _AnswerRow(
          p,
          icon: Ic.arrowDownToLine,
          label: Scene.optionDown,
          state: !Scene.correctUp ? _Ans.right : (!up ? _Ans.wrong : _Ans.idle),
        ),
      ],
    );
  }
}

enum _Ans { idle, right, wrong }

class _AnswerRow extends StatelessWidget {
  const _AnswerRow(
    this.p, {
    required this.icon,
    required this.label,
    required this.state,
  });
  final _P p;
  final IconData icon;
  final String label;
  final _Ans state;

  @override
  Widget build(BuildContext context) {
    final (fill, edge, mark, note) = switch (state) {
      _Ans.idle => (p.card, p.line, null, null),
      _Ans.right => (p.greenSoft, p.green, Ic.check, 'Doğrusu'),
      _Ans.wrong => (p.coralSoft, p.coral, Ic.x, 'Seçtiğin'),
    };
    final tone = state == _Ans.right ? p.green : p.coral;
    return Semantics(
      button: true,
      label: note == null ? label : '$label, $note',
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: edge, width: state == _Ans.idle ? 1 : 1.5),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: p.ink),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: _inter(17, p.ink, weight: FontWeight.w600),
              ),
            ),
            if (mark != null) ...[
              Text(note!, style: _inter(13, tone, weight: FontWeight.w700)),
              const SizedBox(width: 6),
              Icon(mark, size: 18, color: tone),
            ],
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------------- 4 Clap round

class _Clap extends StatelessWidget {
  const _Clap(this.p);
  final _P p;

  @override
  Widget build(BuildContext context) {
    final clap = Scene.clap;
    final span = clap.beats.last + 1;
    final beats = [for (final b in clap.beats) (b + 0.5) / span];
    final beatMs = 60000 / clap.bpm;
    final heard = [for (final ms in Scene.clapOffsetsMs) ms / beatMs / span];
    final now = math.min(Scene.clapsHeard, beats.length - 1);
    const phases = ['Dinle', 'Say', 'Alkışla'];
    return _RoundPage(
      p,
      title: 'Alkışla ritim',
      trailing: 'Seviye ${Scene.level.number}',
      // The round's phases as one strip: listen and count are done, the
      // amber mark is where the learner is.
      strip: Row(
        children: [
          for (final (i, ph) in phases.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i < 2 ? p.track : p.card,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: i == 2 ? p.ink : p.line,
                        width: i == 2 ? 1.3 : 1,
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (i < 2) ...[
                            Icon(Ic.check, size: 14, color: p.body),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            ph,
                            style: _inter(
                              13,
                              i == 2 ? p.ink : p.body,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: i == 2 ? p.amber : Colors.transparent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      bottom: SizedBox(
        width: double.infinity,
        child: _Secondary(p, 'Durdur', icon: Ic.circleStop),
      ),
      children: [
        Text('Sıra sende · ${now + 1}. vuruş', style: _display(26, p.ink)),
        const SizedBox(height: 6),
        Text(
          '${clap.title} · ${clap.beats.length} alkış · '
          '${clap.bpm.round()} BPM',
          style: _inter(15, p.body),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: p.coralSoft,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Ic.mic, size: 16, color: p.coral),
                const SizedBox(width: 6),
                Text(
                  'Mikrofon açık',
                  style: _inter(13, p.coral, weight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Two lanes on one grid: the reference above, the claps heard
        // below, one playhead through both.
        _card(
          p,
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
          Column(
            children: [
              SizedBox(
                height: 168,
                child: Row(
                  children: [
                    SizedBox(
                      width: 54,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 26),
                          FittedBox(child: _caps(p, 'Örnek', color: p.body)),
                          const Spacer(),
                          FittedBox(child: _caps(p, 'Sen', color: p.body)),
                          const SizedBox(height: 26),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SizedBox.expand(
                        child: CustomPaint(
                          painter: _TwinLanePainter(
                            p,
                            beats: beats,
                            heard: heard,
                            playhead: beats[now],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const SizedBox(width: 54),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) => SizedBox(
                        height: 18,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            for (final (i, x) in beats.indexed)
                              Positioned(
                                left: box.maxWidth * x - 12,
                                width: 24,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '${i + 1}',
                                    style: _inter(
                                      12,
                                      i == now ? p.amberInk : p.muted,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Örnek gösterim · mikrofon ölçümü cihazda doğrulanmadı.',
          style: _inter(13, p.muted, height: 1.4),
        ),
      ],
    );
  }
}

/// The clap stage: beat grid lines through both lanes, reference beats on
/// top, heard claps below (each with a whisker to its beat), rings for
/// beats to come, the playhead across.
class _TwinLanePainter extends CustomPainter {
  _TwinLanePainter(
    this.p, {
    required this.beats,
    required this.heard,
    required this.playhead,
  });
  final _P p;
  final List<double> beats;
  final List<double> heard;
  final double playhead;

  @override
  void paint(Canvas canvas, Size size) {
    const laneH = 56.0;
    final top = Rect.fromLTWH(0, 8, size.width, laneH);
    final bottom = Rect.fromLTWH(0, size.height - laneH - 6, size.width, laneH);
    final grid = Paint()
      ..color = p.line
      ..strokeWidth = 1;
    for (final x in beats) {
      canvas.drawLine(
        Offset(size.width * x, 0),
        Offset(size.width * x, size.height),
        grid,
      );
    }
    for (final (i, r) in [top, bottom].indexed) {
      canvas.save();
      canvas.translate(r.left, r.top);
      _BeatLanePainter(
        p,
        beats: beats,
        heard: i == 0 ? const [] : heard,
        reference: i == 0,
        dot: 8,
      ).paint(canvas, r.size);
      canvas.restore();
    }
    _playhead(canvas, size, playhead, p);
  }

  @override
  bool shouldRepaint(_TwinLanePainter old) => false;
}

// --------------------------------------------------------------- 5 Result

class _Result extends StatelessWidget {
  const _Result(this.p);
  final _P p;

  @override
  Widget build(BuildContext context) => _RoundPage(
    p,
    close: true,
    title: Scene.listenTitle,
    trailing: 'Sonuç',
    strip: const SizedBox.shrink(),
    bottom: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Primary(p, 'Sıradaki: ${Scene.nextAfterResult}', icon: Ic.arrowRight),
        Semantics(
          button: true,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            child: Text(
              'Bir tur daha',
              style: _inter(15, p.body, weight: FontWeight.w600),
            ),
          ),
        ),
      ],
    ),
    children: [
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: 14,
        runSpacing: 6,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${Scene.resultRight}',
                  style: _display(76, p.ink, height: 1),
                ),
                TextSpan(
                  text: '/${Scene.listenItems}',
                  style: _display(34, p.muted, height: 1),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'doğru',
                  style: _inter(17, p.ink, weight: FontWeight.w700),
                ),
                Text(
                  'Ölçüt: ${Scene.listenItems} sorudan en az '
                  '${Scene.listenItems - 1}',
                  style: _inter(13, p.muted, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      _card(
        p,
        Row(
          children: [
            Icon(Ic.circleCheck, size: 22, color: p.green),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Adım tamam',
                    style: _inter(17, p.ink, weight: FontWeight.w700),
                  ),
                  Text(
                    'İki ayrı günde temiz: dün ve bugün',
                    style: _inter(13, p.muted, height: 1.3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _DayCells(p, done: Scene.cleanDaysNeeded),
          ],
        ),
      ),
      const SizedBox(height: 18),
      _caps(p, 'Turun şeridi · gerçek yönler'),
      const SizedBox(height: 8),
      for (final (i, it) in Scene.items.indexed) ...[
        _ItemLane(p, n: i + 1, up: it.up, right: it.right),
        const SizedBox(height: 6),
      ],
      const SizedBox(height: 10),
      _card(
        p,
        Row(
          children: [
            Icon(Ic.flag, size: 20, color: p.ink),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Seviye ${Scene.level.number} kontrolü',
                style: _inter(15, p.ink, weight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${Scene.stepsDoneAfter}/${Scene.checkNeeds} adım',
              style: _inter(14, p.body, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
    ],
  );
}

class _ItemLane extends StatelessWidget {
  const _ItemLane(
    this.p, {
    required this.n,
    required this.up,
    required this.right,
  });
  final _P p;
  final int n;
  final bool up;
  final bool right;

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        '$n. soru, ikinci nota ${up ? 'daha tiz' : 'daha pes'}, '
        '${right ? 'doğru' : 'yanlış'}',
    child: Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: right ? p.card : p.coralSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: right ? p.line : p.coral),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(
              '$n',
              style: _inter(14, p.muted, weight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: SizedBox(
              height: 30,
              child: CustomPaint(
                painter: _PairLanePainter(
                  p,
                  second: up ? -1 : 1,
                  dot: 4,
                  spread: 0.6,
                  ticks: 1,
                  firstAt: 0.2,
                  secondAt: 0.55,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          if (!right) ...[
            Icon(Ic.play, size: 16, color: p.ink),
            const SizedBox(width: 4),
            Text(
              'Karşılaştır',
              style: _inter(13, p.ink, weight: FontWeight.w700),
            ),
            const SizedBox(width: 8),
          ],
          Icon(
            right ? Ic.check : Ic.x,
            size: 18,
            color: right ? p.green : p.coral,
          ),
        ],
      ),
    ),
  );
}

// ------------------------------------------------------------- 6 Progress

class _Progress extends StatelessWidget {
  const _Progress(this.p);
  final _P p;

  @override
  Widget build(BuildContext context) {
    final level = Scene.level;
    final most = Scene.weekCounts.reduce(math.max);
    return _TabPage(
      p,
      active: 2,
      children: [
        _caps(p, 'Çalışmaların'),
        const SizedBox(height: 4),
        Text('Gelişim', style: _display(32, p.ink)),
        const SizedBox(height: 18),
        _card(
          p,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _caps(p, 'Program'),
              const SizedBox(height: 12),
              _ProgrammeBand(p),
              const SizedBox(height: 14),
              Text(
                'Seviye ${level.number} · ${level.title}',
                style: _display(20, p.ink),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 0; i < Scene.requiredSteps; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: i < Scene.stepsDoneAfter ? p.green : p.track,
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(
                            color: i < Scene.stepsDoneAfter ? p.green : p.line,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${Scene.stepsDoneAfter}/${Scene.requiredSteps} adım tamam · '
                'kontrol için ${Scene.stepsDoneAfter}/${Scene.checkNeeds}',
                style: _inter(14, p.body, height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _card(
          p,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _caps(p, 'Bu hafta'),
                  Text(
                    '${Scene.weekAnswers} cevap · seri ${Scene.streakAfter} gün',
                    style: _inter(13, p.body, weight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final (i, d) in Scene.weekDays.indexed) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        children: [
                          Container(
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Scene.weekCounts[i] > 0
                                  ? p.ink.withValues(
                                      alpha:
                                          0.4 +
                                          0.55 * Scene.weekCounts[i] / most,
                                    )
                                  : p.track,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Scene.weekCounts[i] > 0
                                ? FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '${Scene.weekCounts[i]}',
                                      style: _inter(
                                        13,
                                        p.onAction,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              d,
                              style: _inter(
                                12,
                                i == Scene.todayIndex ? p.amberInk : p.muted,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            height: 3,
                            width: 16,
                            color: i == Scene.todayIndex
                                ? p.amber
                                : Colors.transparent,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _card(
          p,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _caps(p, 'Dört eksen'),
              const SizedBox(height: 4),
              Text(
                'Ölçülmeyen değer sayı olmaz; şerit boş kalır.',
                style: _inter(13, p.muted, height: 1.35),
              ),
              for (final a in Scene.axes) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        a.name,
                        style: _inter(15, p.ink, weight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      a.status,
                      style: _inter(13, p.body, weight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 16,
                  width: double.infinity,
                  child: CustomPaint(painter: _UnmeasuredLanePainter(p)),
                ),
                const SizedBox(height: 5),
                Text(a.reason, style: _inter(13, p.muted, height: 1.35)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
