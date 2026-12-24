import 'dart:math' as math;

import '../../domain/audio/rhythm_reference_clock.dart';
import 'pcm16_wav.dart';

/// Synthetic reference clicks (1 kHz, 30 ms exponential decay) placed on the
/// exact sample of each onset. Generated locally; no licensed audio.
Pcm16Wav renderClickTrack(
  List<int> onsetsMs, {
  int sampleRateHz = 48000,
  int tailMs = 400,
  double frequencyHz = 1000,
  Set<int> accentedIndices = const {},
}) {
  _checkOnsets(onsetsMs);
  final clickSamples = (0.03 * sampleRateHz).round();
  final length = ((onsetsMs.last + tailMs) * sampleRateHz / 1000).ceil();
  final samples = List<double>.filled(length, 0);
  for (final (index, onset) in onsetsMs.indexed) {
    final start = (onset * sampleRateHz / 1000).round();
    final hz = accentedIndices.contains(index) ? 1600.0 : frequencyHz;
    for (var i = 0; i < clickSamples && start + i < length; i++) {
      final t = i / sampleRateHz;
      samples[start + i] +=
          0.5 * math.exp(-t / 0.006) * math.sin(2 * math.pi * hz * t);
    }
  }
  return Pcm16Wav(
    sampleRateHz: sampleRateHz,
    samples: [for (final s in samples) s.clamp(-1.0, 1.0)],
  );
}

void _checkOnsets(List<int> onsetsMs) {
  if (onsetsMs.isEmpty || onsetsMs.length > 256) {
    throw ArgumentError('Click track needs 1–256 onsets');
  }
  for (var i = 0; i < onsetsMs.length; i++) {
    if (onsetsMs[i] < 0 || (i > 0 && onsetsMs[i] <= onsetsMs[i - 1])) {
      throw ArgumentError('Onsets must be non-negative and increasing');
    }
  }
  if (onsetsMs.last > RhythmReferenceClock.maxOnsetMs) {
    throw ArgumentError('Click track over 30 s');
  }
}

/// The same onsets as [renderClickTrack] with a recorded sound per beat
/// instead of the click, and a tail long enough for the last note to ring. Overlapping tails are mixed;
/// a mix that would peak above 0.95 is turned down as a whole, never clipped.
Pcm16Wav renderVoiceTrack(
  List<int> onsetsMs,
  List<double> Function(int index) voiceAt, {
  int sampleRateHz = 48000,
  int tailMs = 600,
}) {
  _checkOnsets(onsetsMs);
  final length = ((onsetsMs.last + tailMs) * sampleRateHz / 1000).ceil();
  final samples = List<double>.filled(length, 0);
  for (final (index, onset) in onsetsMs.indexed) {
    final start = (onset * sampleRateHz / 1000).round();
    final voice = voiceAt(index);
    for (var i = 0; i < voice.length && start + i < length; i++) {
      samples[start + i] += voice[i];
    }
  }
  // Long enough that a note cut by a short tail dies away, not clicks.
  final fade = math.min(length, sampleRateHz * 7 ~/ 100);
  for (var i = 0; i < fade; i++) {
    samples[length - 1 - i] *= i / fade;
  }
  final peak = samples.fold(0.0, (m, v) => math.max(m, v.abs()));
  final gain = peak > 0.95 ? 0.95 / peak : 1.0;
  return Pcm16Wav(
    sampleRateHz: sampleRateHz,
    samples: [for (final s in samples) s * gain],
  );
}

/// Adds one bar of higher clicks at the group starts. The original track
/// follows unchanged; the prefix is not part of the answer or its clock.
Pcm16Wav renderGroupedRhythmPreview(
  List<int> referenceMs, {
  required List<int> groups,
  required double eighthBpm,
  List<double>? plainVoice,
  List<double>? accentVoice,
  int voiceTailMs = 600,
}) {
  if (groups.isEmpty ||
      groups.length > 4 ||
      groups.any((g) => g != 2 && g != 3) ||
      !eighthBpm.isFinite ||
      eighthBpm < 60 ||
      eighthBpm > 360) {
    throw ArgumentError('Invalid grouped preview');
  }
  var eighths = 0;
  final onsets = <int>[];
  for (final group in groups) {
    onsets.add((eighths * 60000 / eighthBpm).round());
    eighths += group;
  }
  final barMs = (eighths * 60000 / eighthBpm).round();
  final introTail = barMs - onsets.last;
  final intro = accentVoice == null
      ? renderClickTrack(onsets, tailMs: introTail, frequencyHz: 1600)
      : renderVoiceTrack(onsets, (_) => accentVoice, tailMs: introTail);
  final reference = plainVoice == null
      ? renderClickTrack(referenceMs)
      : renderVoiceTrack(referenceMs, (_) => plainVoice, tailMs: voiceTailMs);
  return Pcm16Wav(
    sampleRateHz: reference.sampleRateHz,
    samples: [...intro.samples, ...reference.samples],
  );
}

/// Two synthetic tones (600 ms each, 300 ms silence between). Local only.
Pcm16Wav renderTonePair(
  double firstHz,
  double secondHz, {
  int sampleRateHz = 48000,
}) {
  final a = Pcm16Wav.tone(
    frequencyHz: firstHz,
    sampleRateHz: sampleRateHz,
    durationSeconds: 0.6,
  );
  final b = Pcm16Wav.tone(
    frequencyHz: secondHz,
    sampleRateHz: sampleRateHz,
    durationSeconds: 0.6,
  );
  return Pcm16Wav(
    sampleRateHz: sampleRateHz,
    samples: [
      ...a.samples,
      ...List.filled((0.3 * sampleRateHz).round(), 0.0),
      ...b.samples,
      ...List.filled((0.2 * sampleRateHz).round(), 0.0),
    ],
  );
}

/// Synthetic tones played one after another: (Hz, seconds) with silence gaps
/// (seconds) after each tone. Local only.
Pcm16Wav renderToneSequence(
  List<(double, double)> tones, {
  List<double>? gapsAfter,
  int sampleRateHz = 48000,
}) {
  if (tones.isEmpty || tones.length > 16) {
    throw ArgumentError('Need 1–16 tones');
  }
  final gaps = gapsAfter ?? List.filled(tones.length, 0.1);
  if (gaps.length != tones.length || gaps.any((g) => g < 0 || g > 2)) {
    throw ArgumentError('Gaps must match tones (0–2 s)');
  }
  final samples = <double>[];
  for (var i = 0; i < tones.length; i++) {
    final (hz, seconds) = tones[i];
    samples.addAll(
      Pcm16Wav.tone(
        frequencyHz: hz,
        sampleRateHz: sampleRateHz,
        durationSeconds: seconds,
      ).samples,
    );
    samples.addAll(List.filled((gaps[i] * sampleRateHz).round(), 0.0));
  }
  return Pcm16Wav(sampleRateHz: sampleRateHz, samples: samples);
}
