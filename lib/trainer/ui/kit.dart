import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../../app/theme/resonia_theme.dart';
import '../../domain/lang.dart';
import '../domain/trainers.dart';
import 'motion.dart';

/// The design's line icons, at the thin stroke its Figma frames use.
typedef Ic = LucideIcons300;

/// Vocalart visual system, "card deck" (DESIGN-16, user decision
/// 2026-11-16): warm cream canvas, white cards, vivid purple heroes, sunny
/// yellow calls to action, orange progress, and heavy rounded Manrope
/// headings. Every sound is a card: a card you can press stands on a hard
/// sand shadow and sinks when pressed ([DeckCard]).
///
/// Each colour has one job; the rules and the screens that still break them
/// are in docs/DESIGN_LANGUAGE.md. Read it before adding a colour.
///
/// Some names predate the palette: `lime*` is now the sunny yellow and
/// [TT.serifTitle] is Manrope. They are kept to avoid a wide rename.
abstract final class TC {
  /// One vivid purple for fills, text and icons; it keeps 4.5:1 on the
  /// cream canvas, white cards and [primarySoft].
  static const primary = Color(0xFF6C3BFF);
  static const primaryFill = Color(0xFF6C3BFF);
  static const primaryDeep = Color(0xFF3A1FA8);
  static const primarySoft = Color(0xFFEDE6FF);
  static const koro = primary;

  /// Sunny yellow: the primary call to action and the highlight on a hero.
  /// Always carries ink, never white.
  static const sun = Color(0xFFFFE14D);
  static const onSun = Color(0xFF2B1B4B);
  static const limeShadow = Color(0xFFD9B81F);
  static const limeSoft = Color(0xFFFFF6C9);
  static const limeDeep = Color(0xFF7A5B00);

  /// Coral: microphone, range and choir accents. The fill carries white
  /// glyphs only; [coralDeep] is its text colour.
  static const coral = Color(0xFFFF6259);
  static const coralDeep = Color(0xFFB63E38);
  static const coralSoft = Color(0xFFFFE3DF);
  static const coralShadow = Color(0xFFD94E47);
  static const peach = Color(0xFFFF8A6B);

  /// Streak chip: warm butter with brown text.
  static const streak = Color(0xFFFFE8B4);
  static const onStreak = Color(0xFF714817);
  static const warnSoft = Color(0xFFFFF1CD);
  static const warn = Color(0xFF8E5A1F);

  /// Success fill (rings, toggles, in tune). Too light for text; use
  /// [green] there.
  static const teal = Color(0xFF8DB93A);
  static const magenta = Color(0xFFC2307A);
  static const amber = Color(0xFFC98400);
  static const sky = Color(0xFF1E88E5);

  /// Success text and ticks, deep enough for 4.5:1.
  static const green = Color(0xFF3D714E);

  /// Soft success fill behind [green] ticks (done lessons, ready banners).
  static const greenSoft = Color(0xFFE3F0CD);
  static const red = Color(0xFFD92D20);

  /// Plum ink: the darkest text. The hero surface is the deep aubergine.
  static const ink = Color(0xFF2B1B4B);
  static const hero = Color(0xFF6C3BFF);
  static const heroTrack = Color(0x33FFFFFF);
  static const heroTile = Color(0xFF5A2FE0);
  static const body = Color(0xFF5B4E7A);
  static const muted = Color(0xFF6A5B8A);
  static const faint = Color(0xFFA9A2B0);
  static const line = Color(0xFFF0E2C6);

  /// Cream canvas; cards stand off it by a hairline and a hard shadow.
  static const canvas = Color(0xFFFFF6E5);
  static const card = Color(0xFFFFFFFF);
  static const cardShadow = Color(0xFFEAD9B8);
  static const heroShadow = Color(0xFF4A22C8);
  static const heroMuted = Color(0xFFE6DEFF);
  static const navBar = Color(0xFFFFFFFF);
  static const navPill = Color(0xFFEDE6FF);

  /// Orange: progress through a round. [orangeDeep] is its text colour.
  static const orange = Color(0xFFFF8A3D);
  static const orangeDeep = Color(0xFFB5521A);
  static const orangeTrack = Color(0xFFF0E2C6);

