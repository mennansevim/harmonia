import '../audio/pitch_sequence_alignment.dart';
import '../audio/rhythm_analyzer.dart';
import 'exercise.dart';
import 'exercise_result.dart';
import 'measurement_provenance.dart';
import 'score_metric.dart';

/// Shared-result adapters for the microphone-only Koro practice rounds.
///
/// These remain device-unverified indicators (ADR-049): the applicable
/// dimension is measured, while `overall` deliberately stays not measured.
abstract final class KoroRoundResult {
  static const scoringVersion = 'koro-indicator-1';
  static const clapAnalyzerVersion = 'event-rhythm-1';

  static ExerciseResult melody({
    required String sessionId,
    required String exerciseId,
    required String contentVersion,
    required int difficulty,
    required int referenceNotes,
    required int referencePlays,
    required PitchSequenceEvidence alignment,
    required MeasurementProvenance provenance,
    required DateTime createdAt,
    ExerciseMode mode = ExerciseMode.choirPractice,
  }) {
    if (referenceNotes < 1 ||
        referencePlays < 0 ||
        alignment.source != provenance.source) {
      throw ArgumentError('Invalid melody round evidence');
    }
    final measured =
        alignment.status == PitchSequenceStatus.aligned &&
        alignment.steps.isNotEmpty;
    final correct = alignment.count(PitchSequenceStepKind.correct);
    final wrongPitch = alignment.count(PitchSequenceStepKind.wrongPitch);
    final wrongOctave = alignment.count(PitchSequenceStepKind.wrongOctave);
    final missing = alignment.count(PitchSequenceStepKind.missing);
    final extra = alignment.count(PitchSequenceStepKind.extra);
    final memory = measured
        ? ScoreMetric.measured(100 * correct / alignment.steps.length)
        : const ScoreMetric.notMeasured();

    return ExerciseResult(
      sessionId: sessionId,
      exerciseId: exerciseId,
      skill: Skill.melody,
      target: {
        'referenceNotes': referenceNotes,
        'comparison': 'exact_order_no_octave_folding',
      },
      measurements: {
        'dimension': 'microphone_indicator',
        'deviceAccuracyVerified': false,
        'referencePlays': referencePlays,
        'correct': measured ? correct : null,
        'wrongPitch': measured ? wrongPitch : null,
        'wrongOctave': measured ? wrongOctave : null,
        'missing': measured ? missing : null,
        'extra': measured ? extra : null,
      },
      scores: measured
          ? ExerciseScores(
              overall: const ScoreMetric.notMeasured(),
              accuracy: const ScoreMetric.notApplicable(),
              timing: const ScoreMetric.notMeasured(),
              stability: const ScoreMetric.notApplicable(),
              memory: memory,
            )
          : const ExerciseScores(),
      errors: measured ? _melodyErrors(alignment.steps) : const [],
      measurementStatus: measured
          ? MeasurementStatus.valid
          : MeasurementStatus.invalid,
      exerciseMode: mode,
      difficulty: difficulty,
      contentVersion: contentVersion,
      scoringVersion: scoringVersion,
      createdAt: createdAt,
      provenance: provenance,
    );
  }

  static ExerciseResult clap({
    required String sessionId,
    required String exerciseId,
    required String contentVersion,
    required int difficulty,
    required List<int> expectedOnsetsMs,
    required double tempoBpm,
    required int referencePlays,
    required RhythmAnalysisResult analysis,
    required MeasurementSource source,
    required DateTime createdAt,
    ExerciseMode mode = ExerciseMode.choirPractice,
  }) {
    if (expectedOnsetsMs.isEmpty ||
        referencePlays < 0 ||
        !tempoBpm.isFinite ||
        tempoBpm <= 0) {
      throw ArgumentError('Invalid clap round evidence');
    }
    final measured =
        analysis.measurementStatus == MeasurementStatus.valid &&
        analysis.timingAccuracy.isMeasured;
    return ExerciseResult(
      sessionId: sessionId,
      exerciseId: exerciseId,
      skill: Skill.rhythm,
      target: {
        'expectedOnsetsMs': List<int>.unmodifiable(expectedOnsetsMs),
        'tempoBpm': tempoBpm,
      },
      measurements: {
        'dimension': 'microphone_indicator',
        'deviceAccuracyVerified': false,
        'referencePlays': referencePlays,
        'matched': measured ? analysis.matchedCount : null,
        'missed': measured ? analysis.missedCount : null,
        'extra': measured ? analysis.extraCount : null,
        'early': measured ? analysis.earlyCount : null,
        'late': measured ? analysis.lateCount : null,
        'meanOffsetMs': measured ? analysis.averageOffsetMs : null,
        'meanAbsoluteOffsetMs': measured
            ? analysis.averageAbsoluteOffsetMs
            : null,
      },
      scores: measured
          ? ExerciseScores(
              overall: const ScoreMetric.notMeasured(),
              accuracy: const ScoreMetric.notApplicable(),
              timing: analysis.timingAccuracy,
              stability: const ScoreMetric.notApplicable(),
              memory: const ScoreMetric.notApplicable(),
            )
          : const ExerciseScores(),
      errors: measured ? _rhythmErrors(analysis) : const [],
      measurementStatus: measured
          ? MeasurementStatus.valid
          : MeasurementStatus.invalid,
      exerciseMode: mode,
      difficulty: difficulty,
      contentVersion: contentVersion,
      scoringVersion: scoringVersion,
      createdAt: createdAt,
      provenance: MeasurementProvenance(
        source: source,
        analyzerVersion: '$clapAnalyzerVersion/$scoringVersion',
      ),
    );
  }

  static List<ExerciseError> _melodyErrors(List<PitchSequenceStep> steps) => [
    for (final step in steps)
      if (step.kind != PitchSequenceStepKind.correct)
        ExerciseError(
          type: switch (step.kind) {
            PitchSequenceStepKind.wrongOctave => ExerciseErrorType.wrongOctave,
            PitchSequenceStepKind.missing => ExerciseErrorType.missingVoice,
            PitchSequenceStepKind.wrongPitch ||
            PitchSequenceStepKind.extra => ExerciseErrorType.wrongNote,
            PitchSequenceStepKind.correct => throw StateError('unreachable'),
          },
          severity: ExerciseErrorSeverity.medium,
          evidence: {
            'referenceIndex': step.referenceIndex,
            'responseIndex': step.responseIndex,
            'absoluteCents': step.absoluteCents,
            'octaveOffset': step.octaveOffset,
          },
        ),
  ];

  static List<ExerciseError> _rhythmErrors(RhythmAnalysisResult analysis) => [
    if (analysis.missedCount > 0)
      ExerciseError(
        type: ExerciseErrorType.missingVoice,
        severity: ExerciseErrorSeverity.medium,
        evidence: {'count': analysis.missedCount},
      ),
    if (analysis.extraCount > 0)
      ExerciseError(
        type: ExerciseErrorType.wrongNote,
        severity: ExerciseErrorSeverity.medium,
        evidence: {'extraEvents': analysis.extraCount},
      ),
    if (analysis.earlyCount > 0)
      ExerciseError(
        type: ExerciseErrorType.early,
        severity: ExerciseErrorSeverity.low,
        evidence: {'count': analysis.earlyCount},
      ),
    if (analysis.lateCount > 0)
      ExerciseError(
        type: ExerciseErrorType.late_,
        severity: ExerciseErrorSeverity.low,
        evidence: {'count': analysis.lateCount},
      ),
  ];
}
