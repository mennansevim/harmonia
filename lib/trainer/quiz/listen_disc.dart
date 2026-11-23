import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import '../../domain/lang.dart';
import '../ui/kit.dart';

/// Round listen button (DESIGN-21, glass in DESIGN-24): a liquid-glass orb
/// inside a clear bubble with the track ring.
///
/// While a sound plays the ring fills over its length; in a timed question
/// it shows the time left instead. After a right answer ([celebrate]) the
/// ring turns green and closes, the disc becomes a green tick and a few
/// sparks fly out (DESIGN-23, user choice: option 2).
class ListenDisc extends StatefulWidget {
  const ListenDisc({
    super.key,
    required this.color,
    required this.playing,
    required this.onTap,
    this.playLength,
    this.timeFraction,
    this.secondsLeft,
    this.celebrate = false,
    this.label,
    this.discSize,
  });
  final Color color;
  final ValueNotifier<bool> playing;
  final VoidCallback? onTap;

  /// How long the sound that just started lasts; the ring fills over it.
  final Duration Function()? playLength;
  final double? timeFraction;
  final int? secondsLeft;

  /// True once the question was answered right.
  final bool celebrate;

  /// Optional first-listen or named-reference caption and accessibility label.
  final String? label;

  /// Drawn size of the disc alone; the caption under it keeps its own
  /// size. Null draws it at its natural size.
  final double? discSize;

  @override
  State<ListenDisc> createState() => _ListenDiscState();
}

class _ListenDiscState extends State<ListenDisc> with TickerProviderStateMixin {
  late final AnimationController _fill = AnimationController(vsync: this);
  late final AnimationController _win = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );

  /// Ring value when the right answer came; the green ring closes from it.
  double _winFrom = 0;
  var _dependenciesReady = false;

  static const _size = 164.0;

  @override
  void initState() {
    super.initState();
    widget.playing.addListener(_onPlaying);
    if (widget.celebrate) _win.value = 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dependenciesReady) return;
    _dependenciesReady = true;
    if (widget.playing.value) _onPlaying();
  }

  @override
  void didUpdateWidget(ListenDisc old) {
    super.didUpdateWidget(old);
    if (old.playing != widget.playing) {
      old.playing.removeListener(_onPlaying);
      widget.playing.addListener(_onPlaying);
    }
    if (widget.celebrate && !old.celebrate) {
      _winFrom = old.timeFraction ?? _fill.value;
      ResoniaMotion.reduced(context) ? _win.value = 1 : _win.forward(from: 0);
    } else if (!widget.celebrate && old.celebrate) {
      _win.value = 0;
    }
  }

  void _onPlaying() {
    if (!mounted || !_dependenciesReady) return;
    if (!widget.playing.value) {
      _fill.value = 0;
      return;
    }
    final length = widget.playLength?.call() ?? Duration.zero;
    if (length <= Duration.zero || ResoniaMotion.reduced(context)) {
      _fill.value = 1;
      return;
    }
    _fill.duration = length;
    _fill.forward(from: 0);
  }

  @override
  void dispose() {
    widget.playing.removeListener(_onPlaying);
    _fill.dispose();
    _win.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: !widget.celebrate,
    excludeSemantics: true,
    label: widget.celebrate
        ? tr('Doğru', 'Right')
        : widget.label ??
              (widget.secondsLeft != null
                  ? tr(
                      'Tekrar dinle, ${widget.secondsLeft} sn',
                      'Listen again, ${widget.secondsLeft} s',
                    )
                  : tr('Tekrar dinle', 'Listen again')),
    child: GestureDetector(
      onTap: widget.onTap,
      child: ValueListenableBuilder<bool>(
        valueListenable: widget.playing,
        builder: (context, isPlaying, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: Listenable.merge([_fill, _win]),
              builder: (context, _) {
                final size = widget.discSize;
                final disc = _disc(isPlaying);
                return size == null
                    ? disc
                    : SizedBox.square(
                        dimension: size,
                        child: FittedBox(child: disc),
                      );
              },
            ),
            const SizedBox(height: 12),
            // After a right answer "listen again" no longer applies; the
            // caption keeps its height so nothing below jumps.
            Visibility.maintain(visible: !widget.celebrate, child: _caption()),
          ],
        ),
      ),
    ),
  );

  Widget _disc(bool isPlaying) {
    final won = widget.celebrate;
    final t = _win.value;
    // Ring closes over the first half, the tick pops in the middle, the
    // sparks fly over the second half.
    final close = Curves.easeOutCubic.transform((t / 0.5).clamp(0.0, 1.0));
    final pop = _popScale(((t - 0.3) / 0.4).clamp(0.0, 1.0));
    final spark = ((t - 0.45) / 0.55).clamp(0.0, 1.0);
    final ringValue = won
        ? _winFrom + (1 - _winFrom) * close
        : widget.timeFraction ?? _fill.value;
    final ringColor = won ? TC.green : widget.color;
    return SizedBox.square(
      dimension: _size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // DESIGN-24 liquid glass: a clear bubble the ring sits in.
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: const Alignment(-0.35, -0.45),
                radius: 0.95,
                colors: [
                  Color.lerp(TC.card, Colors.white, 0.6)!,
                  Color.lerp(TC.card, ringColor, 0.06)!,
                  Color.lerp(TC.card, ringColor, 0.16)!,
                ],
                stops: const [0, 0.6, 1],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: TC.isDark ? 0.18 : 0.9),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: ringColor.withValues(alpha: 0.18),
                  offset: const Offset(0, 14),
                  blurRadius: 30,
                  spreadRadius: -6,
                ),
              ],
            ),
            child: const SizedBox.expand(),
          ),
          IgnorePointer(
            child: CustomPaint(
              size: const Size.square(_size),
              painter: _GlassPainter(rim: true),
            ),
          ),
          SizedBox.square(
            dimension: 146,
            child: CircularProgressIndicator(
              value: ringValue,
              strokeWidth: 6,
              strokeCap: StrokeCap.round,
              color: ringColor,
              backgroundColor: TC.orangeTrack,
            ),
          ),
          if (won && spark > 0 && spark < 1)
            IgnorePointer(
              child: CustomPaint(
                size: const Size.square(_size),
                painter: _SparkPainter(spark),
              ),
            ),
          Transform.scale(
            scale: won ? pop : (isPlaying ? 0.96 : 1),
            child: _GlassOrb(
              tint: won && t >= 0.3 ? TC.green : widget.color,
              icon: won && t >= 0.3
                  ? Ic.check
                  : isPlaying
                  ? Ic.audioLines
                  : Ic.play,
            ),
          ),
        ],
      ),
    );
  }

  /// 1 → 0.85 → 1.12 → 1: a short squash before the tick lands.
  static double _popScale(double p) {
    if (p <= 0) return 1;
    if (p < 0.3) return 1 - 0.15 * (p / 0.3);
    if (p < 0.7) return 0.85 + 0.27 * ((p - 0.3) / 0.4);
    return 1.12 - 0.12 * ((p - 0.7) / 0.3);
  }

  Widget _caption() {
    final secondsLeft = widget.secondsLeft;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (secondsLeft == null && widget.label == null) ...[
          Icon(Ic.rotateCcw, size: 15, color: TC.body),
          const SizedBox(width: 6),
        ],
        Text(
          widget.label ??
              (secondsLeft != null
                  ? tr('$secondsLeft sn', '$secondsLeft s')
                  : tr('Tekrar dinle', 'Listen again')),
          style: TT.small.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

/// Eight small sparks, sun and green, flying out of the ring and fading.
/// The tinted liquid-glass orb at the centre: lit from the top left, a
/// soft coloured shadow under it, a specular highlight and a faint
/// iridescent rim. The glyph is white on a deep tint, ink on a light one.
class _GlassOrb extends StatelessWidget {
  const _GlassOrb({required this.tint, required this.icon});
  final Color tint;
  final IconData icon;

  static const _d = 100.0;

  @override
  Widget build(BuildContext context) {
    final light = tint.computeLuminance() > 0.45;
    return SizedBox.square(
      dimension: _d,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: const Alignment(-0.35, -0.5),
                radius: 0.95,
                colors: [
                  Color.lerp(tint, Colors.white, 0.6)!,
                  Color.lerp(tint, Colors.white, 0.12)!,
                  Color.lerp(tint, Colors.black, 0.18)!,
                ],
                stops: const [0, 0.5, 1],
              ),
              boxShadow: [
                BoxShadow(
                  color: tint.withValues(alpha: 0.45),
                  offset: const Offset(0, 9),
                  blurRadius: 18,
                  spreadRadius: -3,
                ),
              ],
            ),
            child: const SizedBox.expand(),
          ),
          const IgnorePointer(
            child: CustomPaint(
              size: Size.square(_d),
              painter: _GlassPainter(rim: false),
            ),
          ),
          Icon(
            icon,
            size: 42,
            color: TC.contrastOn(tint),
            shadows: light
                ? null
                : [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      offset: const Offset(0, 1.5),
                      blurRadius: 3,
                    ),
                  ],
          ),
        ],
      ),
    );
  }
}

