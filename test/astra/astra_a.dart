// ASTRA-01 direction A "Deste": today's sky language, matured. Today is a
// real deck (the front card and the edges of the cards behind it), every
// exercise sits in one shared frame (header with one counter, the stage,
// a fixed answer zone with one main action) and progress is told in clean
// days, not percentages. Prototype only: static screens drawn from Scene.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:resonia/trainer/ui/kit.dart' show Ic, TrainerPalette, trCaps;

import 'astra_scene.dart';

final astraA = AstraDirection(
  id: 'A',
  name: 'Deste',
  idea:
      'Bugünkü dil kalır: Bugün gerçek bir deste, her egzersiz aynı iskelet, '
      'ilerleme gün noktalarıyla.',
  screens: [
    (slug: 'bugun', label: 'Bugün', build: (b) => _look(b, const _Today())),
    (
      slug: 'egzersizler',
      label: 'Egzersizler',
      build: (b) => _look(b, const _Exercises()),
    ),
    (
      slug: 'dinle',
      label: 'Dinleme turu',
      build: (b) => _look(b, const _Listen()),
    ),
    (slug: 'alkis', label: 'Alkış turu', build: (b) => _look(b, const _Clap())),
    (slug: 'sonuc', label: 'Sonuç', build: (b) => _look(b, const _Result())),
    (
      slug: 'gelisim',
      label: 'Gelişim',
      build: (b) => _look(b, const _Progress()),
    ),
  ],
);

Widget _look(Brightness b, Widget child) => _Look(
  p: b == Brightness.dark ? TrainerPalette.dark : TrainerPalette.light,
  child: child,
);

/// The palette of this one picture. The board draws light and dark side by
/// side, so nothing reads the app's global tokens.
class _Look extends InheritedWidget {
  const _Look({required this.p, required super.child});
  final TrainerPalette p;

  static TrainerPalette of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Look>()!.p;

  @override
  bool updateShouldNotify(_Look old) => old.p != p;
}

/// DESIGN.md type, for one palette.
extension on TrainerPalette {
  TextStyle get tH1 => TextStyle(
    fontFamily: 'Manrope',
    fontSize: 30,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.5,
    color: ink,
  );
  TextStyle get tDisplay => TextStyle(
    fontFamily: 'Manrope',
    fontSize: 22,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.2,
    color: ink,
  );
  TextStyle get tSection => TextStyle(
    fontFamily: 'Manrope',
    fontSize: 16,
    fontWeight: FontWeight.w800,
    height: 1.3,
    letterSpacing: -0.3,
    color: ink,
  );
  TextStyle get tTitle => TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: ink,
  );
  TextStyle get tBody => TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: body,
  );
  TextStyle get tSmall => TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: muted,
  );
  TextStyle get tEyebrow => TextStyle(
    fontFamily: 'Inter',
    fontSize: 10,
    fontWeight: FontWeight.w800,
    height: 1.3,
    letterSpacing: 1.5,
    color: eyebrow,
  );
  TextStyle get tButton => TextStyle(
    fontFamily: 'Inter',
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: onSun,
  );
  TextStyle get tNumber => TextStyle(
    fontFamily: 'Manrope',
    fontSize: 26,
    fontWeight: FontWeight.w800,
    height: 1.1,
    color: ink,
  );
}

// ---------------------------------------------------------------------------
// Shared pieces: page, nav bar, buttons, cards, day dots, exercise frame.

/// A tab page: scrolls under large text; the floating nav bar stays put.
class _Page extends StatelessWidget {
  const _Page({required this.tab, required this.children});
  final int tab;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Scaffold(
      backgroundColor: p.canvas,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
      bottomNavigationBar: _NavBar(active: tab),
    );
  }
}

/// The floating white pill with the decided play key in its middle.
class _NavBar extends StatelessWidget {
  const _NavBar({required this.active});
  final int active;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    Widget item(int i, IconData icon, String label) {
      final on = i == active;
      final c = on ? p.primary : p.muted;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          label: label,
          excludeSemantics: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 32,
                decoration: BoxDecoration(
                  color: on ? p.navPill : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: c),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: c,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: p.line),
          ),
          child: Row(
            children: [
              item(0, Ic.house, 'Bugün'),
              item(1, Ic.layoutGrid, 'Egzersizler'),
              const _PlayKey(),
              item(2, Ic.chartNoAxesColumn, 'Gelişim'),
              item(3, Ic.user, 'Profil'),
            ],
          ),
        ),
      ),
    );
  }
}

/// The middle play key: it opens the front card of Today's deck.
class _PlayKey extends StatelessWidget {
  const _PlayKey();

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Semantics(
      button: true,
      label: 'Sıradaki adımı başlat',
      excludeSemantics: true,
      child: SizedBox(
        width: 68,
        height: 56,
        child: Center(
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [p.sun, p.limeShadow],
              ),
              boxShadow: [
                BoxShadow(
                  color: p.sun.withValues(alpha: 0.28),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(Ic.play, size: 24, color: p.onSun),
          ),
        ),
      ),
    );
  }
}

