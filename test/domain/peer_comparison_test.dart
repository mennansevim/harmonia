import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/models/exercise.dart';
import 'package:resonia/domain/models/exercise_result.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';
import 'package:resonia/domain/models/score_metric.dart';
import 'package:resonia/domain/social/peer_comparison.dart';

void main() {
  final decidedAt = DateTime.utc(2026, 11, 16, 12);

  PeerComparisonConsent consent(
    int index, {
    bool optedIn = true,
    String? alias,
  }) => PeerComparisonConsent(
    participantToken: 'participant-$index',
    alias: alias ?? 'Nota$index',
    consentVersion: 'peer-v1',
    optedIn: optedIn,
    decidedAt: decidedAt,
  );

  ExerciseResult result({
    double score = 80,
    Skill skill = Skill.rhythm,
    ExerciseMode mode = ExerciseMode.learning,
    int difficulty = 2,
    String contentVersion = '3',
    String scoringVersion = '2',
    MeasurementSource source = MeasurementSource.touch,
    String analyzerVersion = 'rhythm-v2',
    bool valid = true,
  }) => ExerciseResult(
    sessionId: 'private-session',
    exerciseId: skill == Skill.range ? 'range-1' : 'rhythm-1',
    skill: skill,
    target: const {'privateTarget': 'must-not-cross'},
    measurements: const {'privateMeasurement': 42},
    scores: valid
        ? ExerciseScores(overall: ScoreMetric.measured(score))
        : const ExerciseScores(),
    errors: const [],
    createdAt: decidedAt,
    provenance: MeasurementProvenance(
      source: source,
      analyzerVersion: analyzerVersion,
    ),
    measurementStatus: valid
        ? MeasurementStatus.valid
        : MeasurementStatus.invalid,
    exerciseMode: mode,
    difficulty: difficulty,
    contentVersion: contentVersion,
    scoringVersion: scoringVersion,
  );

  PeerComparisonSubmission submission(
    int index, {
    double? score,
    String? alias,
    ExerciseResult? evidence,
  }) => PeerComparisonSubmission.fromResult(
    consent: consent(index, alias: alias),
    result: evidence ?? result(score: score ?? 80),
  );

  test(
    'opted-in real evidence becomes a minimized deterministic submission',
    () {
      final value = submission(1, score: 82.345);

      expect(value.alias, 'Nota1');
      expect(value.scoreBasisPoints, 8235);
      expect(value.cohort.difficulty, 2);
      expect(value.cohort.mode, ExerciseMode.learning);
      expect(value.cohort.source, MeasurementSource.touch);
    },
  );

  test('opt-out and invalid or unmeasured evidence fail closed', () {
    expect(
      () => PeerComparisonSubmission.fromResult(
        consent: consent(1, optedIn: false),
        result: result(),
      ),
      throwsStateError,
    );
    expect(
      () => PeerComparisonSubmission.fromResult(
        consent: consent(1),
        result: result(valid: false),
      ),
      throwsStateError,
    );
  });

  test('mock synthetic and unverified evidence are always excluded', () {
    for (final source in [
      MeasurementSource.mock,
      MeasurementSource.synthetic,
      MeasurementSource.unverified,
    ]) {
      expect(
        () => submission(1, evidence: result(source: source)),
        throwsStateError,
      );
    }
  });

  test('voice range is never eligible for peer ranking', () {
    expect(
      () => submission(1, evidence: result(skill: Skill.range)),
      throwsStateError,
    );
  });

  test('fewer than ten distinct participants exposes no entries', () {
    final board = PeerComparisonBoard.build([
      for (var index = 0; index < 9; index++) submission(index),
    ]);

    expect(board.status, PeerComparisonBoardStatus.insufficientSample);
    expect(board.sampleSize, 9);
    expect(board.entries, isEmpty);
  });

  test('ready board sorts deterministically and shares tie ranks', () {
    final board = PeerComparisonBoard.build([
      submission(0, score: 70),
      submission(1, score: 95, alias: 'Beta'),
      submission(2, score: 95, alias: 'Alfa'),
      for (var index = 3; index < 10; index++)
        submission(index, score: (80 - index).toDouble()),
    ]);

    expect(board.status, PeerComparisonBoardStatus.ready);
    expect(board.entries.map((entry) => entry.alias).take(2), ['Alfa', 'Beta']);
    expect(board.entries[0].rank, 1);
    expect(board.entries[1].rank, 1);
    expect(board.entries[2].rank, 3);
    expect(
      () => board.entries.add(board.entries.first),
      throwsUnsupportedError,
    );
  });

  test('mode difficulty and every version dimension must match exactly', () {
    final base = [for (var index = 0; index < 9; index++) submission(index)];
    for (final different in [
      result(mode: ExerciseMode.recallExam),
      result(difficulty: 3),
      result(contentVersion: '4'),
      result(scoringVersion: '3'),
      result(analyzerVersion: 'rhythm-v3'),
      result(source: MeasurementSource.microphone),
    ]) {
      expect(
        () => PeerComparisonBoard.build([
          ...base,
          submission(10, evidence: different),
        ]),
        throwsStateError,
      );
    }
  });

  test('duplicate participant or alias is rejected before ranking', () {
    expect(
      () => PeerComparisonBoard.build([submission(1), submission(1)]),
      throwsStateError,
    );
    expect(
      () => PeerComparisonBoard.build([
        submission(1, alias: 'Same'),
        submission(2, alias: 'same'),
      ]),
      throwsStateError,
    );
  });

  test('unsafe aliases, local consent time and sample bounds are rejected', () {
    expect(() => consent(1, alias: 'real name'), throwsArgumentError);
    expect(
      () => PeerComparisonConsent(
        participantToken: 'participant-1',
        alias: 'Nota1',
        consentVersion: 'peer-v1',
        optedIn: true,
        decidedAt: DateTime(2026, 11, 16),
      ),
      throwsArgumentError,
    );
    expect(() => PeerComparisonBoard.build(const []), throwsArgumentError);
  });

  test('gateway stays unavailable and performs no fake publication', () {
    const gateway = UnavailablePeerComparisonGateway();
    expect(
      gateway.submit(submission(1), idempotencyKey: 'submit-1'),
      throwsStateError,
    );
  });
}
