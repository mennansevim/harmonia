// Dotted 3D orbs, ported to Dart from ThinkingOrbs
// (https://github.com/haplollc/ThinkingOrbs), MIT License:
//
//   Copyright (c) 2026 Haplo LLC
//   Copyright (c) 2026 Jakub Antalik (the original thinking-orbs designs and
//   engine)
//
//   Permission is hereby granted, free of charge, to any person obtaining a
//   copy of this software and associated documentation files (the
//   "Software"), to deal in the Software without restriction, including
//   without limitation the rights to use, copy, modify, merge, publish,
//   distribute, sublicense, and/or sell copies of the Software, and to permit
//   persons to whom the Software is furnished to do so, subject to the
//   following conditions: The above copyright notice and this permission
//   notice shall be included in all copies or substantial portions of the
//   Software. THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND.
//
// Only three of the nine designs are ported: breathing (a slowly morphing
// ring), listening (a waveform rolling through rings) and working (particles
// on tilted orbits). The formulas follow the Swift engine term for term; the
// drawing adds a colour tint (ink fades from the tint towards the
// background with depth) instead of pure grayscale.

import '../../app/theme/resonia_theme.dart';
import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'kit.dart';

/// Adds the ThinkingOrbs MIT notice to the app's license registry, so the
/// shipped binary carries it (the comment above does not ship).
void registerThinkingOrbsLicense() => LicenseRegistry.addLicense(
  () => Stream.value(
    const LicenseEntryWithLineBreaks(['ThinkingOrbs'], _thinkingOrbsLicense),
  ),
);

const _thinkingOrbsLicense = """MIT License

Copyright (c) 2026 Haplo LLC
Copyright (c) 2026 Jakub Antalik (the original thinking-orbs designs and engine)

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.""";

/// The ported designs.
enum OrbDesign {
  /// A slowly morphing ring: breathing, calm waiting.
  breathing,

  /// A waveform rolling through the rings: the microphone is listening.
  listening,

  /// Particles on tilted orbits: a recording is being analysed.
  working,
}

/// One dot of a frame, in a 64 × 64 box. [white] is ink from 0 (darkest)
/// to 1 (paper); [a] is opacity. Frames are z-sorted far to near.
@immutable
class OrbDot {
  const OrbDot(this.x, this.y, this.z, this.r, this.white, [this.a = 1]);
  final double x, y, z, r, white, a;
}

/// The design's side in points; frames are drawn in this box and scaled.
const orbUnit = 64.0;

typedef _Opts = Map<String, double>;

({double speed, _Opts opts}) _resolve(OrbDesign d) => switch (d) {
  // Presets "regular", already multiplied out of the base profiles.
  OrbDesign.breathing => (
    speed: 3.24,
    opts: _scaleRadii(
      _scaleCounts({
        'lanes': 5,
        'segs': 88,
        'ghostN': 0,
        'faceOn': 1,
        'rBase': 1.1,
        'rDepth': 1.7,
        'rsPow': 0.6,
        'rMin': 0.3,
      }, 0.25),
      0.956,
    )..addAll({'spin': 0, 'bandMul': 3.627, 'wobMul': 0.368}),
  ),
  OrbDesign.listening => (
    speed: 4.388,
    opts: _scaleCounts({
      'rings': 15,
      'lonDensity': 40,
      'rBase': 0.6,
      'rDepth': 1.7,
      'rsPow': 0.6,
      'rMin': 0.3,
    }, 0.341),
  ),
  OrbDesign.working => (
    speed: 1.885,
    opts: {
      'orbitN': 12,
      'ghostN': 40,
      'ghostR': 0.9,
      'ghostA': 0.5,
      'particles': 3,
      'partR': 1.2,
      'partRDepth': 1.6,
      'rsPow': 0.6,
      'rMin': 0.3,
    },
  ),
};

final Map<OrbDesign, ({double speed, _Opts opts})> _resolved = {
  for (final d in OrbDesign.values) d: _resolve(d),
};

/// The tuned clock speed of [design] (geometry seconds per real second).
double orbSpeed(OrbDesign design) => _resolved[design]!.speed;

/// The draw list of [design] at geometry time [t], in a [orbUnit] box.
/// [breath] (0–1, breathing only) opens and closes the ring like a breath;
/// null draws the shipped ring.
List<OrbDot> orbFrame(OrbDesign design, double t, {double? breath}) {
  final o = _resolved[design]!.opts;
  final time = t.isFinite ? t : 0.0;
  return switch (design) {
    OrbDesign.breathing => _ribbon(orbUnit, time, o, breath: breath),
    OrbDesign.listening => _wave(orbUnit, time, o),
    OrbDesign.working => _orbits(orbUnit, time, o),
  };
}

