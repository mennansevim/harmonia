import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/content/rhythm_concepts.dart';
import 'package:resonia/domain/content/rhythm_patterns.dart';
import 'package:resonia/infrastructure/audio/click_track.dart';
import 'package:resonia/infrastructure/audio/jelly_voices.dart';
import 'package:resonia/infrastructure/audio/pcm16_wav.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // A failed load falls back to the synthetic click without a word, so the
  // bundled files are checked here.
  test('the recorded notes ship with the app and sound at once', () async {
    final voices = await JellyVoices.load();
    expect(voices, isNotNull);
    for (final note in JellyVoices.notes) {
      final samples = voices!.samplesOf(note);
      final peak = samples.map((s) => s.abs()).reduce(math.max);
      expect(peak, inInclusiveRange(0.2, 1), reason: note);
      // The attack is within 20 ms, so the note marks its beat.
      expect(
        samples.take(960).map((s) => s.abs()).reduce(math.max),
        greaterThan(peak * 0.25),
        reason: note,
      );
      expect(samples.last.abs(), lessThan(0.01), reason: note);
    }
    for (final name in [JellyVoices.passed, JellyVoices.notYet]) {
      expect(Pcm16Wav.decode(voices!.wavs[name]!).sampleRateHz, 48000);
    }
  });

  test('the tune climbs, sways and ends on C with the last beat', () {
    List<String> tune(int n) => [
      for (var i = 0; i < n; i++) JellyVoices.noteAt(i, n),
    ];
    expect(tune(1), ['C5']);
    expect(tune(4), ['E4', 'G4', 'A4', 'C5']);
    expect(tune(7), ['E4', 'G4', 'A4', 'G4', 'A4', 'G4', 'C5']);
    expect(JellyVoices.noteAt(9, 4), 'C5');
  });

  test('a voice track keeps the onsets, mixes tails and never clips', () {
    final voice = List<double>.generate(4800, (i) => 0.9 * (1 - i / 4800));
    final wav = renderVoiceTrack([0, 50, 750], (_) => voice, tailMs: 600);
    expect(wav.samples.length, 1350 * 48);
    expect(wav.samples.map((s) => s.abs()).reduce(math.max), closeTo(.95, .01));
    // Silence up to the third onset, sound on its very sample.
    expect(wav.samples[750 * 48 - 1], 0);
    expect(wav.samples[750 * 48], greaterThan(0.5));
    expect(() => renderVoiceTrack([0, 0], (_) => voice), throwsArgumentError);
  });

  test('the last note is over before a learner may come in', () {
    for (final p in [
      ...draftRhythmPatterns,
      ...rhythmLadderPatterns,
      ...rhythmConceptPatterns,
    ]) {
      final protocol = p.exercise.protocol;
      final quarter = 15000 * protocol.meterDenominator / protocol.tempoBpm;
      expect(
        quarter - JellyVoices.tailMs(quarter),
        greaterThanOrEqualTo(90),
        reason: '${p.title}: $quarter ms',
      );
    }
    expect(JellyVoices.tailMs(750), 600);
    expect(JellyVoices.tailMs(545), 445);
  });
}
