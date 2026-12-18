// ASTRA-01 direction C · "Merdiven": pitch is the vertical axis. The app's
// spine is a ladder: progress is climbing rungs, a direction question is
// answered up (higher) or down (lower), and the singing step turns the
// ladder into an unscored tuner. A new "conservatory" theme (ivory, ink,
// one deep violet action, DM Serif Display for syllables and numbers).
// Prototype only: static screens with the shared scene, no navigation.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:resonia/trainer/ui/app_icons.dart';

import 'astra_scene.dart';

final astraC = AstraDirection(
  id: 'C',
  name: 'Merdiven',
  idea:
      'Perde dikey eksen: ilerlemek basamak tırmanmak, cevap yukarı ya da '
      'aşağı dokunmak.',
  screens: [
    (slug: 'bugun', label: 'Bugün', build: (b) => _Today(_P.of(b))),
    (
      slug: 'egzersizler',
      label: 'Egzersizler',
      build: (b) => _Exercises(_P.of(b)),
    ),
    (slug: 'dinle', label: 'Dinleme turu', build: (b) => _Listen(_P.of(b))),
    (slug: 'soyle', label: 'Söyleme turu', build: (b) => _Sing(_P.of(b))),
    (slug: 'sonuc', label: 'Sonuç', build: (b) => _Result(_P.of(b))),
    (slug: 'gelisim', label: 'Gelişim', build: (b) => _Progress(_P.of(b))),
  ],
);

/// The conservatory palette. Violet is the action and progress, green is
/// right or done, coral is wrong or the microphone; nothing else is tinted.
class _P {
  const _P({
    required this.dark,
    required this.bg,
    required this.card,
    required this.ink,
    required this.muted,
    required this.line,
    required this.action,
    required this.onAction,
    required this.rung,
    required this.rungLine,
    required this.green,
    required this.greenSoft,
    required this.coral,
    required this.coralSoft,
  });

  final bool dark;
  final Color bg;
  final Color card;
  final Color ink;
  final Color muted;
  final Color line;
  final Color action;
  final Color onAction;

  /// The rung tint: a quiet violet surface, and its stroke.
  final Color rung;
  final Color rungLine;
  final Color green;
  final Color greenSoft;
  final Color coral;
  final Color coralSoft;

  /// Violet as text or a thin stroke on the page.
  Color get actionInk => dark ? action : const Color(0xFF4C35C8);

  static const light = _P(
    dark: false,
    bg: Color(0xFFFAF7F0),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF1B1726),
    muted: Color(0xFF615B73),
    line: Color(0xFFE6E0D4),
    action: Color(0xFF4C35C8),
    onAction: Color(0xFFFFFFFF),
    rung: Color(0xFFEEEAFB),
    rungLine: Color(0xFFD6CDF4),
    green: Color(0xFF1E7A4F),
    greenSoft: Color(0xFFE2F3E8),
    coral: Color(0xFFC0304B),
    coralSoft: Color(0xFFFCE7EB),
  );

  static const darkP = _P(
    dark: true,
    bg: Color(0xFF141221),
    card: Color(0xFF1F1B30),
    ink: Color(0xFFF3F0FA),
    muted: Color(0xFFB1AAC6),
    line: Color(0xFF312B47),
    action: Color(0xFF9C8BFF),
    onAction: Color(0xFF141221),
    rung: Color(0xFF2A2442),
    rungLine: Color(0xFF453C6B),
    green: Color(0xFF5FD39C),
    greenSoft: Color(0xFF173528),
    coral: Color(0xFFFF8597),
    coralSoft: Color(0xFF3B1C29),
  );

  static _P of(Brightness b) => b == Brightness.dark ? darkP : light;
}

TextStyle _serif(double size, Color color, {double height = 1.08}) => TextStyle(
  fontFamily: 'DMSerifDisplay',
  fontSize: size,
  height: height,
  color: color,
  letterSpacing: -0.2,
);

TextStyle _sans(
  double size,
  Color color, {
  FontWeight weight = FontWeight.w400,
  double height = 1.35,
  double spacing = 0,
}) => TextStyle(
  fontFamily: 'Inter',
  fontSize: size,
  fontWeight: weight,
  height: height,
  color: color,
  letterSpacing: spacing,
);

TextStyle _caps(Color color) =>
    _sans(12, color, weight: FontWeight.w700, spacing: 1.4);

// ---------------------------------------------------------------- shared

/// A page that fills the screen and scrolls only when large text needs it.
class _FillOrScroll extends StatelessWidget {
  const _FillOrScroll({required this.child, this.padding = EdgeInsets.zero});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      padding: padding,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(0, box.maxHeight - padding.vertical),
        ),
        child: IntrinsicHeight(child: child),
      ),
    ),
  );
}

