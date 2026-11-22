import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/resonia_theme.dart';
import '../app/scope.dart';
import '../audio/ui_sounds.dart';
import 'kit.dart';
import 'mascot_catalog.dart';
import 'mascot_characters.dart';

/// Resonia's shared motion language (UX-MOTION-01). Every screen that adopts
/// it moves the same way: content arrives in a short stagger from below,
/// choices pop on a spring with a matching note, steps slide sideways, and
/// the guide speaks after a brief "typing" beat. Everything is
/// short enough that a tap is never kept waiting, and with reduced motion
/// the content is simply there.
abstract final class Motion {
  /// One item's entrance.
  static const enter = Duration(milliseconds: 360);

  /// Delay between staggered items; the whole run stays under ~0.5 s.
  static const stagger = Duration(milliseconds: 45);
  static const maxStagger = Duration(milliseconds: 220);

  /// Step-to-step slide.
  static const step = Duration(milliseconds: 380);

  /// How long the guide "types" before its line shows.
  static const typing = Duration(milliseconds: 420);

  static const curve = Curves.easeOutCubic;

  /// Lively overshoot for pops and selected states.
  static const pop = Curves.elasticOut;
  static const spring = Cubic(0.34, 1.56, 0.64, 1);

  static Duration delayFor(int index) {
    final ms = stagger.inMilliseconds * index;
    return Duration(milliseconds: math.min(ms, maxStagger.inMilliseconds));
  }
}

/// Plays an interface cue when the learner allows them. Safe anywhere under
/// a [TrainerScope]; silent without one. Never sounds over a reference
/// being played: the learner may be holding that pitch.
void uiCue(BuildContext context, UiCue cue) {
  final scope = context.getInheritedWidgetOfExactType<TrainerScope>();
  if (scope == null || !scope.store.uiSounds) return;
  if (scope.audio.playing.value) return;
  scope.audio.ui.play(cue);
}

/// A cue with a light haptic, for a choice or a step.
void uiFeedback(BuildContext context, UiCue cue, {bool haptic = true}) {
  uiCue(context, cue);
  if (haptic && ResoniaHapticsScope.enabled(context)) {
    HapticFeedback.selectionClick();
  }
}

/// Fades and lifts [child] in once, after [index] stagger steps.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 18,
    this.delay,
  });

  final Widget child;
  final int index;

  /// Rise distance in logical pixels.
  final double offset;

  /// Overrides the stagger delay.
  final Duration? delay;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  // The delay is part of the controller's run, not a timer: nothing is left
  // pending when the screen goes away.
  late final Duration _delay = widget.delay ?? Motion.delayFor(widget.index);
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _delay + Motion.enter,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Interval(
      _delay.inMilliseconds / (_delay + Motion.enter).inMilliseconds,
      1,
      curve: Motion.curve,
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    ResoniaMotion.reduced(context) ? _c.value = 1 : _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    child: widget.child,
    builder: (context, child) => Opacity(
      opacity: _t.value,
      child: Transform.translate(
        offset: Offset(0, (1 - _t.value) * widget.offset),
        child: child,
      ),
    ),
  );
}

/// Springs [child] from small to full size once, e.g. a tile appearing.
class PopIn extends StatefulWidget {
  const PopIn({super.key, required this.child, this.delay = Duration.zero});
  final Widget child;
  final Duration delay;
  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  static const _run = Duration(milliseconds: 520);
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.delay + _run,
  );
  late final double _start =
      widget.delay.inMilliseconds / (widget.delay + _run).inMilliseconds;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    ResoniaMotion.reduced(context) ? _c.value = 1 : _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) {
      final t = ((_c.value - _start) / (1 - _start)).clamp(0.0, 1.0);
      final scale = Motion.pop.transform(t);
      return Opacity(
        opacity: math.min(1, t * 4),
        child: Transform.scale(scale: 0.2 + 0.8 * scale, child: child),
      );
    },
  );
}

