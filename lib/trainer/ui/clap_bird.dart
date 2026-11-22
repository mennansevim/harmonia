import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../app/theme/resonia_theme.dart';
import 'clap_timeline.dart';
import 'mascot_catalog.dart' show mascotEnabled;
import 'mascot_characters.dart';

/// The clap bird is drawn from three layers of the two-wing headset pose
/// (Masko "Headset singer"): the body and each wing, cut apart by
/// `tool/mascot_clap_rig.py`. Code swings the wings, so every rhythm and
/// tempo uses the same pictures and the bird always has exactly two wings
/// (Masko's clap videos kept turning the wings into hands).
const clapBodyAsset = 'assets/mascot/clap/body.webp';
const clapWingLeftAsset = 'assets/mascot/clap/wing_l.webp';
const clapWingRightAsset = 'assets/mascot/clap/wing_r.webp';

/// One clap as 29 steps at 48 per second: wings open at step 0, together
/// at step 14, open again at 28 (windup and release about 292 ms each).
/// The steps are fine enough that the swing looks continuous.
final ClapTiming clapTiming = ClapTiming(
  frameCount: 29,
  contact: 14,
  frameMs: 1000 / 48,
  span: [for (var i = 0; i < 29; i++) (i - 14).abs().toDouble()],
);

/// How closed the wings are at timeline step [frame]: 0 open, 1 together.
double clapClosure(int frame) {
  final c = clapTiming.contact;
  return (1 - (frame - c).abs() / c).clamp(0.0, 1.0);
}

/// Where each layer sits on the 512 px rig canvas (from the cut script):
/// the wing picture's top-left corner and the shoulder it swings around.
/// At contact a wing is mirrored across its shoulder ([mirror] past -1
/// makes the tips overlap a little) and turned by [turnDeg] so the tips
/// meet in front of the belly.
@immutable
class ClapWing {
  const ClapWing({
    required this.topLeft,
    required this.pivot,
    required this.turnDeg,
    this.mirror = 1.0,
  });
  final Offset topLeft;
  final Offset pivot;
  final double turnDeg;
  final double mirror;

  /// The wing's transform on the rig canvas at closure [t] (0..1). The
  /// swing speeds up into the clap and slows out of it (t squared).
  Matrix4 matrixAt(double t) {
    final e = t * t;
    var sx = 1 - (1 + mirror) * e;
    // Edge-on for an instant: never a zero-width (degenerate) transform.
    if (sx.abs() < 0.04) sx = sx < 0 ? -0.04 : 0.04;
    return Matrix4.identity()
      ..translateByDouble(pivot.dx, pivot.dy, 0, 1)
      ..rotateZ(turnDeg * e * math.pi / 180)
      ..scaleByDouble(sx, 1, 1, 1)
      ..translateByDouble(-pivot.dx, -pivot.dy, 0, 1);
  }
}

const double clapRigCanvas = 512;
const clapWingLeft = ClapWing(
  topLeft: Offset(73, 314),
  pivot: Offset(175.1, 362.7),
  turnDeg: 12,
);
const clapWingRight = ClapWing(
  topLeft: Offset(333, 283),
  pivot: Offset(345.2, 344.2),
  turnDeg: -32,
);

/// One character's clap layers (body and two wings on a 512 px canvas)
/// and where each wing swings. A character without a rig never claps; the
/// clap screen shows the hands instead.
@immutable
class ClapRig {
  const ClapRig({
    required this.body,
    required this.wingLeftAsset,
    required this.wingRightAsset,
    required this.wingLeft,
    required this.wingRight,
  });

  final String body;
  final String wingLeftAsset;
  final String wingRightAsset;
  final ClapWing wingLeft;
  final ClapWing wingRight;

  /// The default bird's rig (`tool/mascot_clap_rig.py`).
  static const standard = ClapRig(
    body: clapBodyAsset,
    wingLeftAsset: clapWingLeftAsset,
    wingRightAsset: clapWingRightAsset,
    wingLeft: clapWingLeft,
    wingRight: clapWingRight,
  );
}

