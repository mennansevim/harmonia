import 'dart:math' as math;
import 'dart:typed_data';

import '../../infrastructure/audio/pcm16_wav.dart';
import '../domain/trainers.dart';
import 'piano_notes.dart';

/// One recorded note ready to play: samples from its onset on, and how many
/// semitones it must be moved to sound the wanted note.
class PianoSource {
  const PianoSource(this.samples, this.sampleRateHz, this.shift);
  final List<double> samples;
  final int sampleRateHz;

  /// Wanted MIDI minus recorded MIDI; 0 or ±1, and -2 for A5.
  final int shift;
}

/// Renders single-note sounds from the cleared piano recordings
/// ([PianoNoteBank]). A spec is played from recordings only when every one
/// of its events is a single note the recordings can sound; otherwise
/// [render] returns null and the caller plays the whole spec on the synth,
/// so one question never mixes two instruments. Chords and harmonic
/// intervals are never built from single recordings here: they wait for
/// the pre-recorded 2/3/4-voice piano takes (AGENTS).
class PianoSampler {
  PianoSampler(this.bank);
  final PianoNoteBank bank;

  /// Fade at the end of each note's written length, like the synth's release.
  static const releaseSeconds = 0.12;

  /// Ease-in at each note's start. Short enough to keep the hammer's attack,
  /// long enough that a take starting mid-waveform does not click.
  static const fadeInSeconds = 0.005;

  /// Raised cosine 0 → 1: no corner at either end.
  static double _ease(double t) => 0.5 - 0.5 * math.cos(math.pi * t);

  final _sources = <int, Future<_Recorded?>>{};

  /// The source for [midi]: its own recording, else the white key above
  /// (moved down), else the one below (moved up): recordings cover white
  /// keys, and a semitone is about 6 % shorter or longer, inaudible as a
  /// timbre change. A white key missing between two recorded ones (A5: no
  /// take of it exists) borrows the one above, a whole tone down. Null when
  /// none is cleared.
  Future<PianoSource?> sourceFor(int midi) async {
    for (final shift in const [0, -1, 1]) {
      final rec = await _recorded(midi - shift);
      if (rec != null) return PianoSource(rec.samples, rec.rate, shift);
    }
    final above = await _recorded(midi + 2);
    if (above == null || await _recorded(midi - 2) == null) return null;
    return PianoSource(above.samples, above.rate, -2);
  }

  Future<_Recorded?> _recorded(int midi) => _sources[midi] ??= _load(midi);

  Future<_Recorded?> _load(int midi) async {
    if (PianoNoteBank.noteName(midi) == null) return null;
    final bytes = await bank.wav(midi);
    if (bytes == null) return null;
    try {
      final wav = Pcm16Wav.decode(bytes);
      return _Recorded(
        // PCM16 fits a 32-bit float exactly, in half the memory.
        Float32List.fromList(trimOnset(wav.samples, rate: wav.sampleRateHz)),
        wav.sampleRateHz,
      );
    } catch (_) {
      return null;
    }
  }

  /// The recorded rendering of [spec], or null when it must stay synthetic.
  /// [evenLevels] brings the recordings to one loudness first (see [mix]).
  Future<Pcm16Wav?> render(SoundSpec spec, {bool evenLevels = false}) async {
    if (spec.events.isEmpty ||
        spec.events.any((e) => e.midiNotes.length != 1)) {
      return null;
    }
    final sources = <int, PianoSource>{};
    for (final e in spec.events) {
      final midi = e.midiNotes.single;
      if (sources.containsKey(midi)) continue;
      final source = await sourceFor(midi);
      if (source == null) return null;
      sources[midi] = source;
    }
    return mix(spec, sources, evenLevels: evenLevels);
  }

