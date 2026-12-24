import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/resonia_theme.dart';
import '../../app/ui/pressable.dart';
import '../../app/ui/stage_tone.dart';
import '../../domain/lang.dart';
import '../domain/trainers.dart';
import 'app_icons.dart';
import 'motion.dart';

export '../../app/ui/stage_tone.dart' show StageTone;
export 'app_icons.dart';

/// Vocalart's sky-blue visual system: cool white surfaces, navy typography,
/// blue actions and pale-blue selections. Existing tactile cards, glass,
/// piano materials and motion keep their own rendering and interactions.
/// Token names are retained for compatibility; `sun` is the primary action.
/// See docs/DESIGN_LANGUAGE.md for the current design decision.
enum TrainerBrightness {
  light,
  dark;

  String get id => name;
  static TrainerBrightness fromId(String? id) =>
      id == 'dark' ? TrainerBrightness.dark : TrainerBrightness.light;
}

/// Every colour token of the trainer, for one brightness. [TC] reads the
/// active one; screens never pick a palette themselves.
///
/// DESIGN-30 combines both approved visual references: a pale sky canvas,
/// white cards, navy ink and blue actions. Dark mode keeps ocean surfaces
/// with the same blue action and a lighter blue for text and thin strokes.
final class TrainerPalette {
  const TrainerPalette({
    required this.brightness,
    required this.primary,
    required this.primaryFill,
    required this.primaryDeep,
    required this.primarySoft,
    required this.block,
    required this.sun,
    required this.onSun,
    required this.sunInk,
    required this.limeShadow,
    required this.limeSoft,
    required this.limeDeep,
    required this.coral,
    required this.coralDeep,
    required this.coralSoft,
    required this.coralShadow,
    required this.peach,
    required this.streak,
    required this.onStreak,
    required this.warnSoft,
    required this.warn,
    required this.teal,
    required this.magenta,
    required this.amber,
    required this.sky,
    required this.green,
    required this.greenSoft,
    required this.red,
    required this.ink,
    required this.hero,
    required this.heroTrack,
    required this.heroTile,
    required this.body,
    required this.muted,
    required this.faint,
    required this.line,
    required this.canvas,
    required this.card,
    required this.cardShadow,
    required this.heroShadow,
    required this.heroMuted,
    required this.onHero,
    required this.heroGlass,
    required this.navBar,
    required this.navPill,
    required this.eyebrow,
    required this.heroFrom,
    required this.heroTo,
    required this.heroLine,
    required this.glow,
    required this.mascotGlow,
    required this.bar,
    required this.tints,
    required this.orange,
    required this.orangeDeep,
    required this.orangeTrack,
    required this.ivory,
    required this.ivoryEdge,
    required this.onIvory,
    required this.pillLine,
    required this.deckTints,
  });

  final Brightness brightness;
  final Color primary;
  final Color primaryFill;
  final Color primaryDeep;
  final Color primarySoft;
  final Color block;
  final Color sun;
  final Color onSun;

  /// Blue as a glyph, text or thin stroke: light on dark, deep on light.
  final Color sunInk;
  final Color limeShadow;
  final Color limeSoft;
  final Color limeDeep;
  final Color coral;
  final Color coralDeep;
  final Color coralSoft;
  final Color coralShadow;
  final Color peach;
  final Color streak;
  final Color onStreak;
  final Color warnSoft;
  final Color warn;
  final Color teal;
  final Color magenta;
  final Color amber;
  final Color sky;
  final Color green;
  final Color greenSoft;
  final Color red;
  final Color ink;
  final Color hero;
  final Color heroTrack;
  final Color heroTile;
  final Color body;
  final Color muted;
  final Color faint;
  final Color line;
  final Color canvas;
  final Color card;
  final Color cardShadow;
  final Color heroShadow;
  final Color heroMuted;
  final Color onHero;
  final Color heroGlass;
  final Color navBar;
  final Color navPill;
  final Color eyebrow;
  final Color heroFrom;
  final Color heroTo;
  final Color heroLine;
  final Color glow;
  final Color mascotGlow;
  final Color bar;
  final List<Color> tints;
  final Color orange;
  final Color orangeDeep;
  final Color orangeTrack;
  final Color ivory;
  final Color ivoryEdge;
  final Color onIvory;
  final Color pillLine;

  /// DESIGN-41 pastel card faces (sky, lilac, aqua, sand), cycled by
  /// position. Decorative only: no mint, peach or rose, which would read as
  /// success, progress or wrong.
  final List<Color> deckTints;