/// A tab page: its body above the bar with the round play in the middle.
class _TabPage extends StatelessWidget {
  const _TabPage({required this.p, required this.tab, required this.body});
  final _P p;
  final int tab;
  final Widget body;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: p.bg,
    body: SafeArea(bottom: false, child: body),
    bottomNavigationBar: _NavBar(p: p, tab: tab),
  );
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.p, required this.tab});
  final _P p;
  final int tab;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    Widget item(int i, IconData icon, String label) {
      final on = i == tab;
      final color = on ? p.actionInk : p.muted;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          label: label,
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _sans(
                    11,
                    color,
                    weight: on ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Tab labels stay readable but do not grow past 1.3×, as system tab
    // bars do; the pages themselves follow the full system size.
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
      ),
      child: Container(
        padding: EdgeInsets.only(bottom: bottom + 4, top: 8),
        decoration: BoxDecoration(
          color: p.card,
          border: Border(top: BorderSide(color: p.line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            item(0, Ic.house, 'Bugün'),
            item(1, Ic.stairs, 'Egzersizler'),
            Expanded(
              child: Semantics(
                button: true,
                label: 'Sıradaki adımı başlat',
                // The round play rises above the bar; the bar keeps the
                // height of its labels.
                child: SizedBox(
                  height: 44,
                  child: OverflowBox(
                    maxHeight: 66,
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: 62,
                      height: 62,
                      margin: const EdgeInsets.only(bottom: 4),
                      decoration: BoxDecoration(
                        color: p.action,
                        shape: BoxShape.circle,
                        border: Border.all(color: p.card, width: 5),
                      ),
                      child: Icon(Ic.play, color: p.onAction, size: 26),
                    ),
                  ),
                ),
              ),
            ),
            item(2, Ic.chartNoAxesColumn, 'Gelişim'),
            item(3, Ic.user, 'Profil'),
          ],
        ),
      ),
    );
  }
}

class _Primary extends StatelessWidget {
  const _Primary({required this.p, required this.label, this.icon});
  final _P p;
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: p.action,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, color: p.onAction, size: 20),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: _sans(17, p.onAction, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A quiet second action: text with an icon, 44 pt tall.
class _Quiet extends StatelessWidget {
  const _Quiet({required this.p, required this.label, this.icon});
  final _P p;
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, color: p.actionInk, size: 18),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: _sans(15, p.actionInk, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Back extends StatelessWidget {
  const _Back({required this.p, this.close = false});
  final _P p;
  final bool close;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: close ? 'Kapat' : 'Geri',
    child: Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: p.card,
        shape: BoxShape.circle,
        border: Border.all(color: p.line),
      ),
      child: Icon(close ? Ic.x : Ic.arrowLeft, color: p.ink, size: 20),
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.fg,
    required this.bg,
    this.icon,
  });
  final String label;
  final Color fg;
  final Color bg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            label,
            style: _sans(13, fg, weight: FontWeight.w600, height: 1.2),
          ),
        ),
      ],
    ),
  );
}

/// A small coral dot: the microphone is open.
class _MicDot extends StatelessWidget {
  const _MicDot({required this.p});
  final _P p;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(color: p.coral, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Icon(Ic.mic, size: 15, color: p.coral),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          'Mikrofon açık',
          style: _sans(13, p.ink, weight: FontWeight.w600, height: 1.2),
        ),
      ),
    ],
  );
}

/// Two day marks: filled for each clean day, hollow for the one to come.
class _DayMarks extends StatelessWidget {
  const _DayMarks({required this.p, required this.done, this.size = 10});
  final _P p;
  final int done;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < Scene.cleanDaysNeeded; i++)
        Container(
          width: size,
          height: size,
          margin: const EdgeInsets.only(right: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i < done ? p.actionInk : null,
            border: Border.all(color: p.actionInk, width: 1.6),
          ),
        ),
    ],
  );
}

/// Ladder rails with rungs: two rails at the edges, rungs between them at
/// [rungs] (fractions of the height). Rungs are thick and far apart so the
/// ladder never reads as a staff.
class _LadderPainter extends CustomPainter {
  _LadderPainter({required this.p, required this.rungs, this.inset = 16});
  final _P p;
  final List<double> rungs;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final rail = Paint()
      ..color = p.rungLine
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(inset, 10), Offset(inset, size.height - 10), rail);
    canvas.drawLine(
      Offset(size.width - inset, 10),
      Offset(size.width - inset, size.height - 10),
      rail,
    );
    final rung = Paint()
      ..color = p.rung
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    for (final f in rungs) {
      final y = f * size.height;
      canvas.drawLine(
        Offset(inset + 8, y),
        Offset(size.width - inset - 8, y),
        rung,
      );
    }
  }

  @override
  bool shouldRepaint(_LadderPainter old) => true;
}

// ----------------------------------------------------------------- Today

