import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import '../../app/theme/resonia_theme.dart';
import 'kit.dart';

/// The welcome intro (INTRO-02): one cloud of glowing dots rises from star
/// dust and spells [words] one after another, looping, until [toLogo] turns
/// true. Then the dots fly from wherever they are into the app icon's note
/// and the wordmark, and the real icon and wordmark take over in place.
///
/// Each shape is drawn once offscreen and its lit pixels become the dots'
/// targets; dot `i` always takes the `i`-th target from the left, so every
/// morph runs as a left-to-right wave. While a word holds, a faint fill of
/// the same drawing sits under the dots so it stays readable; the old fill
/// fades out as the next morph starts instead of popping away.
///
/// With reduced motion, or when the offscreen drawing cannot run, the words
/// cross-fade as plain text and [toLogo] shows the final mark at once.
/// [onRevealed] fires once the final mark is up.
class ParticleIntro extends StatefulWidget {
  const ParticleIntro({
    super.key,
    required this.words,
    this.toLogo = false,
    this.cheering = false,
    this.onRevealed,
    this.minHeight = 240,
  });

  /// The words spelled in turn while waiting.
  final List<String> words;

  /// Fly into the icon and wordmark now (and stay there).
  final bool toLogo;

  /// Signed in just now: the icon pops a touch larger.
  final bool cheering;

  /// Called once the final mark is up; [played] is false when the dots did
  /// not fly (reduced motion, or the drawing was not ready).
  final void Function(bool played)? onRevealed;

  /// The height reported to intrinsic layout (a scrolling parent); the
  /// intro itself fills whatever it is given.
  final double minHeight;

  static const iconAsset = 'assets/brand/app_icon.png';

  /// Particle count of the cloud.
  static const count = 1700;

  @override
  State<ParticleIntro> createState() => _ParticleIntroState();
}

// Seconds.
const _firstAt = 0.35;
const _firstDur = 1.2;
const _morph = 1.0;
const _hold = 1.4;
const _logoDur = 1.3;
const _logoHold = 0.25;
const _reveal = 0.7;
const _plainEvery = Duration(milliseconds: 2400);

/// Gold of the app icon's note.
Color get _gold =>
    TC.isDark ? const Color(0xFFFFCE40) : const Color(0xFFF0B400);

class _Layout {
  _Layout(this.w, this.h);
  final double w, h;
  double get cx => w / 2;
  double get mid => h * 0.5;
  double get icon => math.min(112.0, math.min(w * 0.30, h * 0.42));
  static const _gap = 16.0, _markH = 48.0;
  double get iconY => h / 2 - (icon + _gap + _markH) / 2 + icon / 2;
  double get markY => iconY + icon / 2 + _gap + _markH / 2;
  double get textW => w * 0.86;
  double get wordSize => math.min(w * 0.27, h * 0.24);
}

TextStyle _markStyle() =>
    TT.h1.copyWith(fontSize: 44, height: 1.05, letterSpacing: -1.4);

TextSpan _markSpan({Color? body, Color? dot}) => TextSpan(
  text: 'vocalart',
  style: _markStyle().copyWith(color: body),
  children: [
    TextSpan(
      text: '.',
      style: TextStyle(color: dot ?? TC.sky),
    ),
  ],
);

/// One morph: every dot flies from [from] to [to], starting at [at].
class _Seg {
  _Seg(this.from, this.to, this.at, this.dur);
  final _Shape from, to;
  final double at, dur;
  double get settledAt => at + dur;
}