/// The round back key of pushed screens.
class _Back extends StatelessWidget {
  const _Back({this.icon});
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Semantics(
      button: true,
      label: icon == null ? 'Geri' : 'Kapat',
      excludeSemantics: true,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: p.card,
          shape: BoxShape.circle,
          border: Border.all(color: p.line),
        ),
        child: Icon(icon ?? Ic.arrowLeft, size: 20, color: p.ink),
      ),
    );
  }
}

/// The one blue action of a screen.
class _BigButton extends StatelessWidget {
  const _BigButton(this.label, {this.icon});
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [p.sun, p.limeShadow],
          ),
          boxShadow: [
            BoxShadow(
              color: p.sun.withValues(alpha: 0.16),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: p.onSun),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(label, textAlign: TextAlign.center, style: p.tButton),
            ),
          ],
        ),
      ),
    );
  }
}

/// A second action: selection-sky fill, never blue.
class _SoftButton extends StatelessWidget {
  const _SoftButton(this.label, {this.icon});
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: p.primarySoft,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: p.ink),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: p.tTitle.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A small play chip: hear something again, never counted.
class _HearChip extends StatelessWidget {
  const _HearChip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Semantics(
      button: true,
      label: '$label dinle',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: p.pillLine),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Ic.play, size: 15, color: p.primary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: p.tTitle.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A status card: flat, hairline, nothing to press.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.color, this.padding = 16});
  final Widget child;
  final Color? color;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: color ?? p.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color == null ? p.line : Colors.transparent),
      ),
      child: child,
    );
  }
}

/// A card that opens something: the same face on the 5 px deck ledge.
class _DeckCard extends StatelessWidget {
  const _DeckCard({required this.child, required this.label});
  final Widget child;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Semantics(
      button: true,
      label: label,
      child: Container(
        margin: const EdgeInsets.only(bottom: 5),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.line),
          boxShadow: [
            BoxShadow(color: p.cardShadow, offset: const Offset(0, 5)),
          ],
        ),
        child: child,
      ),
    );
  }
}

/// An eyebrow over a section title.
class _Head extends StatelessWidget {
  const _Head(this.eyebrow, this.title, {this.trailing});
  final String eyebrow;
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(trCaps(eyebrow), style: p.tEyebrow),
                const SizedBox(height: 4),
                Text(title, style: p.tSection),
              ],
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: p.tSmall.copyWith(
                color: p.body,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

/// Clean days of a step: filled dots for clean days, rings for the rest.
class _DayDots extends StatelessWidget {
  const _DayDots(this.done, {this.suffix});
  final int done;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    const total = Scene.cleanDaysNeeded;
    return Semantics(
      label: '$total günden $done günü temiz',
      excludeSemantics: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        runSpacing: 4,
        children: [
          for (var i = 0; i < total; i++)
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < done ? p.green : null,
                border: i < done
                    ? null
                    : Border.all(color: p.faint, width: 1.5),
              ),
            ),
          const SizedBox(width: 2),
          Text(
            '$done/$total gün${suffix ?? ''}',
            style: p.tSmall.copyWith(
              color: p.body,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// A neutral square with the step's action: listen, tap, sing, check.
class _ActionIcon extends StatelessWidget {
  const _ActionIcon(this.icon, {this.size = 40});
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: p.primarySoft,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, size: size * 0.5, color: p.primary),
    );
  }
}

IconData _soundIcon(StepSound s) => switch (s) {
  StepSound.twoNotes => Ic.ear,
  StepSound.beats => Ic.hand,
  StepSound.melody => Ic.music,
  StepSound.voice => Ic.micVocal,
  StepSound.check => Ic.flag,
};

/// The 17 levels in one strip; package boundaries are small gaps.
class _LevelMarks extends StatelessWidget {
  const _LevelMarks({this.onHero = false});
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    final groups = [for (final pkg in Scene.packages) pkg.levels.length];
    final marks = <Widget>[];
    var n = 0;
    for (var g = 0; g < groups.length; g++) {
      if (g > 0) marks.add(const SizedBox(width: 6));
      for (var i = 0; i < groups[g]; i++, n++) {
        if (i > 0) marks.add(const SizedBox(width: 3));
        final current = n == 0;
        marks.add(
          Expanded(
            child: Container(
              height: current ? 10 : 6,
              decoration: BoxDecoration(
                color: current ? p.primary : (onHero ? p.heroLine : p.line),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        );
      }
    }
    return Semantics(
      label: 'Seviye 1 / ${Scene.levelCount}',
      excludeSemantics: true,
      child: Row(children: marks),
    );
  }
}

/// The shared exercise frame: back, title and one counter on top, progress
/// under it, the stage in the middle (scrolls under large text) and a fixed
/// answer zone with one main action at the bottom.
class _ExerciseFrame extends StatelessWidget {
  const _ExerciseFrame({
    required this.title,
    required this.trailing,
    required this.progress,
    required this.stage,
    required this.answer,
    this.closing = false,
  });
  final String title;
  final Widget trailing;
  final Widget progress;
  final Widget stage;
  final Widget answer;
  final bool closing;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Scaffold(
      backgroundColor: p.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  _Back(icon: closing ? Ic.x : null),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: p.tSection,
                    ),
                  ),
                  const SizedBox(width: 12),
                  trailing,
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: progress,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: stage,
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: p.line)),
              ),
              child: answer,
            ),
          ],
        ),
      ),
    );
  }
}

