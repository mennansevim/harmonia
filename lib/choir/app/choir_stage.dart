import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../app/theme/resonia_theme.dart';
import '../../app/ui/jelly.dart';
import '../../app/ui/stage_tone.dart';
import '../../domain/lang.dart';
import '../../trainer/prepare/pattern_guide.dart';
import '../../trainer/prepare/stair_scene.dart';
import '../../trainer/prepare/sung_pattern.dart';
import '../../trainer/ui/kit.dart';
import '../domain/choir.dart';
import '../domain/choir_warm_ups.dart';

/// Always in sight while the choir sings: there it stands over the button,
/// not in the part that scrolls.
class StopNote extends StatelessWidget {
  const StopNote({super.key});

  @override
  Widget build(BuildContext context) => Text(
    tr(
      'Acı ya da zorlanma varsa dur. Kısıksan bugün söyleme.',
      'Stop if it hurts or feels forced. If you are hoarse, do not sing today.',
    ),
    textAlign: TextAlign.center,
    style: TT.small.copyWith(color: TC.warn),
  );
}

/// Plays a pattern key after key and leaves time to sing each one back.
mixin SungRounds<T extends StatefulWidget> on PatternGuide<T> {
  /// The starting notes, and which one is on.
  List<int> keys = const [];
  var keyIndex = 0;
  var singing = false;

  /// Grows whenever the flow is stopped or moved, so an older run that wakes
  /// up later does nothing.
  var _run = 0;
  int takeRun() => ++_run;
  bool isCurrent(int run) => mounted && run == _run;

  StairMode get stairMode => singing
      ? StairMode.sing
      : guidePlaying
      ? StairMode.listen
      : StairMode.idle;

  /// From [keyIndex] to the last key. True when all were sung; false when
  /// the sound did not play; null when another run took over.
  Future<bool?> runKeys(int run, SungPattern p) async {
    while (keyIndex < keys.length) {
      final root = keys[keyIndex];
      setState(() => singing = false);
      final end = await playGuide(
        sungKeySpec(p, root),
        evenLevels: true,
        recordedPiano: true,
      );
      if (!isCurrent(run)) return null;
      // No sound: wait for the singer rather than run through the keys.
      if (end != GuideEnd.completed) return false;
      setState(() => singing = true);
      await restGuide(turnSeconds);
      if (!isCurrent(run)) return null;
      await singBack(sungBackSpec(p, root));
      if (!isCurrent(run)) return null;
      await restGuide(breathBetweenKeys);
      if (!isCurrent(run)) return null;
      keyIndex++;
    }
    return true;
  }

  /// A touched jelly sounds its note, but never over the piano's turn.
  ValueChanged<int>? touchFrom(SungPattern p, int root) =>
      stairMode == StairMode.listen
      ? null
      : (i) => touchNote(root + p.steps[i]);
}

/// A body step: one big jelly shows the movement, the floor fills with the
/// time. The words above it carry the instruction.
class MimeScene extends StatefulWidget {
  const MimeScene({
    super.key,
    required this.stepId,
    required this.left,
    required this.total,
    required this.running,
  });
  final String stepId;

  /// Seconds left of [total].
  final int left, total;
  final bool running;

  @override
  State<MimeScene> createState() => _MimeSceneState();
}

