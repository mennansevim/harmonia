import 'dart:math' as math;

import 'package:flutter/services.dart';

import '../../infrastructure/audio/click_track.dart';
import '../../infrastructure/audio/jelly_voices.dart';
import '../../infrastructure/audio/pcm16_wav.dart';
import 'your_turn.dart' show renderGoCue;

// The clap a rhythm is played with, and the note that hands the turn over.

/// One synthesised hand clap (no recorded samples), modelled on how a real
/// clap sounds: three or four very short noise bursts a few milliseconds
/// apart as the palms meet, then a short body, band-passed around 1.2 kHz
/// where the cupped palms resonate, with a little air on top and two faint
/// room reflections. Ends silent within 200 ms.
List<double> renderClap({int sampleRateHz = 48000}) {
  final rate = sampleRateHz;
  final n = (0.2 * rate).round();
  final noise = math.Random(11);
  // RBJ band-pass at 1.2 kHz, Q 0.9.
  final w0 = 2 * math.pi * 1200 / rate, alpha = math.sin(w0) / (2 * 0.9);
  final a0 = 1 + alpha, a1 = -2 * math.cos(w0), a2 = 1 - alpha;
  var x1 = 0.0, x2 = 0.0, y1 = 0.0, y2 = 0.0, hp = 0.0;
  const bursts = [
    (0.0, 0.85, 0.0022),
    (8.0, 0.7, 0.0025),
    (16.0, 1.0, 0.0028),
    (24.0, 0.55, 0.045),
  ];
  final dry = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    final t = i / rate;
    var env = 0.0;
    for (final (ms, gain, decay) in bursts) {
      final d = t - ms / 1000;
      if (d >= 0) env += gain * math.exp(-d / decay);
    }
    final white = noise.nextDouble() * 2 - 1;
    final band = (alpha * white - alpha * x2 - a1 * y1 - a2 * y2) / a0;
    x2 = x1;
    x1 = white;
    y2 = y1;
    y1 = band;
    final air = white - hp;
    hp = white;
    dry[i] = env * (band * 2.2 + air * 0.25);
  }
  final out = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    out[i] = dry[i];
    for (final (ms, gain) in const [(19, 0.18), (37, 0.1)]) {
      final j = i - ms * rate ~/ 1000;
      if (j >= 0) out[i] += dry[j] * gain;
    }
  }
  final fade = (0.04 * rate).round();
  for (var i = 0; i < fade; i++) {
    out[n - 1 - i] *= i / fade;
  }
  final peak = out.fold(0.0, (m, v) => math.max(m, v.abs()));
  return [for (final v in out) v / peak * 0.9];
}

/// The recorded clap, mono PCM16 WAV (converted from the user-supplied
/// `assets/audio/post-punk-clap.wav`). If it cannot be read
/// [loadClapSample] returns null and the synthesised [renderClap] plays.
const clapSampleAsset = 'assets/audio/clap/clap.wav';

/// The recorded clap at [sampleRateHz], peak-normalised to 0.9 and trimmed
/// to 400 ms, or null when it is missing or unreadable.
Future<List<double>?> loadClapSample({
  AssetBundle? bundle,
  int sampleRateHz = 48000,
}) async {
  try {
    final data = await (bundle ?? rootBundle).load(clapSampleAsset);
    final wav = Pcm16Wav.decode(data.buffer.asUint8List());
    return prepareClapSample(wav, sampleRateHz: sampleRateHz);
  } catch (_) {
    return null;
  }
}

/// Peak of a prepared clap: headroom so a choked overlap (see
/// [renderClapTrack]) never reaches full scale.
const clapSamplePeak = 0.8;

