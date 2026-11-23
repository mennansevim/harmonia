import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/audio/pitch_analyzer.dart';
import 'package:resonia/domain/audio/rhythm_imitation.dart';
import 'package:resonia/domain/content/rhythm_patterns.dart';
import 'package:resonia/domain/models/exercise.dart';
import 'package:resonia/domain/models/exercise_result.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';
import 'package:resonia/domain/perception/interval_identification.dart';
import 'package:resonia/domain/perception/pitch_comparison.dart';
import 'package:resonia/domain/scoring/pitch_exercise_scorer.dart';

void main() {
  final createdAt = DateTime.utc(2026, 11, 23);

  test('touch producers emit eligible 0-100 overall evidence', () {
    final pitchRound = PitchComparisonRound.generate(
      draftPitchLevels.first,
      Random(1),
    );
    final intervalRound = IntervalRound.generate(
      draftIntervalLevels.first,
      Random(2),
    );
    final results = <ExerciseResult>[
      PitchComparisonOutcome(
        round: pitchRound,
        answers: [for (final item in pitchRound.items) item.correct],
        plays: List.filled(pitchRound.items.length, 1),
      ).toResult(sessionId: 'pitch', createdAt: createdAt),
      IntervalOutcome(
        round: intervalRound,
        answers: [for (final item in intervalRound.items) item.degree],
        plays: List.filled(intervalRound.items.length, 1),
      ).toResult(sessionId: 'interval', createdAt: createdAt),
    ];

    for (final result in results) {
      expect(result.provenance.source, MeasurementSource.touch);
      expect(result.scores.overall.value, inInclusiveRange(0, 100));
      expect(result.isProgressEligible, isTrue);
      expect(result.isSuccess, isTrue);
    }
  });

  test('incomplete touch attempts remain unscored and ineligible', () {
    final pitchRound = PitchComparisonRound.generate(
      draftPitchLevels.first,
      Random(3),
    );
    final intervalRound = IntervalRound.generate(
      draftIntervalLevels.first,
      Random(4),
    );
    final results = <ExerciseResult>[
      PitchComparisonOutcome(
        round: pitchRound,
        answers: [
          null,
          ...pitchRound.items.skip(1).map((item) => item.correct),
        ],
        plays: List.filled(pitchRound.items.length, 1),
      ).toResult(sessionId: 'pitch-invalid', createdAt: createdAt),
      IntervalOutcome(
        round: intervalRound,
        answers: [
          null,
          ...intervalRound.items.skip(1).map((item) => item.degree),
        ],
        plays: List.filled(intervalRound.items.length, 1),
      ).toResult(sessionId: 'interval-invalid', createdAt: createdAt),
    ];

    for (final result in results) {
      expect(result.measurementStatus, MeasurementStatus.invalid);
      expect(result.scores.hasMeasurements, isFalse);
      expect(result.isProgressEligible, isFalse);
      expect(result.isSuccess, isFalse);
    }
  });

  test(
    'rhythm touch producer separates measured and invalid attempts',
    () async {
      final pattern = draftRhythmPatterns.first;
      final measured = await RhythmImitationEvaluator.evaluate(
        protocol: pattern.exercise.protocol,
        tapTimestamps: const [
          Duration(milliseconds: 1000),
          Duration(milliseconds: 1750),
          Duration(milliseconds: 2500),
          Duration(milliseconds: 3250),
        ],
      );
      final valid = measured.toResult(
        exercise: pattern.exercise,
        sessionId: 'rhythm',
        createdAt: createdAt,
      );
      final invalid =
          (await RhythmImitationEvaluator.evaluate(
            protocol: pattern.exercise.protocol,
            tapTimestamps: const [Duration(milliseconds: 1000)],
          )).toResult(
            exercise: pattern.exercise,
            sessionId: 'rhythm-invalid',
            createdAt: createdAt,
          );

      expect(valid.provenance.source, MeasurementSource.touch);
      expect(valid.scores.overall.value, inInclusiveRange(0, 100));
      expect(valid.isProgressEligible, isTrue);
      expect(invalid.scores.hasMeasurements, isFalse);
      expect(invalid.isProgressEligible, isFalse);
    },
  );

  test('single-tone provenance decides eligibility, not visible score', () {
    const exercise = Exercise(
      id: 'single-tone-c4',
      skill: Skill.pitch,
      title: 'C4',
      difficulty: 1,
      targetNote: TargetNote(note: 'C4', frequencyHz: 261.63),
    );
    ExerciseResult score(MeasurementSource source) =>
        const PitchExerciseScorer().score(
          exercise: exercise,
          sessionId: source.name,
          pitch: PitchAnalysisResult(
            provenance: MeasurementProvenance(
              source: source,
              analyzerVersion: 'producer-audit-1',
            ),
            detectedFrequencyHz: 261.63,
            centsDifference: 0,
            octaveOffset: 0,
            voicedRatio: 0.95,
            stabilityCents: 5,
            isNoisy: false,
          ),
          createdAt: createdAt,
        );

    final microphone = score(MeasurementSource.microphone);
    expect(microphone.scores.overall.isMeasured, isTrue);
    expect(microphone.isProgressEligible, isTrue);
    expect(microphone.isSuccess, isTrue);

    for (final source in const [
      MeasurementSource.mock,
      MeasurementSource.synthetic,
      MeasurementSource.unverified,
    ]) {
      final diagnostic = score(source);
      expect(diagnostic.scores.overall.isMeasured, isTrue);
      expect(diagnostic.isProgressEligible, isFalse);
      expect(diagnostic.isSuccess, isFalse);
    }
  });
}