/// The one counter of a round.
class _Counter extends StatelessWidget {
  const _Counter(this.text, {this.label});
  final String text;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Semantics(
      label: label ?? text,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: p.line),
        ),
        child: Text(
          text,
          style: p.tSection.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

/// Round progress in segments: orange only, as DESIGN.md wants.
class _Segments extends StatelessWidget {
  const _Segments({required this.total, required this.done, this.current});
  final int total;
  final int done;
  final int? current;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: i < done
                    ? p.orange
                    : i == current
                    ? p.orange.withValues(alpha: 0.45)
                    : p.orangeTrack,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 1 · Today: the deck.

class _Today extends StatelessWidget {
  const _Today();

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    final steps = Scene.todaySteps;
    final total = steps.fold<int>(0, (a, s) => a + s.minutes);
    return _Page(
      tab: 0,
      children: [
        Row(
          children: [
            Expanded(child: Text(trCaps(Scene.dateLabel), style: p.tEyebrow)),
            const _StreakChip(days: Scene.streakBefore),
            const SizedBox(width: 10),
            const _Bird(),
          ],
        ),
        const SizedBox(height: 4),
        Text('Bugün', style: p.tH1),
        const SizedBox(height: 2),
        Text(
          '${steps.length} adım · yaklaşık $total dk · '
          'günlük hedefin ${Scene.dailyMinutes} dk',
          style: p.tBody.copyWith(color: p.muted),
        ),
        const SizedBox(height: 18),
        const _Deck(),
        const _Head('Bugünün sırası', 'Üç adım, bu sırayla'),
        _Card(
          padding: 0,
          child: Column(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0) Divider(height: 1, color: p.line),
                _RouteRow(index: i, now: i == 0),
              ],
            ],
          ),
        ),
        const _Head('Bu hafta', 'Çalıştığın günler'),
        const _WeekDots(),
      ],
    );
  }
}

class _StreakChip extends StatelessWidget {
  const _StreakChip({required this.days});
  final int days;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Semantics(
      label: 'Seri $days gün',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: p.streak,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Ic.flame, size: 16, color: p.onStreak),
            const SizedBox(width: 4),
            Text(
              '$days gün',
              style: p.tTitle.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: p.onStreak,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The bird in a round frame; at most one per screen.
class _Bird extends StatelessWidget {
  const _Bird({this.asset = 'kitap', this.size = 44});
  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: p.primarySoft,
          border: Border.all(color: p.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset('assets/mascot/$asset.png', fit: BoxFit.cover),
      ),
    );
  }
}

/// The front card carries today's next step; the next two cards show their
/// edges below it, in order.
class _Deck extends StatelessWidget {
  const _Deck();

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    final steps = Scene.todaySteps;
    final peek = MediaQuery.textScalerOf(context).scale(12) * 1.4 + 16;
    Widget back(int i, double inset) => Container(
      margin: EdgeInsets.symmetric(horizontal: inset),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 7),
      alignment: Alignment.bottomLeft,
      decoration: BoxDecoration(
        color: p.deckTints[i],
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.line),
      ),
      child: Text(
        '${i + 1} · ${steps[i].title} · ${steps[i].minutes} dk',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: p.tSmall.copyWith(color: p.ink, fontWeight: FontWeight.w700),
      ),
    );
    return Semantics(
      label: 'Bugünün destesi: ${steps.length} kart',
      child: Stack(
        children: [
          Positioned.fill(top: 40, child: back(2, 24)),
          Positioned.fill(top: 20, bottom: peek, child: back(1, 12)),
          Padding(
            padding: EdgeInsets.only(bottom: peek * 2),
            child: const _FrontCard(),
          ),
        ],
      ),
    );
  }
}

class _FrontCard extends StatelessWidget {
  const _FrontCard();

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    final step = Scene.todaySteps.first;
    final soft = p.heroMuted;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _heroDecoration(p),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(trCaps('1 / 3 · ${step.kind}'), style: p.tEyebrow),
              ),
              Icon(Ic.clock, size: 14, color: soft),
              const SizedBox(width: 4),
              Text(
                '~${step.minutes} dk',
                style: p.tSmall.copyWith(
                  color: soft,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // What the step sounds like: two notes, the second hidden.
          _TwoNotes(color: p.onHero),
          const SizedBox(height: 12),
          Text(step.title, style: p.tDisplay.copyWith(color: p.onHero)),
          const SizedBox(height: 4),
          Text(step.note, style: p.tBody.copyWith(color: soft)),
          const SizedBox(height: 10),
          const _DayDots(1, suffix: ' · bugün ikinci tur'),
          const SizedBox(height: 18),
          const _BigButton('Başla', icon: Ic.play),
        ],
      ),
    );
  }
}