class _MimeSceneState extends State<MimeScene>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((e) {
    _time.value = _base + e.inMicroseconds / 1e6;
  });
  final _time = ValueNotifier<double>(0);
  double _base = 0;

  void _sync() {
    final move = widget.running && !ResoniaMotion.reduced(context);
    if (move && !_ticker.isActive) {
      _base = _time.value;
      _ticker.start();
    } else if (!move && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(MimeScene old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.left;
    final clock = '${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}';
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            painter: _MimePainter(
              widget.stepId,
              1 - left / math.max(1, widget.total),
              StageTheme.of(context),
              _time,
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            height: _MimePainter.band,
            child: Semantics(
              label: tr('Kalan süre $clock', 'Time left $clock'),
              excludeSemantics: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  clock,
                  style: TT.h2.copyWith(
                    color: Colors.white,
                    letterSpacing: 0,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MimePainter extends CustomPainter {
  _MimePainter(this.stepId, this.done, this.stage, this.time)
    : super(repaint: time);
  final StageColors stage;
  final String stepId;
  final double done;
  final ValueNotifier<double> time;
  static const band = 50.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final floor = size.height - band, t = time.value;
    JellyInk.ground(canvas, size, floor, stage);
    canvas.drawRect(
      Rect.fromLTRB(0, floor, size.width * done.clamp(0, 1), size.height),
      JellyInk.fill(stage.lift.withValues(alpha: 0.55)),
    );
    final body = JellyBody();
    // Shoulders rise and drop, head tilts; a jaw that opens by itself;
    // otherwise only calm breathing.
    final jaw = stepId == 'face';
    if (stepId == 'loosen') {
      body
        ..s = 0.1 * math.max(0.0, math.sin(t * 1.6))
        ..w = 0.9 * math.sin(t * 0.8);
    } else {
      body.s = 0.03 * math.sin(t * 1.3);
    }
    final half = math.min(72.0, size.width * 0.24);
    final x = size.width / 2;
    final shape = JellyShape(
      x - half,
      x + half,
      floor,
      math.max(110, math.min(size.height * 0.56, 230)),
      body,
      maxRadius: 46,
    );
    canvas.drawPath(shape.path, JellyInk.fill(Colors.white));
    paintJellyFace(
      canvas,
      Offset(x + shape.lean * 0.7, shape.top + 56),
      1.35,
      spread: 21,
      mouth: jaw ? JellyMouth.a : JellyMouth.smile,
      open: 0.35 + 0.65 * (0.5 - 0.5 * math.cos(t * 1.1)),
    );
  }

  @override
  bool shouldRepaint(_MimePainter old) =>
      old.done != done || old.stepId != stepId || old.stage != stage;
}

/// The four parts side by side: thin and tall for soprano, wide and low for
/// bass. The chosen one is white with the ball over it.
class PartScene extends StatefulWidget {
  const PartScene({super.key, required this.part, required this.onPart});
  final ChoirPart part;
  final ValueChanged<ChoirPart> onPart;

  @override
  State<PartScene> createState() => _PartSceneState();
}

class _PartSceneState extends State<PartScene>
    with SingleTickerProviderStateMixin {
  static const _widths = [88, 95, 100, 119];
  static const _heights = [1.12, 1.0, 0.92, 0.78];
  static const _side = 14.0, _gap = 6.0, _band = 46.0;

  late final Ticker _ticker;
  final _time = ValueNotifier<double>(0);
  final _bodies = [for (final _ in ChoirPart.values) JellyBody()];
  double _base = 0;

  @override
  void initState() {
    super.initState();
    // Not lazily: leaving without a touch would create it in dispose.
    _ticker = createTicker(_tick);
  }

  void _tick(Duration elapsed) {
    final before = _time.value;
    final now = _base + elapsed.inMicroseconds / 1e6;
    JellyBody.advance(_bodies, now - before);
    _time.value = now;
    if (_bodies.every((b) => b.still)) _ticker.stop();
  }

  void _pick(ChoirPart part) {
    if (!ResoniaMotion.reduced(context)) {
      JellyBody.strike(_bodies, part.index);
      if (!_ticker.isActive) {
        _base = _time.value;
        _ticker.start();
      }
    }
    widget.onPart(part);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(
        child: CustomPaint(
          painter: _PartPainter(
            _bodies,
            widget.part.index,
            StageTheme.of(context),
            _time,
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: _side),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final p in ChoirPart.values) ...[
              if (p.index > 0) const SizedBox(width: _gap),
              Expanded(
                flex: _widths[p.index],
                child: Semantics(
                  button: true,
                  selected: p == widget.part,
                  child: GestureDetector(
                    key: Key('part_jelly_${p.name}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _pick(p),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        height: _band,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            p.voice.title,
                            style: TT.section.copyWith(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: p == widget.part
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

class _PartPainter extends CustomPainter {
  _PartPainter(this.bodies, this.selected, this.stage, Listenable time)
    : super(repaint: time);
  final StageColors stage;
  final List<JellyBody> bodies;
  final int selected;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final floor = size.height - _PartSceneState._band;
    JellyInk.ground(canvas, size, floor, stage);
    const widths = _PartSceneState._widths;
    final unit =
        (size.width - _PartSceneState._side * 2 - _PartSceneState._gap * 3) /
        widths.reduce((a, b) => a + b);
    final tall = math.min(floor * 0.68, 210.0);
    var x = _PartSceneState._side;
    for (final (i, flex) in widths.indexed) {
      final w = unit * flex;
      final on = i == selected;
      final height = tall * _PartSceneState._heights[i] / 1.12;
      final shape = JellyShape(x, x + w, floor, height, bodies[i]);
      canvas.drawPath(
        shape.path,
        JellyInk.fill(
          on ? Colors.white : JellyColors.ice.withValues(alpha: 0.6),
        ),
      );
      JellyInk.shine(
        canvas,
        shape,
        math.min(height * 0.4, 44) - shape.radius * 0.9 - 8,
      );
      final centre = x + w / 2 + shape.lean * 0.7;
      paintJellyFace(
        canvas,
        Offset(centre, shape.top + math.min(height * 0.4, 44)),
        (w / 60).clamp(0.6, 1.15),
        spread: math.min(15, w * 0.2),
      );
      if (on) {
        canvas
          ..save()
          ..translate(centre, shape.top - 14);
        JellyInk.disc(canvas, 0, 0, 14, Colors.white);
        JellyInk.ballShine(canvas, 14);
        canvas.restore();
      }
      x += w + _PartSceneState._gap;
    }
  }

  @override
  bool shouldRepaint(_PartPainter old) =>
      old.selected != selected || old.stage != stage;
}

/// Four jellies, one per beat of the bar. [beat] is the one struck now;
/// null keeps all four still, so nothing here gives a tempo away.
class PulseScene extends StatefulWidget {
  const PulseScene({
    super.key,
    this.beat,
    this.numbers = false,
    this.asleep = false,
  });
  final int? beat;

  /// The beat numbers under the jellies.
  final bool numbers;

  /// Eyes shut: the singer keeps the beat alone.
  final bool asleep;

  @override
  State<PulseScene> createState() => _PulseSceneState();
}

class _PulseSceneState extends State<PulseScene>
    with SingleTickerProviderStateMixin {
  static const _side = 16.0, _gap = 6.0, _band = 46.0;

  late final Ticker _ticker;
  final _time = ValueNotifier<double>(0);
  final _bodies = [for (var i = 0; i < 4; i++) JellyBody()];
  double _base = 0;

  @override
  void initState() {
    super.initState();
    // Not lazily: leaving before the first beat would create it in dispose.
    _ticker = createTicker(_tick);
  }

  void _tick(Duration elapsed) {
    final now = _base + elapsed.inMicroseconds / 1e6;
    JellyBody.advance(_bodies, now - _time.value);
    _time.value = now;
    if (_bodies.every((b) => b.still)) _ticker.stop();
  }

  @override
  void didUpdateWidget(PulseScene old) {
    super.didUpdateWidget(old);
    final beat = widget.beat;
    if (beat == null || beat == old.beat || ResoniaMotion.reduced(context)) {
      return;
    }
    JellyBody.strike(_bodies, beat);
    if (!_ticker.isActive) {
      _base = _time.value;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            painter: _PulsePainter(
              _bodies,
              widget.beat,
              widget.asleep,
              StageTheme.of(context),
              _time,
            ),
          ),
        ),
        if (widget.numbers)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: _side),
              child: Row(
                children: [
                  for (var i = 0; i < 4; i++)
                    Expanded(
                      child: SizedBox(
                        key: Key('pulse_dot_$i'),
                        height: _band,
                        child: Center(
                          child: Text(
                            '${i + 1}',
                            textScaler: TextScaler.noScaling,
                            style: TT.h3.copyWith(
                              color: Colors.white,
                              fontWeight: i == widget.beat
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class _PulsePainter extends CustomPainter {
  _PulsePainter(
    this.bodies,
    this.beat,
    this.asleep,
    this.stage,
    Listenable time,
  ) : super(repaint: time);
  final List<JellyBody> bodies;
  final int? beat;
  final bool asleep;
  final StageColors stage;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const side = _PulseSceneState._side, gap = _PulseSceneState._gap;
    final floor = size.height - _PulseSceneState._band;
    JellyInk.ground(canvas, size, floor, stage);
    final w = (size.width - side * 2 - gap * 3) / 4;
    final tall = (floor * 0.56).clamp(56.0, 118.0);
    for (final (i, body) in bodies.indexed) {
      final x = side + i * (w + gap);
      final on = i == beat;
      final shape = JellyShape(x, x + w, floor, tall, body);
      canvas.drawPath(
        shape.path,
        JellyInk.fill(
          on ? Colors.white : JellyColors.ice.withValues(alpha: 0.6),
        ),
      );
      JellyInk.shine(canvas, shape, tall * 0.24);
      final centre = x + w / 2 + shape.lean * 0.7;
      final face = Offset(centre, shape.top + tall * 0.4);
      final k = (w / 60).clamp(0.6, 1.1);
      if (asleep) {
        final pen = JellyInk.line(JellyColors.face, 2.6 * k);
        for (final q in const [-1, 1]) {
          canvas.drawArc(
            Rect.fromCircle(
              center: face + Offset(q * 12 * k, 0),
              radius: 4 * k,
            ),
            0,
            math.pi,
            false,
            pen,
          );
        }
      } else {
        paintJellyFace(canvas, face, k, spread: 13 * k);
      }
      if (on) {
        canvas
          ..save()
          ..translate(centre, shape.top - 13);
        JellyInk.disc(canvas, 0, 0, 13, Colors.white);
        JellyInk.ballShine(canvas, 13);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_PulsePainter old) =>
      old.beat != beat || old.asleep != asleep || old.stage != stage;
}