  /// Ocean surfaces with blue actions and readable pale-blue accents.
  static const dark = TrainerPalette(
    brightness: Brightness.dark,
    primary: Color(0xFF9CC2FF),
    primaryFill: Color(0xFF3F7FE8),
    primaryDeep: Color(0xFFBBD5FF),
    primarySoft: Color(0xFF1D3E73),
    block: Color(0xFF9CC2FF),
    sun: Color(0xFF2F5AA6),
    onSun: Color(0xFFFFFFFF),
    sunInk: Color(0xFF9CC2FF),
    limeShadow: Color(0xFF234784),
    limeSoft: Color(0xFF1D3E73),
    limeDeep: Color(0xFFBBD5FF),
    coral: Color(0xFFE5455F),
    coralDeep: Color(0xFFFF8FA3),
    coralSoft: Color(0xFF4A2A45),
    coralShadow: Color(0xFFB03048),
    peach: Color(0xFFFF9B7A),
    streak: Color(0xFF3F3520),
    onStreak: Color(0xFFFFD98A),
    warnSoft: Color(0xFF3F3520),
    warn: Color(0xFFFFC96B),
    teal: Color(0xFF6FD3C2),
    magenta: Color(0xFFE05A9D),
    amber: Color(0xFFFFC96B),
    sky: Color(0xFF4DA3FF),
    green: Color(0xFF6FD3C2),
    greenSoft: Color(0xFF14473F),
    red: Color(0xFFFF8A8A),
    ink: Color(0xFFF4F7FF),
    hero: Color(0xFF2459A8),
    heroTrack: Color(0x33FFFFFF),
    heroTile: Color(0xFF1B4C94),
    body: Color(0xFFC9D6EE),
    muted: Color(0xFF9FB3D1),
    faint: Color(0xFF7186A6),
    line: Color(0xFF2A4470),
    canvas: Color(0xFF0E1B33),
    card: Color(0xFF16294A),
    cardShadow: Color(0xFF07142B),
    heroShadow: Color(0xFF0F2F63),
    heroMuted: Color(0xFFC4D6F5),
    onHero: Color(0xFFFFFFFF),
    heroGlass: Color(0x2BFFFFFF),
    navBar: Color(0xFF0E1B33),
    navPill: Color(0xFF1D3E73),
    eyebrow: Color(0xFF4DA3FF),
    heroFrom: Color(0xFF18365F),
    heroTo: Color(0xFF214E8C),
    heroLine: Color(0xFF3866A3),
    glow: Color(0x243F7FE8),
    mascotGlow: Color(0x2E4DA3FF),
    bar: Color(0xFF29466F),
    tints: [
      Color(0xFF6FD3C2),
      Color(0xFF4DA3FF),
      Color(0xFFEDB9E0),
      Color(0xFFFFC96B),
    ],
    orange: Color(0xFFFFA24D),
    orangeDeep: Color(0xFFFFB679),
    orangeTrack: Color(0xFF24467F),
    ivory: Color(0xFFECE8DE),
    ivoryEdge: Color(0xFFB8B1A2),
    onIvory: Color(0xFF1E2A44),
    pillLine: Color(0xFF6F9FDB),
    deckTints: [
      Color(0xFF1A3A66),
      Color(0xFF2C2D5A),
      Color(0xFF163E4A),
      Color(0xFF3A3328),
    ],
  );

  /// Sky palette. Blue actions carry white, pale-blue selections carry navy.
  static const light = TrainerPalette(
    brightness: Brightness.light,
    primary: Color(0xFF2A5BB2),
    primaryFill: Color(0xFF3A6CC4),
    primaryDeep: Color(0xFF234C99),
    primarySoft: Color(0xFFDCE9FF),
    block: Color(0xFF3A6CC4),
    sun: Color(0xFF3A6CC4),
    onSun: Color(0xFFFFFFFF),
    sunInk: Color(0xFF2A5BB2),
    limeShadow: Color(0xFF2C59A8),
    limeSoft: Color(0xFFE8F0FF),
    limeDeep: Color(0xFF2A5BB2),
    coral: Color(0xFFD83A55),
    coralDeep: Color(0xFFB0233F),
    coralSoft: Color(0xFFFDE5EA),
    coralShadow: Color(0xFFA82B44),
    peach: Color(0xFFB8501A),
    streak: Color(0xFFFFE9D6),
    onStreak: Color(0xFF8A3A0E),
    warnSoft: Color(0xFFFFF1D6),
    warn: Color(0xFF8A6400),
    teal: Color(0xFF2FA58A),
    magenta: Color(0xFFB8357D),
    amber: Color(0xFFD99A00),
    sky: Color(0xFF2F7DE0),
    green: Color(0xFF1E7A4F),
    greenSoft: Color(0xFFE1F4E8),
    red: Color(0xFFC0392B),
    ink: Color(0xFF121F3D),
    hero: Color(0xFFE8F0FC),
    heroTrack: Color(0xFFFFFFFF),
    heroTile: Color(0xFFC5DAFA),
    body: Color(0xFF344363),
    muted: Color(0xFF526382),
    faint: Color(0xFF73839F),
    line: Color(0xFFD5E0F0),
    canvas: Color(0xFFF3F7FC),
    card: Color(0xFFFFFFFF),
    cardShadow: Color(0xFFDCE6F5),
    heroShadow: Color(0xFFCCDDF6),
    heroMuted: Color(0xFF526382),
    onHero: Color(0xFF121F3D),
    heroGlass: Color(0x8CFFFFFF),
    navBar: Color(0xFFFFFFFF),
    navPill: Color(0xFFDCE9FF),
    eyebrow: Color(0xFF2A5BB2),
    heroFrom: Color(0xFFF0F5FF),
    heroTo: Color(0xFFE1ECFE),
    heroLine: Color(0xFFCCDDF6),
    glow: Color(0x50CFE0FF),
    mascotGlow: Color(0x80FFFFFF),
    bar: Color(0xFFC5DAFA),
    tints: [
      Color(0xFF1E7A4F),
      Color(0xFF2A5BB2),
      Color(0xFF7A436D),
      Color(0xFF8A6400),
    ],
    orange: Color(0xFFE0702A),
    orangeDeep: Color(0xFFA8480F),
    orangeTrack: Color(0xFFD5E0F0),
    ivory: Color(0xFFFFFDF7),
    ivoryEdge: Color(0xFFD9D2C2),
    onIvory: Color(0xFF1E2A44),
    pillLine: Color(0xFFA9C1E8),
    deckTints: [
      Color(0xFFDDEEFF),
      Color(0xFFECE6FA),
      Color(0xFFDDF1F5),
      Color(0xFFF5EDE2),
    ],
  );
}

