import 'dart:math' as math;

import '../models/measurement_provenance.dart';
import 'mpm_pitch_detector.dart';

/// One recording judged the way the Agora Voice web range test does
/// (`src/PitchTest/lib/pitchDetector.ts` `analyzeBuffer`, PITCH-MPM-01):
/// MPM frames, a window long enough for four periods of the target, a band
/// of two octaves either side of it, frames kept only at clarity ≥ 0.85,
/// and the median of the kept frames as the take's pitch.
///
/// Spread is reported, never a gate. [clearFrameRatio] counts frames, it is
/// NOT a voiced ratio, breath support or elapsed-time coverage.
class TargetPitchResult {
  const TargetPitchResult({
    required this.frequencyHz,
    required this.clearFrames,
    required this.totalFrames,
    required this.windowSize,
    required this.spreadCents,
    required this.rms,
    required this.provenance,
  });

  /// Median of the clear in-band frames; null below [minClearFrames].
  final double? frequencyHz;
  final int clearFrames;
  final int totalFrames;
  final int windowSize;

  /// Std-dev in cents of the clear frames around their median; null without
  /// a pitch. Display/diagnostic only.
  final double? spreadCents;

  /// Whole-recording RMS, relative to the microphone distance.
  final double rms;
  final MeasurementProvenance provenance;

  double get clearFrameRatio =>
      totalFrames == 0 ? 0 : clearFrames / totalFrames;
}

class TargetPitchAnalyzer {
  static const version = 'target-pitch-1/${MpmPitchDetector.version}';
  static const minClarity = 0.85;
  static const minClearFrames = 3;
  static const defaultMinHz = 70.0;
  static const defaultMaxHz = 1200.0;
  static const minVolumeDb = -50.0;

  /// Four periods of [targetHz]; 2048 without a target, as on the web.
  static int windowFor(double? targetHz, int sampleRateHz) {
    if (targetHz == null) return 2048;
    final minSamples = sampleRateHz / targetHz * 4;
    if (minSamples > 8192) return 16384;
    if (minSamples > 4096) return 8192;
    if (minSamples > 2048) return 4096;
    return 2048;
  }

  TargetPitchResult analyze({
    required List<double> samples,
    required int sampleRateHz,
    double? targetHz,
    MeasurementSource source = MeasurementSource.unverified,
  }) {
    final provenance = MeasurementProvenance(
      source: source,
      analyzerVersion: version,
    );
    final target = targetHz != null && targetHz.isFinite && targetHz > 0
        ? targetHz
        : null;
    final window = windowFor(target, sampleRateHz);
    // A bad sample anywhere means no pitch, never a guess from the rest.
    final invalid =
        sampleRateHz < 8000 ||
        sampleRateHz > 48000 ||
        samples.any((x) => !x.isFinite || x.abs() > 1);
    if (invalid || window > samples.length) {
      if (target != null && !invalid) {
        // Too short for the target's window: try once without a target.
        return analyze(
          samples: samples,
          sampleRateHz: sampleRateHz,
          source: source,
        );
      }
      return TargetPitchResult(
        frequencyHz: null,
        clearFrames: 0,
        totalFrames: 0,
        windowSize: window,
        spreadCents: null,
        rms: invalid ? 0 : _rms(samples),
        provenance: provenance,
      );
    }
    final hop = window ~/ 2;
    final minHz = target != null ? math.max(20.0, target / 4) : defaultMinHz;
    final maxHz = target != null ? math.min(5000.0, target * 4) : defaultMaxHz;
    final detector = MpmPitchDetector(window)..minVolumeDecibels = minVolumeDb;
    final freqs = <double>[];
    for (var start = 0; start + window <= samples.length; start += hop) {
      final (pitch, clarity) = detector.findPitch(
        samples.sublist(start, start + window),
        sampleRateHz,
      );
      if (clarity >= minClarity && pitch >= minHz && pitch <= maxHz) {
        freqs.add(pitch);
      }
    }
    final total = math.max(1, (samples.length - window) ~/ hop + 1);
    if (freqs.length < minClearFrames) {
      return TargetPitchResult(
        frequencyHz: null,
        clearFrames: freqs.length,
        totalFrames: total,
        windowSize: window,
        spreadCents: null,
        rms: _rms(samples),
        provenance: provenance,
      );
    }
    freqs.sort();
    final median = freqs[freqs.length ~/ 2];
    final cents = [
      for (final f in freqs) 1200 * math.log(f / median) / math.ln2,
    ];
    final mean = cents.reduce((a, b) => a + b) / cents.length;
    var variance = 0.0;
    for (final c in cents) {
      variance += (c - mean) * (c - mean);
    }
    return TargetPitchResult(
      frequencyHz: median,
      clearFrames: freqs.length,
      totalFrames: total,
      windowSize: window,
      spreadCents: math.sqrt(variance / cents.length),
      rms: _rms(samples),
      provenance: provenance,
    );
  }

  static double _rms(List<double> samples) {
    var sum = 0.0;
    for (final x in samples) {
      sum += x * x;
    }
    return math.sqrt(sum / math.max(1, samples.length));
  }
}