/// Bounces [child] when [trigger] changes to a new value that is neither
/// null nor false (a selection, a right answer).
class Bump extends StatefulWidget {
  const Bump({super.key, required this.trigger, required this.child});
  final Object? trigger;
  final Widget child;
  @override
  State<Bump> createState() => _BumpState();
}

class _BumpState extends State<Bump> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    value: 1,
  );

  @override
  void didUpdateWidget(Bump old) {
    super.didUpdateWidget(old);
    // Only a new, positive trigger bumps: clearing a choice stays still.
    final on = widget.trigger != null && widget.trigger != false;
    if (on &&
        old.trigger != widget.trigger &&
        !ResoniaMotion.reduced(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) {
      // Squash then overshoot back to rest.
      final t = _c.value;
      final s = 1 + 0.06 * math.sin(t * math.pi) * (1 - t) * 2;
      return Transform.scale(scale: s, child: child);
    },
  );
}

/// The onboarding speaker (MASCOT-07, after the Gizmo pattern): the bird
/// sits at the top of every question step as the one asking, with its name
/// and a short spoken line under it. It stays put while the steps slide
/// beneath it; only its pose and line change, so the learner talks to one
/// character from start to end.
///
/// Motion: a new [state] swaps the pose with a springy scale and fade; a new
/// [message] replays a short typing beat before the line shows; a new,
/// non-null [react] (the learner's answer) bumps the bird once. With reduced
/// motion the pose and line are simply there. With the helper switched off
/// only the name and line remain.
class MascotSpeaker extends StatefulWidget {
  const MascotSpeaker({
    super.key,
    required this.message,
    this.state = MascotState.welcome,
    this.name = 'Vocalart',
    this.react,
    this.playClip = true,
  });
  final String message;
  final MascotState state;
  final String name;
  final Object? react;
  final bool playClip;

  @override
  State<MascotSpeaker> createState() => _MascotSpeakerState();
}