/// Light on glass: a specular highlight at the top left, a small caustic
/// at the bottom right and, on the orb, a thin iridescent rim. Pure
/// drawing; its colours are light, not palette tokens.
class _GlassPainter extends CustomPainter {
  const _GlassPainter({required this.rim});

  /// The outer bubble: a wider, fainter highlight and no rainbow.
  final bool rim;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    // Specular highlight: a tilted soft ellipse.
    canvas.save();
    canvas.translate(c.dx - r * 0.32, c.dy - r * 0.5);
    canvas.rotate(-0.5);
    final hl = Rect.fromCenter(
      center: Offset.zero,
      width: r * (rim ? 0.9 : 0.78),
      height: r * (rim ? 0.36 : 0.34),
    );
    canvas.drawOval(
      hl,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: rim ? 0.75 : 0.85),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(hl),
    );
    canvas.restore();
    // Caustic: light gathering at the bottom right inside the glass.
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.78),
      0.25,
      1.0,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = r * 0.07
        ..color = Colors.white.withValues(alpha: rim ? 0.35 : 0.4),
    );
    if (!rim) {
      // A thin rainbow edge, as on a soap bubble.
      canvas.drawCircle(
        c,
        r - 1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..shader = SweepGradient(
            colors: [
              Colors.white.withValues(alpha: 0.7),
              const Color(0x66FF9ED8),
              const Color(0x6699E8FF),
              const Color(0x66C8FF9E),
              Colors.white.withValues(alpha: 0.7),
            ],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }
  }

  @override
  bool shouldRepaint(_GlassPainter old) => old.rim != rim;
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final eased = Curves.easeOutCubic.transform(t);
    final fade = (1 - t).clamp(0.0, 1.0);
    for (var i = 0; i < 8; i++) {
      final a = -math.pi / 2 + i * math.pi / 4 + math.pi / 8;
      final r = 76 + 34 * eased;
      final p = c + Offset(math.cos(a), math.sin(a)) * r;
      final paint = Paint()
        ..color = (i.isEven ? TC.sunInk : TC.green).withValues(alpha: fade);
      canvas.drawCircle(p, i.isEven ? 4.5 : 3.5, paint);
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.t != t;
}