// --- primitives -----------------------------------------------------------

double _jsRound(double x) => (x + 0.5).floorToDouble();

double _hashD(double a, double b) {
  final h = math.sin(a * 12.9898 + b * 78.233) * 43758.5453;
  return h - h.floorToDouble();
}

double _radiusScale(double size, double p) => math.pow(size / 300, p) * 1.0;

int _below(double n) => n > 0 ? n.ceil() : 0;
int _through(double n) => n >= 0 ? n.floor() + 1 : 0;

class _Projector {
  _Projector(double yaw, double tilt, this.cx, this.cy, this.scale)
    : st = math.sin(tilt),
      ct = math.cos(tilt),
      sy = math.sin(yaw),
      cyw = math.cos(yaw);
  final double st, ct, sy, cyw, cx, cy, scale;

  (double, double, double) call(double x, double y, double z) {
    final x1 = x * cyw + z * sy;
    final z1 = -x * sy + z * cyw;
    final y1 = y * ct - z1 * st;
    final z2 = y * st + z1 * ct;
    return (cx + x1 * scale, cy - y1 * scale, z2);
  }
}

List<OrbDot> _finalize(List<OrbDot> dots, double rMin) {
  final visible = <(int, OrbDot)>[
    for (final (i, d) in dots.indexed)
      if (d.a >= 0.02)
        (i, OrbDot(d.x, d.y, d.z, math.max(rMin, d.r), d.white, d.a)),
  ]..sort((a, b) => a.$2.z != b.$2.z ? a.$2.z.compareTo(b.$2.z) : a.$1 - b.$1);
  return [for (final v in visible) v.$2];
}

_Opts _scaleCounts(_Opts opts, double scale) {
  final out = {...opts};
  final done = <String>{};
  final rt = math.sqrt(scale);
  for (final (a, b) in const [
    ('latRings', 'lonDensity'),
    ('rings', 'lonDensity'),
    ('lanes', 'segs'),
  ]) {
    final va = out[a], vb = out[b];
    if (va != null && vb != null && !done.contains(a) && !done.contains(b)) {
      out[a] = math.max(2, _jsRound(va * rt));
      out[b] = math.max(2, _jsRound(vb * rt));
      done
        ..add(a)
        ..add(b);
    }
  }
  for (final k in const ['orbitN', 'ghostN', 'nodeN', 'strandN', 'signals']) {
    final v = out[k];
    if (v != null && v != 0 && !done.contains(k)) {
      out[k] = math.max(1, _jsRound(v * scale));
    }
  }
  return out;
}

_Opts _scaleRadii(_Opts opts, double scale) => {
  for (final e in opts.entries)
    e.key:
        const {
          'rBase',
          'rDepth',
          'rActive',
          'rDot',
          'ghostR',
          'partR',
          'partRDepth',
          'nodeR',
          'nodeRDepth',
        }.contains(e.key)
        ? e.value * scale
        : e.value,
};

// --- modes ----------------------------------------------------------------