class _MascotSpeakerState extends State<MascotSpeaker>
    with SingleTickerProviderStateMixin {
  // The typing beat; when it completes the line shows.
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: Motion.typing,
  )..addStatusListener(_beatDone);
  bool _typing = true;
  bool _reduced = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _beat; // Create now: reduced motion never touches it, dispose() does.
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = ResoniaMotion.reduced(context);
    if (!_started) {
      _started = true;
      _say();
    }
  }

  @override
  void didUpdateWidget(MascotSpeaker old) {
    super.didUpdateWidget(old);
    if (old.message != widget.message) _say();
  }

  void _say() {
    if (_reduced) {
      _typing = false;
      return;
    }
    _typing = true;
    _beat.forward(from: 0);
  }

  void _beatDone(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    setState(() => _typing = false);
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bird = mascotEnabled(context);
    final swap = _reduced ? Duration.zero : const Duration(milliseconds: 320);
    return Semantics(
      // Screen readers get the line at once, not the typing beat.
      label: '${widget.name}: ${widget.message}',
      liveRegion: true,
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (bird) ...[
            Bump(
              trigger: widget.react,
              child: SizedBox.square(
                dimension: 64,
                child: AnimatedSwitcher(
                  duration: swap,
                  switchInCurve: Motion.spring,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: ScaleTransition(
                      scale: Tween(begin: 0.7, end: 1.0).animate(anim),
                      child: child,
                    ),
                  ),
                  child: MascotView(
                    widget.state,
                    key: ValueKey(widget.state),
                    size: 64,
                    badge: true,
                    playClip: widget.playClip,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.name,
                  style: TT.small.copyWith(
                    color: TC.ink,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedSize(
                  duration: swap,
                  curve: Motion.curve,
                  alignment: Alignment.topLeft,
                  child: AnimatedSwitcher(
                    duration: _reduced
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.topLeft,
                      children: [...previous, ?current],
                    ),
                    child: _typing
                        ? const Align(
                            key: ValueKey('typing'),
                            alignment: Alignment.centerLeft,
                            child: _TypingDots(),
                          )
                        : Text(
                            widget.message,
                            key: ValueKey(widget.message),
                            style: TT.body.copyWith(
                              color: TC.muted,
                              fontSize: 15,
                              height: 1.35,
                            ),
                          ),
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

class _TypingDots extends StatefulWidget {
  const _TypingDots();
  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 20,
    child: AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.5),
              child: Transform.translate(
                offset: Offset(
                  0,
                  -3 *
                      math.max(
                        0,
                        math.sin((_c.value - i * 0.18) * 2 * math.pi),
                      ),
                ),
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: TC.faint,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// The mascot's poses, one image each under `assets/mascot/`. A screen picks
/// the pose that matches what the learner is doing; the name is the file.
enum MascotPose {
  /// Singing into a handheld microphone: welcome, speaking.
  sarki,

  /// Eyes closed, hands on the headphones: listening, range test.
  dinle,

  /// Conducting with a baton: choir.
  sef,

  /// Reading a song book: today, lessons.
  kitap,

  /// At the studio microphone: recording, singing a target note.
  studyo,

  /// Holding the trophy: round and session end.
  kupa,

  /// Sitting cross-legged, calm: breathing.
  nefes,

  /// Holding a heart with a note: encouragement, guide messages.
  kalp,

  /// Climbing the growth steps: progress.
  buyume;

  /// The default bird's picture; other characters use
  /// [MascotCharacter.still].
  String get asset => 'assets/mascot/$name.png';
}

/// Vocalart's mascot: a round sky-blue bird wearing headphones, in the
/// poses of [MascotPose]. [phase] 0..1 drives a gentle breathing scale.
/// [talking] picks the singing pose when [pose] is not given and the
/// listening pose when it is false. If the image cannot be loaded the old
/// code-drawn bird is shown, so a screen never loses its guide.
class GuideBird extends StatelessWidget {
  const GuideBird({
    super.key,
    this.size = 40,
    this.phase = 0,
    this.talking = false,
    this.pose,
  });

  final double size;
  final double phase;
  final bool talking;
  final MascotPose? pose;

  @override
  Widget build(BuildContext context) =>
      Mascot(size: size, phase: phase, talking: talking, pose: pose);
}

/// The mascot as decoration on a screen (a hero card, a result page). The
/// same picture as [GuideBird], but not the guide: only the guide corner and
/// the guide bubble speak for the app.
class Mascot extends StatelessWidget {
  const Mascot({
    super.key,
    this.size = 40,
    this.phase = 0,
    this.talking = false,
    this.pose,
    this.character,
  });

  final double size;
  final double phase;
  final bool talking;
  final MascotPose? pose;

  /// Whose picture; the learner's pick ([currentMascot]) when null.
  final MascotCharacter? character;

  @override
  Widget build(BuildContext context) {
    final s = 1 + 0.035 * math.sin(phase * 2 * math.pi);
    final shown = pose ?? (talking ? MascotPose.sarki : MascotPose.dinle);
    final character = this.character ?? currentMascot(context);
    Widget bird(BuildContext context, Object error, StackTrace? stack) =>
        CustomPaint(painter: _BirdPainter(talking));
    return ExcludeSemantics(
      child: Transform.scale(
        scale: s,
        alignment: Alignment.bottomCenter,
        child: SizedBox.square(
          dimension: size,
          child: Image.asset(
            character.still(shown),
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
            // A missing picture of a picked character falls back to the
            // default bird's, then to the code-drawn bird.
            errorBuilder: identical(character, MascotCharacter.standard)
                ? bird
                : (context, error, stack) => Image.asset(
                    shown.asset,
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: bird,
                  ),
          ),
        ),
      ),
    );
  }
}

/// How a [LiveMascot] moves. Every motion is finite (it settles by itself, so
/// `pumpAndSettle` and reduced-motion users are never stuck) and replays on tap.
enum MascotMotion { bounce, sway, heartbeat }

class LiveMascot extends StatefulWidget {
  const LiveMascot({
    super.key,
    required this.pose,
    required this.motion,
    this.size = 56,
  });

  final MascotPose pose;
  final MascotMotion motion;
  final double size;

  @override
  State<LiveMascot> createState() => _LiveMascotState();
}

class _LiveMascotState extends State<LiveMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      if (!ResoniaMotion.reduced(context)) _c.forward();
    }
  }

  void _replay() {
    if (ResoniaMotion.reduced(context)) return;
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Replaying a decorative flourish changes no app state and exposes no
      // action. Keep it out of the accessibility tree instead of presenting
      // an unlabeled button; the surrounding screen carries the meaning.
      excludeFromSemantics: true,
      onTap: _replay,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final t = _c.value;
          // Fade the motion out over the last 25% so it settles softly.
          final k = t < 0.75 ? 1.0 : (1 - t) / 0.25;
          var dy = 0.0;
          var angle = 0.0;
          var scale = 1.0;
          switch (widget.motion) {
            case MascotMotion.bounce:
              dy =
                  -widget.size * 0.16 * k * math.sin(t * 3 * 2 * math.pi).abs();
            case MascotMotion.sway:
              angle = 0.09 * k * math.sin(t * 3 * 2 * math.pi);
            case MascotMotion.heartbeat:
              scale = 1 + 0.07 * k * math.pow(math.sin(t * 4 * math.pi), 8);
          }
          return Transform.translate(
            offset: Offset(0, dy),
            child: Transform.rotate(
              angle: angle,
              alignment: Alignment.bottomCenter,
              child: Transform.scale(
                scale: scale,
                alignment: Alignment.bottomCenter,
                child: child,
              ),
            ),
          );
        },
        child: Mascot(size: widget.size, pose: widget.pose),
      ),
    );
  }
}

/// DESIGN-20 the one way a screen places the mascot beside its title: the
/// bird in a soft round glow, bottom-aligned, decorative only. Every hero
/// card and intro page uses it, so the bird keeps one size ratio and one
/// halo across the app instead of a hand-tuned spot per screen.
class MascotBadge extends StatelessWidget {
  const MascotBadge({
    super.key,
    required this.pose,
    this.size = 88,
    this.motion = MascotMotion.sway,
  });

  final MascotPose pose;
  final double size;
  final MascotMotion motion;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: TC.mascotGlow,
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(dimension: size * 0.92),
          ),
          LiveMascot(size: size * 0.96, pose: pose, motion: motion),
        ],
      ),
    ),
  );
}