/// The one hero face of a screen: the 120° wash, its hairline, a soft drop.
BoxDecoration _heroDecoration(TrainerPalette p) => BoxDecoration(
  borderRadius: BorderRadius.circular(18),
  gradient: LinearGradient(
    begin: const Alignment(-1, -0.6),
    end: const Alignment(1, 0.6),
    colors: [p.heroFrom, p.heroTo],
  ),
  border: Border.all(color: p.heroLine),
  boxShadow: const [
    BoxShadow(
      color: Color(0x1F000000),
      blurRadius: 24,
      spreadRadius: -6,
      offset: Offset(0, 8),
    ),
  ],
);

/// A sound preview that never gives the answer away: the first note on a
/// staff, a ring with a question mark where the second one will sound.
class _TwoNotes extends StatelessWidget {
  const _TwoNotes({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 40,
      width: double.infinity,
      child: CustomPaint(painter: _TwoNotesPainter(color)),
    ),
  );
}

class _TwoNotesPainter extends CustomPainter {
  _TwoNotesPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final line = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..strokeWidth = 1;
    for (final dy in [-12.0, -6.0, 0.0, 6.0, 12.0]) {
      canvas.drawLine(Offset(0, mid + dy), Offset(size.width, mid + dy), line);
    }
    canvas.save();
    canvas.translate(size.width * 0.28, mid);
    canvas.rotate(-0.35);
    canvas.drawOval(
      const Rect.fromLTWH(-7, -5, 14, 10),
      Paint()..color = color,
    );
    canvas.restore();
    canvas.drawCircle(
      Offset(size.width * 0.62, mid),
      9,
      Paint()
        ..color = color.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: '?',
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: color.withValues(alpha: 0.75),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(size.width * 0.62 - tp.width / 2, mid - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(_TwoNotesPainter old) => old.color != color;
}

class _RouteRow extends StatelessWidget {
  const _RouteRow({required this.index, required this.now});
  final int index;
  final bool now;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    final s = Scene.todaySteps[index];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: now ? p.sun : null,
              border: now ? null : Border.all(color: p.pillLine, width: 1.5),
            ),
            child: Text(
              '${index + 1}',
              style: p.tTitle.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: now ? p.onSun : p.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.title, style: p.tTitle),
                Text(
                  now ? 'Şimdi · ${s.note}' : 'Sırada · ${s.note}',
                  style: p.tSmall.copyWith(
                    color: now ? p.primary : p.muted,
                    fontWeight: now ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${s.minutes} dk',
            style: p.tSmall.copyWith(
              color: p.body,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Seven days, Monday first: practised days filled, today ringed in ink.
class _WeekDots extends StatelessWidget {
  const _WeekDots({this.after = false});

  /// Drawn after today's session: today counts as practised.
  final bool after;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    final streak = after ? Scene.streakAfter : Scene.streakBefore;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        Scene.weekDays[i],
                        style: p.tSmall.copyWith(
                          color: i == Scene.todayIndex ? p.ink : p.muted,
                          fontWeight: i == Scene.todayIndex
                              ? FontWeight.w800
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _dayDot(p, i),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            after
                ? 'Seri $streak gün · bu hafta 2 çalışma günü'
                : 'Seri $streak gün · bugün çalışınca ${streak + 1} olur',
            style: p.tBody,
          ),
        ],
      ),
    );
  }

  Widget _dayDot(TrainerPalette p, int i) {
    final today = i == Scene.todayIndex;
    final practised = Scene.weekCounts[i] > 0 && (!today || after);
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: practised ? p.sun : null,
        border: practised
            ? (today ? Border.all(color: p.ink, width: 2) : null)
            : Border.all(color: today ? p.ink : p.line, width: today ? 2 : 1.5),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2 · Exercises: my programme, with the way to free practice beside it.

class _Exercises extends StatelessWidget {
  const _Exercises();

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    final steps = Scene.steps;
    return _Page(
      tab: 1,
      children: [
        Text(trCaps('Çalışma'), style: p.tEyebrow),
        const SizedBox(height: 4),
        Text('Egzersizler', style: p.tH1),
        const SizedBox(height: 14),
        const _ProgrammeSwitch(),
        const SizedBox(height: 14),
        _DeckCard(
          label: 'Programın haritası',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(trCaps(Scene.package.title), style: p.tEyebrow),
                  ),
                  Text(
                    'Harita',
                    style: p.tSmall.copyWith(
                      color: p.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Icon(Ic.chevronRight, size: 16, color: p.primary),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Seviye 1 / ${Scene.levelCount} · ${Scene.level.title}',
                style: p.tSection,
              ),
              const SizedBox(height: 4),
              Text(Scene.level.goal, style: p.tSmall.copyWith(color: p.body)),
              const SizedBox(height: 14),
              const _LevelMarks(),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: Text('Şu an', style: p.tSmall)),
                  Text('Seviye ${Scene.levelCount}', style: p.tSmall),
                ],
              ),
            ],
          ),
        ),
        const _Head(
          'Seviye 1',
          'Adımlar',
          trailing: '0/${Scene.requiredSteps} tamam',
        ),
        _Card(
          padding: 0,
          child: Column(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0) Divider(height: 1, color: p.line),
                _StepRow(steps[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// "Programım | Serbest çalışma": the catalogue stays one tap away while
/// the programme is on.
class _ProgrammeSwitch extends StatelessWidget {
  const _ProgrammeSwitch();

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    Widget seg(String label, bool on) => Expanded(
      child: Semantics(
        button: true,
        selected: on,
        label: label,
        excludeSemantics: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: on ? p.navPill : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: p.tTitle.copyWith(
              fontWeight: FontWeight.w700,
              color: on ? p.primary : p.body,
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

class _StepRow extends StatelessWidget {
  const _StepRow(this.step);
  final SceneStep step;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    final locked = step.state == SceneStepState.locked;
    final Widget status = switch (step.state) {
      SceneStepState.cleanOnce => const _DayDots(
        1,
        suffix: ' · bugün ikinci tur',
      ),
      SceneStepState.next => Text(
        'Sıradaki',
        style: p.tSmall.copyWith(color: p.primary, fontWeight: FontWeight.w700),
      ),
      SceneStepState.notStarted => Text('Başlanmadı', style: p.tSmall),
      SceneStepState.optional => Text(
        'Söyleme · puansız · isteğe bağlı',
        style: p.tSmall,
      ),
      SceneStepState.locked => Text(
        '${Scene.checkNeeds} adım iki ayrı günde temiz olunca açılır · '
        '0/${Scene.checkNeeds}',
        style: p.tSmall,
      ),
    };
    return Semantics(
      button: !locked,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _ActionIcon(_soundIcon(step.sound)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: p.tTitle.copyWith(color: locked ? p.body : p.ink),
                  ),
                  const SizedBox(height: 3),
                  status,
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              locked ? Ic.lock : Ic.chevronRight,
              size: 18,
              color: locked ? p.faint : p.muted,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3 · Listening round: item 4 answered wrong, the unscored comparison open.

class _Listen extends StatelessWidget {
  const _Listen();

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return _ExerciseFrame(
      title: Scene.listenTitle,
      trailing: const _Counter(
        '${Scene.listenItem}/${Scene.listenItems}',
        label: 'Soru ${Scene.listenItem} / ${Scene.listenItems}',
      ),
      progress: const _Segments(
        total: Scene.listenItems,
        done: Scene.listenItem - 1,
        current: Scene.listenItem - 1,
      ),
      stage: Column(
        children: [
          Text(
            Scene.listenPrompt,
            textAlign: TextAlign.center,
            style: p.tDisplay,
          ),
          const SizedBox(height: 20),
          const _Disc(),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            children: [
              Icon(Ic.circleCheck, size: 18, color: p.green),
              Text(
                'Doğrusu: ${Scene.optionDown}',
                style: p.tTitle.copyWith(
                  fontWeight: FontWeight.w800,
                  color: p.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [_HearChip('Doğrusu'), _HearChip('Seçtiğin')],
          ),
          const SizedBox(height: 8),
          Text(
            'İkisini arka arkaya dinle. Karşılaştırma sayılmaz.',
            textAlign: TextAlign.center,
            style: p.tSmall,
          ),
        ],
      ),
      answer: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Option(
                  label: Scene.optionUp,
                  up: true,
                  state: _Opt.wrong,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _Option(
                  label: Scene.optionDown,
                  up: false,
                  state: _Opt.right,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          _BigButton('Sonraki', icon: Ic.arrowRight),
        ],
      ),
    );
  }
}

enum _Opt { wrong, right }

/// An answer option: state by border and fill, never a shadow.
class _Option extends StatelessWidget {
  const _Option({required this.label, required this.up, required this.state});
  final String label;
  final bool up;
  final _Opt state;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    final wrong = state == _Opt.wrong;
    final fill = wrong ? p.coralSoft : p.greenSoft;
    final edge = wrong ? p.coral : p.green;
    final ink = wrong ? p.coralDeep : p.green;
    return Semantics(
      button: true,
      label: wrong ? '$label, senin cevabın, yanlış' : '$label, doğru cevap',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 92),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: edge, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(up ? Ic.trendingUp : Ic.trendingDown, size: 26, color: ink),
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                Icon(wrong ? Ic.circleX : Ic.circleCheck, size: 18, color: ink),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: p.tTitle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The listening disc: a glass bubble, a ring that has run the sound's
/// length, a blue sphere with its highlight. After an answer it replays
/// the item, uncounted.
class _Disc extends StatelessWidget {
  const _Disc();

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    const size = 168.0;
    const core = 108.0;
    return Semantics(
      button: true,
      label: 'Soruyu tekrar dinle, sayılmaz',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [p.card, p.primarySoft.withValues(alpha: 0.6)],
                ),
                border: Border.all(color: p.line),
              ),
            ),
            CustomPaint(
              size: const Size.square(size),
              painter: _RingPainter(track: p.orangeTrack, fill: p.primary),
            ),
            Container(
              width: core,
              height: core,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.35, -0.45),
                  radius: 0.95,
                  colors: [
                    Color.lerp(p.sun, Colors.white, 0.35)!,
                    p.sun,
                    p.limeShadow,
                  ],
                  stops: const [0, 0.55, 1],
                ),
                boxShadow: [
                  BoxShadow(
                    color: p.sun.withValues(alpha: 0.3),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(Ic.rotateCcw, size: 38, color: p.onSun),
            ),
            Positioned(
              top: size / 2 - core / 2 + 12,
              left: size / 2 - core / 2 + 20,
              child: Container(
                width: 34,
                height: 16,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.white.withValues(alpha: 0.35),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.track, required this.fill});
  final Color track;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.width / 2 - 12,
    );
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * 0.999,
      false,
      Paint()
        ..color = fill
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 5,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.track != track || old.fill != fill;
}

// ---------------------------------------------------------------------------
// 4 · Clap round: the same frame; the learner's turn, two claps heard.

class _Clap extends StatelessWidget {
  const _Clap();

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    final r = Scene.clap;
    return _ExerciseFrame(
      title: 'Alkışla ritim',
      trailing: const _TurnChip(),
      progress: const _Phases(current: 2),
      stage: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            decoration: BoxDecoration(
              color: p.deckTints[0],
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Text(r.title, style: p.tSection),
                    Text(
                      '${r.beats.length} alkış · ${r.bpm.round()} BPM',
                      style: p.tSmall.copyWith(
                        color: p.body,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const _Lane(label: 'Örnek', reference: true),
                const SizedBox(height: 10),
                const _Lane(label: 'Sen', reference: false),
                const SizedBox(height: 18),
                const _Pulse(),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Card(
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.coral,
                  ),
                  child: const Icon(Ic.mic, size: 22, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mikrofon açık · ${Scene.clapsHeard}/'
                        '${r.beats.length} alkış duyuldu',
                        style: p.tTitle,
                      ),
                      Text('Telefonu önüne koy, net alkışla.', style: p.tSmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(Ic.info, size: 14, color: p.faint),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Örnek gösterim · mikrofon ölçümü cihazda doğrulanmadı',
                  style: p.tSmall,
                ),
              ),
            ],
          ),
        ],
      ),
      answer: const _SoftButton('Durdur', icon: Ic.circleStop),
    );
  }
}

/// "Your turn" in the microphone's colour: coral means the mic is on.
class _TurnChip extends StatelessWidget {
  const _TurnChip();

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Semantics(
      label: 'Sıra sende, mikrofon açık',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: p.coralSoft,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(shape: BoxShape.circle, color: p.coral),
            ),
            const SizedBox(width: 6),
            Text(
              'Sıra sende',
              style: p.tTitle.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: p.coralDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The clap phases as equal pills (DESIGN-42): done sky with a tick, now
/// blue, to come white.
class _Phases extends StatelessWidget {
  const _Phases({required this.current});
  final int current;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    const names = ['Dinle', 'Say', 'Alkışla'];
    return Row(
      children: [
        for (var i = 0; i < names.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 36),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: BoxDecoration(
                color: i == current
                    ? p.sun
                    : i < current
                    ? p.navPill
                    : p.card,
                borderRadius: BorderRadius.circular(99),
                border: i > current ? Border.all(color: p.line) : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (i < current) ...[
                    Icon(Ic.check, size: 14, color: p.primary),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(
                      names[i],
                      textAlign: TextAlign.center,
                      style: p.tSmall.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: i == current
                            ? p.onSun
                            : i < current
                            ? p.primary
                            : p.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// One lane of the clap stage: the example's beats or the claps heard.
class _Lane extends StatelessWidget {
  const _Lane({required this.label, required this.reference});
  final String label;
  final bool reference;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Row(
      children: [
        SizedBox(
          width: 56,
          child: Text(
            label,
            style: p.tSmall.copyWith(color: p.ink, fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: SizedBox(
            height: 34,
            child: CustomPaint(
              painter: _LanePainter(
                reference: reference,
                line: p.line,
                dot: p.primary,
                heard: p.ink,
                waiting: p.faint,
                head: p.orange,
                card: p.card,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LanePainter extends CustomPainter {
  _LanePainter({
    required this.reference,
    required this.line,
    required this.dot,
    required this.heard,
    required this.waiting,
    required this.head,
    required this.card,
  });
  final bool reference;
  final Color line;
  final Color dot;
  final Color heard;
  final Color waiting;
  final Color head;
  final Color card;

  @override
  void paint(Canvas canvas, Size size) {
    final beats = Scene.clap.beats;
    final msPerBeat = 60000 / Scene.clap.bpm;
    final mid = size.height / 2;
    final span = math.max(1.0, beats.last - beats.first);
    final usable = size.width - 40;
    double x(double beat) => 20 + (beat - beats.first) / span * usable;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(17)),
      Paint()..color = card,
    );
    canvas.drawLine(
      Offset(12, mid),
      Offset(size.width - 12, mid),
      Paint()
        ..color = line
        ..strokeWidth = 2,
    );
    for (var i = 0; i < beats.length; i++) {
      final at = x(beats[i]);
      if (reference) {
        canvas.drawCircle(Offset(at, mid), 7, Paint()..color = dot);
      } else if (i < Scene.clapsHeard) {
        final off = Scene.clapOffsetsMs[i] / msPerBeat / span * usable;
        canvas.drawLine(
          Offset(at, mid - 11),
          Offset(at, mid + 11),
          Paint()
            ..color = waiting
            ..strokeWidth = 1.5,
        );
        canvas.drawCircle(Offset(at + off, mid), 6, Paint()..color = heard);
      } else {
        canvas.drawCircle(
          Offset(at, mid),
          6,
          Paint()
            ..color = waiting
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }
    // The playhead, between the second and the third beat.
    final ph = x(beats[1]) + (x(beats[2]) - x(beats[1])) * 0.45;
    canvas.drawLine(
      Offset(ph, 3),
      Offset(ph, size.height - 3),
      Paint()
        ..color = head
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_LanePainter old) => false;
}

/// The count, big: beats heard, the beat now, the beats to come.
class _Pulse extends StatelessWidget {
  const _Pulse();

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    final n = Scene.clap.beats.length;
    return Semantics(
      label: 'Vuruş ${Scene.clapsHeard + 1} / $n',
      excludeSemantics: true,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          for (var i = 0; i < n; i++)
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < Scene.clapsHeard ? p.ink : p.card,
                border: i == Scene.clapsHeard
                    ? Border.all(color: p.orange, width: 3)
                    : i > Scene.clapsHeard
                    ? Border.all(color: p.line, width: 1.5)
                    : null,
              ),
              child: FittedBox(
                child: Text(
                  '${i + 1}',
                  style: p.tSection.copyWith(
                    color: i < Scene.clapsHeard ? p.canvas : p.ink,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5 · Result: one big number, the second clean day, what slipped.

class _Result extends StatelessWidget {
  const _Result();

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return _ExerciseFrame(
      closing: true,
      title: Scene.listenTitle,
      trailing: const _Counter(
        '${Scene.listenItems}/${Scene.listenItems}',
        label: 'Tur bitti',
      ),
      progress: const _Segments(
        total: Scene.listenItems,
        done: Scene.listenItems,
      ),
      stage: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Semantics(
                  label:
                      '${Scene.listenItems} sorudan '
                      '${Scene.resultRight} doğru',
                  excludeSemantics: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${Scene.resultRight}/${Scene.listenItems}',
                        style: p.tH1.copyWith(fontSize: 64, height: 1),
                      ),
                      const SizedBox(height: 4),
                      Text('doğru', style: p.tBody),
                    ],
                  ),
                ),
              ),
              const _Bird(asset: 'kupa', size: 84),
            ],
          ),
          const SizedBox(height: 14),
          const _ItemStrip(),
          const SizedBox(height: 16),
          _Card(
            color: p.greenSoft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Ic.circleCheckFilled, size: 24, color: p.green),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Adım tamam: iki ayrı günde temiz',
                        style: p.tSection.copyWith(color: p.green),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Dün 7/8, bugün 7/8. Turda bir hata hakkın vardı.',
                        style: p.tBody.copyWith(color: p.ink),
                      ),
                      const SizedBox(height: 8),
                      const _DayDots(2),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Ic.flag, size: 18, color: p.primary),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Seviye 1 kontrolü', style: p.tTitle)),
                    Text(
                      '${Scene.stepsDoneAfter}/${Scene.checkNeeds} adım',
                      style: p.tSmall.copyWith(
                        color: p.body,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const _Segments(
                  total: Scene.checkNeeds,
                  done: Scene.stepsDoneAfter,
                ),
                const SizedBox(height: 8),
                Text(
                  'Bir adım daha iki ayrı günde temiz olunca kontrol açılır.',
                  style: p.tSmall.copyWith(color: p.body),
                ),
              ],
            ),
          ),
          const _Head('Bu turda', 'Kaçan soru'),
          _Card(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.coralSoft,
                  ),
                  child: Text(
                    '${Scene.wrongItem}',
                    style: p.tTitle.copyWith(
                      fontWeight: FontWeight.w800,
                      color: p.coralDeep,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pes çaldı, sen tiz dedin.',
                        style: p.tBody.copyWith(color: p.ink),
                      ),
                      const SizedBox(height: 8),
                      const _HearChip('İkisini karşılaştır'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      answer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _BigButton(
            'Sıradaki: ${Scene.nextAfterResult}',
            icon: Ic.lungs,
          ),
          const SizedBox(height: 4),
          Semantics(
            button: true,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              alignment: Alignment.center,
              child: Text(
                'Bir tur daha',
                style: p.tBody.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The round's items in order: a tick or a cross, each in its one meaning.
class _ItemStrip extends StatelessWidget {
  const _ItemStrip();

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Semantics(
      label: '${Scene.wrongItem}. soru yanlış, diğerleri doğru',
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < Scene.items.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Container(
                height: 30,
                decoration: BoxDecoration(
                  color: Scene.items[i].right ? p.greenSoft : p.coralSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Scene.items[i].right ? Ic.check : Ic.x,
                  size: 16,
                  color: Scene.items[i].right ? p.green : p.coralDeep,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6 · Progress: the programme first, then habit, then four honest axes.

class _Progress extends StatelessWidget {
  const _Progress();

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return _Page(
      tab: 2,
      children: [
        Text(trCaps('Çalışmaların'), style: p.tEyebrow),
        const SizedBox(height: 4),
        Text('Gelişim', style: p.tH1),
        const SizedBox(height: 16),
        const _ProgrammeHero(),
        const _Head('Alışkanlık', 'Bu hafta'),
        const Row(
          children: [
            Expanded(
              child: _Stat(
                icon: Ic.flame,
                value: '${Scene.streakAfter}',
                unit: 'gün seri',
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _Stat(
                icon: Ic.circleCheck,
                value: '${Scene.weekAnswers + 8}',
                unit: 'cevap',
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _Stat(icon: Ic.calendar, value: '2', unit: 'çalışma günü'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const _WeekDots(after: true),
        const _Head('Beceriler', 'Dört eksen'),
        const _Axes(),
        const SizedBox(height: 10),
        Text(
          'Eksenler tek puana çevrilmez. Ölçülmeyen değer boş kalır; '
          'sayı yalnız ölçümden gelir.',
          style: p.tSmall,
        ),
      ],
    );
  }
}

/// The programme as the page's one hero card.
class _ProgrammeHero extends StatelessWidget {
  const _ProgrammeHero();

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    final soft = p.heroMuted;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _heroDecoration(p),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(trCaps('Program · ${Scene.package.title}'), style: p.tEyebrow),
          const SizedBox(height: 6),
          Text(
            'Seviye 1 · ${Scene.level.title}',
            style: p.tDisplay.copyWith(color: p.onHero),
          ),
          const SizedBox(height: 14),
          const _LevelMarks(onHero: true),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < Scene.requiredSteps; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: i < Scene.stepsDoneAfter ? p.green : p.heroLine,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${Scene.stepsDoneAfter}/${Scene.requiredSteps} adım tamam',
            style: p.tTitle.copyWith(color: p.onHero),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Icon(Ic.flag, size: 14, color: soft),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Seviye kontrolüne 1 adım kaldı',
                  style: p.tSmall.copyWith(color: soft),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.unit});
  final IconData icon;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    return Semantics(
      label: '$value $unit',
      excludeSemantics: true,
      child: _Card(
        padding: 14,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: p.primary),
            const SizedBox(height: 8),
            Text(value, style: p.tNumber),
            Text(unit, style: p.tSmall.copyWith(color: p.body)),
          ],
        ),
      ),
    );
  }
}

/// Four axes, each with its own reason for having no number yet. One column
/// on a narrow phone or with large text.
class _Axes extends StatelessWidget {
  const _Axes();

  @override
  Widget build(BuildContext context) {
    const icons = [Ic.ear, Ic.hand, Ic.repeat, Ic.micVocal];
    final cards = [
      for (var i = 0; i < Scene.axes.length; i++)
        _AxisCard(icon: icons[i], index: i),
    ];
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < 330 || scale > 1.3) {
          return Column(
            children: [
              for (final c in cards) ...[c, const SizedBox(height: 10)],
            ],
          );
        }
        Widget pair(int a) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cards[a]),
              const SizedBox(width: 10),
              Expanded(child: cards[a + 1]),
            ],
          ),
        );
        return Column(children: [pair(0), const SizedBox(height: 10), pair(2)]);
      },
    );
  }
}

class _AxisCard extends StatelessWidget {
  const _AxisCard({required this.icon, required this.index});
  final IconData icon;
  final int index;

  @override
  Widget build(BuildContext context) {
    final p = _Look.of(context);
    final a = Scene.axes[index];
    return Semantics(
      label: '${a.name}: ${a.status}. ${a.reason}',
      excludeSemantics: true,
      child: _Card(
        padding: 14,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _ActionIcon(icon, size: 34),
                const SizedBox(width: 10),
                Expanded(child: Text(a.name, style: p.tSection)),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: p.pillLine),
              ),
              child: Text(
                a.status,
                style: p.tSmall.copyWith(
                  color: p.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(a.reason, style: p.tSmall.copyWith(color: p.body)),
          ],
        ),
      ),
    );
  }
}