  /// Row fills for a list of tinted cards, cycled in order: lavender,
  /// coral, sunny yellow. Ink and purple text keep 4.5:1 on each.
  static const deckFills = [primarySoft, coralSoft, limeSoft];

  /// Note colours, by note name: Do, Re, Mi, Fa, Sol, La, Si. A sharp or a
  /// flat takes the colour of the natural note it is written on (Re♭ is
  /// Re). Only where notes are shown as notes: the welcome tiles, a note
  /// card, a keyboard legend. Never on a quiz option or a quiz keyboard,
  /// where a colour would give the answer away. They carry large bold
  /// white glyphs only, never small text.
  static const notes = [
    coral,
    Color(0xFFF5A524),
    teal,
    Color(0xFF2BB3A3),
    sky,
    primaryFill,
    magenta,
  ];
}

/// The design's three icon tints, cycled across a row of cards: lavender,
/// coral, lime.
(Color, Color) toneAt(int i) => switch (i % 3) {
  0 => (TC.primarySoft, TC.primary),
  1 => (TC.coralSoft, TC.coralDeep),
  _ => (TC.limeSoft, TC.limeDeep),
};

/// Rounded icon square in one of the [toneAt] tints.
class ToneIcon extends StatelessWidget {
  const ToneIcon(this.icon, {super.key, this.tone = 0, this.size = 40});
  final IconData icon;
  final int tone;
  final double size;
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = toneAt(tone);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.33),
      ),
      child: Icon(icon, color: fg, size: size * 0.55),
    );
  }
}

/// One accent for every skill, as on the choir screens; the icon tells
/// skills apart.
Color trainerColor(TrainerKind kind) => TC.primary;

IconData trainerIcon(TrainerKind kind) => switch (kind) {
  TrainerKind.pitch => Ic.circleDot,
  TrainerKind.interval => Ic.moveVertical,
  TrainerKind.chord => Ic.layers,
  TrainerKind.scale => Ic.signal,
  TrainerKind.progression => Ic.route,
};

Color _shade(Color c, double amount) {
  final hsl = HSLColor.fromColor(c);
  return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
}

Color soft(Color c) =>
    Color.alphaBlend(c.withValues(alpha: 0.12), Colors.white);

ThemeData trainerTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(
      seedColor: TC.primary,
      primary: TC.primary,
      secondaryContainer: TC.navPill,
      surface: TC.card,
    ),
    scaffoldBackgroundColor: TC.canvas,
    splashFactory: InkRipple.splashFactory,
  );
  return base.copyWith(
    pageTransitionsTheme: resoniaPageTransitions,
    textTheme: base.textTheme.apply(bodyColor: TC.ink, displayColor: TC.ink),
    appBarTheme: const AppBarTheme(
      backgroundColor: TC.canvas,
      surfaceTintColor: Colors.transparent,
      foregroundColor: TC.ink,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: TC.card,
      surfaceTintColor: Colors.transparent,
    ),
    chipTheme: base.chipTheme.copyWith(
      // Same shape and colours as [OptionChip] (Figma 89/95).
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      side: const BorderSide(color: TC.line),
      backgroundColor: TC.card,
      selectedColor: TC.primary,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      labelStyle: const TextStyle(
        color: TC.ink,
        fontWeight: FontWeight.w600,
        fontFamily: 'Inter',
      ),
    ),
    sliderTheme: base.sliderTheme.copyWith(
      trackHeight: 6,
      activeTrackColor: TC.primary,
      inactiveTrackColor: TC.line,
      thumbColor: TC.primary,
      overlayShape: SliderComponentShape.noOverlay,
      thumbShape: const _ThumbDot(),
      tickMarkShape: SliderTickMarkShape.noTickMark,
    ),
    switchTheme: SwitchThemeData(
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? TC.primary : TC.line,
      ),
      thumbColor: WidgetStateProperty.all(Colors.white),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: TC.ink,
        backgroundColor: TC.card,
        iconSize: 18,
        side: const BorderSide(color: TC.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 14,
          fontFamily: 'Inter',
        ),
      ),
    ),
  );
}

/// The design's slider handle: a primary dot in a white ring, no shadow.
class _ThumbDot extends SliderComponentShape {
  const _ThumbDot();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.square(16);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    canvas.drawCircle(center, 8, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      6,
      Paint()
        ..color = enableAnimation.value == 0
            ? TC.faint
            : sliderTheme.thumbColor ?? TC.primary,
    );
  }
}

