import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../app/theme/resonia_theme.dart';
import '../../app/ui/jelly.dart';
import '../../app/ui/stage_tone.dart';
import '../../domain/lang.dart';
import '../ui/audio_reactive_orb.dart' show emaStep, orbAmplitude;
import '../ui/kit.dart';
import 'stair_scene.dart' show JellyMouth, paintJellyFace;

/// What the listening jelly is doing.
enum VoiceMood {
  /// Nothing runs.
  rest,

  /// The room is measured: its mouth stays shut, as the singer's should.
  hush,

  /// A breath before the singer's turn.
  ready,

  /// The singer's turn: the mouth opens with the input level.
  sing,

  /// The recording is being checked.
  think,

  /// Not measured or not counted: a dashed outline, never a filled body.
  unmeasured,
}

/// One big jelly for the pages that open the microphone. It shows the input
/// level and the state, nothing else: it never says how good a voice is.
/// Nothing moves at rest, and with reduced motion only the level shows.
class VoiceScene extends StatefulWidget {
  const VoiceScene({
    super.key,
    required this.mood,
    this.levelDb,
    this.floor = _band,
  });
  final VoiceMood mood;

  /// How deep the dark band under the jelly is.
  final double floor;

  /// Live input level; null when there is no meter.
  final double? levelDb;

  @override
  State<VoiceScene> createState() => _VoiceSceneState();
}

class _VoiceSceneState extends State<VoiceScene>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _frame = ValueNotifier<int>(0);
  Duration _last = Duration.zero;
  double _time = 0, _amp = 0;

  double get _target => switch ((widget.mood, widget.levelDb)) {
    (VoiceMood.sing, final db?) => orbAmplitude(db),
    _ => 0,
  };

  @override
  void initState() {
    super.initState();
    // Not lazily: a scene that never moved would create it in dispose.
    _ticker = createTicker(_tick);
  }

  void _tick(Duration now) {
    final dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    _time += dt;
    _amp = emaStep(_amp, _target, dt);
    _frame.value++;
  }

  void _sync() {
    final moves = switch (widget.mood) {
      VoiceMood.ready || VoiceMood.sing || VoiceMood.think => true,
      _ => false,
    };
    if (moves && !ResoniaMotion.reduced(context)) {
      if (!_ticker.isActive) {
        _last = Duration.zero;
        _ticker.start();
      }
    } else {
      _ticker.stop();
      _time = 0;
      _amp = _target;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(VoiceScene old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _VoicePainter(
          this,
          widget.mood,
          widget.floor,
          StageTheme.of(context),
          _frame,
        ),
      ),
    ),
  );
}

/// How deep the dark band under the objects is, unless a page has more there.
const _band = 50.0;

class _VoicePainter extends CustomPainter {
  _VoicePainter(this.s, this.mood, this.band, this.stage, Listenable frame)
    : super(repaint: frame);
  final _VoiceSceneState s;
  final VoiceMood mood;
  final double band;
  final StageColors stage;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final floor = size.height - band, t = s._time, amp = s._amp;
    JellyInk.ground(canvas, size, floor, stage);
    final body = JellyBody();
    switch (mood) {
      case VoiceMood.ready:
        body.s = 0.05 * math.sin(t * 1.9);
      case VoiceMood.sing:
        body.s = 0.015 * math.sin(t * 1.9) - 0.1 * amp;
      case VoiceMood.think:
        body.w = 0.3 * math.sin(t * 2.2);
      case _:
    }
    final half = math.min(72.0, size.width * 0.24);
    final x = size.width / 2;
    final shape = JellyShape(
      x - half,
      x + half,
      floor,
      math.max(96, math.min(size.height * 0.52, 210)),
      body,
      maxRadius: 46,
    );
    final hollow = mood == VoiceMood.unmeasured;
    if (hollow) {
      canvas
        ..drawPath(
          shape.path,
          JellyInk.fill(Colors.white.withValues(alpha: 0.1)),
        )
        ..drawPath(JellyInk.dashed(shape.path), JellyInk.line(Colors.white, 3));
    } else {
      canvas.drawPath(shape.path, JellyInk.fill(Colors.white));
    }
    final face = Offset(x + shape.lean * 0.7, shape.top + 52);
    // The sound it hears, on both sides of the face.
    if (amp > 0.03) {
      for (var i = 0; i < 3; i++) {
        final ink = JellyInk.line(
          Colors.white.withValues(alpha: (amp * 3 - i).clamp(0.0, 1.0) * 0.8),
          3.5,
        );
        final rect = Rect.fromCircle(
          center: face + const Offset(0, 14),
          radius: half + 16 + i * 15,
        );
        canvas
          ..drawArc(rect, -0.42, 0.84, false, ink)
          ..drawArc(rect, math.pi - 0.42, 0.84, false, ink);
      }
    }
    paintJellyFace(
      canvas,
      face,
      1.35,
      spread: 21,
      ink: hollow ? Colors.white : JellyColors.face,
      look: mood == VoiceMood.think
          ? face + Offset(90 * math.sin(t * 2.2), -30)
          : null,
      mouth: switch (mood) {
        VoiceMood.sing => JellyMouth.a,
        VoiceMood.hush || VoiceMood.unmeasured => JellyMouth.hum,
        _ => JellyMouth.smile,
      },
      open: 0.14 + 0.86 * amp,
    );
  }

  @override
  bool shouldRepaint(_VoicePainter old) =>
      old.mood != mood ||
      old.band != band ||
      old.stage != stage ||
      mood == VoiceMood.sing;
}

/// [child] standing on the stage's floor, where a jelly would stand.
class StandingScene extends StatelessWidget {
  const StandingScene({super.key, required this.child, this.floor = _band});
  final Widget child;
  final double floor;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      CustomPaint(painter: _GroundPainter(StageTheme.of(context), floor)),
      Positioned(
        left: 0,
        right: 0,
        bottom: floor - 6,
        child: Center(child: child),
      ),
    ],
  );
}

class _GroundPainter extends CustomPainter {
  const _GroundPainter(this.stage, this.floor);
  final StageColors stage;
  final double floor;

  @override
  void paint(Canvas canvas, Size size) =>
      JellyInk.ground(canvas, size, size.height - floor, stage);

  @override
  bool shouldRepaint(_GroundPainter old) =>
      old.stage != stage || old.floor != floor;
}

/// The live input level on the stage's dark band. An indicator only: the
/// [note] says what it is not.
class StageLevel extends StatelessWidget {
  const StageLevel({
    super.key,
    required this.db,
    required this.note,
    this.hot = false,
  });
  final double? db;
  final String note;

  /// Turns yellow near the top of the scale, where a voice clips.
  final bool hot;

  @override
  Widget build(BuildContext context) {
    final v = db == null ? 0.0 : ((db! + 60) / 60).clamp(0.0, 1.0);
    final small = TT.small.copyWith(color: Colors.white);
    return Column(
      children: [
        Text(
          tr('Giriş seviyesi', 'Input level'),
          style: small.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        ProgressBar(
          value: v,
          height: 10,
          color: hot && v > 0.92 ? JellyColors.shifted : Colors.white,
          track: Colors.white.withValues(alpha: 0.22),
        ),
        const SizedBox(height: 6),
        Text(note, textAlign: TextAlign.center, style: small),
      ],
    );
  }
}