/// The helper bird clapping a rhythm: the wings meet exactly on every
/// onset of [onsetsMs] (ms on the rhythm's clock), rest between slow
/// claps, and open only part way when claps come fast.
///
/// Time comes from [clock] (the audio playback position) when given, so the
/// bird stays on the sound; otherwise from an internal ticker that starts
/// when the widget appears. Change [onsetsMs] to clap a new rhythm (the
/// internal clock restarts).
///
/// Display only, never part of scoring. Shows nothing when the learner
/// switched the helper off; with reduced motion it stands still in the rest
/// pose.
class ClapBird extends StatefulWidget {
  const ClapBird({
    super.key,
    required this.onsetsMs,
    this.clock,
    this.size = 120,
  });

  /// Claps written as waits: the first after [leadInMs] (a full windup by
  /// default), then one after each gap in [gapsMs].
  /// `ClapBird.fromGaps([500, 500, 250, 250, 1000])` claps 6 times.
  ClapBird.fromGaps(
    List<int> gapsMs, {
    Key? key,
    int? leadInMs,
    ValueListenable<Duration>? clock,
    double size = 120,
  }) : this(
         key: key,
         onsetsMs: onsetsFromGaps(
           gapsMs,
           leadInMs: leadInMs ?? clapTiming.windupMs.ceil(),
         ),
         clock: clock,
         size: size,
       );

  final List<int> onsetsMs;
  final ValueListenable<Duration>? clock;
  final double size;

  /// Decodes the clap layers ahead of time and keeps them for the app's
  /// lifetime (about 1.3 MB), so a clap screen starts with no empty box.
  /// Optional; calling it again does nothing.
  /// [rig] is the default bird's unless given.
  static Future<void> warmUp([ClapRig rig = ClapRig.standard]) {
    if (_warm.add(rig)) {
      _ClapLayers.acquire(rig); // Never released: an app-lifetime reference.
    }
    return _ClapLayers.acquire(rig).then((_) => _ClapLayers.release(rig));
  }

  static final Set<ClapRig> _warm = {};

  @override
  State<ClapBird> createState() => _ClapBirdState();
}

/// The three layers of a rig decoded once and shared by every [ClapBird]
/// on screen (about 1.3 MB of pixels); freed when the last one goes, unless
/// [ClapBird.warmUp] keeps them.
abstract final class _ClapLayers {
  static final _load = <ClapRig, Future<List<ui.Image>?>>{};
  static final _users = <ClapRig, int>{};

  static Future<List<ui.Image>?> acquire(ClapRig rig) {
    _users[rig] = (_users[rig] ?? 0) + 1;
    return _load[rig] ??= _decode(rig);
  }

  static void release(ClapRig rig) {
    final left = (_users[rig] ?? 1) - 1;
    if (left > 0) {
      _users[rig] = left;
      return;
    }
    _users.remove(rig);
    _load.remove(rig)?.then((layers) {
      for (final l in layers ?? const <ui.Image>[]) {
        l.dispose();
      }
    });
  }

  static Future<List<ui.Image>?> _decode(ClapRig rig) async {
    Future<ui.Image> one(String asset) async {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final image = (await codec.getNextFrame()).image;
      codec.dispose();
      return image;
    }

    try {
      return await Future.wait([
        one(rig.body),
        one(rig.wingLeftAsset),
        one(rig.wingRightAsset),
      ]);
    } catch (_) {
      return null; // Missing asset: the bird simply is not shown.
    }
  }
}