/// Colour tokens. Each reads the active [TrainerPalette]; [TC.use] switches
/// it and the app root rebuilds every element (`TrainerApp`), as a language
/// change does. Never cache a token in a field that outlives a build.
abstract final class TC {
  static TrainerPalette _p = TrainerPalette.light;

  /// The active palette.
  static TrainerPalette get palette => _p;
  static bool get isDark => _p.brightness == Brightness.dark;

  /// Switches every token. Callers rebuild the tree afterwards.
  static void use(TrainerBrightness b) => _p = b == TrainerBrightness.dark
      ? TrainerPalette.dark
      : TrainerPalette.light;

  /// Brand accent for text, icons and outlines; adapts to each surface.
  static Color get primary => _p.primary;
  static Color get primaryFill => _p.primaryFill;
  static Color get primaryDeep => _p.primaryDeep;
  static Color get primarySoft => _p.primarySoft;
  static Color get koro => _p.primary;

  /// A large surface in the brand blue (a story card, the front card, the
  /// play button). At most one per screen. Text on it: [onBlock].
  static Color get block => _p.block;
  static Color get onBlock => contrastOn(_p.block);

  /// Blue primary action fill. Always carries [onSun].
  static Color get sun => _p.sun;
  static Color get onSun => _p.onSun;

  /// Foreground for an arbitrary opaque material, including ivory and glass.
  static Color contrastOn(Color fill) =>
      fill.computeLuminance() > 0.35 ? const Color(0xFF121F3D) : Colors.white;

  /// [sun] where it is a glyph, text or stroke rather than a fill.
  static Color get sunInk => _p.sunInk;
  static Color get limeShadow => _p.limeShadow;
  static Color get limeSoft => _p.limeSoft;
  static Color get limeDeep => _p.limeDeep;

  /// Coral: microphone, range and choir accents. The fill carries white
  /// glyphs only; [coralDeep] is its text colour.
  static Color get coral => _p.coral;
  static Color get coralDeep => _p.coralDeep;
  static Color get coralSoft => _p.coralSoft;
  static Color get coralShadow => _p.coralShadow;
  static Color get peach => _p.peach;

  /// Streak chip.
  static Color get streak => _p.streak;
  static Color get onStreak => _p.onStreak;
  static Color get warnSoft => _p.warnSoft;
  static Color get warn => _p.warn;

  /// Success fill (rings, toggles, in tune). Use [green] for text.
  static Color get teal => _p.teal;
  static Color get magenta => _p.magenta;
  static Color get amber => _p.amber;
  static Color get sky => _p.sky;

  /// Success text and ticks, deep enough for 4.5:1.
  static Color get green => _p.green;

  /// Soft success fill behind [green] ticks (done lessons, ready banners).
  static Color get greenSoft => _p.greenSoft;
  static Color get red => _p.red;

  /// The darkest text, and the hero surface.
  static Color get ink => _p.ink;
  static Color get hero => _p.hero;
  static Color get heroTrack => _p.heroTrack;
  static Color get heroTile => _p.heroTile;
  static Color get body => _p.body;
  static Color get muted => _p.muted;
  static Color get faint => _p.faint;
  static Color get line => _p.line;