/// The bird on a 72-unit grid, scaled to the widget.
class _BirdPainter extends CustomPainter {
  _BirdPainter(this.talking);
  final bool talking;

  static const _body = Color(0xFF85B7EB);
  static const _deep = Color(0xFF378ADD);
  static const _belly = Color(0xFFE6F1FB);
  static const _phones = Color(0xFFFAC775);
  static const _beak = Color(0xFFEF9F27);
  static const _blush = Color(0xFFED93B1);
  static const _mouth = Color(0xFF4A1B0C);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 72);
    final deep = Paint()..color = _deep;
    final beak = Paint()..color = _beak;

    // Tail and feet sit behind the body.
    canvas.drawPath(_poly(const [(15, 52), (4, 58), (17, 61)]), deep);
    final foot = Paint()
      ..color = _beak
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(30, 65), const Offset(30, 69), foot);
    canvas.drawLine(const Offset(42, 65), const Offset(42, 69), foot);

    // Three crest feathers.
    canvas.drawPath(
      Path()
        ..moveTo(36, 20)
        ..cubicTo(30, 15, 30, 10, 33, 8)
        ..cubicTo(34, 12, 36, 15, 38, 19)
        ..close()
        ..moveTo(37, 20)
        ..cubicTo(37, 13, 39, 9, 43, 9)
        ..cubicTo(42, 13, 41, 17, 40, 20)
        ..close()
        ..moveTo(39, 21)
        ..cubicTo(43, 15, 47, 14, 50, 16)
        ..cubicTo(46, 18, 43, 20, 41, 22)
        ..close(),
      deep,
    );

    canvas.drawCircle(const Offset(36, 43), 23, Paint()..color = _body);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(36, 54), width: 28, height: 20),
      Paint()..color = _belly,
    );
    for (final (x, turn) in const [(15.0, 0.21), (57.0, -0.21)]) {
      canvas.save();
      canvas.translate(x, 49);
      canvas.rotate(turn);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 9, height: 18),
        deep,
      );
      canvas.restore();
    }

    final eye = Paint()..color = TC.ink;
    final glint = Paint()..color = Colors.white;
    final blush = Paint()..color = _blush;
    for (final x in const [27.0, 45.0]) {
      canvas.drawCircle(Offset(x, 39), 3.6, eye);
      canvas.drawCircle(Offset(x + 1.2, 37.8), 1.2, glint);
    }
    for (final x in const [20.0, 52.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 46), width: 7.2, height: 4.4),
        blush,
      );
    }

    if (talking) {
      canvas.drawPath(_poly(const [(29, 44), (43, 44), (36, 48)]), beak);
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(36, 50), width: 9, height: 8),
        Paint()..color = _mouth,
      );
      canvas.drawPath(_poly(const [(31, 52), (41, 52), (36, 57)]), beak);
    } else {
      canvas.drawPath(_poly(const [(31, 44), (41, 44), (36, 51)]), beak);
    }

    // Headphones: a band over the head and a cup on each side.
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(36, 38), radius: 23),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = _phones
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    final cup = Paint()..color = _phones;
    for (final x in const [6.0, 55.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 32, 11, 17),
          const Radius.circular(4.5),
        ),
        cup,
      );
    }
    canvas.restore();
  }

  static Path _poly(List<(double, double)> points) {
    final path = Path()..moveTo(points.first.$1, points.first.$2);
    for (final (x, y) in points.skip(1)) {
      path.lineTo(x, y);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_BirdPainter old) => old.talking != talking;
}