abstract final class TT {
  /// Hero card titles: a work, a choir, a promise. Smaller than [h1], as the
  /// page title leads and the card sits under it.
  static const display = TextStyle(
    fontFamily: 'Manrope',
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: TC.ink,
    height: 1.2,
    letterSpacing: -0.2,
  );

  /// Step titles inside a flow (welcome, onboarding result, lesson pages).
  /// The name is historical: it is Manrope ExtraBold like every heading.
  static const serifTitle = TextStyle(
    fontFamily: 'Manrope',
    fontSize: 30,
    fontWeight: FontWeight.w800,
    color: TC.ink,
    height: 1.15,
    letterSpacing: -0.3,
  );

  /// Page titles ("Bugün sesin nasıl?", "Gelişim"): Manrope ExtraBold 30.
  static const h1 = TextStyle(
    fontSize: 30,
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w800,
    color: TC.ink,
    height: 1.2,
    letterSpacing: -0.5,
  );
  static const h2 = TextStyle(
    fontSize: 22,
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w800,
    color: TC.ink,
    height: 1.15,
    letterSpacing: -0.8,
  );
  static const h3 = TextStyle(
    fontSize: 18,
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w800,
    color: TC.ink,
  );

  /// Section heading in sentence case ("Hızlı egzersizler").
  static const section = TextStyle(
    fontSize: 16,
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w800,
    color: TC.ink,
    letterSpacing: -0.3,
  );
  static const title = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: TC.ink,
    height: 1.5,
  );
  static const body = TextStyle(fontSize: 13, color: TC.body, height: 1.5);

  /// Medium weight: Manrope's regular strokes render too thin at 12 pt to
  /// keep the muted colour at 4.5:1.
  static const small = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: TC.muted,
    height: 1.4,
  );
  static const caps = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: TC.muted,
    letterSpacing: 1.5,
  );

  /// Eyebrow over a page title: coral capitals, widely tracked.
  static const crumb = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w800,
    color: TC.primary,
    letterSpacing: 1.8,
  );

  /// The lime label at the top of a hero card.
  static const heroCaps = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: TC.sun,
    letterSpacing: 1.5,
  );
}

/// Capitals for labels. Dart's toUpperCase ignores Turkish, where i
/// capitalises to İ and ı to I.
String trCaps(String label) => Lang.en
    ? label.toUpperCase()
    : label.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

void tapHaptic() => HapticFeedback.selectionClick();

/// Full-width pill call to action. Pressing squeezes it slightly. A light
/// fill (lime) carries ink text, a deep one white.
/// Fills the screen so spacers work; scrolls only when the content no longer
/// fits, as with large system text or a landscape phone.
class FitOrScroll extends StatelessWidget {
  const FitOrScroll({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: IntrinsicHeight(child: child),
      ),
    ),
  );
}

class BigButton extends StatefulWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.icon,
    this.chevron = false,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Null: yellow on a purple [HeroCard] ("Derse başla"), the purple
  /// primary everywhere else ("İleri", "Başlat").
  final Color? color;
  final IconData? icon;
  final bool chevron;
  final bool busy;

  @override
  State<BigButton> createState() => _BigButtonState();
}

class _BigButtonState extends State<BigButton> {
  bool _down = false;