  /// Canvas and cards.
  static Color get canvas => _p.canvas;
  static Color get card => _p.card;
  static Color get cardShadow => _p.cardShadow;
  static Color get heroShadow => _p.heroShadow;
  static Color get heroMuted => _p.heroMuted;

  /// Strong text and glyphs on a hero (white on dark, ink on light), and the
  /// translucent tile a hero row or pill sits on.
  static Color get onHero => _p.onHero;
  static Color get heroGlass => _p.heroGlass;
  static Color get navBar => _p.navBar;
  static Color get navPill => _p.navPill;

  /// DESIGN-19: eyebrow over page and hero titles, the hero gradient and
  /// its hairline, the soft glow behind a page header and a mascot, and the
  /// bar of a chart.
  static Color get eyebrow => _p.eyebrow;
  static Color get heroFrom => _p.heroFrom;
  static Color get heroTo => _p.heroTo;
  static Color get heroLine => _p.heroLine;
  static Color get glow => _p.glow;
  static Color get mascotGlow => _p.mascotGlow;
  static Color get bar => _p.bar;

  /// Tinted icon squares of a list row, cycled. The glyph takes the colour,
  /// the square 12 % of it.
  static List<Color> get tints => _p.tints;

  /// Orange: progress through a round. [orangeDeep] is its text colour.
  static Color get orange => _p.orange;
  static Color get orangeDeep => _p.orangeDeep;
  static Color get orangeTrack => _p.orangeTrack;

  /// DESIGN-20 sound keys of a "which one is it?" question.
  static Color get ivory => _p.ivory;
  static Color get ivoryEdge => _p.ivoryEdge;
  static Color get onIvory => _p.onIvory;

  /// Outline of a quiet secondary pill on the canvas.
  static Color get pillLine => _p.pillLine;

  /// Row fills for a list of tinted cards, cycled in order.
  /// DESIGN-41 pastel card faces, cycled by position.
  static List<Color> get deckTints => _p.deckTints;

  static List<Color> get deckFills => [primarySoft, coralSoft, limeSoft];

  /// Note colours, by note name: Do, Re, Mi, Fa, Sol, La, Si. A sharp or a
  /// flat takes the colour of the natural note it is written on. Only where
  /// notes are shown as notes, never on a quiz option. They carry large bold
  /// white glyphs only, never small text.
  static List<Color> get notes => [
    coral,
    const Color(0xFFE08A00),
    const Color(0xFF2E9E6B),
    const Color(0xFF1A9E94),
    const Color(0xFF2F7DE0),
    primaryFill,
    magenta,
  ];
}

/// The design's three icon tints, cycled across a row of cards: blue, plum,
/// lime. No red: it would read as a warning.
(Color, Color) toneAt(int i) => switch (i % 3) {
  0 => (TC.primarySoft, TC.primary),
  1 => familyTint(StageTone.voice),
  _ => (TC.limeSoft, TC.limeDeep),
};

/// The soft fill and ink of an exercise family: a list row or icon outside
/// the exercise is tinted by the family it leads to (TEMA-01).
(Color, Color) familyTint(StageTone tone) {
  final c = tone.of(dark: TC.isDark);
  return (c.soft, c.ink);
}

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

/// DESIGN-41: an icon on a white disc, for icons that sit on a
/// [TC.deckTints] face (Click Learning's round white buttons).
class IconDisc extends StatelessWidget {
  const IconDisc(this.icon, {super.key, this.color, this.size = 36});
  final IconData icon;
  final Color? color;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: TC.card, shape: BoxShape.circle),
    child: Icon(icon, color: color ?? TC.sunInk, size: size * 0.5),
  );
}

/// One accent for every skill, as on the choir screens; the icon tells
/// skills apart.
Color trainerColor(TrainerKind kind) => TC.primary;

/// Every listening skill's lesson page is in the distance family; its icon
/// tells the skills apart.
(Color fill, Color accent) skillTone(TrainerKind kind) =>
    familyTint(StageTone.distance);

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

Color soft(Color c) => Color.alphaBlend(c.withValues(alpha: 0.12), TC.card);

/// Status bar glyphs for the active palette: light on dark, dark on light.
/// Only the status bar fields are set, so Android keeps its own navigation
/// bar colour (`SystemUiOverlayStyle.light`/`.dark` would paint it black).
SystemUiOverlayStyle trainerStatusBar() => SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: TC.isDark ? Brightness.light : Brightness.dark,
  statusBarBrightness: TC.isDark ? Brightness.dark : Brightness.light,
);

