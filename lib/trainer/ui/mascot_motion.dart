import '../../app/theme/resonia_theme.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mascot_characters.dart';
import 'motion.dart';
import 'app_icons.dart';

/// The first four mascot reactions (prototype). They animate the existing
/// transparent poses of [MascotPose] with transforms only: no new artwork,
/// so the bird is always exactly the approved character.
///
/// Honest limit: the headphone is not physically lifted and there is no
/// finger-to-beak gesture, because those poses do not exist as images. The
/// reactions approximate them with body language; real versions need new
/// art (see the animation brief).
///
/// The widget only plays what it is told; it never reads the microphone,
/// scores or decides anything.
enum MascotReaction {
  /// 01: sings clearly off pitch. A short, mild recoil, then back to calm.
  offPitch(MascotPose.dinle, Duration(milliseconds: 2600), loops: false),

  /// 02: stable, accurate note. Sways with closed eyes; loops seamlessly.
  peacefulListening(MascotPose.dinle, Duration(milliseconds: 3200)),

  /// 03: the reference ended, now the learner sings. Leans in, then listens.
  yourTurn(MascotPose.sarki, Duration(milliseconds: 2400), intro: 0.42),

  /// 04: a reference note is playing. Settles into a quiet listening tilt.
  listenFirst(MascotPose.dinle, Duration(milliseconds: 3600), intro: 0.4),

  /// Singing along: a rhythmic bounce (twice per loop), a slight sway and a
  /// volume-keeping breath. Loops seamlessly.
  singing(MascotPose.sarki, Duration(seconds: 3));

  const MascotReaction(
    this.pose,
    this.duration, {
    this.loops = true,
    this.intro = 0,
  });

  final MascotPose pose;
  final Duration duration;

  /// Whether it repeats; a one-shot ends in the neutral pose.
  final bool loops;

  /// Fraction of [duration] that is the one-time entrance (loop restarts after it).
  final double intro;
}

class _Frame {
  const _Frame({
    this.dx = 0,
    this.dy = 0,
    this.rot = 0,
    this.sx = 1,
    this.sy = 1,
  });
  final double dx; // in units of widget size
  final double dy;
  final double rot; // radians
  final double sx;
  final double sy;
}

/// Pure function of time: the same t always gives the same frame, which
/// keeps the motion deterministic and easy to test.
_Frame _frameOf(MascotReaction m, double t) {
  double wave(double x) => math.sin(x * 2 * math.pi);
  double ease(double x) => Curves.easeInOutCubic.transform(x.clamp(0.0, 1.0));
  final breathe = 1 + 0.018 * wave(t);
  switch (m) {
    case MascotReaction.offPitch:
      // 0-.18 surprise squash, .18-.4 lean back + tilt, .4-.7 hold with a
      // small earcup shudder, .7-1 return to neutral.
      final lean = ease(t / .18) * (1 - ease((t - .7) / .3));
      final hold = (t > .3 && t < .7) ? math.sin((t - .3) * 40) * .012 : 0.0;
      final squash = 0.05 * math.sin((t / .18).clamp(0.0, 1.0) * math.pi);
      return _Frame(
        dx: .03 * lean + hold,
        dy: .01 * lean,
        rot: .12 * lean,
        sx: 1 + squash * .6 - .02 * lean,
        sy: 1 - squash + .01 * lean,
      );
    case MascotReaction.peacefulListening:
      return _Frame(
        dx: .035 * wave(t),
        rot: .055 * wave(t - .12),
        sx: breathe,
        sy: breathe,
      );
    case MascotReaction.yourTurn:
      final e = ease(t / .42);
      final idle = t > .42 ? wave((t - .42) / .58 * 2) : 0.0;
      return _Frame(
        dx: -.025 * e,
        rot: -.07 * e + .012 * idle,
        sx: 1 + .07 * e + .008 * idle,
        sy: 1 + .07 * e + .008 * idle,
        dy: .015 * e,
      );
    case MascotReaction.listenFirst:
      final e = ease(t / .4);
      final idle = t > .4 ? wave((t - .4) / .6) : 0.0;
      return _Frame(
        rot: .10 * e + .02 * idle,
        dx: .02 * e,
        dy: .012 * e,
        sx: 1 - .02 * e + .006 * idle,
        sy: 1 - .02 * e + .006 * idle,
      );
    case MascotReaction.singing:
      // Two bounces per loop (6 px at 160 px), sway ±0.04 rad, and a breath
      // that stretches up while it narrows by half as much.
      final sy = 1 + .025 * wave(2 * t);
      return _Frame(
        dy: .0375 * wave(2 * t),
        rot: .04 * wave(t),
        sx: 1 - (sy - 1) * .5,
        sy: sy,
      );
  }
}