  void _press(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.busy;
    final lit = enabled || widget.busy;
    final base = widget.color ?? (_OnHero.of(context) ? TC.sun : TC.primary);
    final fill = lit ? base : TC.line;
    final plain = base == Colors.white || base == TC.card;
    // Yellow and white buttons are flat; the purple primary carries a soft
    // purple drop shadow.
    final soft = lit && base == TC.primary;
    final light = base.computeLuminance() > 0.35;
    final fg = !lit
        ? TC.muted
        : light
        ? TC.ink
        : Colors.white;
    void activate() {
      tapHaptic();
      widget.onPressed!();
    }

    // Its own node with its own action: inside a list item the button would
    // otherwise melt into the item and VoiceOver could not activate it.
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: widget.label,
      onTap: enabled ? activate : null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _press(true) : null,
        onTapCancel: () => _press(false),
        onTapUp: enabled ? (_) => _press(false) : null,
        onTap: enabled ? activate : null,
        child: AnimatedScale(
          scale: enabled && _down ? 0.97 : 1,
          duration: const Duration(milliseconds: 90),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            height: 56,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(soft ? 19 : 18),
              border: plain ? Border.all(color: TC.line) : null,
              boxShadow: soft
                  ? const [
                      BoxShadow(
                        color: Color(0x2E5C33B0),
                        offset: Offset(0, 4),
                        blurRadius: 6,
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: widget.busy
                ? _Dots(color: fg)
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(widget.icon, color: fg, size: 18),
                          const SizedBox(width: 10),
                        ],
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              widget.label,
                              maxLines: 1,
                              style: TextStyle(
                                color: fg,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        if (widget.chevron) ...[
                          const SizedBox(width: 6),
                          Icon(Ic.chevronRight, color: fg),
                        ],
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatefulWidget {
  const _Dots({this.color = Colors.white});
  final Color color;
  @override
  State<_Dots> createState() => _DotsState();
}

class _DotsState extends State<_Dots> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, _) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.color.withValues(
                alpha: ((_c.value * 3 - i) % 3) < 1 ? 1 : 0.45,
              ),
            ),
          ),
      ],
    ),
  );
}

class TextLink extends StatelessWidget {
  const TextLink(this.label, {super.key, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(foregroundColor: TC.body),
    child: Text(
      label,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
    ),
  );
}

/// Secondary full-width action on the soft lavender fill.
class SoftButton extends StatelessWidget {
  const SoftButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: TextButton(
      onPressed: onPressed == null
          ? null
          : () {
              tapHaptic();
              onPressed!();
            },
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF4C357B),
        backgroundColor: const Color(0xFFE9DFFF),
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    ),
  );
}

/// Aubergine surface for the one thing a screen is about, on a lavender
/// ledge.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.ring = true,
    this.orbs = HeroOrbs.none,
  });
  final Widget child;
  final EdgeInsets padding;

  /// Kept for callers that want no decoration.
  final bool ring;

  /// The design's ring shapes behind the content, right-hand side.
  final HeroOrbs orbs;
  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment(-1, -0.35),
          end: Alignment(1, 0.35),
          colors: [TC.hero, TC.heroTile],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      clipBehavior: Clip.antiAlias,
      // passthrough: the content gets the card's full width. With the
      // default loose fit a centred Column shrank to its widest line and sat
      // on the left, leaving the right side of the card empty.
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          if (ring && orbs != HeroOrbs.none)
            ...switch (orbs) {
              HeroOrbs.plan => const [
                _Orb(
                  right: -36,
                  bottom: -58,
                  size: 168,
                  width: 38,
                  c: TC.coral,
                ),
                _Orb(
                  right: -24,
                  top: 54,
                  size: 132,
                  width: 24,
                  c: Color(0xE6DAF774),
                ),
                _Orb(
                  right: 1,
                  top: 79,
                  size: 82,
                  width: 1,
                  c: Color(0x73FFFFFF),
                ),
              ],
              HeroOrbs.level => const [
                _Orb(right: -55, top: -74, size: 170, width: 28, c: TC.coral),
              ],
              HeroOrbs.none => const <Widget>[],
            },
          Padding(
            padding: padding,
            child: _OnHero(child: child),
          ),
        ],
      ),
    ),
  );
}

/// Marks the dark hero surface so a [BigButton] there defaults to lime.
class _OnHero extends InheritedWidget {
  const _OnHero({required super.child});
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OnHero>() != null;
  @override
  bool updateShouldNotify(_OnHero old) => false;
}

enum HeroOrbs { none, plan, level }

class _Orb extends StatelessWidget {
  const _Orb({
    this.right,
    this.top,
    this.bottom,
    required this.size,
    required this.width,
    required this.c,
  });
  final double? right;
  final double? top;
  final double? bottom;
  final double size;
  final double width;
  final Color c;
  @override
  Widget build(BuildContext context) => Positioned(
    right: right,
    top: top,
    bottom: bottom,
    child: IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c, width: width),
        ),
      ),
    ),
  );
}

/// Small uppercase pill on a hero (white on translucent white).
class HeroPill extends StatelessWidget {
  const HeroPill(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.17),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
      ),
    ),
  );
}

