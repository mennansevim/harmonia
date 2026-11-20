import 'package:flutter/foundation.dart';

/// How one clap clip is built: [frameCount] frames, [frameMs] apart, rest
/// pose at frame 0, wings meeting at [contact], back near rest at the last
/// frame. [span] is the measured wing width per frame (any unit, larger =
/// wider open); it lets a fast rhythm open the wings only part way and wind
/// up again from the frame that looks the same.
@immutable
class ClapTiming {
  const ClapTiming({
    required this.frameCount,
    required this.contact,
    required this.frameMs,
    required this.span,
  }) : assert(contact > 0 && contact < frameCount - 1),
       assert(span.length == frameCount);

  final int frameCount;
  final int contact;
  final double frameMs;
  final List<double> span;

  /// Rest → contact at natural speed.
  double get windupMs => contact * frameMs;

  /// Contact → rest at natural speed.
  double get releaseMs => (frameCount - 1 - contact) * frameMs;

  /// The windup frame (0..contact) whose wing span is closest to [s].
  int windupFrameFor(double s) {
    var best = contact;
    var bestErr = double.infinity;
    for (var i = 0; i <= contact; i++) {
      final err = (span[i] - s).abs();
      if (err < bestErr) {
        best = i;
        bestErr = err;
      }
    }
    return best;
  }
}

/// One stretch of the timeline: frames [from] → [to] played evenly over
/// [startMs, endMs).
@immutable
class ClapSegment {
  const ClapSegment(this.startMs, this.endMs, this.from, this.to);
  final double startMs;
  final double endMs;
  final int from;
  final int to;

  int frameAt(double ms) {
    final len = endMs - startMs;
    if (len <= 0 || from == to) return from;
    final p = ((ms - startMs) / len).clamp(0.0, 1.0);
    final f = from + (p * (to - from)).floor();
    return to > from ? f.clamp(from, to) : f.clamp(to, from);
  }

  @override
  String toString() => 'ClapSegment($startMs-$endMs: $from→$to)';
}

/// Which frame of the clap clip to show at any moment so that the wings
/// meet exactly on every onset.
///
/// * Gap long enough: full release, hold the rest pose, full windup that
///   lands on the next onset.
/// * Gap too short: the wings open only part way (natural speed, smaller
///   swing) and wind up from the windup frame with the same span, scaled to
///   fill the gap exactly. Fast rhythms look like fast, small claps.
/// * First onset sooner than a full windup: the windup runs faster from 0,
///   never late; an onset at 0 starts on the contact frame.
/// * After the last onset: full release, then rest.
///
/// Pure and deterministic: display only, never part of scoring.
@immutable
class ClapTimeline {
  const ClapTimeline._(this.timing, this.onsetsMs, this.segments);

  factory ClapTimeline(ClapTiming timing, List<int> onsetsMs) {
    for (var i = 1; i < onsetsMs.length; i++) {
      if (onsetsMs[i] <= onsetsMs[i - 1]) {
        throw ArgumentError('Clap onsets must increase: $onsetsMs');
      }
    }
    if (onsetsMs.isNotEmpty && onsetsMs.first < 0) {
      throw ArgumentError('Clap onsets must not be negative: $onsetsMs');
    }
    final t = timing;
    final c = t.contact;
    final segs = <ClapSegment>[];
    if (onsetsMs.isNotEmpty) {
      // Windup into the first onset; with less time than a full windup it
      // is played faster from the clock's start (no jump from rest), and an
      // onset at 0 starts on the contact frame.
      final o0 = onsetsMs.first.toDouble();
      if (o0 >= t.windupMs) {
        segs.add(ClapSegment(o0 - t.windupMs, o0, 0, c));
      } else if (o0 > 0) {
        segs.add(ClapSegment(0, o0, 0, c));
      }
    }
    for (var k = 0; k < onsetsMs.length; k++) {
      final o = onsetsMs[k].toDouble();
      if (k == onsetsMs.length - 1) {
        segs.add(ClapSegment(o, o + t.releaseMs, c, t.frameCount - 1));
        break;
      }
      final next = onsetsMs[k + 1].toDouble();
      final gap = next - o;
      if (gap >= t.releaseMs + t.windupMs) {
        segs.add(ClapSegment(o, o + t.releaseMs, c, t.frameCount - 1));
        segs.add(ClapSegment(next - t.windupMs, next, 0, c));
        continue;
      }
      // Open part way: the widest release frame j whose matching windup
      // frame i still fits, (j - c) + (c - i) frames within the gap.
      final budget = gap / t.frameMs;
      var j = c;
      var i = c;
      for (var cand = c + 1; cand < t.frameCount; cand++) {
        final ci = t.windupFrameFor(t.span[cand]);
        if ((cand - c) + (c - ci) > budget) break;
        j = cand;
        i = ci;
      }
      final frames = (j - c) + (c - i);
      if (frames == 0) {
        // Too fast to move at all: hold the contact pose through the gap.
        segs.add(ClapSegment(o, next, c, c));
        continue;
      }
      // Fill the gap exactly, keeping release:windup in proportion.
      final mid = o + gap * (j - c) / frames;
      segs.add(ClapSegment(o, mid, c, j));
      segs.add(ClapSegment(mid, next, i, c));
    }
    return ClapTimeline._(
      timing,
      List.unmodifiable(onsetsMs),
      List.unmodifiable(segs),
    );
  }

  /// Onsets written as waits: first clap after [leadInMs], then each gap in
  /// [gapsMs] in turn. `fromGaps(t, [500, 500, 250, 250])` claps 5 times.
  factory ClapTimeline.fromGaps(
    ClapTiming timing,
    List<int> gapsMs, {
    int? leadInMs,
  }) => ClapTimeline(
    timing,
    onsetsFromGaps(gapsMs, leadInMs: leadInMs ?? timing.windupMs.ceil()),
  );

  final ClapTiming timing;
  final List<int> onsetsMs;
  final List<ClapSegment> segments;

  /// When the last movement ends (ms); rest pose from then on.
  double get endMs => segments.isEmpty ? 0 : segments.last.endMs;

  /// The frame to show at [ms] on the rhythm's clock.
  int frameAt(double ms) {
    // Segments are in time order and do not overlap.
    var lo = 0;
    var hi = segments.length - 1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final s = segments[mid];
      if (ms < s.startMs) {
        hi = mid - 1;
      } else if (ms >= s.endMs) {
        lo = mid + 1;
      } else {
        return s.frameAt(ms);
      }
    }
    return 0;
  }
}

/// [leadInMs], then the running sum of [gapsMs].
List<int> onsetsFromGaps(List<int> gapsMs, {required int leadInMs}) {
  if (gapsMs.any((g) => g <= 0)) {
    throw ArgumentError('Clap gaps must be positive: $gapsMs');
  }
  final out = [leadInMs];
  for (final g in gapsMs) {
    out.add(out.last + g);
  }
  return out;
}