class _Today extends StatelessWidget {
  const _Today(this.p);
  final _P p;

  @override
  Widget build(BuildContext context) {
    final steps = Scene.todaySteps;
    final total = steps.fold<int>(0, (s, e) => s + e.minutes);
    final lesson = steps.first;
    return _TabPage(
      p: p,
      tab: 0,
      body: _FillOrScroll(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bugün', style: _serif(46, p.ink)),
                      const SizedBox(height: 4),
                      Text(
                        '${Scene.dateLabel} · ${steps.length} basamak · '
                        'yaklaşık $total dk',
                        style: _sans(15, p.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: p.rung,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Image.asset('assets/mascot/kitap.png'),
                    ),
                    const SizedBox(height: 8),
                    _Chip(
                      label: '${Scene.streakBefore} gün',
                      icon: Ic.flame,
                      fg: p.ink,
                      bg: p.card,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            // The day's ladder, read from the bottom up: the step to do now
            // sits lowest, next to the thumb; the top rung is "done".
            Expanded(
              child: Stack(
                children: [
                  Positioned(
                    left: 13,
                    top: 14,
                    bottom: 80,
                    child: Container(
                      width: 4,
                      decoration: BoxDecoration(
                        color: p.rungLine,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _TodayRung(
                        p: p,
                        icon: Ic.flag,
                        title: 'Bugün tamam',
                        note: 'Üç basamak bitince',
                        minutes: null,
                        faint: true,
                      ),
                      // Even rungs, like a ladder's.
                      const Spacer(),
                      for (final s in steps.skip(1).toList().reversed) ...[
                        _TodayRung(
                          p: p,
                          icon: s.kind == 'Nefes' ? Ic.lungs : Ic.hand,
                          title: s.title,
                          note: s.note,
                          minutes: s.minutes,
                        ),
                        const Spacer(),
                      ],
                      _Deck(
                        p: p,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: _Chip(
                                    label: '1. basamak · ${lesson.kind}',
                                    fg: p.actionInk,
                                    bg: p.rung,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '~${lesson.minutes} dk',
                                  style: _sans(15, p.muted),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(lesson.title, style: _serif(30, p.ink)),
                            const SizedBox(height: 6),
                            Text(lesson.note, style: _sans(15, p.muted)),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                _DayMarks(p: p, done: 1),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Dün temiz · bugün ikinci gün',
                                    style: _sans(
                                      13,
                                      p.muted,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _Primary(p: p, label: 'Başla', icon: Ic.play),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A rung of the day's ladder: its node on the rail, the step on a tread.
class _TodayRung extends StatelessWidget {
  const _TodayRung({
    required this.p,
    required this.icon,
    required this.title,
    required this.note,
    required this.minutes,
    this.faint = false,
  });
  final _P p;
  final IconData icon;
  final String title;
  final String note;
  final int? minutes;
  final bool faint;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: p.bg,
          shape: BoxShape.circle,
          border: Border.all(color: p.rungLine, width: 2),
        ),
        child: Icon(icon, size: 15, color: faint ? p.muted : p.ink),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: faint
                        ? _sans(15, p.muted, weight: FontWeight.w600)
                        : _serif(22, p.ink),
                  ),
                ),
                if (minutes != null)
                  Text('$minutes dk', style: _sans(15, p.muted)),
              ],
            ),
            const SizedBox(height: 2),
            Text(note, style: _sans(13, p.muted)),
            const SizedBox(height: 8),
            // The tread: a thick rung under the step.
            Container(
              height: 7,
              decoration: BoxDecoration(
                color: faint ? p.line : p.rung,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// The card deck on the lowest rung: the front card and two edges behind.
class _Deck extends StatelessWidget {
  const _Deck({required this.p, required this.child});
  final _P p;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        for (final (lift, inset, color) in [
          (18.0, 30.0, p.rung),
          (9.0, 15.0, p.dark ? p.line : p.rungLine),
        ])
          Positioned(
            top: -lift,
            left: inset,
            right: inset,
            height: 40,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(22),
              ),
            ),
          ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: p.line),
            boxShadow: [
              BoxShadow(
                color: p.dark
                    ? const Color(0x66000000)
                    : const Color(0x144C35C8),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: child,
        ),
      ],
    ),
  );
}

// ------------------------------------------------------------- Exercises

class _Exercises extends StatelessWidget {
  const _Exercises(this.p);
  final _P p;

  @override
  Widget build(BuildContext context) {
    final packages = Scene.packages;
    final second = packages[1];
    final level2 = packages[0].levels[1];
    return _TabPage(
      p: p,
      tab: 1,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text('Egzersizler', style: _serif(38, p.ink)),
                    ),
                    Text(
                      'Seviye 1 / ${Scene.levelCount}',
                      style: _sans(13, p.muted, weight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _Segment(p: p),
              ],
            ),
          ),
          // The programme is one ladder climbed upwards: the page opens at
          // its foot, where the learner is; later levels wait above.
          Expanded(
            // Faded at the top: the ladder goes on above the page.
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (r) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00000000), Color(0xFF000000)],
                stops: [0, 0.12],
              ).createShader(r),
              child: SingleChildScrollView(
                reverse: true,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Ic.chevronUp, size: 18, color: p.muted),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Yukarı tırman · ${packages.length} paket, '
                            '${Scene.levelCount} seviye',
                            style: _sans(13, p.muted, weight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _PackageBand(p: p, index: 2, title: second.title),
                    for (final l in second.levels.reversed)
                      _LevelRung(p: p, number: l.number, title: l.title),
                    _PackageBand(p: p, index: 1, title: packages[0].title),
                    _LevelRung(
                      p: p,
                      number: level2.number,
                      title: level2.title,
                    ),
                    const SizedBox(height: 10),
                    _CurrentLevel(p: p),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.p});
  final _P p;

  @override
  Widget build(BuildContext context) {
    Widget seg(String label, bool on) => Expanded(
      child: Semantics(
        button: true,
        selected: on,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: on ? p.rung : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: _sans(
              15,
              on ? p.actionInk : p.muted,
              weight: on ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.line),
      ),
      child: Row(
        children: [seg('Programım', true), seg('Serbest çalışma', false)],
      ),
    );
  }
}

/// A package's name beside the ladder, where its levels begin.
class _PackageBand extends StatelessWidget {
  const _PackageBand({
    required this.p,
    required this.index,
    required this.title,
  });
  final _P p;
  final int index;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 6),
    child: Row(
      children: [
        Text('PAKET $index', style: _caps(p.muted)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: _sans(13, p.muted, weight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

/// A later level: a locked rung with its number and name.
class _LevelRung extends StatelessWidget {
  const _LevelRung({
    required this.p,
    required this.number,
    required this.title,
  });
  final _P p;
  final int number;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: p.rungLine, width: 5),
          right: BorderSide(color: p.rungLine, width: 5),
          bottom: BorderSide(color: p.rung, width: 7),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Text('$number', style: _serif(24, p.muted)),
          ),
          Expanded(
            child: Text(
              title,
              style: _sans(15, p.muted, weight: FontWeight.w600),
            ),
          ),
          Icon(Ic.lock, size: 16, color: p.muted),
        ],
      ),
    ),
  );
}

/// Level 1, open: its steps as sub-rungs from the first (bottom) to the
/// check at the top, the landing of the level.
class _CurrentLevel extends StatelessWidget {
  const _CurrentLevel({required this.p});
  final _P p;

  @override
  Widget build(BuildContext context) {
    final steps = Scene.steps.reversed.toList();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.actionInk, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${Scene.level.number}', style: _serif(40, p.actionInk)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ŞU AN BURADASIN', style: _caps(p.actionInk)),
                    const SizedBox(height: 2),
                    Text(Scene.level.title, style: _serif(24, p.ink)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // The next step is the level's one action: its row is the button.
          for (final s in steps) _StepRung(p: p, step: s),
        ],
      ),
    );
  }
}

class _StepRung extends StatelessWidget {
  const _StepRung({required this.p, required this.step});
  final _P p;
  final SceneStep step;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color fg, Color bg) = switch (step.state) {
      SceneStepState.cleanOnce => (Ic.check, p.actionInk, p.rung),
      SceneStepState.next => (Ic.play, p.onAction, p.action),
      SceneStepState.notStarted => (Ic.circle, p.muted, p.card),
      SceneStepState.optional => (Ic.mic, p.coral, p.card),
      SceneStepState.locked => (Ic.lock, p.muted, p.card),
    };
    final Widget state = switch (step.state) {
      SceneStepState.cleanOnce => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DayMarks(p: p, done: 1, size: 9),
          Flexible(
            child: Text(
              '1/2 gün · bugün ikinci gün',
              style: _sans(13, p.muted, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
      SceneStepState.next => Text(
        'Sıradaki · dokun ve başla',
        style: _sans(13, p.actionInk, weight: FontWeight.w700),
      ),
      SceneStepState.notStarted => Text(
        'Başlanmadı',
        style: _sans(13, p.muted),
      ),
      SceneStepState.optional => Text(
        'Puansız · isteğe bağlı',
        style: _sans(13, p.muted),
      ),
      SceneStepState.locked => Text(
        '2 adım iki ayrı günde temiz · 0/${Scene.checkNeeds}',
        style: _sans(13, p.muted),
      ),
    };
    final next = step.state == SceneStepState.next;
    return Container(
      margin: EdgeInsets.symmetric(vertical: next ? 4 : 0),
      padding: EdgeInsets.symmetric(vertical: 6, horizontal: next ? 10 : 0),
      decoration: BoxDecoration(
        color: next ? p.rung : null,
        borderRadius: next ? BorderRadius.circular(14) : null,
        border: next ? null : Border(bottom: BorderSide(color: p.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
              border: Border.all(
                color: step.state == SceneStepState.next
                    ? p.action
                    : p.rungLine,
                width: 1.5,
              ),
            ),
            child: Icon(icon, size: 15, color: fg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: _sans(15, p.ink, weight: FontWeight.w600),
                ),
                state,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Listen

class _Listen extends StatelessWidget {
  const _Listen(this.p);
  final _P p;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: p.bg,
    body: SafeArea(
      child: _FillOrScroll(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Back(p: p),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Scene.listenTitle.toUpperCase(),
                        style: _caps(p.actionInk),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Soru ${Scene.listenItem} / ${Scene.listenItems}',
                        style: _sans(15, p.muted, weight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(Scene.listenPrompt, style: _serif(28, p.ink, height: 1.12)),
            const SizedBox(height: 14),
            Expanded(child: _PitchColumn(p: p)),
            const SizedBox(height: 10),
            _Quiet(
              p: p,
              label: 'İkisini sırayla dinle · sayılmaz',
              icon: Ic.play,
            ),
            const SizedBox(height: 8),
            _Primary(p: p, label: 'Sonraki'),
          ],
        ),
      ),
    ),
  );
}

/// The answer surface: the upper half means higher, the lower half lower.
/// Drawn after a wrong answer: the second note sits a rung below the
/// first, the chosen half is ringed coral, the right one green.
class _PitchColumn extends StatelessWidget {
  const _PitchColumn({required this.p});
  final _P p;

  /// The notes' lane at the left of each half.
  static const _lane = 72.0;

  Widget _verdict({required bool right}) => right
      ? _Chip(label: 'Doğrusu', icon: Ic.check, fg: p.green, bg: p.card)
      : _Chip(label: 'Seçtiğin', icon: Ic.x, fg: p.coral, bg: p.coralSoft);

  @override
  Widget build(BuildContext context) {
    Widget half({required bool up}) {
      final chosen = up == Scene.answeredUp;
      final right = up == Scene.correctUp;
      final label = up ? Scene.optionUp : Scene.optionDown;
      return Semantics(
        button: true,
        label: label,
        child: Container(
          constraints: const BoxConstraints(minHeight: 120),
          margin: EdgeInsets.only(
            top: up ? 0 : 14,
            bottom: up ? 14 : 0,
            left: 28,
            right: 28,
          ),
          padding: const EdgeInsets.fromLTRB(_lane, 12, 14, 12),
          // See-through: the ladder's rungs stay visible behind the
          // answer; the halves are the ladder's upper and lower part.
          decoration: BoxDecoration(
            color: right
                ? p.greenSoft.withValues(alpha: 0.78)
                : p.card.withValues(alpha: p.dark ? 0.35 : 0.5),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: right
                  ? p.green
                  : chosen
                  ? p.coral
                  : p.line,
              width: right || chosen ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: up
                ? MainAxisAlignment.start
                : MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!up && (right || chosen)) ...[
                _verdict(right: right),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  Icon(
                    up ? TablerIcons.arrow_up : TablerIcons.arrow_down,
                    size: 24,
                    color: right ? p.green : p.ink,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      style: _sans(
                        21,
                        right ? p.green : p.ink,
                        weight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
              if (up && (right || chosen)) ...[
                const SizedBox(height: 8),
                _verdict(right: right),
              ],
            ],
          ),
        ),
      );
    }

    // The ladder behind, the two notes in front of the halves.
    return CustomPaint(
      painter: _LadderBack(p: p),
      foregroundPainter: _NotesPainter(p: p, secondUp: Scene.correctUp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: half(up: true)),
          Expanded(child: half(up: false)),
        ],
      ),
    );
  }
}

/// Rung spacing of the listening ladder: one rung per step of the item.
double _rungStep(Size size) => math.min(52.0, size.height / 7);

/// The listening ladder: rails at both edges, rungs across. The left rail
/// fills from the foot with the round's progress (items done before this
/// one), so the round itself is a short climb.
class _LadderBack extends CustomPainter {
  _LadderBack({required this.p});
  final _P p;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final step = _rungStep(size);
    final rungs = [
      for (var i = -4; i <= 4; i++) (mid + i * step) / size.height,
    ].where((f) => f > 0.03 && f < 0.97).toList();
    _LadderPainter(p: p, rungs: rungs, inset: 10).paint(canvas, size);
    final done = (Scene.listenItem - 1) / Scene.listenItems;
    final top = size.height - 10 - (size.height - 20) * done;
    canvas.drawLine(
      Offset(10, size.height - 10),
      Offset(10, top),
      Paint()
        ..color = p.actionInk
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(Offset(10, top), 7, Paint()..color = p.actionInk);
    canvas.drawCircle(Offset(10, top), 3, Paint()..color = p.bg);
  }

  @override
  bool shouldRepaint(_LadderBack old) => true;
}

/// Once answered, the two notes: the first on the middle rung, the second
/// a rung up or down. Before the answer nothing shows where it lies.
class _NotesPainter extends CustomPainter {
  _NotesPainter({required this.p, required this.secondUp});
  final _P p;
  final bool secondUp;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final step = _rungStep(size);
    const x = 28 + _PitchColumn._lane / 2;
    final first = Offset(x, mid);
    final second = Offset(x, mid + (secondUp ? -step : step) * 2);
    canvas.drawLine(
      first,
      second,
      Paint()
        ..color = p.green
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(first, 12, Paint()..color = p.ink);
    canvas.drawCircle(second, 12, Paint()..color = p.green);
    void label(String text, Offset at, Color fg, Color bg) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: _sans(12, fg, weight: FontWeight.w700),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final box = Rect.fromLTWH(
        at.dx,
        at.dy - tp.height / 2 - 3,
        tp.width + 12,
        tp.height + 6,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(8)),
        Paint()..color = bg,
      );
      tp.paint(canvas, box.topLeft + const Offset(6, 3));
    }

    label('1. nota', first + const Offset(20, 0), p.bg, p.ink);
    label(
      '2. nota',
      second + const Offset(20, 0),
      p.dark ? p.bg : p.card,
      p.green,
    );
  }

  @override
  bool shouldRepaint(_NotesPainter old) => true;
}

// ------------------------------------------------------------------ Sing

class _Sing extends StatelessWidget {
  const _Sing(this.p);
  final _P p;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: p.bg,
    body: SafeArea(
      child: _FillOrScroll(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _Back(p: p),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('SEVİYE 1 · SÖYLE', style: _caps(p.actionInk)),
                ),
                Flexible(child: _MicDot(p: p)),
              ],
            ),
            const SizedBox(height: 14),
            Text(Scene.singTitle, style: _serif(30, p.ink)),
            const SizedBox(height: 6),
            Text(
              'Sesi dinle, aynısını söyle ve tut.',
              style: _sans(15, p.muted),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: _Chip(
                label: 'Puansız · ilerlemeye yazılmaz',
                fg: p.actionInk,
                bg: p.rung,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(child: _Tuner(p: p)),
            const SizedBox(height: 8),
            Text(
              'Örnek gösterim · cihazda doğrulanmadı',
              textAlign: TextAlign.center,
              style: _sans(13, p.muted, weight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            _Quiet(p: p, label: 'Sesi dinle', icon: Ic.play),
            const SizedBox(height: 8),
            _Primary(p: p, label: 'Tutmaya başla', icon: Ic.mic),
          ],
        ),
      ),
    ),
  );
}