/// The back arrow every pushed screen starts with: a round off-white
/// button on its ledge.
class BackSquare extends StatelessWidget {
  const BackSquare({
    super.key,
    this.onTap,
    this.icon = Ic.arrowLeft,
    this.label,
  });
  final VoidCallback? onTap;
  final IconData icon;
  final String? label;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 48,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            color: TC.card,
            shape: BoxShape.circle,
            border: Border.fromBorderSide(BorderSide(color: TC.line)),
          ),
        ),
        IconButton(
          tooltip: label ?? tr('Geri', 'Back'),
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          padding: EdgeInsets.zero,
          onPressed: onTap ?? () => Navigator.of(context).maybePop(),
          icon: Icon(icon, color: const Color(0xFF443B4C), size: 20),
        ),
      ],
    ),
  );
}

/// Top line of a pushed screen: the back arrow and where you are, in
/// violet capitals. Pass [crumb] already capitalised.
class CrumbBar extends StatelessWidget {
  const CrumbBar({
    super.key,
    required this.crumb,
    this.onBack,
    this.backIcon = Ic.arrowLeft,
    this.backLabel,
    this.trailing,
  });
  final String crumb;
  final VoidCallback? onBack;
  final IconData backIcon;
  final String? backLabel;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 4, 16, 0),
    child: Row(
      children: [
        BackSquare(onTap: onBack, icon: backIcon, label: backLabel),
        Expanded(
          child: Text(
            crumb,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TT.crumb,
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Large title of a page, with an optional muted line under it.
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(header: true, child: Text(title, style: TT.h1)),
      if (subtitle != null) ...[
        const SizedBox(height: 6),
        Text(subtitle!, style: TT.body.copyWith(color: TC.muted)),
      ],
    ],
  );
}

class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    this.color = TC.orange,
    this.height = 8,
    this.track = TC.orangeTrack,
  });
  final double value;
  final Color color;
  final double height;
  final Color track;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height),
    child: Stack(
      children: [
        Container(height: height, color: track),
        AnimatedFractionallySizedBox(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          widthFactor: value.clamp(0.0, 1.0),
          child: Container(height: height, color: color),
        ),
      ],
    ),
  );
}

