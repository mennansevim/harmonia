import 'dart:math' as math;

import '../../infrastructure/audio/tone_clip.dart';
import '../domain/trainers.dart';
import 'piano_notes.dart';
import 'piano_sampler.dart';
import 'synth.dart';

/// The piano of the programme's listening questions and melodic dictation.
/// Every question fits the recordings (see `lesson_piano_test`), whatever its
/// answer: an instrument that changed with the answer would give it away.
/// Should they fail to load, the additive piano sounds the whole clip. Loudness is evened out, so no note stands out
/// for having been played softer.
class LessonPiano {
  LessonPiano([PianoNoteBank? notes])
    : _recordings = PianoSampler(notes ?? PianoNoteBank());
  final PianoSampler _recordings;

  /// The controllers read a clip's length off its bytes, at 48 kHz.
  static const _synth = TrainerSynth(sampleRateHz: 48000);

  /// The piano key at [hz], or null between keys (more than 5 cents off):
  /// rounding would turn a quarter tone into the same note twice.
  static int? keyOf(double hz) {
    final midi = 69 + 12 * math.log(hz / 440) / math.ln2;
    final key = midi.round();
    return (midi - key).abs() > 0.05 ? null : key;
  }

  /// A [ToneRenderer]; null for a clip with a pitch no piano key has.
  Future<List<int>?> render(ToneClip clip) async {
    final keys = [for (final (hz, _) in clip.tones) keyOf(hz)];
    if (keys.contains(null)) return null;
    final spec = SoundSpec([
      for (final (i, key) in keys.indexed)
        ToneEvent(clip.startOf(i), clip.tones[i].$2, [key!]),
    ]);
    final recorded = await _recordings.render(spec, evenLevels: true);
    return (recorded ?? _synth.render(spec, Timbre.piano)).encode();
  }
}

/// One for the app, so each recording is decoded once.
final lessonPiano = LessonPiano();
