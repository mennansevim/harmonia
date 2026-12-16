import '../audio/rhythm_imitation.dart';
import '../content/rhythm_patterns.dart';
import '../models/exercise_result.dart';
import '../models/exercise.dart';
import '../models/result_cohort.dart';
import '../models/measurement_provenance.dart';
import '../perception/interval_identification.dart';
import '../perception/melodic_contour.dart';
import '../perception/pitch_comparison.dart';
import '../perception/melodic_dictation.dart';
import '../perception/meter_choice.dart';
import '../perception/mixed_round.dart';
import '../perception/rhythm_dictation.dart';
import '../perception/scale_choice.dart';
import '../perception/scale_degree.dart';
import '../perception/step_size.dart';
import 'rhythm_next_step.dart';

/// An in-app exercise that can produce comparable evidence for a skill.
abstract interface class MeasuredExercise {
  String get exerciseId;
  String get title;
  String get contentVersion;
  String get analyzerVersion;
  ResultCohort get cohort;

  /// Draft time estimate for one round incl. listening (LEARN-03 daily
  /// plan budget). Developer hypothesis; not measured on learners.
  int get draftMinutes;

  /// Draft criterion for one attempt (educator review pending).
  bool isClean(ExerciseResult r);
}

class RhythmMeasuredExercise implements MeasuredExercise {
  RhythmMeasuredExercise(this.pattern);
  final RhythmPattern pattern;
  @override
  String get exerciseId => pattern.exercise.exercise.id;
  @override
  String get title => pattern.title;
  @override
  String get contentVersion => pattern.exercise.exercise.contentVersion;
  @override
  String get analyzerVersion => RhythmImitationOutcome.version;
  @override
  ResultCohort get cohort => ResultCohort.forConfiguredExercise(
    pattern.exercise,
    source: MeasurementSource.touch,
    analyzerVersion: analyzerVersion,
  );
  @override
  int get draftMinutes => 2;
  @override
  bool isClean(ExerciseResult r) => RhythmNextStepPolicy.isClean(r);
}

/// Shared draft criterion for perception rounds (educator review): at most
/// one wrong answer, so 7 of 8 in free practice and 3 of 4 in a package
/// round (user decision 2026-12-03). P(≥3/4 | guessing, two options) is
/// about 31 %, against 3.5 % for 7/8.
abstract final class PerceptionCriterion {
  static const minCorrect = 7;

  static bool met(ExerciseResult r) {
    final total = r.measurements['total'] as int? ?? 8;
    return r.isValid &&
        total >= 4 &&
        (r.measurements['correct'] as int? ?? 0) >= total - 1;
  }
}

class PitchComparisonMeasuredExercise implements MeasuredExercise {
  PitchComparisonMeasuredExercise(this.level);
  final PitchComparisonLevel level;

  /// Draft: ≥ 7 of 8 correct (P(≥7/8 | guessing) ≈ 3.5 %).
  static const minCorrect = PerceptionCriterion.minCorrect;

  @override
  String get exerciseId => level.exerciseId;
  @override
  String get title => level.title;
  @override
  String get contentVersion => level.contentVersion;
  @override
  String get analyzerVersion => PitchComparisonOutcome.version;
  @override
  ResultCohort get cohort => ResultCohort(
    exerciseId: exerciseId,
    skill: Skill.pitch,
    mode: ExerciseMode.learning,
    difficulty: 1,
    contentVersion: contentVersion,
    scoringVersion: '2',
    source: MeasurementSource.touch,
    analyzerVersion: analyzerVersion,
  );
  @override
  int get draftMinutes => 2;
  @override
  bool isClean(ExerciseResult r) => PerceptionCriterion.met(r);
}

/// Movable-do degree round; with ≥3 options P(≥7/8 | guessing) < 0.3 %.
class IntervalMeasuredExercise implements MeasuredExercise {
  IntervalMeasuredExercise(this.level);
  final IntervalLevel level;
  @override
  String get exerciseId => level.exerciseId;
  @override
  String get title => level.title;
  @override
  String get contentVersion => level.contentVersion;
  @override
  String get analyzerVersion => IntervalOutcome.version;
  @override
  ResultCohort get cohort => ResultCohort(
    exerciseId: exerciseId,
    skill: Skill.interval,
    mode: ExerciseMode.learning,
    difficulty: 1,
    contentVersion: contentVersion,
    scoringVersion: '2',
    source: MeasurementSource.touch,
    analyzerVersion: analyzerVersion,
  );
  @override
  int get draftMinutes => 3;
  @override
  bool isClean(ExerciseResult r) =>
      r.isValid &&
      (r.measurements['correct'] as int? ?? 0) >=
          PerceptionCriterion.minCorrect;
}