List<OrbDot> _orbits(double size, double t, _Opts o) {
  final cx = size / 2, cy = size / 2;
  final r = (size / 2) * 0.82;
  final pt = _Projector(t * 0.12, 0.3, cx, cy, 1);
  final rs = _radiusScale(size, o['rsPow'] ?? 0.6);
  final orbitN = o['orbitN'] ?? 12;
  final ghostN = o['ghostN'] ?? 40;
  final particles = o['particles'] ?? 3;
  final ghostR = o['ghostR'] ?? 0.9;
  final ghostA = o['ghostA'] ?? 0.5;
  final partR = o['partR'] ?? 1.2;
  final partRDepth = o['partRDepth'] ?? 1.6;
  final dots = <OrbDot>[];
  for (var orb = 0; orb < _below(orbitN); orb++) {
    final h1 = _hashD(orb.toDouble(), 1.7);
    final h2 = _hashD(orb.toDouble(), 5.2);
    final h3 = _hashD(orb.toDouble(), 8.9);
    final ro = r * (0.45 + 0.52 * h1);
    final th = h1 * 2 * math.pi;
    final phi = math.acos(2 * h2 - 1);
    final nx = math.sin(phi) * math.cos(th);
    final ny = math.cos(phi);
    final nz = math.sin(phi) * math.sin(th);
    var ux = -ny;
    var uy = nx;
    const uz = 0.0;
    final ul = math.max(1e-6, math.sqrt(ux * ux + uy * uy));
    ux /= ul;
    uy /= ul;
    final vx = ny * uz - nz * uy;
    final vy = nz * ux - nx * uz;
    final vz = nx * uy - ny * ux;
    final speed = (0.25 + 0.55 * h3) * (h3 > 0.5 ? 1 : -1);
    (double, double, double) at(double a) => pt(
      (ux * math.cos(a) + vx * math.sin(a)) * ro,
      (uy * math.cos(a) + vy * math.sin(a)) * ro,
      (uz * math.cos(a) + vz * math.sin(a)) * ro,
    );
    for (var k = 0; k < _below(ghostN); k++) {
      final (px, py, z) = at((k / ghostN) * 2 * math.pi);
      final depth = (z / ro + 1) / 2;
      dots.add(
        OrbDot(px, py, z, ghostR * rs, 0.72, ghostA * (0.4 + 0.6 * depth)),
      );
    }
    for (var m = 0; m < _below(particles); m++) {
      final a = t * speed + (m / particles) * 2 * math.pi + h2 * 6;
      final (px, py, z) = at(a);
      final depth = (z / ro + 1) / 2;
      dots.add(
        OrbDot(
          px,
          py,
          z,
          (partR + partRDepth * depth) * rs,
          0.3 - 0.22 * depth,
        ),
      );
    }
  }
  return _finalize(dots, o['rMin'] ?? 0.3);
}

List<OrbDot> _wave(double size, double t, _Opts o) {
  final cx = size / 2, cy = size / 2;
  final r = (size / 2) * 0.874;
  final pt = _Projector(t * 0.18, 0.38, cx, cy, 1);
  final rs = _radiusScale(size, o['rsPow'] ?? 0.6);
  final rBase = o['rBase'] ?? 0.6;
  final rDepth = o['rDepth'] ?? 1.7;
  final rings = o['rings'] ?? 15;
  final lonDensity = o['lonDensity'] ?? 40;
  final dots = <OrbDot>[];
  for (var ri = 0; ri < _through(rings); ri++) {
    final lat = -math.pi / 2 + (ri / rings) * math.pi;
    final cosLat = math.cos(lat), sinLat = math.sin(lat);
    final w =
        0.62 * math.sin(t * 2.1 - ri * 0.52) +
        0.38 * math.sin(t * 1.27 + ri * 0.83);
    final rr = r * (0.88 + 0.105 * w);
    final lonCount = math.max(1, _jsRound(cosLat.abs() * lonDensity).toInt());
    for (var lj = 0; lj < lonCount; lj++) {
      final lon = (lj / lonCount) * 2 * math.pi;
      final (px, py, z) = pt(
        cosLat * math.cos(lon) * rr,
        sinLat * rr,
        cosLat * math.sin(lon) * rr,
      );
      final depth = (z / r + 1) / 2;
      final crest = math.max(0.0, w);
      dots.add(
        OrbDot(
          px,
          py,
          z,
          (rBase + rDepth * depth) * (1 + 0.4 * crest) * rs,
          0.66 - 0.56 * depth - 0.1 * crest,
        ),
      );
    }
  }
  return _finalize(dots, o['rMin'] ?? 0.3);
}

