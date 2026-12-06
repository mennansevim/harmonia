import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/audio/reviewed_chord_recording_manifest.dart';
import 'package:resonia/domain/audio/starter_triad_recording_plan.dart';
import 'package:resonia/domain/perception/starter_triad_round.dart';

void main() {
  final rows = [
    for (final (i, entry) in starterTriadTargets.entries.indexed)
      ReviewedChordRecording(
        id: 'synthetic-$i',
        voiceCount: 3,
        relativePath: entry.key,
        targetMidiNotes: entry.value,
        sha256: i.toRadixString(16).padLeft(64, '0'),
        sampleRateHz: 48000,
        channels: 1,
        sampleFrames: 48000,
        a4Hz: 440,
        rightsReference: 'synthetic-only',
        labelReviewReference: 'synthetic-only',
      ),
  ];
  final manifest = ReviewedChordRecordingManifest(rows);
  StarterTriadRound round(StarterTriadLevel level, {int seed = 42}) =>
      StarterTriadRound.plan(
        level: level,
        manifest: manifest,
        random: Random(seed),
      );

  test('S8 gives four of each quality with no repeated recording', () {
    final planned = round(StarterTriadLevel.s8);
    expect(planned.questions, hasLength(8));
    expect(planned.questions.map((q) => q.recordingId).toSet(), hasLength(8));
    expect(
      planned.questions.where((q) => q.answer == StarterTriadQuality.major),
      hasLength(4),
    );
    expect(
      planned.questions.where((q) => q.answer == StarterTriadQuality.minor),
      hasLength(4),
    );
  });

  test('S9 includes all four qualities and rotates the two extra items', () {
    final doubled = <StarterTriadQuality>{};
    for (var seed = 0; seed < 20; seed++) {
      final planned = round(StarterTriadLevel.s9, seed: seed);
      expect(planned.questions.map((q) => q.recordingId).toSet(), hasLength(6));
      final counts = [
        for (final quality in StarterTriadQuality.values)
          planned.questions.where((q) => q.answer == quality).length,
      ];
      expect(counts..sort(), [1, 1, 2, 2]);
      for (final quality in StarterTriadQuality.values) {
        if (planned.questions.where((q) => q.answer == quality).length == 2) {
          doubled.add(quality);
        }
      }
    }
    expect(doubled, StarterTriadQuality.values.toSet());
  });

  test('round is stable across input order and rejects incomplete plans', () {
    final wanted = round(StarterTriadLevel.s9).questions;
    expect(
      StarterTriadRound.plan(
        level: StarterTriadLevel.s9,
        manifest: ReviewedChordRecordingManifest(rows.reversed.toList()),
        random: Random(42),
      ).questions,
      wanted,
    );
    expect(
      () => StarterTriadRound.plan(
        level: StarterTriadLevel.s8,
        manifest: ReviewedChordRecordingManifest(rows.skip(1).toList()),
        random: Random(42),
      ),
      throwsArgumentError,
    );
  });

  test(
    'practice score is absent when incomplete; S8 and S9 use own thresholds',
    () {
      for (final level in StarterTriadLevel.values) {
        final planned = round(level);
        final answers = <StarterTriadQuality?>[
          for (final q in planned.questions) q.answer,
        ];
        answers[0] = null;
        expect(planned.score(answers), isNull);
        for (var i = 0; i < 2; i++) {
          answers[i] = level.options.firstWhere(
            (choice) => choice != planned.questions[i].answer,
          );
          expect(planned.score(answers)?.meetsPracticeTarget, i == 0);
        }
      }
      final s8 = round(StarterTriadLevel.s8);
      expect(
        () => s8.score(List.filled(8, StarterTriadQuality.augmented)),
        throwsArgumentError,
      );
    },
  );
}