  /// Drops the silence before the attack (recordings start 0–0.4 s late),
  /// keeping 5 ms before the first sample above 5 % of the peak.
  static List<double> trimOnset(List<double> samples, {int rate = 48000}) {
    var peak = 0.0;
    for (final s in samples) {
      peak = math.max(peak, s.abs());
    }
    if (peak == 0) return samples;
    final first = samples.indexWhere((s) => s.abs() > 0.05 * peak);
    final from = math.max(0, first - rate * 5 ~/ 1000);
    return samples.sublist(from);
  }

  /// Places each event's note at its start, moved by its shift, cut with a
  /// short fade at its written length; peak-normalised to 0.8 like the synth.
  /// Null when sources disagree on sample rate.
  ///
  /// The takes were not played equally loud (D4 is about 6 dB under its
  /// neighbours). With [evenLevels] each one is moved to the average level,
  /// so in a melody no note stands out for its loudness alone. Off by
  /// default: every other exercise sounds as before.
  static Pcm16Wav? mix(
    SoundSpec spec,
    Map<int, PianoSource> sources, {
    bool evenLevels = false,
  }) {
    final rates = sources.values.map((s) => s.sampleRateHz).toSet();
    if (rates.length != 1) return null;
    final rate = rates.single;
    final release = (releaseSeconds * rate).round();
    final fadeIn = (fadeInSeconds * rate).round();
    final total = ((spec.durationSeconds + releaseSeconds + 0.02) * rate)
        .ceil();
    final out = List<double>.filled(total, 0);
    final gains = evenLevels ? _evenGains(sources) : const <int, double>{};
    for (final e in spec.events) {
      final source = sources[e.midiNotes.single]!;
      final gain = gains[e.midiNotes.single] ?? 1.0;
      final step = math.pow(2, source.shift / 12).toDouble();
      final start = (e.startSeconds * rate).round();
      final src = source.samples;
      // Output samples the recording can feed; the release must end inside
      // it, so a short take is faded early rather than cut off (a click).
      final available = ((src.length - 2) / step).floor();
      final length = math.min(
        (e.durationSeconds * rate).round() + release,
        available,
      );
      if (length <= 0) continue;
      final hold = math.max(0, length - release);
      final fadeOut = length - hold;
      for (var i = 0; i < length; i++) {
        final at = start + i;
        if (at >= total) break;
        // Linear-interpolated read: moving pitch by [step].
        final pos = i * step;
        final j = pos.floor();
        var v = src[j] + (src[j + 1] - src[j]) * (pos - j);
        // Some takes begin mid-attack: a jump from silence to a loud sample
        // pops on a speaker, so every note eases in and out on a cosine.
        if (i < fadeIn) v *= _ease(i / fadeIn);
        if (i >= hold) v *= _ease(1 - (i - hold) / fadeOut);
        out[at] += v * gain;
      }
    }
    var peak = 0.0;
    for (final s in out) {
      peak = math.max(peak, s.abs());
    }
    final scale = peak > 0 ? 0.8 / peak : 0.0;
    return Pcm16Wav(
      sampleRateHz: rate,
      samples: [for (final s in out) (s * scale).clamp(-1.0, 1.0)],
    );
  }
}

/// Per note, the gain that brings its first half second to the average level
/// (in dB) of all [sources]; at most 12 dB either way.
Map<int, double> _evenGains(Map<int, PianoSource> sources) {
  final levels = <int, double>{};
  for (final MapEntry(:key, :value) in sources.entries) {
    final n = math.min(value.samples.length, value.sampleRateHz ~/ 2);
    var sum = 0.0;
    for (var i = 0; i < n; i++) {
      sum += value.samples[i] * value.samples[i];
    }
    if (sum > 0) levels[key] = 10 * math.log(sum / n) / math.ln10;
  }
  if (levels.isEmpty) return const {};
  final mean = levels.values.reduce((a, b) => a + b) / levels.length;
  return {
    for (final MapEntry(:key, :value) in levels.entries)
      key: math.pow(10, (mean - value).clamp(-12.0, 12.0) / 20).toDouble(),
  };
}

class _Recorded {
  const _Recorded(this.samples, this.rate);
  final List<double> samples;
  final int rate;
}