ThemeData trainerTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    brightness: TC.palette.brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: TC.primary,
      brightness: TC.palette.brightness,
      primary: TC.primary,
      onPrimary: TC.contrastOn(TC.primary),
      secondaryContainer: TC.navPill,
      surface: TC.card,
      onSurface: TC.ink,
    ),
    scaffoldBackgroundColor: TC.canvas,
    splashFactory: InkRipple.splashFactory,
  );
  return base.copyWith(
    pageTransitionsTheme: resoniaPageTransitions,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: TC.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      hintStyle: TextStyle(color: TC.muted, fontSize: 15),
      labelStyle: TextStyle(color: TC.muted, fontSize: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: TC.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: TC.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: TC.primary, width: 1.5),
      ),
    ),
    textTheme: base.textTheme.apply(bodyColor: TC.ink, displayColor: TC.ink),
    appBarTheme: AppBarTheme(
      backgroundColor: TC.canvas,
      surfaceTintColor: Colors.transparent,
      foregroundColor: TC.ink,
      elevation: 0,
      systemOverlayStyle: trainerStatusBar(),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: TC.card,
      surfaceTintColor: Colors.transparent,
    ),
    chipTheme: base.chipTheme.copyWith(
      // Same shape and colours as [OptionChip] (Figma 89/95).
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      side: BorderSide(color: TC.line),
      backgroundColor: TC.card,
      selectedColor: TC.sun,
      checkmarkColor: TC.onSun,
      secondaryLabelStyle: TextStyle(
        color: TC.onSun,
        fontWeight: FontWeight.w600,
        fontFamily: 'Inter',
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      labelStyle: TextStyle(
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
        side: BorderSide(color: TC.line),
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
  static TextStyle get display => TextStyle(
    fontFamily: 'Manrope',
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: TC.ink,
    height: 1.2,
    letterSpacing: -0.2,
  );

  /// Step titles inside a flow (welcome, onboarding result, lesson pages).
  /// The name is historical: it is Manrope ExtraBold like every heading.
  static TextStyle get serifTitle => TextStyle(
    fontFamily: 'Manrope',
    fontSize: 30,
    fontWeight: FontWeight.w800,
    color: TC.ink,
    height: 1.15,
    letterSpacing: -0.3,
  );

  /// Page titles ("Bugün sesin nasıl?", "Gelişim"): Manrope ExtraBold 30.
  static TextStyle get h1 => TextStyle(
    fontSize: 30,
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w800,
    color: TC.ink,
    height: 1.2,
    letterSpacing: -0.5,
  );
  static TextStyle get h2 => TextStyle(
    fontSize: 22,
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w800,
    color: TC.ink,
    height: 1.15,
    letterSpacing: -0.8,
  );
  static TextStyle get h3 => TextStyle(
    fontSize: 18,
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w800,
    color: TC.ink,
  );

  /// Section heading in sentence case ("Hızlı egzersizler").
  static TextStyle get section => TextStyle(
    fontSize: 16,
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w800,
    color: TC.ink,
    letterSpacing: -0.3,
  );
  static TextStyle get title => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: TC.ink,
    height: 1.5,
  );

  /// 15 pt (DESIGN-20, user decision 2026-11-19): readable for older
  /// learners without zooming.
  static TextStyle get body =>
      TextStyle(fontSize: 15, color: TC.body, height: 1.45);

  /// Medium weight: Manrope's regular strokes render too thin at 12 pt to
  /// keep the muted colour at 4.5:1.
  static TextStyle get small => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: TC.muted,
    height: 1.4,
  );
  static TextStyle get caps => TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: TC.muted,
    letterSpacing: 1.5,
  );

  /// Eyebrow over a page title: blue capitals, widely tracked (DESIGN-19).
  static TextStyle get crumb => TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w800,
    color: TC.eyebrow,
    letterSpacing: 1.5,
  );

  /// The label at the top of a hero card: eyebrow blue (DESIGN-19).
  static TextStyle get heroCaps => TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w800,
    color: TC.eyebrow,
    letterSpacing: 1.5,
  );
}

/// Capitals for labels. Dart's toUpperCase ignores Turkish, where i
/// capitalises to İ and ı to I.
String trCaps(String label) => Lang.en
    ? label.toUpperCase()
    : label.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

/// A tap haptic, gated by the learner's haptics setting (see [pressHaptic]).
void tapHaptic(BuildContext context) => pressHaptic(context);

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
    this.foreground,
    this.leading,
  });

  final String label;
  final VoidCallback? onPressed;

  /// A brand mark drawn before the label when there is no [icon].
  final Widget? leading;

  /// Text and icon colour when lit; null picks it from the fill.
  final Color? foreground;

  /// Null uses the exercise page's own colour ([StageTheme]), elsewhere the
  /// blue action fill, including on a [HeroCard].
  final Color? color;
  final IconData? icon;
  final bool chevron;
  final bool busy;

  @override
  State<BigButton> createState() => _BigButtonState();
}

