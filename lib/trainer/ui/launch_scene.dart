import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'kit.dart';

/// Timing of one launch scene, in seconds. The voices come in from the bass
/// up, close to the note entries of the piano greeting that plays with it.
class LaunchCut {
  const LaunchCut._({
    required this.voices,
    required this.before,
    required this.after,
    required this.speed,
    required this.settle,
    required this.dawn,
    required this.glow,
    required this.dim,
    required this.zoom,
    required this.warm,
    required this.opens,
    required this.ends,
  });

  /// The day's first launch: the whole phrase.
  static const long = LaunchCut._(
    voices: [.80, 1.28, 1.76, 2.77],
    before: .20,
    after: .62,
    speed: 1,
    settle: 4.04,
    dawn: (-.5, .8),
    glow: 2.3,
    dim: .92,
    zoom: 1.10,
    warm: (2.3, 4.1),
    opens: 4.2,
    ends: 4.8,
  );

  /// Later launches: only the last phrase; two voices on its first chord,
  /// two on the closing one.
  static const short = LaunchCut._(
    voices: [.06, .20, .70, .82],
    before: .10,
    after: .24,
    speed: 2.5,
    settle: 1.45,
    dawn: (-.22, .62),
    glow: 1,
    dim: .78,
    zoom: 1.06,
    warm: (.45, 1.35),
    opens: 1.4,
    ends: 1.9,
  );

  final List<double> voices;
  final double before, after, speed, settle, dim, zoom, opens, ends;

  /// Daylight on the wall before any voice: the native launch screen is
  /// pale, so the scene must not drop into the dark first.
  final double glow;
  final (double, double) dawn, warm;
}

/// The scene's shader and baked images, decoded once at launch.
class LaunchArt {
  LaunchArt._(this.shader, this._images);

  final ui.FragmentShader shader;
  final List<ui.Image> _images;

  static const _names = ['surface', 'normals', 'material', 'glyphs'];

  /// Null when the scene cannot be drawn here; the app then simply opens.
  static Future<LaunchArt?> load() async {
    try {
      final program = ui.FragmentProgram.fromAsset('shaders/launch_score.frag');
      final images = await Future.wait([
        for (final name in _names) _decode('assets/launch/$name.webp'),
      ]);
      final shader = (await program).fragmentShader();
      for (final (i, image) in images.indexed) {
        shader.setImageSampler(i, image, filterQuality: FilterQuality.low);
      }
      return LaunchArt._(shader, images);
    } catch (_) {
      return null;
    }
  }

  static Future<ui.Image> _decode(String asset) async {
    final buffer = await rootBundle.loadBuffer(asset);
    final codec = await ui.instantiateImageCodecFromBuffer(buffer);
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    return image;
  }

  void dispose() {
    shader.dispose();
    for (final image in _images) {
      image.dispose();
    }
  }
}

/// Covers the app at launch, then lets it through (ACILIS-01). Plain launch
/// colour until [art] and [cut] are given. [onDone] fires once, when nothing
/// is left to draw; a tap calls [onSkip] and fades at once.
class LaunchScene extends StatefulWidget {
  const LaunchScene({
    super.key,
    this.art,
    this.cut,
    this.still = false,
    required this.onDone,
    this.onSkip,
  });

  final LaunchArt? art;
  final LaunchCut? cut;

  /// Reduced motion: one resting picture, then a plain fade.
  final bool still;
  final VoidCallback onDone;
  final VoidCallback? onSkip;

  @override
  State<LaunchScene> createState() => _LaunchSceneState();
}

class _LaunchSceneState extends State<LaunchScene>
    with SingleTickerProviderStateMixin {
  static const _stillFor = .9, _fade = .22;

  late final Ticker _ticker;
  final _time = ValueNotifier<double>(0);
  double? _fadeFrom;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    _start();
  }

  @override
  void didUpdateWidget(LaunchScene old) {
    super.didUpdateWidget(old);
    _start();
  }

  void _start() {
    if (widget.art != null && widget.cut != null && !_ticker.isActive) {
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final t = elapsed.inMicroseconds / 1e6;
    if (widget.still && t >= _stillFor) _fadeFrom ??= t;
    _time.value = t;
    final from = _fadeFrom;
    if (from != null ? t >= from + _fade : t >= widget.cut!.ends) _finish();
  }

  void _finish() {
    if (_done) return;
    _done = true;
    _ticker.stop();
    // A tick runs before build; the owner may drop this widget right away.
    widget.onDone();
  }

  void _skip() {
    if (!_ticker.isActive || _fadeFrom != null) return;
    _fadeFrom = _time.value;
    widget.onSkip?.call();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final art = widget.art, cut = widget.cut;
    // The app below is already there for a screen reader.
    return ExcludeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _skip,
        child: art == null || cut == null
            ? ColoredBox(color: TC.canvas, child: const SizedBox.expand())
            : CustomPaint(
                size: Size.infinite,
                painter: _ScenePainter(
                  art: art,
                  cut: cut,
                  still: widget.still,
                  time: _time,
                  fade: () => switch (_fadeFrom) {
                    null => 1,
                    final from => 1 - _part(_time.value, from, from + _fade),
                  },
                ),
              ),
      ),
    );
  }
}

double _part(double t, double from, double to) =>
    ((t - from) / (to - from)).clamp(0.0, 1.0);
double _ease(double x) => x * x * (3 - 2 * x);
double _slow(double x) => x * x * x * (x * (6 * x - 15) + 10);
double _mix(double a, double b, double x) => a + (b - a) * x;

class _ScenePainter extends CustomPainter {
  _ScenePainter({
    required this.art,
    required this.cut,
    required this.still,
    required this.time,
    required this.fade,
  }) : super(repaint: time);

  final LaunchArt art;
  final LaunchCut cut;
  final bool still;
  final ValueNotifier<double> time;
  final double Function() fade;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final now = time.value;
    final t = still ? cut.opens : now;
    final sun = _slow(_part(t, 0, cut.settle));
    final day = _ease(_part(t, cut.warm.$1, cut.warm.$2));
    final plain = TC.canvas;
    final values = <double>[
      size.width, size.height, t, //
      ...cut.voices,
      for (final v in cut.voices)
        _ease(_part(t, v - cut.before, v + cut.after)),
      cut.speed,
      _mix(-2.85, -2.2, sun), _mix(.34, .94, sun), //
      _mix(.1, -.05, sun),
      _mix(
        cut.dim,
        1,
        _ease(_part(t, math.min(.2, cut.settle * .05), cut.settle * .88)),
      ),
      cut.glow * _ease(_part(t, cut.dawn.$1, cut.dawn.$2)),
      _mix(cut.zoom, 1, sun),
      // Out of the native launch screen's colour, without a jump.
      _ease(_part(now, 0, .3)),
      still ? 0 : _ease(_part(t, cut.opens, cut.ends)),
      _mix(1.03, 1, day), 1, _mix(.97, 1, day), //
      plain.r, plain.g, plain.b,
    ];
    for (final (i, value) in values.indexed) {
      art.shader.setFloat(i, value);
    }
    final opacity = fade();
    final rect = Offset.zero & size;
    if (opacity < 1) {
      canvas.saveLayer(rect, Paint()..color = Color.fromRGBO(0, 0, 0, opacity));
    }
    canvas.drawRect(rect, Paint()..shader = art.shader);
    if (opacity < 1) canvas.restore();
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.art != art || old.cut != cut || old.still != still;
}