/// Header of a focused pushed screen: back arrow, where you are in violet
/// capitals, optional progress.
class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    this.title,
    this.leading,
    this.progress,
    this.progressColor = TC.primary,
    this.counter,
    this.onBack,
    this.trailing,
  });
  final String? title;
  final Widget? leading;
  final double? progress;
  final Color progressColor;
  final String? counter;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 4, 16, 8),
    child: Column(
      children: [
        SizedBox(
          height: 48,
          child: Row(
            children: [
              leading ?? BackSquare(onTap: onBack),
              Expanded(
                child: Text(
                  trCaps(title ?? ''),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TT.crumb,
                ),
              ),
              ?trailing,
            ],
          ),
        ),
        if (progress != null) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Row(
              children: [
                Expanded(
                  child: ProgressBar(value: progress!, color: progressColor),
                ),
                if (counter != null) ...[
                  const SizedBox(width: 10),
                  Text(
                    counter!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: TC.body,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color = TC.card,
    this.border,
    this.radius = 22,
    this.ledge,
    this.lift = true,
  });
  final Widget child;
  final EdgeInsets padding;

  /// With a tap the card is pressable and is drawn as a [DeckCard] (hard
  /// shadow, sinks when pressed): docs/DESIGN_LANGUAGE.md §3.
  final VoidCallback? onTap;
  final Color color;
  final Color? border;
  final double radius;

  /// False keeps a tappable card flat: choice rows and answer options show
  /// their state with a border, like [ChoiceTile], not with a shadow.
  final bool lift;

  /// Colour of the hard shadow under a tinted card; a white card stays flat
  /// even with one (a pressable card is a [DeckCard]).
  final Color? ledge;
  @override
  Widget build(BuildContext context) {
    if (onTap != null && lift) {
      return DeckCard(
        onTap: onTap,
        color: color,
        border: border,
        padding: padding,
        radius: radius,
        child: child,
      );
    }
    final plain = color == Colors.white || color == TC.card;
    final shadow = ledge ?? (plain ? TC.cardShadow : _shade(color, -0.08));
    return Semantics(
      container: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 5),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          // Plain cards keep a hairline; tinted ones stand on their ledge.
          border: border != null
              ? Border.all(color: border!, width: 1.5)
              : plain
              ? Border.all(color: TC.line)
              : null,
          // A resting card is flat; only a tinted card given a [ledge]
          // stands on a hard shadow. A pressable one is a [DeckCard].
          boxShadow: plain || ledge == null
              ? null
              : [BoxShadow(color: shadow, offset: const Offset(0, 5))],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(radius),
            onTap: onTap == null
                ? null
                : () {
                    tapHaptic();
                    onTap!();
                  },
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// A card you press: white (or tinted) on a hard sand shadow; it sinks
/// onto its shadow while held. The deck's one tactile gesture, for a card
/// that opens or plays something. A card that only shows a state is an
/// [AppCard].
class DeckCard extends StatefulWidget {
  const DeckCard({
    super.key,
    required this.child,
    required this.onTap,
    this.color = TC.card,
    this.border,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.semanticLabel,
  });

  /// Depth of the hard shadow; a press moves the card down by all of it.
  static const depth = 5.0;

  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color? border;
  final EdgeInsets padding;
  final double radius;
  final String? semanticLabel;

  @override
  State<DeckCard> createState() => _DeckCardState();
}

class _DeckCardState extends State<DeckCard> {
  bool _down = false;

  void _press(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final plain = widget.color == TC.card || widget.color == Colors.white;
    final shadow = plain ? TC.cardShadow : _shade(widget.color, -0.08);
    final sunk = enabled && _down;
    final duration = ResoniaMotion.reduced(context)
        ? Duration.zero
        : const Duration(milliseconds: 90);
    void activate() {
      tapHaptic();
      widget.onTap!();
    }

    // Its own node: the card's text, button role and tap together, so
    // VoiceOver reads and activates it as one control, while a control
    // inside it (a [BigButton], a switch) keeps a node of its own. The
    // outer box keeps the card's full height, pressed or not, so the list
    // never moves.
    return Semantics(
      container: true,
      child: Semantics(
        button: enabled,
        enabled: enabled,
        label: widget.semanticLabel,
        onTap: enabled ? activate : null,
        child: GestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => _press(true) : null,
          onTapCancel: () => _press(false),
          onTapUp: enabled ? (_) => _press(false) : null,
          onTap: enabled ? activate : null,
          child: Padding(
            padding: const EdgeInsets.only(bottom: DeckCard.depth),
            child: AnimatedContainer(
              duration: duration,
              curve: Curves.easeOut,
              transform: Matrix4.translationValues(
                0,
                sunk ? DeckCard.depth : 0,
                0,
              ),
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(widget.radius),
                border: Border.all(
                  color: widget.border ?? (plain ? TC.line : widget.color),
                  width: widget.border != null ? 1.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: shadow,
                    offset: Offset(0, sunk ? 0 : DeckCard.depth),
                  ),
                ],
              ),
              padding: widget.padding,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Status pill; yellow is the app's signature for "look at this".
class TiltTag extends StatelessWidget {
  const TiltTag(this.text, {super.key, this.color = TC.sun});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
    child: Text(
      text,
      style: const TextStyle(
        color: TC.ink,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// A choice in a wrapping row: primary with a check when on, white when off.
class OptionChip extends StatelessWidget {
  const OptionChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: Material(
      // Figma 89/95: purple when chosen, white otherwise, rounded square.
      // The hairline keeps an unchosen chip visible on a white sheet.
      color: selected ? TC.primary : TC.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? TC.primary : TC.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          tapHaptic();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Ic.check, color: Colors.white, size: 12),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : TC.body,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Gradient rounded-square trainer badge.
class TrainerBadge extends StatelessWidget {
  const TrainerBadge({
    super.key,
    required this.color,
    required this.icon,
    this.size = 44,
  });
  final Color color;
  final IconData icon;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    // Flat tinted circle: the skill colour lives in the glyph.
    decoration: BoxDecoration(shape: BoxShape.circle, color: soft(color)),
    child: Icon(icon, color: color, size: size * 0.52),
  );
}

/// Bordered selectable row with checkbox or radio indicator.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.multi = true,
    this.leading,
    this.trailing,
    this.color = TC.primary,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool multi;
  final String? leading;
  final String? trailing;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: selected ? TC.primarySoft : TC.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? color : TC.line,
            width: selected ? 2 : 1.5,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            tapHaptic();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                _Indicator(selected: selected, multi: multi, color: color),
                const SizedBox(width: 12),
                if (leading != null) ...[
                  Text(leading!, style: const TextStyle(fontSize: 17)),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: TC.ink,
                    ),
                  ),
                ),
                if (trailing != null)
                  Text(
                    trailing!,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: selected ? color : TC.body,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Indicator extends StatelessWidget {
  const _Indicator({
    required this.selected,
    required this.multi,
    required this.color,
  });
  final bool selected;
  final bool multi;
  final Color color;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 160),
    width: 22,
    height: 22,
    decoration: BoxDecoration(
      color: selected ? color : Colors.white,
      shape: multi ? BoxShape.rectangle : BoxShape.circle,
      borderRadius: multi ? BorderRadius.circular(6) : null,
      border: Border.all(color: selected ? color : TC.faint, width: 1.6),
    ),
    child: selected
        ? const Icon(Ic.check, size: 16, color: Colors.white)
        : null,
  );
}

/// Pill segmented control (Low / Medium / High etc.).
class Segmented<T> extends StatelessWidget {
  const Segmented({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
    this.color = TC.primary,
    this.joined = false,
  });
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  final Color color;
  final bool joined;

  @override
  Widget build(BuildContext context) {
    final children = [
      for (final v in values)
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: joined ? 0 : 4),
            child: Semantics(
              selected: v == selected,
              button: true,
              child: GestureDetector(
                onTap: () {
                  tapHaptic();
                  onChanged(v);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: v == selected ? color : TC.card,
                    borderRadius: BorderRadius.circular(joined ? 10 : 14),
                  ),
                  child: Text(
                    label(v),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: v == selected ? Colors.white : TC.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ];
    if (!joined) {
      return Padding(
        padding: EdgeInsets.zero,
        child: Row(children: children),
      );
    }
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: TC.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: TC.line, width: 1.5),
      ),
      child: Row(children: children),
    );
  }
}

/// White rounded bottom sheet with a drag handle.
Future<T?> showTrainerSheet<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool dismissible = true,
}) => showModalBottomSheet<T>(
  context: context,
  isDismissible: dismissible,
  enableDrag: dismissible,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  barrierColor: Colors.black.withValues(alpha: 0.4),
  builder: (context) => SafeArea(
    child: Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      decoration: BoxDecoration(
        color: TC.card,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: TC.line,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 14),
          builder(context),
        ],
      ),
    ),
  ),
);

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String cancel,
  required String confirm,
  bool destructive = true,
}) async =>
    await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: destructive,
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirm),
          ),
        ],
      ),
    ) ??
    false;

