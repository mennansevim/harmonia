import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/resonia_theme.dart';
import '../../domain/lang.dart';
import '../app/scope.dart';
import '../state/trainer_store.dart';
import '../ui/kit.dart';
import 'exercise_catalog.dart';

/// DESIGN-EX10 choice (user, 2026-11-28): the Exercises tab takes study 08's
/// header (blue greeting, week strip card) and study 07's lower part
/// (category squares, list rows).

const _trDays = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
const _enDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _trMonths = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', //
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];
const _enMonths = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// Blue greeting with a coral circle, and a white card holding the month
/// and this week (Monday first). Today is filled; a day with stored
/// practice sessions gets a dot. Nothing else is claimed about a day.
class WeekHeader extends StatelessWidget {
  const WeekHeader({super.key, this.trailing, this.leading});

  /// Top-right control on the blue (profile button).
  final Widget? trailing;

  /// Top-left control on the blue (back button when pushed).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final now = store.now;
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final stage = TC.primary;
    final onStage = TC.contrastOn(stage);
    final top = MediaQuery.paddingOf(context).top;
    // Status bar glyphs sit on the blue: light on a dark blue, dark on the
    // pale blue of the dark palette.
    final light = onStage.computeLuminance() > 0.5;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (light ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: Stack(
        key: const Key('lib_week_header'),
        children: [
          // The blue ends halfway down the week card.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: 58,
            child: ClipRect(
              child: ColoredBox(
                color: stage,
                child: Stack(
                  children: [
                    Positioned(
                      right: -60,
                      top: -50,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          color: TC.coral,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, top + 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 48,
                  child: Row(children: [?leading, const Spacer(), ?trailing]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 22),
                  child: Semantics(
                    header: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Merhaba,', 'Hello,'),
                          style: TT.h1.copyWith(color: onStage, fontSize: 36),
                        ),
                        Text(
                          tr('bugün ne çalışalım?', 'what shall we practise?'),
                          style: TT.h2.copyWith(color: onStage),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(6, 14, 6, 12),
                  decoration: BoxDecoration(
                    color: TC.card,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: TC.cardShadow,
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        tr(_trMonths[now.month - 1], _enMonths[now.month - 1]),
                        style: TT.title.copyWith(color: TC.primary),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (var i = 0; i < 7; i++)
                            Expanded(
                              child: _Day(
                                name: tr(_trDays[i], _enDays[i]),
                                day: monday.add(Duration(days: i)),
                                today: i == today.weekday - 1,
                                practised:
                                    (store
                                            .days[dayKey(
                                              monday.add(Duration(days: i)),
                                            )]
                                            ?.sessions ??
                                        0) >
                                    0,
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
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.name,
    required this.day,
    required this.today,
    required this.practised,
  });
  final String name;
  final DateTime day;
  final bool today;
  final bool practised;
  @override
  Widget build(BuildContext context) {
    final fg = today ? TC.contrastOn(TC.primary) : TC.primary;
    return Semantics(
      label:
          '$name ${day.day}'
          '${today ? tr(', bugün', ', today') : ''}'
          '${practised ? tr(', çalışıldı', ', practised') : ''}',
      child: ExcludeSemantics(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: today ? TC.primary : null,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            children: [
              FittedBox(
                child: Text(
                  name,
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                child: Text(
                  '${day.day}',
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: practised
                      ? (today ? fg : TC.coral)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A coloured category square with quiet geometric marks; keys stay
/// `cat_<area>`.
class CategorySquare extends StatelessWidget {
  const CategorySquare({
    super.key,
    required this.area,
    required this.index,
    required this.selected,
    required this.onTap,
  });
  final ExerciseArea area;
  final int index;
  final bool selected;
  final VoidCallback onTap;

  static IconData iconOf(ExerciseArea area) => switch (area) {
    ExerciseArea.all => Ic.layoutGrid,
    ExerciseArea.ear => Ic.ear,
    ExerciseArea.rhythm => Ic.timer,
    ExerciseArea.voice => Ic.mic,
    ExerciseArea.exam => Ic.graduationCap,
  };

  @override
  Widget build(BuildContext context) {
    final face = stageFaces[index % 4];
    final ink = TC.contrastOn(face);
    final label = area == ExerciseArea.all ? tr('Hepsi', 'All') : area.label;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: onTap,
      child: Material(
        key: Key('cat_${area.name}'),
        color: face,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: selected
              ? BorderSide(color: TC.ink, width: 1.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            tapHaptic(context);
            onTap();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72, minWidth: 72),
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _Pattern(TC.ink, index)),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(iconOf(area), color: ink, size: 22),
                          const SizedBox(height: 4),
                          FittedBox(
                            child: Text(
                              label,
                              style: TextStyle(
                                color: ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (selected)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Icon(Ic.circleCheckFilled, color: ink, size: 16),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pattern extends CustomPainter {
  _Pattern(this.ink, this.seed);
  final Color ink;
  final int seed;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      Offset(size.width * (seed.isEven ? 0.02 : 0.98), size.height * 0.98),
      size.width * 0.24,
      Paint()..color = ink.withValues(alpha: 0.22),
    );
    final stripe = Paint()
      ..color = const Color(0x66FFFFFF)
      ..strokeWidth = 2;
    for (var i = 0; i < 4; i++) {
      final d = i * 7.0;
      canvas.drawLine(Offset(d, 0), Offset(0, d), stripe);
    }
  }

  @override
  bool shouldRepaint(_Pattern old) => old.ink != ink || old.seed != seed;
}

/// One list row of the tab: a tinted icon square, title, one line, an
/// optional status tag or eyebrow, and a chevron.
class ExerciseRow extends StatelessWidget {
  const ExerciseRow({
    super.key,
    required this.icon,
    required this.fill,
    required this.ink,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.tag,
    this.eyebrow,
    this.progress,
    this.face,
    this.trailing,
  });

  factory ExerciseRow.entry(ExerciseEntry e) {
    final (fill, ink) = e.skill != null
        ? skillTone(e.skill!)
        : _areaTone(e.category);
    return ExerciseRow(
      key: e.key,
      icon: e.icon,
      fill: fill,
      ink: ink,
      title: e.title,
      subtitle: e.subtitle,
      tag: e.tag,
      progress: e.progress,
      onTap: e.onTap,
    );
  }

  final IconData icon;
  final Color fill;
  final Color ink;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final String? tag;
  final String? eyebrow;
  final double? progress;

  /// Row background; null is the card colour.
  final Color? face;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: face ?? TC.card,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                tapHaptic(context);
                onTap!();
              },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: ink, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (eyebrow != null) Text(eyebrow!, style: TT.heroCaps),
                    Text(title, style: TT.title),
                    Text(subtitle, style: TT.small),
                    if (progress != null) ...[
                      const SizedBox(height: 6),
                      ProgressBar(
                        value: progress!,
                        color: TC.primary,
                        track: TC.line,
                        height: 4,
                      ),
                    ],
                    if (tag != null) ...[
                      const SizedBox(height: 6),
                      Tag(tag!, color: TC.koro),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing ?? Icon(Ic.chevronRight, color: TC.muted, size: 18),
            ],
          ),
        ),
      ),
    ),
  );
}

/// ENVATO-ADAPT-01: one area of the Exercises tab as a round, tinted
/// button with its name and how many exercises it holds; keys stay
/// `cat_<area>`. The selected one carries a primary ring.
class AreaCircle extends StatelessWidget {
  const AreaCircle({
    super.key,
    required this.area,
    required this.count,
    required this.selected,
    required this.onTap,
  });
  final ExerciseArea area;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (fill, ink) = _areaTone(area);
    return Semantics(
      button: true,
      selected: selected,
      label: tr(
        '${area.label}, $count egzersiz',
        '${area.label}, $count exercises',
      ),
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: onTap,
      child: InkWell(
        key: Key('cat_${area.name}'),
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          tapHaptic(context);
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: ResoniaMotion.quick,
                width: 58,
                height: 58,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? TC.primary : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: fill,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: TC.cardShadow,
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    CategorySquare.iconOf(area),
                    color: ink,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  area.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? TC.primary : TC.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text('$count', style: TT.small),
            ],
          ),
        ),
      ),
    );
  }
}

(Color, Color) _areaTone(ExerciseArea area) => switch (area) {
  ExerciseArea.rhythm => (TC.coralSoft, TC.coralDeep),
  ExerciseArea.voice => (TC.greenSoft, TC.green),
  ExerciseArea.exam => (TC.warnSoft, TC.warn),
  _ => (TC.primarySoft, TC.primary),
};

/// The faces of the coloured squares, in order; each holds white (light
/// palette) or navy (dark palette) text at 4.5:1.
List<Color> get stageFaces => [
  TC.primary,
  TC.coralDeep,
  TC.green,
  TC.warn,
  TC.magenta,
];

/// A coloured square like [CategorySquare] that carries a little more: a
/// title, one detail line and an optional figure (Today's quick exercises).
class StageSquare extends StatelessWidget {
  const StageSquare({
    super.key,
    required this.index,
    required this.icon,
    required this.title,
    required this.onTap,
    this.detail,
    this.figure,
    this.figureKey,
  });
  final int index;
  final IconData icon;
  final String title;
  final String? detail;
  final String? figure;
  final Key? figureKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final face = stageFaces[index % stageFaces.length];
    final ink = TC.contrastOn(face);
    return Semantics(
      button: true,
      label: [title, ?detail, ?figure].join(' · '),
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: onTap,
      child: Material(
        color: face,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            tapHaptic(context);
            onTap();
          },
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _Pattern(TC.ink, index)),
              ),
              Padding(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: ink, size: 24),
                    const SizedBox(height: 22),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (detail != null)
                      Text(
                        detail!,
                        style: TextStyle(
                          color: ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (figure != null)
                      Text(
                        figure!,
                        key: figureKey,
                        style: TextStyle(
                          color: ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