class _BigButtonState extends State<BigButton> {
  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.busy;
    final lit = enabled || widget.busy;
    final stage = StageTheme.maybeOf(context)?.field;
    final base = widget.color ?? stage ?? TC.sun;
    final fill = lit ? base : TC.line;
    final plain = base == Colors.white || base == TC.card;
    // Brand actions carry a subtle gradient and tinted shadow; neutral
    // secondary buttons keep their outlined surface.
    final soft = lit && (base == TC.sun || base == TC.primary || base == stage);
    final fg = !lit ? TC.muted : widget.foreground ?? TC.contrastOn(base);
    // Its own node with its own action: inside a list item the button would
    // otherwise melt into the item and VoiceOver could not activate it.
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: widget.label,
      onTap: enabled ? widget.onPressed : null,
      excludeSemantics: true,
      child: Pressable(
        onTap: enabled ? widget.onPressed : null,
        builder: (context, _) => AnimatedContainer(
          duration: ResoniaMotion.of(context, ResoniaMotion.quick),
          height: 56,
          decoration: BoxDecoration(
            color: soft ? null : fill,
            gradient: soft
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [base, _shade(base, -0.035)],
                  )
                : null,
            borderRadius: BorderRadius.circular(soft ? 19 : 18),
            border: plain ? Border.all(color: TC.line) : null,
            boxShadow: soft
                ? [
                    BoxShadow(
                      color: base.withValues(alpha: 0.16),
                      offset: const Offset(0, 4),
                      blurRadius: 10,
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
                      ] else if (widget.leading != null) ...[
                        widget.leading!,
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
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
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
    );
  }
}

/// Sign in with Apple, drawn the way Apple's guidelines ask: black with
/// white text on the light palette, white with black text on the dark one.
/// The only place pure black/white is written by hand (brand rule, not a
/// palette colour).
class AppleSignInButton extends StatelessWidget {
  const AppleSignInButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => BigButton(
    label: label,
    onPressed: onPressed,
    busy: busy,
    icon: Ic.apple,
    color: TC.isDark ? Colors.white : Colors.black,
    foreground: TC.isDark ? Colors.black : Colors.white,
  );
}

/// Continue with Google: a neutral outlined button with a blue "G" mark.
/// A placeholder mark until the official asset is added with the backend.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => BigButton(
    label: label,
    onPressed: onPressed,
    busy: busy,
    color: TC.card,
    foreground: TC.ink,
    leading: const Text(
      'G',
      style: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 19,
        fontWeight: FontWeight.w800,
        color: Color(0xFF4285F4),
        height: 1,
      ),
    ),
  );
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
              tapHaptic(context);
              onPressed!();
            },
      style: TextButton.styleFrom(
        foregroundColor: TC.ink,
        // On an exercise page it takes the family's soft colour.
        backgroundColor: StageTheme.maybeOf(context)?.soft ?? TC.navPill,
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
      // DESIGN-19: a 120° navy-to-blue wash on a blue hairline, soft drop.
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-1, -0.6),
          end: Alignment(1, 0.6),
          colors: [TC.heroFrom, TC.heroTo],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: TC.heroLine),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            offset: Offset(0, 8),
            blurRadius: 24,
            spreadRadius: -6,
          ),
        ],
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
              HeroOrbs.plan => [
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
              HeroOrbs.level => [
                _Orb(right: -55, top: -74, size: 170, width: 28, c: TC.coral),
              ],
              HeroOrbs.none => const <Widget>[],
            },
          Padding(padding: padding, child: child),
        ],
      ),
    ),
  );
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
      color: TC.heroGlass,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: TC.onHero,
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
          decoration: BoxDecoration(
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
          icon: Icon(icon, color: TC.body, size: 20),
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
    this._color,
    this.height = 8,
    this._track,
  });
  final double value;
  final Color? _color;
  Color get color => _color ?? TC.orange;
  final double height;
  final Color? _track;
  Color get track => _track ?? TC.orangeTrack;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height),
    child: Stack(
      children: [
        Container(height: height, color: track),
        AnimatedFractionallySizedBox(
          duration: ResoniaMotion.slow,
          curve: Curves.easeOutCubic,
          widthFactor: value.clamp(0.0, 1.0),
          child: Container(height: height, color: color),
        ),
      ],
    ),
  );
}

/// Compact brand signature used above the two application modes.
class VocalartWordmark extends StatelessWidget {
  const VocalartWordmark({super.key, this.color});