/// Bright tile colours for notes and letters, cycling in this order: the
/// note colours, Do to Si ([TC.notes]).
List<Color> get noteTileColors => TC.notes;

/// A squarish, slightly tilted tile with a tiny face: one letter of a name
/// or one note of a scale.
class NoteTile extends StatelessWidget {
  const NoteTile({
    super.key,
    required this.label,
    required this.index,
    this.size = 46,
  });

  final String label;
  final int index;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = noteTileColors[index % noteTileColors.length];
    final tilt = (index.isEven ? -1 : 1) * 0.06;
    final ink = color.computeLuminance() > 0.4 ? TC.onSun : Colors.white;
    return Transform.rotate(
      angle: tilt,
      child: Container(
        width: size,
        height: size * 1.08,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size * 0.3),
          boxShadow: [
            BoxShadow(
              color: Color.lerp(color, Colors.black, 0.25)!,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 2; i++)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: size * 0.08,
                    height: size * 0.1,
                    decoration: BoxDecoration(
                      color: ink,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ],
            ),
            SizedBox(height: size * 0.04),
            // Decorative and sized to the tile: system text scale would
            // only push the letter out of it.
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size * 0.08),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: ink,
                    fontSize: size * 0.42,
                    height: 1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A row of [NoteTile]s, one per letter of [text]; each new letter pops in.
/// Decorative: the text field it mirrors carries the meaning.
class LetterTiles extends StatelessWidget {
  const LetterTiles({super.key, required this.text, this.size = 46});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final letters = text.characters
        .where((c) => c.trim().isNotEmpty)
        .take(12)
        .toList();
    return ExcludeSemantics(
      child: SizedBox(
        height: size * 1.25,
        child: Wrap(
          spacing: 6,
          children: [
            for (var i = 0; i < letters.length; i++)
              PopIn(
                // Keyed by position and letter: an edited letter pops anew.
                key: ValueKey('$i${letters[i]}'),
                child: NoteTile(
                  label: trCaps(letters[i]),
                  index: i,
                  size: size,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Notes floating around the welcome orb, each bobbing on its own phase.
class FloatingNotes extends StatefulWidget {
  const FloatingNotes({super.key, required this.labels, this.size = 260});
  final List<String> labels;
  final double size;
  @override
  State<FloatingNotes> createState() => _FloatingNotesState();
}

class _FloatingNotesState extends State<FloatingNotes>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = ResoniaMotion.reduced(context);
    _reduced ? _c.stop() : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.labels.length;
    final s = widget.size;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: s,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: MascotView(
                  MascotState.welcome,
                  size: s * 0.6,
                  phase: _c.value * 2,
                ),
              ),
              for (var i = 0; i < n; i++)
                _place(i, n, s, _reduced ? 0 : _c.value),
            ],
          ),
        ),
      ),
    );
  }