/// PKG-01 motif direction round (draft content). Same shared one-mistake
/// criterion; with four shapes P(≥3/4 | guessing) ≈ 5 %. Not in
/// [defaultMeasuredCatalog]: it is only reachable from a learning package.
class ContourMeasuredExercise implements MeasuredExercise {
  ContourMeasuredExercise(this.level);
  final ContourLevel level;
  @override
  String get exerciseId => level.exerciseId;
  @override
  String get title => level.exerciseId;
  @override
  String get contentVersion => level.contentVersion;
  @override
  String get analyzerVersion => ContourOutcome.version;
  @override
  ResultCohort get cohort => ResultCohort(
    exerciseId: exerciseId,
    skill: Skill.melody,
    mode: ExerciseMode.learning,
    difficulty: 1,
    contentVersion: contentVersion,
    scoringVersion: '2',
    source: MeasurementSource.touch,
    analyzerVersion: analyzerVersion,
  );
  @override
  int get draftMinutes => 2;
  @override
  bool isClean(ExerciseResult r) => PerceptionCriterion.met(r);
}

/// PKG-02 whole tone or semitone (draft content). Same shared one-mistake
/// criterion: 3 of 4 in a package round; with two options P(≥3/4 |
/// guessing) ≈ 31 %, so a pass is a step, not proof. Not in
/// [defaultMeasuredCatalog]: only reachable from a learning package.
class StepSizeMeasuredExercise implements MeasuredExercise {
  StepSizeMeasuredExercise(this.level);
  final StepSizeLevel level;
  @override
  String get exerciseId => level.exerciseId;
  @override
  String get title => level.exerciseId;
  @override
  String get contentVersion => level.contentVersion;
  @override
  String get analyzerVersion => StepSizeOutcome.version;
  @override
  ResultCohort get cohort => ResultCohort(
    exerciseId: exerciseId,
    skill: Skill.interval,
    mode: ExerciseMode.learning,
    difficulty: 1,
    contentVersion: contentVersion,
    scoringVersion: '2',
    source: MeasurementSource.touch,
    analyzerVersion: analyzerVersion,
  );
  @override
  int get draftMinutes => 2;
  @override
  bool isClean(ExerciseResult r) => PerceptionCriterion.met(r);
}

/// The cohort every Seviye 6+ tap round shares: its own exercise id,
/// content and analyzer version, touch source.
ResultCohort _tapCohort(
  String exerciseId,
  Skill skill,
  String contentVersion,
  String analyzerVersion,
) => ResultCohort(
  exerciseId: exerciseId,
  skill: skill,
  mode: ExerciseMode.learning,
  difficulty: 1,
  contentVersion: contentVersion,
  scoringVersion: '2',
  source: MeasurementSource.touch,
  analyzerVersion: analyzerVersion,
);

/// Seviye 6+ scale degree round: 6 items, 5 of 6 (shared criterion; not
/// INT-01a's fixed 7 of 8).
class ScaleDegreeMeasuredExercise implements MeasuredExercise {
  ScaleDegreeMeasuredExercise(this.level);
  final ScaleDegreeLevel level;
  @override
  String get exerciseId => level.exerciseId;
  @override
  String get title => level.exerciseId;
  @override
  String get contentVersion => level.contentVersion;
  @override
  String get analyzerVersion => ScaleDegreeOutcome.version;
  @override
  ResultCohort get cohort =>
      _tapCohort(exerciseId, Skill.interval, contentVersion, analyzerVersion);
  @override
  int get draftMinutes => 3;
  @override
  bool isClean(ExerciseResult r) => PerceptionCriterion.met(r);
}

/// Seviye 9+ scale round: 8 items with two scales, otherwise 6.
class ScaleChoiceMeasuredExercise implements MeasuredExercise {
  ScaleChoiceMeasuredExercise(this.level);
  final ScaleChoiceLevel level;
  @override
  String get exerciseId => level.exerciseId;
  @override
  String get title => level.exerciseId;
  @override
  String get contentVersion => level.contentVersion;
  @override
  String get analyzerVersion => ScaleChoiceOutcome.version;
  @override
  ResultCohort get cohort =>
      _tapCohort(exerciseId, Skill.melody, contentVersion, analyzerVersion);
  @override
  int get draftMinutes => 3;
  @override
  bool isClean(ExerciseResult r) => PerceptionCriterion.met(r);
}

