import 'dart:math' as math;

import '../../domain/models/exercise.dart';
import '../../domain/models/exercise_result.dart';
import '../../domain/models/measurement_provenance.dart';
import '../../domain/models/score_metric.dart';
import 'range_ladder.dart';

/// RANGE-04: deterministic 0–100 match score of one range test, from the
/// ladder's own judgements. The reached range (width) is DESCRIPTIVE only and
/// is not part of the score: a wider range is not a better voice, and a
/// loosely sung wide range must not outscore a clean narrower one. The score
/// is how precisely the notes that were reached were matched (accuracy, first
/// try). Not a voice type, not a skill grade and not a teacher's assessment;
/// octave-off, missed and unmeasured takes never count as reached.

/// 36 semitones (three octaves) is the full scale of the descriptive [width]
/// bar; wider adds nothing. Not scored.
const rangeScoreFullWidth = 36;

/// Weights of the match score (the earlier .25 : .15 accuracy : first-try
/// ratio, normalised to 1).
const rangeScoreAccuracyWeight = 0.625;
const rangeScoreFirstTryWeight = 0.375;

/// A matched take has closeness 60–100 (within [rangeToleranceCents]·0.4 =
/// 40 cents); accuracy rescales that band to 0–100 so it can spread.
const rangeScoreClosenessFloor = rangePassMark;

/// Stored scores follow this formula; a different version's scores are
/// dropped, not mixed (see TrainerStore).
const rangeScoreModelVersion = 'match-1';

/// Published reference spans (semitones), not a ranking against users:
/// untrained adults commonly sing 12–18 (voicescience.org summary), non-singers
/// averaged about 18 and singers about 23 in the modal register (JSHR 1972,
/// 35 non-singers, 8 singers).
const rangeTypicalLow = 12;
const rangeTypicalHigh = 18;
const rangeSingerAverage = 23;

/// Range points (user decision 2026-12-06): the learner's own tests are
/// ranked by how wide AND how clean the range was. Half is the width on the
/// three-octave scale ([rangeScoreFullWidth] semitones = full), half is the
/// match score, so a sloppy wide range cannot beat a clean one by width
/// alone and a clean narrow one cannot top a clean wide one. Width barely
/// depends on sex (only where the range sits does), so no gender split is
/// needed. Not stored: always derived from the saved width and match score.
/// Not a voice type, a skill grade or a comparison with other people.
int rangePoints({required int semitones, required int matchScore}) =>
    (math.min(1, semitones / rangeScoreFullWidth) * 50 + matchScore * 0.5)
        .round();

enum RangeBand {
  /// Under [rangeTypicalLow].
  narrow,

  /// [rangeTypicalLow]–[rangeTypicalHigh]: typical untrained adult.
  typical,

  /// Above typical, below the singers' average.
  wide,

  /// At or above [rangeSingerAverage].
  singer,
}

RangeBand rangeBandOf(int semitones) => semitones < rangeTypicalLow
    ? RangeBand.narrow
    : semitones <= rangeTypicalHigh
    ? RangeBand.typical
    : semitones < rangeSingerAverage
    ? RangeBand.wide
    : RangeBand.singer;

class RangeScore {
  const RangeScore({
    required this.semitones,
    required this.width,
    required this.accuracy,
    required this.firstTry,
  });

  /// Null without a range (fewer than two reached notes).
  static RangeScore? of(RangeLadder ladder) {
    final bounds = ladder.bounds;
    if (bounds == null) return null;
    final matched = [
      for (final a in ladder.log)
        if (a.judgement.match == RangeMatch.matched) a,
    ];
    if (matched.isEmpty) return null;
    final closeness = [
      for (final a in matched) a.judgement.closeness ?? 0,
    ].fold(0.0, (s, c) => s + c);
    // First try: no MEASURED miss before the match on that note. An
    // unmeasured take is the recorder's fault, not the singer's.
    var clean = 0;
    for (final m in matched) {
      final misses = ladder.log.where(
        (a) =>
            a.targetMidi == m.targetMidi &&
            a.direction == m.direction &&
            a.attempt < m.attempt &&
            a.judgement.match != RangeMatch.unmeasured,
      );
      if (misses.isEmpty) clean++;
    }
    return RangeScore(
      semitones: bounds.semitones,
      width: math.min(1, bounds.semitones / rangeScoreFullWidth) * 100,
      accuracy: math.max(
        0,
        math.min(
          100,
          (closeness / matched.length - rangeScoreClosenessFloor) /
              (100 - rangeScoreClosenessFloor) *
              100,
        ),
      ),
      firstTry: clean / matched.length * 100,
    );
  }

