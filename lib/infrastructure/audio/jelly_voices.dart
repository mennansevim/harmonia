import 'package:flutter/services.dart';

import 'pcm16_wav.dart';

/// Short piano notes for the jelly rhythm stage, cut from the owner's own
/// piano recordings (`assets/audio/jelly/catalog.json`). Nothing here is
/// synthesised; the synthetic click stays the fallback when a file cannot be
/// read.
class JellyVoices {
  JellyVoices._(this.wavs, this._samples);

  static const notes = ['E4', 'G4', 'A4', 'C5'];
  static const passed = 'passed', notYet = 'not_yet';
  static const sampleRateHz = 48000;

  /// Encoded files by name: the four [notes], [passed] and [notYet].
  final Map<String, Uint8List> wavs;
  final Map<String, List<double>> _samples;

  List<double> samplesOf(String note) => _samples[note]!;

  static Future<JellyVoices?>? _shared;

  /// Loaded once for the app; a failed load is tried again next time.
  static Future<JellyVoices?> shared() => _shared ??= load().then((voices) {
    if (voices == null) _shared = null;
    return voices;
  });

  static Future<JellyVoices?> load({AssetBundle? bundle}) async {
    try {
      final wavs = <String, Uint8List>{};
      for (final name in const [...notes, passed, notYet]) {
        final data = await (bundle ?? rootBundle).load(
          'assets/audio/jelly/$name.wav',
        );
        wavs[name] = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
      }
      final samples = <String, List<double>>{};
      for (final note in notes) {
        final wav = Pcm16Wav.decode(wavs[note]!);
        if (wav.sampleRateHz != sampleRateHz) return null;
        samples[note] = wav.samples;
      }
      return JellyVoices._(wavs, samples);
    } catch (_) {
      return null;
    }
  }

  /// How long the last note rings: all of it, but over before the next
  /// quarter ([quarterMs]), where a learner may already come in. A tap while
  /// the reference still sounds does not count.
  static int tailMs(double quarterMs) =>
      (quarterMs - 100).round().clamp(400, 600);

  /// The tune the beats play: up E–G–A, swaying between G and A while the
  /// rhythm goes on, and home on C with the last of [count] beats. Beats past
  /// the end keep the last note.
  static String noteAt(int index, int count) {
    if (index >= count - 1) return 'C5';
    if (index < 3) return notes[index];
    return index.isOdd ? 'G4' : 'A4';
  }
}