/// Paints the body and the two wings at closure [t].
class _ClapRigPainter extends CustomPainter {
  _ClapRigPainter(this.rig, this.layers, this.t);
  final ClapRig rig;
  final List<ui.Image> layers;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..filterQuality = FilterQuality.medium;
    final s = size.shortestSide / clapRigCanvas;
    canvas.save();
    canvas.translate(
      (size.width - clapRigCanvas * s) / 2,
      size.height - clapRigCanvas * s,
    );
    canvas.scale(s);
    // A small squash on the clap itself, from the feet.
    final hit = ((t - 0.8) / 0.2).clamp(0.0, 1.0);
    if (hit > 0) {
      const feet = Offset(clapRigCanvas / 2, clapRigCanvas * 0.97);
      canvas.translate(feet.dx, feet.dy);
      canvas.scale(1 + 0.025 * hit, 1 - 0.03 * hit);
      canvas.translate(-feet.dx, -feet.dy);
    }
    canvas.drawImage(layers[0], Offset.zero, paint);
    for (final (wing, image) in [
      (rig.wingLeft, layers[1]),
      (rig.wingRight, layers[2]),
    ]) {
      canvas.save();
      canvas.transform(wing.matrixAt(t).storage);
      canvas.drawImage(image, wing.topLeft, paint);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ClapRigPainter old) =>
      old.t != t || old.layers != layers || old.rig != rig;
}

class _ClapBirdState extends State<ClapBird>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  late ClapTimeline _timeline = ClapTimeline(clapTiming, widget.onsetsMs);
  List<ui.Image>? _layers;
  ClapRig? _rig;
  int _frame = 0;
  bool? _reduced;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    widget.clock?.addListener(_onClock);
  }

  /// Loads the picked character's rig; a character without one shows
  /// nothing here (the clap screen hides the bird for it).
  void _useRig(ClapRig? rig) {
    if (rig == _rig) return;
    final old = _rig;
    _rig = rig;
    _layers = null;
    if (old != null) _ClapLayers.release(old);
    if (rig == null) return;
    _ClapLayers.acquire(rig).then((layers) {
      if (_disposed || _rig != rig) return;
      setState(() => _layers = layers);
      // The internal clock waits for the layers, so a cold start does not
      // spend the first windup on an empty box.
      _restart();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _useRig(currentMascot(context).clapRig);
    // Other dependencies (the helper switch, text size…) must not restart
    // a rhythm that is playing: only a change of reduced motion does.
    final reduced = ResoniaMotion.reduced(context);
    if (reduced == _reduced) return;
    _reduced = reduced;
    _restart();
  }

  @override
  void didUpdateWidget(ClapBird old) {
    super.didUpdateWidget(old);
    if (old.clock != widget.clock) {
      old.clock?.removeListener(_onClock);
      widget.clock?.addListener(_onClock);
    }
    if (!listEquals(old.onsetsMs, widget.onsetsMs)) {
      _timeline = ClapTimeline(clapTiming, widget.onsetsMs);
      _restart();
    }
  }

  void _restart() {
    if (_disposed) return;
    _ticker.stop();
    if (_reduced ?? false) {
      _show(0);
      return;
    }
    if (widget.clock != null) {
      _onClock();
    } else if (_layers != null) {
      _show(_timeline.frameAt(0));
      _ticker.start();
    }
  }

  void _onClock() {
    if (_reduced ?? false) return;
    final ms = widget.clock!.value.inMicroseconds / 1000;
    _show(_timeline.frameAt(ms));
  }

  void _tick(Duration elapsed) {
    final ms = elapsed.inMicroseconds / 1000;
    _show(_timeline.frameAt(ms));
    if (ms > _timeline.endMs) _ticker.stop(); // Rest pose from here on.
  }

  void _show(int frame) {
    if (frame == _frame || _disposed) return;
    if (mounted) setState(() => _frame = frame);
  }

  @override
  void dispose() {
    _disposed = true;
    widget.clock?.removeListener(_onClock);
    _ticker.dispose();
    final rig = _rig;
    if (rig != null) _ClapLayers.release(rig);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!mascotEnabled(context)) return const SizedBox.shrink();
    final layers = _layers;
    final rig = _rig;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.size,
        child: layers == null || rig == null || layers.length < 3
            ? null
            : CustomPaint(
                // The timeline step, for tests and the widget inspector.
                key: ValueKey('clap-frame-$_frame'),
                painter: _ClapRigPainter(rig, layers, clapClosure(_frame)),
              ),
      ),
    );
  }
}