  final int semitones;

  /// Each part 0–100. [width] is descriptive and not in [total].
  final double width, accuracy, firstTry;

  /// Whether every measured attempt contributing to this result belongs to
  /// the learner. Diagnostic/scripted ladders may render a score, but must
  /// not enter learner history or progress.
  static bool isProgressEligible(RangeLadder ladder) {
    return provenanceOf(ladder).source.isLearnerMeasurement;
  }

  /// One result has one provenance cohort. Mixed source/analyzer attempts
  /// fail closed instead of being promoted to learner evidence.
  static MeasurementProvenance provenanceOf(RangeLadder ladder) {
    final measured = ladder.log
        .where((a) => a.judgement.match != RangeMatch.unmeasured)
        .toList();
    if (measured.isEmpty) return const MeasurementProvenance();
    final sources = {for (final a in measured) a.source};
    final versions = {for (final a in measured) a.analyzerVersion};
    if (sources.length != 1 || versions.length != 1) {
      return const MeasurementProvenance(analyzerVersion: 'mixed');
    }
    return MeasurementProvenance(
      source: sources.single,
      analyzerVersion: versions.single,
    );
  }

  double get total =>
      rangeScoreAccuracyWeight * accuracy + rangeScoreFirstTryWeight * firstTry;

  int get points => total.round();

  RangeBand get band => rangeBandOf(semitones);

  /// Adapts the device-unverified range indicator to the shared result
  /// contract. The match score stays in the applicable accuracy dimension;
  /// `overall` is deliberately not measured, so this is never generic
  /// success, XP or mastery evidence.
  ExerciseResult toResult({
    required RangeLadder ladder,
    required String sessionId,
    required DateTime createdAt,
  }) {
    final current = RangeScore.of(ladder);
    final bounds = ladder.bounds;
    if (current == null ||
        bounds == null ||
        (current.total - total).abs() > 1e-9 ||
        current.semitones != semitones) {
      throw StateError('Range score does not match its ladder evidence');
    }
    int count(RangeMatch match) =>
        ladder.log.where((a) => a.judgement.match == match).length;
    return ExerciseResult(
      sessionId: sessionId,
      exerciseId: 'voice-range',
      skill: Skill.range,
      target: {'startMidi': ladder.startMidi, 'ladder': 'natural_notes_e1_c7'},
      measurements: {
        'dimension': 'microphone_indicator',
        'deviceAccuracyVerified': false,
        'lowMidi': bounds.lowMidi,
        'highMidi': bounds.highMidi,
        'semitones': semitones,
        'widthPercent': width,
        'pitchClosenessScore': accuracy,
        'firstTryScore': firstTry,
        'rangeMatchScore': total,
        'matched': count(RangeMatch.matched),
        'missed': count(RangeMatch.missed),
        'octaveOff': count(RangeMatch.octaveOff),
        'unmeasured': count(RangeMatch.unmeasured),
      },
      scores: ExerciseScores(
        overall: const ScoreMetric.notMeasured(),
        accuracy: ScoreMetric.measured(total),
        timing: const ScoreMetric.notApplicable(),
        stability: const ScoreMetric.notMeasured(),
        memory: const ScoreMetric.notApplicable(),
      ),
      errors: [
        for (final attempt in ladder.log)
          if (attempt.judgement.match != RangeMatch.matched)
            ExerciseError(
              type: switch (attempt.judgement.match) {
                RangeMatch.octaveOff => ExerciseErrorType.wrongOctave,
                RangeMatch.unmeasured => ExerciseErrorType.invalidSignal,
                RangeMatch.missed => ExerciseErrorType.wrongNote,
                RangeMatch.matched => throw StateError('unreachable'),
              },
              severity: attempt.judgement.match == RangeMatch.unmeasured
                  ? ExerciseErrorSeverity.low
                  : ExerciseErrorSeverity.medium,
              evidence: {
                'targetMidi': attempt.targetMidi,
                'direction': attempt.direction.name,
                'attempt': attempt.attempt,
                'cents': attempt.judgement.cents,
                'closeness': attempt.judgement.closeness,
                'octave': attempt.judgement.octave,
              },
            ),
      ],
      exerciseMode: ExerciseMode.choirPractice,
      difficulty: 1,
      contentVersion: 'range-ladder-1',
      scoringVersion: rangeScoreModelVersion,
      createdAt: createdAt,
      provenance: provenanceOf(ladder),
    );
  }
}

/// 1-based place of [points] among [history] (which includes it); ties share
/// the better place.
int personalRank(int points, List<int> history) =>
    1 + history.where((p) => p > points).length;