/// Small rounded label (CHECKPOINT, NEW LESSON, ...).
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, required this.color});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: soft(color),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: _shade(color, -0.08),
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// Bulleted info row on a white card (lesson slides).
class BulletCard extends StatelessWidget {
  const BulletCard(this.text, {super.key, required this.color, this.highlight});
  final String text;
  final Color color;
  final List<String>? highlight;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: highlighted(text, highlight, color)),
        ],
      ),
    ),
  );
}

Widget highlighted(
  String text,
  List<String>? words,
  Color color, {
  TextStyle style = const TextStyle(fontSize: 14.5, color: TC.ink, height: 1.4),
  TextAlign align = TextAlign.start,
}) {
  if (words == null || words.isEmpty) {
    return Text(text, style: style, textAlign: align);
  }
  final spans = <TextSpan>[];
  var rest = text;
  while (rest.isNotEmpty) {
    var best = -1;
    String? hit;
    for (final w in words) {
      final i = rest.indexOf(w);
      if (i >= 0 && (best < 0 || i < best)) {
        best = i;
        hit = w;
      }
    }
    if (hit == null) {
      spans.add(TextSpan(text: rest));
      break;
    }
    spans.add(TextSpan(text: rest.substring(0, best)));
    spans.add(
      TextSpan(
        text: hit,
        style: TextStyle(color: color, fontWeight: FontWeight.w800),
      ),
    );
    rest = rest.substring(best + hit.length);
  }
  return Text.rich(
    TextSpan(style: style, children: spans),
    textAlign: align,
  );
}