class MeterChoiceMeasuredExercise implements MeasuredExercise {
  const MeterChoiceMeasuredExercise();
  @override
  String get exerciseId => MeterChoice.exerciseId;
  @override
  String get title => exerciseId;
  @override
  String get contentVersion => MeterChoice.contentVersion;
  @override
  String get analyzerVersion => MeterChoice.analyzerVersion;
  @override
  ResultCohort get cohort =>
      _tapCohort(exerciseId, Skill.rhythm, contentVersion, analyzerVersion);
  @override
  int get draftMinutes => 3;
  @override
  bool isClean(ExerciseResult r) =>
      cohort.matches(r) && PerceptionCriterion.met(r);
}

/// Seviye 6+ melodic dictation: four melodies, three exactly right (D2).
class MelodicDictationMeasuredExercise implements MeasuredExercise {
  MelodicDictationMeasuredExercise(this.level);
  final MelodicDictationLevel level;
  @override
  String get exerciseId => level.exerciseId;
  @override
  String get title => level.exerciseId;
  @override
  String get contentVersion => level.contentVersion;
  @override
  String get analyzerVersion => MelodicDictationOutcome.version;
  @override
  ResultCohort get cohort =>
      _tapCohort(exerciseId, Skill.melody, contentVersion, analyzerVersion);
  @override
  int get draftMinutes => 4;
  @override
  bool isClean(ExerciseResult r) => PerceptionCriterion.met(r);
}

/// Seviye 7+ rhythm dictation: B1 5 of 6, B2–B3 3 of 4 measures.
class RhythmDictationMeasuredExercise implements MeasuredExercise {
  RhythmDictationMeasuredExercise(this.level);
  final RhythmDictationLevel level;
  @override
  String get exerciseId => level.exerciseId;
  @override
  String get title => level.exerciseId;
  @override
  String get contentVersion => level.contentVersion;
  @override
  String get analyzerVersion => RhythmDictationOutcome.version;
  @override
  ResultCohort get cohort =>
      _tapCohort(exerciseId, Skill.rhythm, contentVersion, analyzerVersion);
  @override
  int get draftMinutes => 3;
  @override
  bool isClean(ExerciseResult r) => PerceptionCriterion.met(r);
}

/// Seviye 17 mixed round (interval, degree, scale): 6 items, 5 of 6.
class MixedMeasuredExercise implements MeasuredExercise {
  MixedMeasuredExercise(this.level);
  final MixedLevel level;
  @override
  String get exerciseId => level.exerciseId;
  @override
  String get title => level.exerciseId;
  @override
  String get contentVersion => level.contentVersion;
  @override
  String get analyzerVersion => MixedOutcome.version;
  @override
  ResultCohort get cohort =>
      _tapCohort(exerciseId, Skill.interval, contentVersion, analyzerVersion);
  @override
  int get draftMinutes => 4;
  @override
  bool isClean(ExerciseResult r) => PerceptionCriterion.met(r);
}

/// A short package pitch round shares its exercise's cohort (the package
/// must find it) but is no evidence for free-practice skill claims: its
/// 3-of-4 criterion is far easier to pass by guessing. Package rounds have
/// 8 items since 2026-12-09, so this now only keeps older 4-item history
/// out of the claims.
bool _shortPitchRound(MeasuredExercise e, ExerciseResult r) =>
    e is PitchComparisonMeasuredExercise &&
    (r.measurements['total'] as int? ?? PitchComparisonRound.itemCount) <
        PitchComparisonRound.itemCount;

/// Full catalog cohort; unknown modes/versions cannot promote mastery.
List<ExerciseResult> comparableResults(
  List<ExerciseResult> results,
  MeasuredExercise e,
) {
  final cohort = e.cohort;
  return [
    for (final r in results)
      if (cohort.matches(r) && !_shortPitchRound(e, r)) r,
  ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
}

List<MeasuredExercise> defaultMeasuredCatalog() => [
  for (final p in draftRhythmPatterns) RhythmMeasuredExercise(p),
  for (final l in draftPitchLevels) PitchComparisonMeasuredExercise(l),
  for (final l in draftIntervalLevels) IntervalMeasuredExercise(l),
];