  /// Glyph and text colour on a coloured stage; null keeps the brand blue
  /// mark and ink text.
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Vocalart',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Ic.audioLines, color: color ?? TC.primary, size: 26),
        const SizedBox(width: 8),
        Text(
          'vocalart',
          style: TT.h2.copyWith(letterSpacing: -0.8, color: color),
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
    this._progressColor,
    this.counter,
    this.onBack,
    this.trailing,
  });
  final String? title;
  final Widget? leading;
  final double? progress;
  final Color? _progressColor;
  Color get progressColor => _progressColor ?? TC.primary;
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
                    style: TextStyle(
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
    this._color,
    this.border,
    this.radius = 18,
    this.ledge,
    this.lift = true,
    this.hairline = true,
  });
  final Widget child;
  final EdgeInsets padding;

  /// False drops a plain card's hairline: the borderless white surfaces of
  /// the Exercises and Today tabs (DESIGN-EX10).
  final bool hairline;

  /// With a tap the card is pressable and is drawn as a [DeckCard] (hard
  /// shadow, sinks when pressed): docs/DESIGN_LANGUAGE.md §3.
  final VoidCallback? onTap;
  final Color? _color;
  Color get color => _color ?? TC.card;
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
              : plain && hairline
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
                    tapHaptic(context);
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
    this._color,
    this.border,
    this.padding = const EdgeInsets.all(16),
    this.radius = 18,
    this.semanticLabel,
  });

  /// Depth of the hard shadow; a press moves the card down by all of it.
  static const depth = 5.0;

  final Widget child;
  final VoidCallback? onTap;
  final Color? _color;
  Color get color => _color ?? TC.card;
  final Color? border;
  final EdgeInsets padding;
  final double radius;
  final String? semanticLabel;

  @override
  State<DeckCard> createState() => _DeckCardState();
}

class _DeckCardState extends State<DeckCard> {
  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final plain = widget.color == TC.card || widget.color == Colors.white;
    final shadow = plain ? TC.cardShadow : _shade(widget.color, -0.08);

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
        onTap: widget.onTap,
        child: Pressable(
          onTap: widget.onTap,
          excludeFromSemantics: true,
          feel: PressFeel.sink,
          sinkDepth: DeckCard.depth,
          builder: (context, sunk) => Padding(
            padding: const EdgeInsets.only(bottom: DeckCard.depth),
            child: AnimatedContainer(
              duration: ResoniaMotion.of(context, ResoniaMotion.press),
              curve: ResoniaMotion.curve,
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
  const TiltTag(this.text, {super.key, this._color});
  final String text;
  final Color? _color;
  Color get color => _color ?? TC.sun;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
    child: Text(
      text,
      style: TextStyle(
        // Read against its own fill: the accent is a dark blue now.
        color: TC.contrastOn(color),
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
    // A screen reader activates the node itself: excludeSemantics drops
    // the inner tap (dogfood 2026-12-07).
    onTap: onTap,
    child: Material(
      // Figma 89/95: purple when chosen, white otherwise, rounded square.
      // The hairline keeps an unchosen chip visible on a white sheet.
      color: selected ? TC.primarySoft : TC.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? TC.primary : TC.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          tapHaptic(context);
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                Icon(Ic.check, color: TC.primary, size: 12),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected ? TC.primary : TC.body,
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
    this._color,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool multi;
  final String? leading;
  final String? trailing;
  final Color? _color;
  Color get color => _color ?? TC.primary;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: onTap,
      child: AnimatedContainer(
        duration: ResoniaMotion.quick,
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
            tapHaptic(context);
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
    duration: ResoniaMotion.quick,
    width: 22,
    height: 22,
    decoration: BoxDecoration(
      color: selected ? color : TC.card,
      shape: multi ? BoxShape.rectangle : BoxShape.circle,
      borderRadius: multi ? BorderRadius.circular(6) : null,
      border: Border.all(color: selected ? color : TC.faint, width: 1.6),
    ),
    child: selected
        ? Icon(Ic.check, size: 16, color: TC.contrastOn(color))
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
    this._color,
    this.joined = false,
  });
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  final Color? _color;
  Color get color => _color ?? TC.primary;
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
                  tapHaptic(context);
                  onChanged(v);
                },
                child: AnimatedContainer(
                  duration: ResoniaMotion.quick,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: v == selected
                        ? (_color ??
                              StageTheme.maybeOf(context)?.soft ??
                              TC.primarySoft)
                        : TC.card,
                    borderRadius: BorderRadius.circular(joined ? 10 : 14),
                  ),
                  child: Text(
                    label(v),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: v == selected
                          ? (_color == null ? TC.ink : TC.contrastOn(color))
                          : TC.ink,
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
  TextStyle? style,
  TextAlign align = TextAlign.start,
}) {
  style ??= TextStyle(fontSize: 14.5, color: TC.ink, height: 1.4);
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

/// DESIGN-20 page position of a short slide deck: one gold pill for the
/// current page, small dots for the rest. Announced as "Page 1 of 3".
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.index});
  final int count;
  final int index;
  @override
  Widget build(BuildContext context) => Semantics(
    label: tr('Sayfa ${index + 1} / $count', 'Page ${index + 1} of $count'),
    excludeSemantics: true,
    child: Row(
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: ResoniaMotion.quick,
            margin: const EdgeInsets.only(right: 6),
            width: i == index ? 26 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i <= index ? TC.sun : TC.orangeTrack,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    ),
  );
}

/// DESIGN-20 one practical tip under a slide: a gold bulb on a soft gold
/// strip. Information only, never a tap.
class TipRow extends StatelessWidget {
  const TipRow(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: TC.warnSoft,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Ic.lightbulb, size: 18, color: TC.sunInk),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TT.small.copyWith(color: TC.onStreak, height: 1.4),
          ),
        ),
      ],
    ),
  );
}