class _ParticleIntroState extends State<ParticleIntro>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _clock = ValueNotifier<double>(0);
  double _t = 0;

  _Scene? _scene;
  _Seg? _seg;
  int _word = 0;
  Size? _builtFor;
  int _gen = 0;

  bool _reduced = false;
  bool _failed = false;
  bool _flying = false;
  double? _revealAt;
  bool _revealed = false;

  Timer? _plain;
  int _plainWord = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    if (widget.toLogo) {
      _revealed = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onRevealed?.call(false);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = ResoniaMotion.reduced(context);
    if (reduced == _reduced) return;
    _reduced = reduced;
    if (reduced) {
      _drop();
      if (widget.toLogo) {
        _revealNow(played: false);
      } else {
        _startPlain();
      }
    }
  }

  @override
  void didUpdateWidget(ParticleIntro old) {
    super.didUpdateWidget(old);
    if (widget.toLogo && !old.toLogo) {
      _goToLogo();
    } else if (!widget.toLogo && !_listEq(widget.words, old.words)) {
      // Language changed while the words play: spell the new ones.
      _plainWord = 0;
      if (_scene != null || _builtFor != null) {
        _drop();
        _builtFor = null;
      }
    }
  }

  static bool _listEq(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _gen++;
    _plain?.cancel();
    _ticker.dispose();
    _clock.dispose();
    _scene?.dispose();
    super.dispose();
  }

  bool get _plainMode => _reduced || _failed;

  void _startPlain() {
    _plain?.cancel();
    if (widget.toLogo || widget.words.length < 2) return;
    _plain = Timer.periodic(_plainEvery, (_) {
      if (mounted) setState(() => _plainWord++);
    });
  }

  /// Stops the dots and forgets the scene (a new size or new words).
  void _drop() {
    _gen++;
    if (_ticker.isActive) _ticker.stop();
    _scene?.dispose();
    _scene = null;
    _seg = null;
    _flying = false;
    _revealAt = null;
  }

  void _revealNow({required bool played}) {
    if (_revealed) return;
    _plain?.cancel();
    if (_ticker.isActive) _ticker.stop();
    _revealed = true;
    if (mounted) setState(() {});
    // Tell the parent after this frame: its setState cannot run mid-build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onRevealed?.call(played);
    });
  }

  /// Builds the shapes for this size; plays as soon as the first word and
  /// the final mark are ready, and draws the other words meanwhile.
  void _prepare(Size size) {
    if (_plainMode || _revealed || widget.toLogo) return;
    _builtFor = size;
    final gen = ++_gen;
    final words = widget.words;
    _Scene.build(_Layout(size.width, size.height), words, () {
      return mounted && gen == _gen;
    }).then(
      (scene) {
        if (!mounted || gen != _gen) {
          scene.dispose();
          return;
        }
        setState(() {
          _scene = scene;
          _word = 0;
          _seg = _Seg(scene.dust, scene.words[0]!, _firstAt, _firstDur);
        });
        scene.step(_seg!, 0);
        _t = 0;
        _ticker.start();
      },
      onError: (Object _) {
        if (!mounted || gen != _gen) return;
        setState(() => _failed = true);
        if (widget.toLogo) {
          _revealNow(played: false);
        } else {
          _startPlain();
        }
      },
    );
  }

  void _goToLogo() {
    _plain?.cancel();
    final scene = _scene, seg = _seg;
    if (scene == null || seg == null || _revealed) {
      // No dots in flight (reduced motion, still drawing, or failed).
      _gen++;
      _revealNow(played: false);
      return;
    }
    // Fly from wherever the dots are right now.
    final from = scene.snapshot(seg, _t);
    _flying = true;
    _seg = _Seg(from, scene.finale, _t, _logoDur);
    _revealAt = _t + _logoDur + _logoHold;
  }

  void _tick(Duration elapsed) {
    _t = elapsed.inMicroseconds / 1e6;
    final scene = _scene, seg = _seg;
    if (scene == null || seg == null) return;
    final revealAt = _revealAt;
    if (revealAt != null && _t >= revealAt + _reveal) {
      _revealNow(played: true);
      return;
    }
    if (!_flying && _t >= seg.settledAt + _hold) {
      // Next word, once it is drawn; otherwise hold this one a little longer.
      final next = (_word + 1) % scene.words.length;
      final shape = scene.words[next];
      if (shape != null && next != _word) {
        _word = next;
        _seg = _Seg(seg.to, shape, _t, _morph);
      }
    }
    scene.step(_seg!, _t);
    _clock.value = _t;
  }

  @override
  Widget build(BuildContext context) => _MinIntrinsicHeight(
    height: widget.minHeight,
    child: LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        final l = _Layout(size.width, size.height);
        if (!_revealed && !_plainMode && !widget.toLogo) {
          if (_builtFor != size) {
            // First layout, a new size, or new words: (re)draw the shapes.
            final had = _builtFor != null;
            _builtFor = size;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || _builtFor != size) return;
              if (had) _drop();
              _prepare(size);
            });
          }
        } else if (_flying && !_revealed && _builtFor != size) {
          // Resized mid-flight: end on the final mark.
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _revealNow(played: true),
          );
        }
        return ValueListenableBuilder<double>(
          valueListenable: _clock,
          builder: (context, t, _) {
            final scene = _scene, seg = _seg;
            final revealAt = _revealAt;
            final shown = _revealed
                ? 1.0
                : revealAt == null
                ? 0.0
                : ((t - revealAt) / _reveal).clamp(0.0, 1.0);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                if (!_revealed &&
                    scene != null &&
                    seg != null &&
                    _builtFor == size)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _IntroPainter(scene, seg, t, 1 - shown),
                    ),
                  ),
                if (_plainMode && !_revealed && !widget.toLogo)
                  Positioned.fill(child: _plainWords(l)),
                if (shown > 0) ..._final(l, Curves.easeOut.transform(shown)),
              ],
            );
          },
        );
      },
    ),
  );

  /// Reduced motion or no offscreen drawing: the words cross-fade as text.
  Widget _plainWords(_Layout l) {
    final words = widget.words;
    if (words.isEmpty) return const SizedBox.shrink();
    final w = words[_plainWord % words.length];
    return Center(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        child: SizedBox(
          key: ValueKey('intro_word_$w'),
          width: l.textW,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              w,
              key: const Key('intro_word'),
              style: _markStyle().copyWith(
                fontSize: l.wordSize,
                letterSpacing: -1,
                color: TC.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The real icon and wordmark, placed where the dots spelled them.
  List<Widget> _final(_Layout l, double a) {
    final s = l.icon;
    final painter = TextPainter(
      text: _markSpan(),
      textDirection: TextDirection.ltr,
    )..layout();
    final markH = painter.height;
    painter.dispose();
    return [
      Positioned(
        left: l.cx - s / 2,
        top: l.iconY - s / 2,
        width: s,
        height: s,
        child: Opacity(
          opacity: a,
          child: AnimatedScale(
            scale: (widget.cheering ? 1.12 : 1) * (0.92 + 0.08 * a),
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutBack,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(s * 0.23),
                boxShadow: [
                  BoxShadow(
                    color: _gold.withValues(alpha: 0.32),
                    blurRadius: 32,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(s * 0.23),
                child: Image.asset(
                  ParticleIntro.iconAsset,
                  key: const Key('intro_icon'),
                  width: s,
                  height: s,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      ColoredBox(color: TC.card, child: const SizedBox()),
                ),
              ),
            ),
          ),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: l.markY - markH / 2,
        child: Opacity(
          opacity: a,
          child: Text.rich(
            _markSpan(),
            key: const Key('intro_wordmark'),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ];
  }
}

/// Reports a fixed height to intrinsic layout, so the intro (a
/// [LayoutBuilder]) can sit inside an [IntrinsicHeight] / scroll fallback.
class _MinIntrinsicHeight extends SingleChildRenderObjectWidget {
  const _MinIntrinsicHeight({required this.height, super.child});
  final double height;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMinIntrinsicHeight(height);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderMinIntrinsicHeight renderObject,
  ) => renderObject.height = height;
}

class _RenderMinIntrinsicHeight extends RenderProxyBox {
  _RenderMinIntrinsicHeight(this._height);
  double _height;
  set height(double v) {
    if (v == _height) return;
    _height = v;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicHeight(double width) => _height;
  @override
  double computeMaxIntrinsicHeight(double width) => _height;
  @override
  double computeMinIntrinsicWidth(double height) => 0;
  @override
  double computeMaxIntrinsicWidth(double height) => 0;
}

/// Offscreen shapes, the dot sprite, per-dot traits and the dots' current
/// positions for one size.
class _Scene {
  _Scene._(this.w, this.dust, this.words, this.finale, this.sprite);
  final double w;
  final _Shape dust;

  /// One per word; null until drawn.
  final List<_Shape?> words;
  final _Shape finale;
  final ui.Image sprite;
  late final List<double> phase, twinkle, size, swirl, lift;
  late final Int32List baseColor;

  static const _n = ParticleIntro.count;

  /// Where each dot is now, its colour tag and how far its morph has run.
  final px = Float32List(_n), py = Float32List(_n), local = Float32List(_n);
  final tag = Uint8List(_n);
  bool _disposed = false;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    sprite.dispose();
    for (final s in [dust, ...words, finale]) {
      s?.ghost?.dispose();
    }
  }

  static Future<_Scene> build(
    _Layout l,
    List<String> wordList,
    bool Function() alive,
  ) async {
    final rnd = math.Random(7);
    final big = l.wordSize;
    final dust = _Shape.dust(l, rnd);
    Future<_Shape> word(String w) =>
        _Shape.sample(l, (c, mask) => _drawWord(c, l, w, big, mask), rnd);
    final first = await word(wordList.isEmpty ? 'vocalart' : wordList.first);
    final finale = await _Shape.sample(l, (c, mask) {
      _drawNote(c, l.cx, l.iconY, l.icon / 190, mask);
      _drawMark(c, l, l.markY, mask);
    }, rnd);
    final scene = _Scene._(
      l.w,
      dust,
      List<_Shape?>.filled(math.max(1, wordList.length), null)..[0] = first,
      finale,
      await _sprite(),
    );
    scene.phase = List.generate(_n, (_) => rnd.nextDouble() * math.pi * 2);
    scene.twinkle = List.generate(_n, (_) => 1.2 + rnd.nextDouble() * 2.2);
    scene.size = List.generate(_n, (_) => 1.0 + rnd.nextDouble() * 1.0);
    scene.swirl = List.generate(_n, (_) => rnd.nextDouble() - 0.5);
    scene.lift = List.generate(_n, (_) => rnd.nextDouble());
    final palette = [TC.ink, TC.primary, TC.ink, TC.body];
    scene.baseColor = Int32List.fromList([
      for (var i = 0; i < _n; i++) palette[i % palette.length].toARGB32(),
    ]);
    // The other words are drawn while the first one plays.
    unawaited(
      () async {
        for (var i = 1; i < wordList.length; i++) {
          if (!alive() || scene._disposed) return;
          final s = await word(wordList[i]);
          if (!alive() || scene._disposed) {
            s.ghost?.dispose();
            return;
          }
          scene.words[i] = s;
        }
      }().catchError((Object _) {}),
    );
    return scene;
  }

  /// Moves every dot along [seg] to time [t].
  void step(_Seg seg, double t) {
    final a = seg.from, b = seg.to;
    final dur = seg.dur;
    for (var i = 0; i < _n; i++) {
      final delay = (b.xs[i] / w) * dur * 0.35;
      final lc = ((t - seg.at - delay) / (dur * 0.65)).clamp(0.0, 1.0);
      final e = _ease(lc);
      final mx = (a.xs[i] + b.xs[i]) / 2 + swirl[i] * w * 0.35;
      final my = (a.ys[i] + b.ys[i]) / 2 - (40 + lift[i] * 110);
      final u = 1 - e;
      px[i] = u * u * a.xs[i] + 2 * u * e * mx + e * e * b.xs[i];
      py[i] = u * u * a.ys[i] + 2 * u * e * my + e * e * b.ys[i];
      tag[i] = e > 0.5 ? b.tags[i] : a.tags[i];
      local[i] = lc;
    }
  }

  /// The dots where they stand now, as a shape to fly from (no fill).
  _Shape snapshot(_Seg seg, double t) {
    step(seg, t);
    return _Shape(
      Float32List.fromList(px),
      Float32List.fromList(py),
      Uint8List.fromList(tag),
      null,
    );
  }

  /// A soft round dot: bright core, faint halo. Tinted per dot.
  static Future<ui.Image> _sprite() async {
    const d = 24.0;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawCircle(
      const Offset(d / 2, d / 2),
      d / 2,
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(d / 2, d / 2),
          d / 2,
          const [
            Color(0xFFFFFFFF),
            Color(0xEEFFFFFF),
            Color(0x24FFFFFF),
            Color(0x00FFFFFF),
          ],
          const [0, 0.2, 0.42, 1],
        ),
    );
    final pic = rec.endRecording();
    final img = await pic.toImage(d.toInt(), d.toInt());
    pic.dispose();
    return img;
  }

  // Mask colours tag the sampled pixels: red = plain, blue = sky accent,
  // green = gold (the app icon's note).
  static const _plainTag = Color(0xFFFF0000);
  static const _skyTag = Color(0xFF0000FF);
  static const _goldTag = Color(0xFF00FF00);

  static void _drawWord(Canvas c, _Layout l, String w, double size, bool mask) {
    final style = _markStyle().copyWith(
      fontSize: size,
      letterSpacing: -1,
      color: mask ? _plainTag : TC.ink,
    );
    _paintCentered(c, l, TextSpan(text: w, style: style), l.mid);
  }

  static void _drawMark(Canvas c, _Layout l, double cy, bool mask) {
    final span = TextSpan(
      text: 'vocalart',
      style: _markStyle().copyWith(color: mask ? _plainTag : TC.ink),
      children: [
        TextSpan(
          text: '.',
          style: TextStyle(color: mask ? _skyTag : TC.sky),
        ),
      ],
    );
    _paintCentered(c, l, span, cy, fit: false);
  }

  static void _paintCentered(
    Canvas c,
    _Layout l,
    TextSpan span,
    double cy, {
    bool fit = true,
  }) {
    final tp = TextPainter(text: span, textDirection: TextDirection.ltr)
      ..layout();
    var scale = 1.0;
    if (fit && tp.width > l.textW) scale = l.textW / tp.width;
    c.save();
    c.translate(l.cx, cy);
    c.scale(scale);
    tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
    c.restore();
    tp.dispose();
  }

  /// The app icon's ♪ in gold, in a 150-unit box scaled by [s].
  static void _drawNote(Canvas c, double cx, double cy, double s, bool mask) {
    final paint = Paint()..color = mask ? _goldTag : _gold;
    final x = cx - 16 * s, y = cy + 46 * s;
    final stem = 9 * s;
    c.save();
    c.translate(x, y);
    c.rotate(-0.42);
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 42 * s, height: 30 * s),
      paint,
    );
    c.restore();
    c.drawRect(Rect.fromLTWH(x + 12 * s, y - 110 * s, stem, 110 * s), paint);
    c.drawPath(
      Path()
        ..moveTo(x + 12 * s, y - 110 * s)
        ..cubicTo(
          x + 34 * s,
          y - 92 * s,
          x + 70 * s,
          y - 84 * s,
          x + 54 * s,
          y - 36 * s,
        )
        ..cubicTo(
          x + 58 * s,
          y - 70 * s,
          x + 36 * s,
          y - 74 * s,
          x + 12 * s + stem,
          y - 80 * s,
        )
        ..close(),
      paint,
    );
  }
}

/// Dot targets for one shape, sorted by x, plus the faint fill.
class _Shape {
  _Shape(this.xs, this.ys, this.tags, this.ghost);
  final Float32List xs, ys;

  /// 0 plain, 1 sky, 2 gold.
  final Uint8List tags;
  final ui.Picture? ghost;

  static const _n = ParticleIntro.count;

  /// A soft round cloud around the centre, denser in the middle.
  factory _Shape.dust(_Layout l, math.Random rnd) {
    final r = math.min(l.w, l.h) * 0.6;
    final pts = List.generate(_n, (_) {
      final a = rnd.nextDouble() * math.pi * 2;
      final d = math.sqrt(rnd.nextDouble()) * r;
      return (l.cx + math.cos(a) * d, l.mid + math.sin(a) * d * 0.8);
    })..sort((a, b) => a.$1.compareTo(b.$1));
    return _Shape(
      Float32List.fromList([for (final p in pts) p.$1]),
      Float32List.fromList([for (final p in pts) p.$2]),
      Uint8List(_n),
      null,
    );
  }

  static Future<_Shape> sample(
    _Layout l,
    void Function(Canvas, bool mask) draw,
    math.Random rnd,
  ) async {
    final w = l.w.ceil(), h = l.h.ceil();
    final rec = ui.PictureRecorder();
    draw(Canvas(rec), true);
    final pic = rec.endRecording();
    final img = await pic.toImage(w, h);
    pic.dispose();
    final data = await img.toByteData();
    img.dispose();
    final bytes = data!.buffer.asUint8List();

    final px = <double>[], py = <double>[];
    final pt = <int>[];
    const step = 2;
    for (var y = 0; y < h; y += step) {
      for (var x = 0; x < w; x += step) {
        final i = (y * w + x) * 4;
        if (bytes[i + 3] <= 140) continue;
        final r = bytes[i], g = bytes[i + 1], b = bytes[i + 2];
        px.add(x + (rnd.nextDouble() - .5) * 1.2);
        py.add(y + (rnd.nextDouble() - .5) * 1.2);
        pt.add(
          b > 200 && r < 120 ? 1 : (g > 200 && r < 120 && b < 120 ? 2 : 0),
        );
      }
    }
    // Exactly _n targets: a random subset, or repeats with a little jitter.
    final idx = <int>[];
    if (px.isEmpty) {
      return _Shape.dust(l, rnd);
    } else if (px.length >= _n) {
      final all = List.generate(px.length, (i) => i)..shuffle(rnd);
      idx.addAll(all.take(_n));
    } else {
      idx.addAll(List.generate(px.length, (i) => i));
      while (idx.length < _n) {
        idx.add(rnd.nextInt(px.length));
      }
    }
    final jitter = px.length < _n;
    final order = List.generate(_n, (k) => k);
    final xs = Float32List(_n), ys = Float32List(_n);
    final tags = Uint8List(_n);
    for (var k = 0; k < _n; k++) {
      final i = idx[k];
      xs[k] = px[i] + (jitter && k >= px.length ? (rnd.nextDouble() - .5) : 0);
      ys[k] = py[i] + (jitter && k >= px.length ? (rnd.nextDouble() - .5) : 0);
      tags[k] = pt[i];
    }
    order.sort((a, b) => xs[a].compareTo(xs[b]));
    final sx = Float32List(_n), sy = Float32List(_n);
    final st = Uint8List(_n);
    for (var k = 0; k < _n; k++) {
      sx[k] = xs[order[k]];
      sy[k] = ys[order[k]];
      st[k] = tags[order[k]];
    }

    final ghostRec = ui.PictureRecorder();
    draw(Canvas(ghostRec), false);
    return _Shape(sx, sy, st, ghostRec.endRecording());
  }
}

double _ease(double t) =>
    t < .5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;

class _IntroPainter extends CustomPainter {
  _IntroPainter(this.scene, this.seg, this.t, this.alpha);
  final _Scene scene;
  final _Seg seg;
  final double t;
  final double alpha;

  void _ghost(Canvas canvas, Size size, ui.Picture? ghost, double a) {
    if (ghost == null || a <= 0) return;
    canvas.saveLayer(
      Offset.zero & size,
      Paint()..color = Color.fromRGBO(0, 0, 0, 0.26 * a),
    );
    canvas.drawPicture(ghost);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    // The dust fades in rather than popping up.
    final alpha = this.alpha * (t / 0.4).clamp(0.0, 1.0);
    if (alpha <= 0) return;
    final dur = seg.dur;
    // The old fill fades as the dots leave it; the new one as they land.
    final leaving = 1 - ((t - seg.at) / (dur * 0.3)).clamp(0.0, 1.0);
    final settle = ((t - seg.at - dur * 0.75) / (dur * 0.3)).clamp(0.0, 1.0);
    _ghost(canvas, size, seg.from.ghost, leaving * alpha);
    _ghost(canvas, size, seg.to.ghost, settle * alpha);

    const n = ParticleIntro.count;
    final rst = Float32List(n * 4);
    final rects = Float32List(n * 4);
    final colors = Int32List(n);
    final sky = TC.sky.toARGB32(), gold = _gold.toARGB32();
    final sprite = scene.sprite.width.toDouble();
    for (var i = 0; i < n; i++) {
      var x = scene.px[i], y = scene.py[i];
      final settled = scene.local[i] >= 1;
      final ph = scene.phase[i];
      if (settled) {
        x += math.sin(t * 1.7 + ph) * 0.35;
        y += math.cos(t * 1.3 + ph) * 0.35;
      }
      final amp = settled ? 0.25 : 0.5;
      final tw = (1 - amp) + amp * math.sin(t * scene.twinkle[i] + ph);
      final op = (tw * alpha).clamp(0.0, 1.0);
      final tg = scene.tag[i];
      final base = tg == 1 ? sky : (tg == 2 ? gold : scene.baseColor[i]);
      colors[i] = ((op * 255).round() << 24) | (base & 0x00FFFFFF);

      // Sprite radius = halo radius (size × 2.4).
      final scale = scene.size[i] * 2.4 * 2 / sprite;
      final j = i * 4;
      rst[j] = scale;
      rst[j + 1] = 0;
      rst[j + 2] = x - sprite / 2 * scale;
      rst[j + 3] = y - sprite / 2 * scale;
      rects[j] = 0;
      rects[j + 1] = 0;
      rects[j + 2] = sprite;
      rects[j + 3] = sprite;
    }
    canvas.drawRawAtlas(
      scene.sprite,
      rst,
      rects,
      colors,
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  @override
  bool shouldRepaint(_IntroPainter old) =>
      old.t != t || old.alpha != alpha || old.scene != scene || old.seg != seg;
}
