import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/koro_round_history.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/domain/audio/event_rhythm_analyzer.dart';
import 'package:resonia/domain/audio/pitch_sequence_alignment.dart';
import 'package:resonia/domain/audio/rhythm_analyzer.dart';
import 'package:resonia/domain/models/exercise_result.dart';
import 'package:resonia/domain/models/koro_round_result.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';
import 'package:resonia/domain/models/score_metric.dart';

void main() {
  const microphone = MeasurementProvenance(
    source: MeasurementSource.microphone,
    analyzerVersion: 'segmenter-1',
  );

  test('melody bridge keeps a device-unverified memory indicator', () {
    final alignment = PitchSequenceAligner.align(
      reference: const [
        SequencePitchEvent(frequencyHz: 220, onsetMs: 0, durationMs: 500),
        SequencePitchEvent(frequencyHz: 247, onsetMs: 800, durationMs: 500),
        SequencePitchEvent(frequencyHz: 262, onsetMs: 1600, durationMs: 500),
      ],
      response: const [
        SequencePitchEvent(frequencyHz: 220, onsetMs: 0, durationMs: 500),
        SequencePitchEvent(frequencyHz: 247, onsetMs: 800, durationMs: 500),
        SequencePitchEvent(frequencyHz: 294, onsetMs: 1600, durationMs: 500),
      ],
      source: MeasurementSource.microphone,
    );
    final result = KoroRoundResult.melody(
      sessionId: 'melody-session-1',
      exerciseId: 'melody-echo-test',
      contentVersion: 'echo-1',
      difficulty: 2,
      referenceNotes: 3,
      referencePlays: 1,
      alignment: alignment,
      provenance: microphone,
      createdAt: DateTime.utc(2026, 11, 22),
    );

    expect(result.isProgressEligible, isTrue);
    expect(result.isSuccess, isFalse, reason: 'overall remains unmeasured');
    expect(result.scores.overall.status, ScoreMetricStatus.notMeasured);
    expect(result.scores.memory.value, closeTo(200 / 3, 1e-9));
    expect(result.measurements['deviceAccuracyVerified'], isFalse);
    expect(result.errors, hasLength(1));
    expect(ExerciseResult.fromJson(result.toJson()).toJson(), result.toJson());
  });

  test(
    'clap bridge records learner timing without inventing overall',
    () async {
      final analysis = await EventRhythmAnalyzer().analyze(
        const RhythmAnalysisRequest(
          expectedOnsetsMs: [0, 500, 1000],
          userOnsetsMs: [0, 510, 1000],
        ),
      );
      final result = KoroRoundResult.clap(
        sessionId: 'clap-session-1',
        exerciseId: 'clap-test',
        contentVersion: 'clap-1',
        difficulty: 1,
        expectedOnsetsMs: const [0, 500, 1000],
        tempoBpm: 120,
        referencePlays: 1,
        analysis: analysis,
        source: MeasurementSource.microphone,
        createdAt: DateTime.utc(2026, 11, 22),
      );
      final history = InMemoryResultHistory();

      expect(result.isProgressEligible, isTrue);
      expect(result.scores.overall.status, ScoreMetricStatus.notMeasured);
      expect(result.scores.timing.isMeasured, isTrue);
      expect(await recordKoroRound(history, result), RecordOutcome.recorded);
      expect(await history.load(), hasLength(1));
    },
  );

  test('diagnostic source cannot enter shared history', () async {
    final analysis = await EventRhythmAnalyzer().analyze(
      const RhythmAnalysisRequest(
        expectedOnsetsMs: [0, 500],
        userOnsetsMs: [0, 500],
      ),
    );
    final result = KoroRoundResult.clap(
      sessionId: 'clap-session-2',
      exerciseId: 'clap-test',
      contentVersion: 'clap-1',
      difficulty: 1,
      expectedOnsetsMs: const [0, 500],
      tempoBpm: 120,
      referencePlays: 1,
      analysis: analysis,
      source: MeasurementSource.mock,
      createdAt: DateTime.utc(2026, 11, 22),
    );
    final history = InMemoryResultHistory();

    expect(result.isProgressEligible, isFalse);
    expect(await recordKoroRound(history, result), isNull);
    expect(await history.load(), isEmpty);
  });
}