/// Ribbon builder in its face-on "ring" form. [breath] scales the ring's
/// radius from 80 % (empty) to 100 % (full); null is the shipped ring.
List<OrbDot> _ribbon(double size, double t, _Opts o, {double? breath}) {
  final cx = size / 2, cy = size / 2;
  final r = (size / 2) * 0.78;
  final spin = o['spin'] ?? 1;
  const camTilt = 0.3;
  final pt = _Projector(t * 0.1 * spin, camTilt, cx, cy, 1);
  final rs = _radiusScale(size, o['rsPow'] ?? 0.6);
  final faceOn = (o['faceOn'] ?? 0) != 0;
  final wobMul = o['wobMul'] ?? 1;
  final rBase = o['rBase'] ?? 1.1;
  final rDepth = o['rDepth'] ?? 1.7;
  final ya = t * 0.24 * spin;
  final ta = faceOn ? -camTilt : 0.55 + 0.3 * math.sin(t * 0.18) * spin;
  final ux = math.cos(ya);
  const uy = 0.0;
  final uz = math.sin(ya);
  final vx = -uz * math.sin(ta);
  final vy = math.cos(ta);
  final vz = ux * math.sin(ta);
  final nx = uy * vz - uz * vy;
  final ny = uz * vx - ux * vz;
  final nz = ux * vy - uy * vx;
  final wobAmp = 0.23 * wobMul;
  final breathScale = breath == null ? 1.0 : 0.8 + 0.2 * breath.clamp(0.0, 1.0);
  final baseR = (faceOn ? r / (1 + 0.85 * wobAmp) : r) * breathScale;
  final lanes = math.max(
    1,
    _jsRound((o['lanes'] ?? 5) * (o['bandMul'] ?? 1)).toInt(),
  );
  final segs = o['segs'] ?? 88;
  final mid = (lanes - 1) / 2;
  final dots = <OrbDot>[];
  for (var w = 0; w < lanes; w++) {
    final laneOff = (w - mid) * 0.075;
    final edge = (w - mid).abs() / math.max(1, mid);
    for (var k = 0; k < _below(segs); k++) {
      final a = (k / segs) * 2 * math.pi;
      final wob =
          (0.16 * math.sin(a * 3 - t * 1.7 + w * 0.22) +
              0.07 * math.sin(a * 5 + t * 1.1)) *
          wobMul;
      final radial = faceOn ? 1 + wob : 1.0;
      final off = faceOn ? laneOff : laneOff + wob;
      final x = ux * math.cos(a) + vx * math.sin(a) + nx * off;
      final y = uy * math.cos(a) + vy * math.sin(a) + ny * off;
      final z = uz * math.cos(a) + vz * math.sin(a) + nz * off;
      final l = math.sqrt(x * x + y * y + z * z);
      final rr = baseR * radial;
      final (px, py, zr) = pt((x / l) * rr, (y / l) * rr, (z / l) * rr);
      final depth = (zr / r + 1) / 2;
      dots.add(
        OrbDot(
          px,
          py,
          zr,
          (rBase + rDepth * depth) * (1 - 0.25 * edge) * rs,
          0.52 - 0.44 * depth + 0.18 * edge,
          0.4 + 0.6 * depth,
        ),
      );
    }
  }
  return _finalize(dots, o['rMin'] ?? 0.3);
}

// --- widget ---------------------------------------------------------------

/// An animated dotted orb. Ink runs from [color] (near dots) towards the
/// background (far dots). Reduce Motion shows one still, representative
/// frame. [breath] (0–1) opens and closes the breathing ring; other
/// designs ignore it.
class ThinkingOrb extends StatefulWidget {
  const ThinkingOrb({
    super.key,
    required this.design,
    this.size = orbUnit,
    this.color,
    this.breath,
    this.speed = 1,
    this.running = true,
    this.semanticLabel,
  });

  final OrbDesign design;
  final double size;
  final Color? color;

  /// Breath fullness for [OrbDesign.breathing]; null keeps the shipped look.
  final double? breath;

  /// A multiplier on the design's tuned speed.
  final double speed;

  /// False holds the current frame (a paused guide).
  final bool running;
  final String? semanticLabel;

  @override
  State<ThinkingOrb> createState() => _ThinkingOrbState();
}

class _ThinkingOrbState extends State<ThinkingOrb>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  double _seconds = 0.6;

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    setState(() => _seconds += dt * widget.speed);
  }

  bool get _reduced => ResoniaMotion.reduced(context);

  void _sync() {
    final run =
        widget.running && !_reduced && TickerMode.valuesOf(context).enabled;
    if (run && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(ThinkingOrb old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = (_reduced ? 0.6 : _seconds) * orbSpeed(widget.design);
    final frame = orbFrame(widget.design, t, breath: widget.breath);
    return Semantics(
      label: widget.semanticLabel,
      image: widget.semanticLabel != null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(
          painter: _OrbPainter(
            frame,
            widget.color ?? TC.ink,
            Theme.of(context).scaffoldBackgroundColor,
          ),
        ),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter(this.dots, this.color, this.background);
  final List<OrbDot> dots;
  final Color color;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width, size.height) / orbUnit;
    canvas
      ..save()
      ..translate(
        (size.width - orbUnit * scale) / 2,
        (size.height - orbUnit * scale) / 2,
      )
      ..scale(scale);
    final paint = Paint()..isAntiAlias = true;
    for (final d in dots) {
      // white 0 → full tint, 1 → background (paper).
      final ink = Color.lerp(color, background, d.white.clamp(0.0, 1.0))!;
      paint.color = ink.withValues(alpha: d.a.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(d.x, d.y), d.r, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OrbPainter old) =>
      old.dots != dots || old.color != color || old.background != background;
}
