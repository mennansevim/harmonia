import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import '../../domain/lang.dart';
import '../ui/kit.dart';

/// Round listen button, "echo rings" (DESIGN-25, user choice 2026-12-03,
/// `design-exports/play-tusu-2026-12-03` option 04): a flat disc in the
/// skill colour.
///
/// Before the first listen one soft halo breathes out of the disc three
/// times to say "tap me"; it never comes back after the first tap. While a sound plays,
/// three rings ripple out of the disc like a sound wave. A timed question
/// shows the time left as a thin ring. After a right answer ([celebrate])
/// a green ring closes, the disc becomes a green tick with a short squash
/// and a few sparks fly out (DESIGN-23, option 2). Reduced motion keeps
/// the colours and icons and drops the halo, ripples and sparks.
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

  /// How long the sound that just started lasts. The echo design shows
  /// that a sound is playing, not its length, so the disc no longer reads
  /// it; callers may still pass it.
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
  /// One ripple cycle; three rings run a third of it apart.
  late final AnimationController _echo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  /// The "tap me" halo before the first listen.
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  late final AnimationController _win = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );

  /// Ring value when the right answer came; the green ring closes from it.
  double _winFrom = 0;

  /// The disc was tapped or played once; the halo is done.
  var _heard = false;

  /// The three breaths already ran on this disc.
  var _breathed = false;
  var _dependenciesReady = false;

  static const _size = 164.0;
  static const _core = 108.0;

  @override
  void initState() {
    super.initState();
    widget.playing.addListener(_sync);
    if (widget.celebrate) _win.value = 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dependenciesReady = true;
    _sync();
  }

  @override
  void didUpdateWidget(ListenDisc old) {
    super.didUpdateWidget(old);
    if (old.playing != widget.playing) {
      old.playing.removeListener(_sync);
      widget.playing.addListener(_sync);
    }
    if (widget.celebrate && !old.celebrate) {
      _winFrom = old.timeFraction ?? 0;
      ResoniaMotion.reduced(context) ? _win.value = 1 : _win.forward(from: 0);
    } else if (!widget.celebrate && old.celebrate) {
      _win.value = 0;
    }
    _sync();
  }

  /// Runs the ripples while a sound plays and the halo until the first
  /// listen; everything stands still under reduced motion.
  void _sync() {
    if (!mounted || !_dependenciesReady) return;
    final reduced = ResoniaMotion.reduced(context);
    final playing = widget.playing.value && !widget.celebrate;
    if (widget.playing.value) _heard = true;
    if (playing && !reduced) {
      if (!_echo.isAnimating) _echo.repeat();
    } else {
      _echo
        ..stop()
        ..value = 0;
    }
    final breathe =
        !_heard &&
        !playing &&
        !reduced &&
        !widget.celebrate &&
        widget.onTap != null;
    if (breathe) {
      // Three breaths, then rest: a cue, not a loop on screen.
      if (!_breath.isAnimating && !_breathed) {
        _breathed = true;
        _breath.repeat(count: 3);
      }
    } else {
      _breath
        ..stop()
        ..value = 0;
    }
  }

  void _tap() {
    _heard = true;
    widget.onTap?.call();
    _sync();
  }

  @override
  void dispose() {
    widget.playing.removeListener(_sync);
    _echo.dispose();
    _breath.dispose();
    _win.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: !widget.celebrate,
    excludeSemantics: true,
    // A screen reader activates the node itself: excludeSemantics drops
    // the inner tap (dogfood 2026-12-07).
    onTap: widget.onTap == null ? null : _tap,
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
      onTap: widget.onTap == null ? null : _tap,
      child: ValueListenableBuilder<bool>(
        valueListenable: widget.playing,
        builder: (context, isPlaying, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: Listenable.merge([_echo, _breath, _win]),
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
    final tick = won && t >= 0.3;
    final tint = tick ? TC.green : widget.color;
    final timed = widget.timeFraction;
    final showRing = won || timed != null;
    final ringValue = won ? _winFrom + (1 - _winFrom) * close : timed ?? 0;
    final rippling = isPlaying && !won && _echo.isAnimating;
    return SizedBox.square(
      key: const Key('listen_disc_echo'),
      dimension: _size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (_breath.isAnimating || rippling)
            IgnorePointer(
              child: CustomPaint(
                key: rippling ? const Key('listen_disc_ripples') : null,
                size: const Size.square(_size),
                painter: _EchoPainter(
                  color: widget.color,
                  coreRadius: _core / 2,
                  echo: rippling ? _echo.value : null,
                  breath: rippling ? null : _breath.value,
                ),
              ),
            ),
          if (showRing)
            SizedBox.square(
              dimension: 146,
              child: CircularProgressIndicator(
                value: ringValue,
                strokeWidth: 4,
                strokeCap: StrokeCap.round,
                color: won ? TC.green : widget.color,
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
          AnimatedScale(
            scale: won ? pop : (isPlaying ? 0.96 : 1),
            duration: won ? Duration.zero : ResoniaMotion.press,
            curve: Curves.easeOut,
            child: AnimatedContainer(
              duration: ResoniaMotion.quick,
              width: _core,
              height: _core,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tint,
                boxShadow: [
                  BoxShadow(
                    color: tint.withValues(alpha: TC.isDark ? 0.35 : 0.42),
                    offset: const Offset(0, 12),
                    blurRadius: 26,
                    spreadRadius: -10,
                  ),
                ],
              ),
              child: AnimatedSwitcher(
                duration: ResoniaMotion.quick,
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.7, end: 1.0).animate(a),
                    child: child,
                  ),
                ),
                child: Icon(
                  tick
                      ? Ic.check
                      : isPlaying
                      ? Ic.audioLines
                      : Ic.play,
                  key: ValueKey(
                    tick
                        ? 'check'
                        : isPlaying
                        ? 'lines'
                        : 'play',
                  ),
                  size: 44,
                  color: TC.contrastOn(tint),
                ),
              ),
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
        // Wraps instead of overflowing with very large text on a narrow
        // phone (layout audit 2026-12-07).
        Flexible(
          child: Text(
            widget.label ??
                (secondsLeft != null
                    ? tr('$secondsLeft sn', '$secondsLeft s')
                    : tr('Tekrar dinle', 'Listen again')),
            textAlign: TextAlign.center,
            style: TT.small.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// The rings around the disc: while playing, three rings a third of a
/// cycle apart grow from the disc edge to 1.72× and fade; before the first
/// listen, one filled halo swells to 1.22× and fades, then rests.
class _EchoPainter extends CustomPainter {
  _EchoPainter({
    required this.color,
    required this.coreRadius,
    this.echo,
    this.breath,
  });
  final Color color;
  final double coreRadius;
  final double? echo;
  final double? breath;

  /// Strong ease-out, as the web mock's cubic-bezier(.23, 1, .32, 1).
  static const _out = Cubic(0.23, 1, 0.32, 1);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final e = echo;
    if (e != null) {
      for (var k = 0; k < 3; k++) {
        final t = (e + k / 3) % 1;
        final grow = _out.transform(t);
        final r = coreRadius * (1 + 0.72 * grow);
        final a = 0.55 * (1 - t);
        canvas
          ..drawCircle(
            c,
            r,
            Paint()..color = color.withValues(alpha: 0.08 * (1 - t)),
          )
          ..drawCircle(
            c,
            r,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = color.withValues(alpha: a),
          );
      }
    }
    final b = breath;
    if (b != null) {
      // 0 → 0.5: swell and fade out; 0.5 → 1: come back in, unseen.
      final swell = math.sin(b * math.pi);
      final out = b < 0.5 ? b * 2 : 0.0;
      final r = coreRadius * (1 + 0.22 * swell);
      canvas.drawCircle(
        c,
        r,
        Paint()..color = color.withValues(alpha: 0.18 * (1 - out) * swell),
      );
    }
  }

  @override
  bool shouldRepaint(_EchoPainter old) =>
      old.echo != echo || old.breath != breath || old.color != color;
}

/// Eight small sparks, sun and green, flying out of the ring and fading.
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
