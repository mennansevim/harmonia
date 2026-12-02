import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import '../../domain/lang.dart';
import '../content/did_you_know.dart';
import '../ui/kit.dart';
import '../ui/mascot_clip.dart';

/// Launch screen (DESIGN-25): the guide bird takes over from the native
/// launch image on the same spot and waves hello, sound rings spread and a
/// few notes float off it, then it rises as the wordmark, a one-line
/// promise and one "Did you know?" fact come in. A thin bar shows the wait.
/// Ends by itself after [duration]; a tap skips it. With reduced motion
/// everything is shown at rest at once.
class LaunchSplash extends StatefulWidget {
  const LaunchSplash({
    super.key,
    required this.onDone,
    this.duration = const Duration(milliseconds: 2800),
    this.random,
  });

  final VoidCallback onDone;
  final Duration duration;
  final math.Random? random;

  /// Size of the bird; the native launch image is drawn at the same size
  /// and centre (ios/Runner/Base.lproj/LaunchScreen.storyboard).
  static const birdSize = 200.0;

  /// A still of the hello clip's first frame, the same picture as the
  /// native launch image.
  static const stillAsset = 'assets/mascot/launch_hello.png';

  @override
  State<LaunchSplash> createState() => _LaunchSplashState();
}

class _LaunchSplashState extends State<LaunchSplash>
    with SingleTickerProviderStateMixin {
  late final DidYouKnow _fact = pickDidYouKnow(widget.random ?? math.Random());
  late final AnimationController _t =
      AnimationController(vsync: this, duration: widget.duration)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) _finish();
        });
  bool _finished = false;

  /// True while the app's first frame is held back (see [initState]).
  bool _holding = false;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    // Keep the native launch image up until the bird's still is decoded:
    // otherwise the first Flutter frame is an empty canvas between two
    // birds. Never held for long (the timer), and only on a cold start.
    final binding = WidgetsBinding.instance;
    if (!binding.firstFrameRasterized) {
      _holding = true;
      binding.deferFirstFrame();
      Future<void>.delayed(const Duration(milliseconds: 600), _release);
    }
    // The clock starts once the first frame is on screen: a slow first
    // frame (cold start, debug build) must not eat the intro.
    binding.addPostFrameCallback((_) {
      if (mounted && !_finished) _t.forward();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    precacheImage(
      const AssetImage(LaunchSplash.stillAsset),
      context,
    ).whenComplete(_release);
  }

  void _release() {
    if (!_holding) return;
    _holding = false;
    WidgetsBinding.instance.allowFirstFrame();
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _release();
    _t.dispose();
    super.dispose();
  }

  /// Progress of one beat of the intro, 0..1, eased.
  double _beat(double v, double from, double to, [Curve c = Curves.easeOut]) =>
      c.transform(((v - from) / (to - from)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final reduced = ResoniaMotion.reduced(context);
    return Scaffold(
      backgroundColor: TC.canvas,
      body: GestureDetector(
        key: const Key('launch_splash'),
        behavior: HitTestBehavior.opaque,
        onTap: _finish,
        child: AnimatedBuilder(
          animation: _t,
          // The bird is built once: rebuilding it would restart its clip.
          child: MascotClipView(
            clip: MascotClip.hello,
            size: LaunchSplash.birdSize,
            placeholder: Image.asset(
              LaunchSplash.stillAsset,
              width: LaunchSplash.birdSize,
              height: LaunchSplash.birdSize,
              fit: BoxFit.contain,
            ),
          ),
          builder: (context, bird) {
            final v = reduced ? 1.0 : _t.value;
            return LayoutBuilder(
              builder: (context, box) {
                final mid = box.maxHeight / 2;
                // The bird starts where the native image was, then rises
                // to make room for the words.
                final rise = _beat(v, 0.10, 0.32, Curves.easeOutCubic);
                final birdY = mid - 96 * rise;
                final words = _beat(v, 0.22, 0.40, Curves.easeOutCubic);
                final line = _beat(v, 0.30, 0.48, Curves.easeOutCubic);
                final fact = _beat(v, 0.40, 0.58, Curves.easeOutCubic);
                final glow = _beat(v, 0.0, 0.25, Curves.easeOutBack);
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    // Soft light behind the bird.
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment(
                              0,
                              (birdY / box.maxHeight) * 2 - 1,
                            ),
                            radius: 0.9,
                            colors: [TC.glow, TC.glow.withValues(alpha: 0)],
                          ),
                        ),
                      ),
                    ),
                    // Sound rings and floating notes, both around the bird.
                    if (!reduced)
                      for (final start in const [0.04, 0.22, 0.40])
                        _Ring(
                          center: Offset(box.maxWidth / 2, birdY),
                          t: _beat(v, start, start + 0.42),
                        ),
                    Positioned(
                      left: box.maxWidth / 2 - 92,
                      top: birdY - 92,
                      child: Transform.scale(
                        scale: reduced ? 1 : 0.7 + 0.3 * glow,
                        child: Container(
                          width: 184,
                          height: 184,
                          decoration: BoxDecoration(
                            color: TC.mascotGlow,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    if (!reduced)
                      for (final (i, n) in _notes.indexed)
                        _Note(
                          note: n,
                          origin: Offset(box.maxWidth / 2, birdY),
                          t: _beat(v, 0.12 + i * 0.07, 0.52 + i * 0.07),
                          color: TC.tints[i % TC.tints.length],
                        ),
                    Positioned(
                      left: box.maxWidth / 2 - LaunchSplash.birdSize / 2,
                      top: birdY - LaunchSplash.birdSize / 2,
                      child: bird!,
                    ),
                    // Wordmark and promise under the bird.
                    Positioned(
                      left: 24,
                      right: 24,
                      top: birdY + LaunchSplash.birdSize / 2 + 8,
                      child: Column(
                        children: [
                          _FadeUp(
                            t: words,
                            child: Semantics(
                              header: true,
                              label: 'Vocalart',
                              excludeSemantics: true,
                              child: Text.rich(
                                TextSpan(
                                  text: 'vocalart',
                                  children: [
                                    TextSpan(
                                      text: '.',
                                      style: TextStyle(color: TC.sky),
                                    ),
                                  ],
                                ),
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 38,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1.2,
                                  height: 1.1,
                                  color: TC.ink,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _FadeUp(
                            t: line,
                            child: Text(
                              tr(
                                'Sesini keşfet, her gün biraz daha özgür söyle.',
                                'Find your voice; sing a little freer every day.',
                              ),
                              textAlign: TextAlign.center,
                              style: TT.body.copyWith(color: TC.muted),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // One fact at the bottom, the wait as a thin bar under it.
                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: 0,
                      child: SafeArea(
                        top: false,
                        minimum: const EdgeInsets.only(bottom: 24),
                        child: _FadeUp(
                          t: fact,
                          child: _FactCard(
                            text: _fact.text,
                            progress: _t.value,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

const _notes = [
  (dx: -1.0, icon: Ic.music2),
  (dx: 1.0, icon: Ic.music),
  (dx: -0.6, icon: Ic.music4),
  (dx: 0.7, icon: Ic.music3),
];

/// A sound ring spreading from the bird and fading.
class _Ring extends StatelessWidget {
  const _Ring({required this.center, required this.t});
  final Offset center;
  final double t;
  @override
  Widget build(BuildContext context) {
    if (t <= 0 || t >= 1) return const SizedBox.shrink();
    final r = 90 + 110 * t;
    return Positioned(
      left: center.dx - r,
      top: center.dy - r,
      child: IgnorePointer(
        child: Container(
          width: r * 2,
          height: r * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: TC.sky.withValues(alpha: 0.35 * (1 - t)),
              width: 2,
            ),
          ),
        ),
      ),
    );
  }
}

/// A note that leaves the bird's side, drifts up and out, and fades.
class _Note extends StatelessWidget {
  const _Note({
    required this.note,
    required this.origin,
    required this.t,
    required this.color,
  });
  final ({double dx, IconData icon}) note;
  final Offset origin;
  final double t;
  final Color color;
  @override
  Widget build(BuildContext context) {
    if (t <= 0 || t >= 1) return const SizedBox.shrink();
    final x = origin.dx + note.dx * (70 + 40 * t);
    final y = origin.dy - 30 - 90 * t;
    final fade = t < 0.2 ? t / 0.2 : (1 - t) / 0.8;
    return Positioned(
      left: x - 12,
      top: y - 12,
      child: IgnorePointer(
        child: Opacity(
          opacity: fade.clamp(0.0, 1.0),
          child: Transform.rotate(
            angle: note.dx * 0.25 * t,
            child: Icon(note.icon, size: 24, color: color),
          ),
        ),
      ),
    );
  }
}

class _FadeUp extends StatelessWidget {
  const _FadeUp({required this.t, required this.child});
  final double t;
  final Widget child;
  @override
  Widget build(BuildContext context) => Opacity(
    opacity: t,
    child: Transform.translate(offset: Offset(0, 16 * (1 - t)), child: child),
  );
}

/// "Did you know?" with today's fact and the loading bar.
class _FactCard extends StatelessWidget {
  const _FactCard({required this.text, required this.progress});
  final String text;
  final double progress;
  @override
  // Capped text size: at accessibility sizes the card grew over the logo.
  // It is a short fact on a loading screen, not content to work with.
  Widget build(BuildContext context) =>
      MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: _card());

  Widget _card() => Container(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
    decoration: BoxDecoration(
      color: TC.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: TC.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(Ic.sparkles, size: 18, color: TC.eyebrow),
            const SizedBox(width: 8),
            Text(
              tr('Biliyor muydunuz?', 'Did you know?'),
              style: TT.section.copyWith(fontSize: 15),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          text,
          key: const Key('launch_fact'),
          style: TT.body.copyWith(color: TC.body, height: 1.45),
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 3,
            backgroundColor: TC.line,
            color: TC.eyebrow,
            semanticsLabel: tr('Yükleniyor', 'Loading'),
          ),
        ),
      ],
    ),
  );
}