/// Resamples (linear) [wav] to [sampleRateHz], removes DC, drops leading
/// silence so the transient lands on the onset (with a 0.5 ms fade-in, so
/// the cut is not a click), trims to 400 ms with a 30 ms fade-out and
/// normalises the peak to [clapSamplePeak].
List<double>? prepareClapSample(Pcm16Wav wav, {int sampleRateHz = 48000}) {
  final src = wav.samples;
  if (src.isEmpty) return null;
  final ratio = wav.sampleRateHz / sampleRateHz;
  final n = (src.length / ratio).floor();
  final out = List<double>.generate(n, (i) {
    final x = i * ratio;
    final j = x.floor();
    final f = x - j;
    final a = src[j.clamp(0, src.length - 1)];
    final b = src[(j + 1).clamp(0, src.length - 1)];
    return a + (b - a) * f;
  });
  if (out.isEmpty) return null;
  final dc = out.fold(0.0, (m, v) => m + v) / out.length;
  for (var i = 0; i < out.length; i++) {
    out[i] -= dc;
  }
  final peak = out.fold(0.0, (m, v) => math.max(m, v.abs()));
  if (peak < 1e-4) return null;
  final start = math.max(
    0,
    out.indexWhere((v) => v.abs() >= peak * 0.05) - sampleRateHz ~/ 2000,
  );
  final keep = math.min(out.length - start, (0.4 * sampleRateHz).round());
  final clip = out.sublist(start, start + keep);
  final fadeIn = math.min(clip.length, sampleRateHz ~/ 2000);
  for (var i = 0; i < fadeIn; i++) {
    clip[i] *= i / fadeIn;
  }
  final fade = math.min(clip.length, (0.03 * sampleRateHz).round());
  for (var i = 0; i < fade; i++) {
    clip[clip.length - 1 - i] *= i / fade;
  }
  return [for (final v in clip) v / peak * clapSamplePeak];
}

/// How long a clap's tail takes to die when the next clap arrives.
const clapChokeMs = 6;

/// Claps on [onsetsMs], mixed from [clap] (a recorded sample) or, without
/// one, from [renderClap].
///
/// Back-to-back claps never pile up: like a drum machine's choke group,
/// each new clap fades the previous one's tail out over [clapChokeMs], so
/// at most two voices overlap and only for those few milliseconds. The
/// track runs until the last clap has fully rung out (at least [tailMs]),
/// and if the mix still peaks above 0.95 the whole track is scaled down
/// instead of clipped, so nothing ever crackles.
Pcm16Wav renderClapTrack(
  List<int> onsetsMs, {
  int sampleRateHz = 48000,
  int tailMs = 300,
  List<double>? clap,
}) {
  if (onsetsMs.isEmpty) throw ArgumentError('Clap track needs onsets');
  final voice = clap ?? renderClap(sampleRateHz: sampleRateHz);
  final starts = [
    for (final ms in onsetsMs) (ms * sampleRateHz / 1000).round(),
  ];
  final length = math.max(
    starts.last + voice.length,
    ((onsetsMs.last + tailMs) * sampleRateHz / 1000).ceil(),
  );
  final choke = math.max(1, clapChokeMs * sampleRateHz ~/ 1000);
  final samples = List<double>.filled(length, 0);
  for (var k = 0; k < starts.length; k++) {
    final start = starts[k];
    final next = k + 1 < starts.length ? starts[k + 1] : null;
    for (var i = 0; i < voice.length && start + i < length; i++) {
      var g = 1.0;
      if (next != null && start + i >= next) {
        final f = start + i - next;
        if (f >= choke) break;
        g = 1 - f / choke;
      }
      samples[start + i] += voice[i] * g;
    }
  }
  final peak = samples.fold(0.0, (m, v) => math.max(m, v.abs()));
  final gain = peak > 0.95 ? 0.95 / peak : 1.0;
  return Pcm16Wav(
    sampleRateHz: sampleRateHz,
    samples: [for (final s in samples) s * gain],
  );
}

/// Silence before the reference's first clap, so the ball is seen falling
/// into it and a slow player start does not swallow it. Playback only:
/// answers are still judged against the rhythm's own onsets.
const clapLeadInMs = 300;

/// The short note before the microphone opens: one recorded piano note,
/// cut short and faded. Only without the recordings does the old
/// synthetic cue play.
Pcm16Wav renderHandover(JellyVoices? voices) => voices == null
    ? renderGoCue()
    : renderVoiceTrack(
        const [0],
        (_) => voices.samplesOf('C5'),
        sampleRateHz: JellyVoices.sampleRateHz,
        tailMs: 280,
      );
