import 'dart:math' as math;

/// The pulse drills of the choir Egzersiz tab (KORO-EX-01 Faz 2b).
///
/// Two are guided only (clicks play, the microphone stays off):
/// "metronoma atak" needs device latency to say whether an entry was on the
/// click, and that is not validated (CAL-02); counting aloud starts most
/// beats on a vowel ("iki", "üç"), which an energy onset reader misses.
/// "İç tempo" is the one measured drill: the clicks stop and only what the
/// singer keeps going afterwards is read. Intervals do not depend on
/// latency; the microphone opening after the clicks is meant to keep click
/// bleed out, which is not yet verified on a device.
enum PulseDrill { attack, count, inner }

/// Tempos offered for the drills. Content choices, not tolerances.
const pulseTempos = <int>[60, 72, 90];

/// Clicks before the silence in [PulseDrill.inner]: two bars of four.
const innerClickBeats = 8;

/// Beats the singer keeps going without clicks; only these are measured.
const innerSilentBeats = 8;

/// Fewer onsets than this give no tempo: three intervals is the least a
/// line can be fitted through with a spread left over.
const pulseMinOnsets = 4;

/// What the microphone heard in the silent bars. Display only: no pass or
/// fail, no score, never stored or sent to a skill axis. The onset reader is
/// the hand-clap detector, not validated on a sung "ta", so every value is
/// device- and voice-unverified.
class PulseReading {
  const PulseReading({
    required this.targetBpm,
    required this.heard,
    required this.skipped,
    required this.sungBpm,
    required this.spreadMs,
  });

  final int targetBpm;

  /// Onsets used, and beat slots between the first and last one with no
  /// onset (a quiet "ta" or a rest).
  final int heard, skipped;

  /// The tempo of the line fitted through the onsets.
  final double sungBpm;

  /// Root-mean-square distance of the onsets from that line, in ms.
  final double spreadMs;

  double get driftBpm => sungBpm - targetBpm;
}

/// Reads the onsets ([onsetsMs], ms since the microphone opened, in order)
/// of [PulseDrill.inner]. Each onset gets a beat number: the gap to the one
/// before, divided by the target beat and rounded, at least 1, so a skipped
/// beat counts as two. A least-squares line through (beat number, time)
/// gives the sung beat and the spread. Returns null when fewer than
/// [pulseMinOnsets] onsets were heard or the line is not a forward tempo.
PulseReading? readInnerPulse(List<int> onsetsMs, {required int targetBpm}) {
  if (targetBpm <= 0 || onsetsMs.length < pulseMinOnsets) return null;
  final beatMs = 60000 / targetBpm;
  final index = <int>[0];
  for (var i = 1; i < onsetsMs.length; i++) {
    final gap = onsetsMs[i] - onsetsMs[i - 1];
    if (gap < 0) return null;
    final steps = (gap / beatMs).round();
    index.add(index.last + (steps < 1 ? 1 : steps));
  }
  final n = onsetsMs.length;
  final meanX = index.reduce((a, b) => a + b) / n;
  final meanY = onsetsMs.reduce((a, b) => a + b) / n;
  var sxx = 0.0, sxy = 0.0;
  for (var i = 0; i < n; i++) {
    final dx = index[i] - meanX;
    sxx += dx * dx;
    sxy += dx * (onsetsMs[i] - meanY);
  }
  if (sxx == 0) return null;
  final slope = sxy / sxx;
  if (slope <= 0) return null;
  final intercept = meanY - slope * meanX;
  var squares = 0.0;
  for (var i = 0; i < n; i++) {
    final r = onsetsMs[i] - (intercept + slope * index[i]);
    squares += r * r;
  }
  return PulseReading(
    targetBpm: targetBpm,
    heard: n,
    skipped: index.last + 1 - n,
    sungBpm: 60000 / slope,
    spreadMs: math.sqrt(squares / n),
  );
}