/// Plays one [MascotReaction] on a transparent background. Under reduced
/// motion it shows the still pose.
class AnimatedMascot extends StatefulWidget {
  const AnimatedMascot({
    super.key,
    required this.motion,
    this.size = 160,
    this.showAccents = true,
  });

  final MascotReaction motion;
  final double size;

  /// Little notes, listening rings and a "shh" cue around the bird.
  final bool showAccents;

  @override
  State<AnimatedMascot> createState() => _AnimatedMascotState();
}

class _AnimatedMascotState extends State<AnimatedMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  bool _reduce = false;

  @override
  void initState() {
    super.initState();
    _c.duration = widget.motion.duration;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = ResoniaMotion.reduced(context);
    _play();
  }

  @override
  void didUpdateWidget(AnimatedMascot old) {
    super.didUpdateWidget(old);
    if (old.motion != widget.motion) {
      _c.duration = widget.motion.duration;
      _play();
    }
  }

  void _play() {
    if (_reduce) {
      _c.stop();
      _c.value = 0;
      return;
    }
    final m = widget.motion;
    _c.value = 0;
    if (!m.loops) {
      _c.forward();
    } else if (m.intro == 0) {
      _c.repeat();
    } else {
      // Entrance once, then loop only the calm part.
      _c.forward().whenComplete(() {
        if (mounted && !_reduce && widget.motion == m) {
          _c.repeat(min: m.intro, max: 1, period: m.duration * (1 - m.intro));
        }
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: s,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final f = _frameOf(widget.motion, t);
            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                if (widget.showAccents) ..._accents(s, t),
                Transform.translate(
                  offset: Offset(f.dx * s, f.dy * s),
                  child: Transform(
                    alignment: Alignment.bottomCenter,
                    transform: Matrix4.identity()
                      ..rotateZ(f.rot)
                      ..scaleByDouble(f.sx, f.sy, 1, 1),
                    child: Image.asset(
                      currentMascot(context).still(widget.motion.pose),
                      width: s,
                      height: s,
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomCenter,
                      filterQuality: FilterQuality.medium,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _accents(double s, double t) {
    switch (widget.motion) {
      case MascotReaction.peacefulListening:
        return [for (var i = 0; i < 2; i++) _note(s, (t + i * .5) % 1, i)];
      case MascotReaction.yourTurn:
        // Soft listening rings opening toward the learner.
        return [
          for (var i = 0; i < 2; i++)
            _ring(s, t <= .42 ? 0 : ((t - .42) / .58 + i * .5) % 1),
        ];
      case MascotReaction.listenFirst:
        final a = ((t - .25) / .25).clamp(0.0, 1.0);
        return [
          Positioned(
            top: s * .06,
            right: s * .04,
            child: Opacity(
              opacity: a,
              child: Text(
                'şşşt',
                style: TextStyle(
                  fontSize: s * .11,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF6B4FA8),
                ),
              ),
            ),
          ),
        ];
      case MascotReaction.offPitch:
      case MascotReaction.singing:
        // The singing pose already carries its own notes.
        return const [];
    }
  }

  Widget _note(double s, double p, int i) => Positioned(
    top: s * (.35 - .3 * p),
    left: i == 0 ? s * .02 : null,
    right: i == 1 ? s * .02 : null,
    child: Opacity(
      opacity: math.sin(p * math.pi),
      child: Icon(
        i == 0 ? Ic.music : Ic.music,
        size: s * .14,
        color: i == 0 ? const Color(0xFFF5B83D) : const Color(0xFF5AA9F0),
      ),
    ),
  );

  Widget _ring(double s, double p) => Positioned.fill(
    child: IgnorePointer(
      child: Opacity(
        opacity: p == 0 ? 0 : (1 - p) * .5,
        child: Align(
          alignment: const Alignment(.2, -.2),
          child: Container(
            width: s * (.5 + .6 * p),
            height: s * (.5 + .6 * p),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF6B4FA8), width: 2),
            ),
          ),
        ),
      ),
    ),
  );
}