  Widget _place(int i, int n, double s, double t) {
    final angle = -math.pi / 2 + i * 2 * math.pi / n;
    final radius = s * 0.4;
    final bob = math.sin((t + i / n) * 2 * math.pi) * 5;
    final tile = s * 0.15;
    return Positioned(
      left: s / 2 + math.cos(angle) * radius - tile / 2,
      top: s / 2 + math.sin(angle) * radius - tile / 2 + bob,
      child: PopIn(
        delay: Duration(milliseconds: 80 + i * 70),
        child: NoteTile(label: widget.labels[i], index: i, size: tile),
      ),
    );
  }
}

/// Step-to-step transition: the new step slides in from the side it comes
/// from while the old one slides out and fades.
class StepSwitcher extends StatelessWidget {
  const StepSwitcher({super.key, required this.forward, required this.child});
  final bool forward;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = ResoniaMotion.reduced(context);
    return AnimatedSwitcher(
      duration: reduced ? Duration.zero : Motion.step,
      switchInCurve: Motion.curve,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, anim) {
        final incoming = child.key == this.child.key;
        final dir = forward ? 1.0 : -1.0;
        final from = incoming ? 0.22 * dir : -0.22 * dir;
        return FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween(
              begin: Offset(from, 0),
              end: Offset.zero,
            ).animate(anim),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Shakes [child] sideways whenever [trigger] changes to a new non-null
/// value: a wrong answer. Motion only; reduced motion leaves it still.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.trigger, required this.child});
  final Object? trigger;
  final Widget child;
  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
    value: 1,
  );

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (widget.trigger != null &&
        old.trigger != widget.trigger &&
        !ResoniaMotion.reduced(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) {
      final t = _c.value;
      final dx = math.sin(t * math.pi * 5) * 7 * (1 - t);
      return Transform.translate(offset: Offset(dx, 0), child: child);
    },
  );
}

/// The app-wide page change (UX-MOTION-01): the new page rises a little
/// and fades in over the old one, which eases back. iOS keeps the native
/// Cupertino push so the edge swipe back still works.
class ResoniaPageTransitionsBuilder extends PageTransitionsBuilder {
  const ResoniaPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (ResoniaMotion.reduced(context)) return child;
    final enter = CurvedAnimation(
      parent: animation,
      curve: Motion.curve,
      reverseCurve: Curves.easeInCubic,
    );
    final under = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Motion.curve,
    );
    return AnimatedBuilder(
      animation: under,
      child: FadeTransition(
        opacity: enter,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0.08, 0),
            end: Offset.zero,
          ).animate(enter),
          child: child,
        ),
      ),
      // The covered page drifts left and dims slightly, like a step back.
      builder: (context, page) => Transform.translate(
        offset: Offset(-24 * under.value, 0),
        child: Opacity(opacity: 1 - 0.3 * under.value, child: page),
      ),
    );
  }
}

/// Page transitions for the trainer theme.
const resoniaPageTransitions = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: ResoniaPageTransitionsBuilder(),
    TargetPlatform.fuchsia: ResoniaPageTransitionsBuilder(),
    TargetPlatform.linux: ResoniaPageTransitionsBuilder(),
    TargetPlatform.windows: ResoniaPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
  },
);