/// The ladder as a tuner: the target rung, its neighbours spaced by real
/// steps (Si–Do a half step, the others whole), and the live voice as a
/// marker. Shown, never scored.
class _Tuner extends StatelessWidget {
  const _Tuner({required this.p});
  final _P p;

  /// Syllables from high to low with half steps to the next one down.
  static const _rungs = [('Mi', 2), ('Re', 2), ('Do', 1), ('Si', 2), ('La', 0)];

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _TunerPainter(p: p, rungs: _rungs),
    child: const SizedBox(width: double.infinity, height: 280),
  );
}

class _TunerPainter extends CustomPainter {
  _TunerPainter({required this.p, required this.rungs});
  final _P p;
  final List<(String, int)> rungs;

  @override
  void paint(Canvas canvas, Size size) {
    const units = 7;
    final unit = (size.height - 60) / units;
    final ys = <double>[];
    var y = 30.0;
    for (final (_, gap) in rungs) {
      ys.add(y);
      y += gap * unit;
    }
    const left = 92.0;
    final right = size.width - 6;
    final rail = Paint()
      ..color = p.rungLine
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(left, 8), Offset(left, size.height - 8), rail);
    canvas.drawLine(Offset(right, 8), Offset(right, size.height - 8), rail);
    void text(String s, TextStyle style, Offset at, {bool alignRight = true}) {
      final tp = TextPainter(
        text: TextSpan(text: s, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(alignRight ? at.dx - tp.width : at.dx, at.dy - tp.height / 2),
      );
    }

    for (var i = 0; i < rungs.length; i++) {
      final target = rungs[i].$1 == Scene.singTarget;
      canvas.drawLine(
        Offset(left + 6, ys[i]),
        Offset(right - 6, ys[i]),
        Paint()
          ..color = target ? p.actionInk : p.rung
          ..strokeWidth = target ? 9 : 8
          ..strokeCap = StrokeCap.round,
      );
      text(
        rungs[i].$1,
        target ? _serif(44, p.actionInk, height: 1) : _serif(24, p.muted),
        Offset(left - 16, ys[i] - (target ? 4 : 0)),
      );
      if (target) {
        text(
          '${Scene.singOctave}. oktav',
          _sans(12, p.actionInk, weight: FontWeight.w700),
          Offset(left - 16, ys[i] + 26),
        );
      }
    }
    // The live voice: a marker a little under the target, its distance
    // drawn to scale (a rung step is a half step = 100 cents).
    final target = ys[rungs.indexWhere((r) => r.$1 == Scene.singTarget)];
    final voice = target - Scene.singCents / 100 * unit;
    final pill = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(left + 58, voice), width: 64, height: 30),
      const Radius.circular(15),
    );
    canvas.drawRRect(pill, Paint()..color = p.ink);
    text(
      'Sen',
      _sans(14, p.bg, weight: FontWeight.w700, height: 1.2),
      Offset(left + 58 - 14, voice),
      alignRight: false,
    );
    text(
      '${Scene.singCents.abs()} sent pes · doğru oktav',
      _sans(14, p.ink, weight: FontWeight.w600),
      Offset(left + 100, voice + 2),
      alignRight: false,
    );
  }

  @override
  bool shouldRepaint(_TunerPainter old) => true;
}