/// DESIGN-19 tinted icon square of a list row: the glyph in [TC.tints]
/// colour on 12 % of it.
class TintIcon extends StatelessWidget {
  const TintIcon(
    this.icon, {
    super.key,
    this.tint = 0,
    this.tone,
    this.size = 40,
  });
  final IconData icon;
  final int tint;

  /// The exercise family the row leads to; its colours instead of [tint].
  final StageTone? tone;
  final double size;
  @override
  Widget build(BuildContext context) {
    final own = TC.tints[tint % TC.tints.length];
    final (fill, c) = tone == null
        ? (own.withValues(alpha: 0.12), own)
        : familyTint(tone!);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: c, size: size * 0.5),
    );
  }
}

/// DESIGN-19 counted figure in a small card: the number large, what it
/// counts under it, a tinted badge top right. Shows a state; never a tap.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.tint = 0,
    this.semanticLabel,
    this.compact = false,
    this.pastel,
  });
  final String value;
  final String label;
  final IconData? icon;
  final int tint;
  final String? semanticLabel;

  /// One line high: tinted icon on the left, the figure beside it.
  final bool compact;

  /// DESIGN-41: a compact tile on this [TC.deckTints] face (cycled), with
  /// no hairline and its icon on a white disc. Null keeps the white tile.
  final int? pastel;
  @override
  Widget build(BuildContext context) {
    final c = TC.tints[tint % TC.tints.length];
    if (compact) {
      final face = pastel == null
          ? null
          : TC.deckTints[pastel! % TC.deckTints.length];
      return Semantics(
        container: true,
        label: semanticLabel,
        excludeSemantics: semanticLabel != null,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: face ?? TC.card,
            borderRadius: BorderRadius.circular(16),
            border: face == null ? Border.all(color: TC.line) : null,
          ),
          child: Row(
            children: [
              if (icon != null && face != null) ...[
                IconDisc(icon!, color: c),
                const SizedBox(width: 12),
              ] else if (icon != null) ...[
                TintIcon(icon!, tint: tint, size: 36),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: TC.ink,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TT.small,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 96),
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        decoration: BoxDecoration(
          color: TC.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: TC.line),
        ),
        child: Stack(
          children: [
            if (icon != null)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 27,
                  height: 27,
                  decoration: BoxDecoration(
                    color: c,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 15, color: TC.canvas),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                      color: TC.ink,
                      height: 1,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(label, style: TT.small),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// DESIGN-19 grouped list: one bordered card, rows split by hairlines.
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: TC.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: TC.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: TC.line),
          children[i],
        ],
      ],
    ),
  );
}

/// One row of a [RowGroup]: tinted icon, title, muted line, trailing
/// (an arrow by default when it opens something).
class GroupRow extends StatelessWidget {
  const GroupRow({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleMaxLines = 2,
    this.leading,
    this.trailing,
    this.onTap,
    this.dim = false,
  });
  final String title;
  final String? subtitle;

  /// Null keeps explanatory text fully readable, including large text sizes.
  final int? subtitleMaxLines;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Done rows: the title steps back.
  final bool dim;
  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: onTap == null
          ? null
          : () {
              tapHaptic(context);
              onTap!();
            },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                        color: dim ? TC.muted : TC.ink,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: subtitleMaxLines,
                        overflow: subtitleMaxLines == null
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                        style: TT.small,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // A word on the right may not push the title out at large text.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                ),
                child:
                    trailing ??
                    (onTap == null
                        ? const SizedBox.shrink()
                        : Icon(Ic.arrowRight, size: 18, color: TC.muted)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// DESIGN-19 section head: blue eyebrow, sentence-case title, an optional
/// count on the right.
class SectionHead extends StatelessWidget {
  const SectionHead({
    super.key,
    required this.eyebrow,
    required this.title,
    this.count,
  });
  final String eyebrow;
  final String title;
  final String? count;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(trCaps(eyebrow), style: TT.crumb),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: TT.section),
              ),
            ),
            if (count != null)
              Text(
                count!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: TC.muted,
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

/// The soft blue glow at the top right of a page (DESIGN-19).
class PageGlow extends StatelessWidget {
  const PageGlow({super.key});
  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.6, -0.75),
            radius: 0.7,
            colors: [TC.glow, Color(0x003F7FE8)],
          ),
        ),
      ),
    ),
  );
}