// ---------------------------------------------------------------- Result

class _Result extends StatelessWidget {
  const _Result(this.p);
  final _P p;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: p.bg,
    body: SafeArea(
      child: _FillOrScroll(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _Back(p: p, close: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    Scene.listenTitle.toUpperCase(),
                    style: _caps(p.actionInk),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 12,
              children: [
                Text(
                  '${Scene.resultRight}/${Scene.listenItems}',
                  style: _serif(76, p.ink, height: 1),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'doğru · ölçüt 8 sorudan en az 7',
                    style: _sans(15, p.muted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ItemsRow(p: p),
            const SizedBox(height: 4),
            _Quiet(
              p: p,
              label: '${Scene.wrongItem}. soruyu karşılaştır · sayılmaz',
              icon: Ic.play,
            ),
            const SizedBox(height: 12),
            _ResultCard(
              p: p,
              icon: Ic.circleCheck,
              iconColor: p.green,
              title: 'Adım tamam',
              body: 'İki ayrı günde temiz: dün ve bugün.',
              trailing: _DayMarks(p: p, done: 2),
            ),
            const SizedBox(height: 10),
            _ResultCard(
              p: p,
              icon: Ic.lock,
              iconColor: p.muted,
              title:
                  'Seviye 1 kontrolü · ${Scene.stepsDoneAfter}/'
                  '${Scene.checkNeeds} adım',
              body: '1 adım daha iki ayrı günde temiz olunca açılır.',
              trailing: null,
            ),
            const Spacer(),
            const SizedBox(height: 16),
            _Primary(
              p: p,
              label: 'Sıradaki: ${Scene.nextAfterResult}',
              icon: Ic.arrowRight,
            ),
            const SizedBox(height: 4),
            _Quiet(p: p, label: 'Bir tur daha', icon: Ic.rotateCcw),
          ],
        ),
      ),
    ),
  );
}

/// The eight items as eight small ladders: each shows the real direction
/// of its two notes, ticked or crossed.
class _ItemsRow extends StatelessWidget {
  const _ItemsRow({required this.p});
  final _P p;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < Scene.items.length; i++) ...[
        if (i > 0) const SizedBox(width: 6),
        Expanded(
          child: Column(
            children: [
              Container(
                height: 76,
                decoration: BoxDecoration(
                  color: p.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Scene.items[i].right ? p.line : p.coral,
                    width: Scene.items[i].right ? 1 : 2,
                  ),
                ),
                child: CustomPaint(
                  painter: _MiniPair(
                    p: p,
                    up: Scene.items[i].up,
                    right: Scene.items[i].right,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              const SizedBox(height: 6),
              Icon(
                Scene.items[i].right ? Ic.check : Ic.x,
                size: 16,
                color: Scene.items[i].right ? p.green : p.coral,
              ),
              Text('${i + 1}', maxLines: 1, style: _sans(12, p.muted)),
            ],
          ),
        ),
      ],
    ],
  );
}

class _MiniPair extends CustomPainter {
  _MiniPair({required this.p, required this.up, required this.right});
  final _P p;
  final bool up;
  final bool right;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    const step = 20.0;
    final rung = Paint()
      ..color = p.rung
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (final y in [mid - step, mid, mid + step]) {
      canvas.drawLine(Offset(7, y), Offset(size.width - 7, y), rung);
    }
    final x = size.width / 2;
    final a = Offset(x, mid);
    final b = Offset(x, mid + (up ? -step : step));
    final color = right ? p.ink : p.coral;
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = color
        ..strokeWidth = 2,
    );
    canvas.drawCircle(a, 4.5, Paint()..color = color);
    canvas.drawCircle(b, 4.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_MiniPair old) => true;
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.p,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
    required this.trailing,
  });
  final _P p;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: p.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: p.line),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: iconColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: _sans(16, p.ink, weight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(body, style: _sans(15, p.muted)),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    ),
  );
}

// -------------------------------------------------------------- Progress

class _Progress extends StatelessWidget {
  const _Progress(this.p);
  final _P p;

  @override
  Widget build(BuildContext context) => _TabPage(
    p: p,
    tab: 2,
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Gelişim', style: _serif(46, p.ink)),
          const SizedBox(height: 14),
          _Section(
            p: p,
            caps: 'PROGRAM',
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    _MiniProgramme(p: p),
                    const SizedBox(height: 4),
                    Text(
                      '1 / ${Scene.levelCount}',
                      style: _sans(12, p.muted, weight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Seviye ${Scene.level.number}',
                        style: _serif(30, p.ink),
                      ),
                      Text(
                        Scene.level.title,
                        style: _sans(15, p.muted, weight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${Scene.stepsDoneAfter}/${Scene.requiredSteps} '
                        'adım tamam',
                        style: _sans(15, p.ink, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          for (var i = 0; i < Scene.requiredSteps; i++)
                            Expanded(
                              child: Container(
                                height: 8,
                                margin: const EdgeInsets.only(right: 4),
                                decoration: BoxDecoration(
                                  color: i < Scene.stepsDoneAfter
                                      ? p.actionInk
                                      : p.rung,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Kontrole 1 adım: iki ayrı günde temiz.',
                        style: _sans(15, p.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            p: p,
            caps: 'ALIŞKANLIK',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 10,
                  children: [
                    Text(
                      '${Scene.streakAfter} gün',
                      style: _serif(36, p.ink, height: 1),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        'seri · bu hafta ${Scene.weekAnswers} cevap',
                        style: _sans(15, p.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Column(
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Scene.weekCounts[i] > 0
                                    ? p.actionInk
                                    : p.rung,
                                border: i == Scene.todayIndex
                                    ? Border.all(color: p.ink, width: 2)
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Scene.weekDays[i],
                              maxLines: 1,
                              style: _sans(12, p.muted),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            p: p,
            caps: 'DÖRT EKSEN',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < Scene.axes.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _AxisColumn(p: p, axis: Scene.axes[i]),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                for (final a in Scene.axes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${a.name}: ',
                            style: _sans(13, p.ink, weight: FontWeight.w700),
                          ),
                          TextSpan(text: a.reason, style: _sans(13, p.muted)),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  'Sayı yalnız ölçülünce görünür.',
                  style: _sans(13, p.muted, weight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.p, required this.caps, required this.child});
  final _P p;
  final String caps;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: p.card,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: p.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(caps, style: _caps(p.actionInk)),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );
}

/// The whole programme as a narrow ladder: 17 rungs, the learner's lit.
class _MiniProgramme extends StatelessWidget {
  const _MiniProgramme({required this.p});
  final _P p;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Seviye 1 / ${Scene.levelCount}',
    child: ExcludeSemantics(
      child: Container(
        width: 46,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          border: Border.symmetric(
            vertical: BorderSide(color: p.rungLine, width: 3),
          ),
        ),
        child: Column(
          children: [
            for (var n = Scene.levelCount; n >= 1; n--)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 2.5),
                height: n == 1 ? 6 : 4,
                width: n == 1 ? 40 : 30,
                decoration: BoxDecoration(
                  color: n == 1 ? p.actionInk : p.rung,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// An axis as an empty tube: dashed, no fill and no number until a value
/// is measured; its state in a word under the name.
class _AxisColumn extends StatelessWidget {
  const _AxisColumn({required this.p, required this.axis});
  final _P p;
  final ({String name, String status, String reason}) axis;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${axis.name}: ${axis.status}',
    child: ExcludeSemantics(
      child: Column(
        children: [
          CustomPaint(
            painter: _DashedBox(color: p.rungLine),
            child: SizedBox(
              height: 96,
              width: double.infinity,
              child: Center(child: Text('—', style: _serif(24, p.rungLine))),
            ),
          ),
          const SizedBox(height: 6),
          Text(axis.name, maxLines: 1, style: _serif(19, p.ink)),
          Text(
            axis.status,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _sans(12, p.muted, weight: FontWeight.w600),
          ),
        ],
      ),
    ),
  );
}

class _DashedBox extends CustomPainter {
  _DashedBox({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
      );
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBox old) => old.color != color;
}
