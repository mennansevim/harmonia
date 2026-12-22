import 'dart:math' as math;

import '../content/rhythm_patterns.dart' show ContentReviewStatus;
import '../models/exercise.dart';
import '../models/exercise_result.dart';
import '../models/measurement_provenance.dart';
import '../models/score_metric.dart';
import 'balanced_draw.dart';

/// PKG-02 "whole tone or semitone?" — two tones one after the other, the
/// second higher; the learner names the step. A perception task answered by
/// tapping: the answer itself is the measurement, nothing about singing.
///
/// The round's start note changes per item, so naming the step never rests
/// on a remembered pitch; only the unscored examples start on the same note
/// (Do–Re♭, Do–Re) to show the difference once.
///
/// PKG-02 levels 4–5 reuse it for wider ascending intervals (thirds, the
/// fourth and the fifth): the same task, more answers, a longer round.
/// Seviye 6–17 (docs/product/SEVIYE_6_17_ARASTIRMA_TASARIM_2026-12-04.md)
/// add the octave, the sixths, the sevenths and the tritone, a direction
/// (down or mixed) and a register (low, high or all).
enum StepSize {
  semitone,
  wholeTone,
  minorThird,
  majorThird,
  perfectFourth,
  perfectFifth,
  tritone,
  minorSixth,
  majorSixth,
  minorSeventh,
  majorSeventh,
  octave,
}

extension StepSizeInfo on StepSize {
  int get semitones => switch (this) {
    StepSize.semitone => 1,
    StepSize.wholeTone => 2,
    StepSize.minorThird => 3,
    StepSize.majorThird => 4,
    StepSize.perfectFourth => 5,
    StepSize.tritone => 6,
    StepSize.perfectFifth => 7,
    StepSize.minorSixth => 8,
    StepSize.majorSixth => 9,
    StepSize.minorSeventh => 10,
    StepSize.majorSeventh => 11,
    StepSize.octave => 12,
  };
}

/// Which way the second tone goes. [up] is every PKG-02 level; [mixed]
/// draws the direction per item, half of the round each way.
enum StepDirection { up, down, mixed }

/// Where the lower tone of a pair lies. [middle] is the PKG-02 range.
enum StepRegister { middle, low, high, lowAndHigh, all }

extension StepRegisterInfo on StepRegister {
  /// Lower tones of the register; every pair stays inside 80–1200 Hz up to
  /// the octave.
  List<double> get bases => switch (this) {
    StepRegister.middle => _middle,
    StepRegister.low => _low,
    StepRegister.high => _high,
    StepRegister.lowAndHigh => [..._low, ..._high],
    StepRegister.all => [..._low, ..._middle, ..._high],
  };
}

/// Comfortable A3–G4 start notes, so the pair never always starts on Do.
const _middle = [220.0, 246.94, 261.63, 293.66, 329.63, 349.23, 392.0];

/// A2–G3: one octave lower.
const _low = [110.0, 123.47, 130.81, 146.83, 164.81, 174.61, 196.0];

/// A4–D5: an octave above A4 still ends below 1200 Hz.
const _high = [440.0, 493.88, 523.25, 587.33];

class StepSizeLevel {
  const StepSizeLevel({
    required this.exerciseId,
    required this.steps,
    this.items = 4,
    this.newSteps,
    this.direction = StepDirection.up,
    this.register = StepRegister.middle,
    this.contentVersion = 'draft-1',
    this.review = ContentReviewStatus.draftAwaitingEducator,
    this.tonicContext = false,
  });
  final String exerciseId;

  /// Seviye 3–5 (2026-12-09 revision): each item opens with a short tonic
  /// arpeggio on its first tone, so the interval is heard in a key. A new
  /// stimulus, so these levels carry a new [contentVersion].
  final bool tonicContext;

  /// Which way the second tone goes; written to the result's target.
  final StepDirection direction;

  /// Where the pairs lie; written to the target when not [middle].
  final StepRegister register;

  /// The answers offered, smallest first; a round uses each of them as
  /// evenly as its length allows.
  final List<StepSize> steps;

  /// Questions per round. The shared criterion allows one mistake, so 6
  /// items means 5 of 6 (user decision 2026-12-04 for the new interval
  /// levels); the original whole/half-step level keeps 4.
  final int items;

  /// The steps this level introduces: the only unscored examples.
  final List<StepSize>? newSteps;

  List<StepSize> get exampleSteps => newSteps ?? steps;
  final String contentVersion;
  final ContentReviewStatus review;
}

/// Draft level (developer proposal; educator review pending).
const draftStepSizeLevel = StepSizeLevel(
  exerciseId: 'draft-step-size-12',
  steps: [StepSize.semitone, StepSize.wholeTone],
  tonicContext: true,
  contentVersion: 'draft-2',
);

/// Level 4 draft: the two seconds plus the two thirds; 5 of 6 to pass.
const draftIntervalThirdsLevel = StepSizeLevel(
  exerciseId: 'draft-interval-thirds',
  steps: [
    StepSize.semitone,
    StepSize.wholeTone,
    StepSize.minorThird,
    StepSize.majorThird,
  ],
  items: 6,
  newSteps: [StepSize.minorThird, StepSize.majorThird],
  tonicContext: true,
  contentVersion: 'draft-2',
);

/// Level 5 draft, first step: the fifth joins the four; 5 of 6.
const draftIntervalFifthLevel = StepSizeLevel(
  exerciseId: 'draft-interval-fifth',
  steps: [
    StepSize.semitone,
    StepSize.wholeTone,
    StepSize.minorThird,
    StepSize.majorThird,
    StepSize.perfectFifth,
  ],
  items: 6,
  newSteps: [StepSize.perfectFifth],
  tonicContext: true,
  contentVersion: 'draft-2',
);

/// Level 5 draft, second step: the fourth joins as well; 5 of 6.
const draftIntervalFourthLevel = StepSizeLevel(
  exerciseId: 'draft-interval-fourth',
  steps: [
    StepSize.semitone,
    StepSize.wholeTone,
    StepSize.minorThird,
    StepSize.majorThird,
    StepSize.perfectFourth,
    StepSize.perfectFifth,
  ],
  items: 6,
  newSteps: [StepSize.perfectFourth, StepSize.perfectFifth],
  tonicContext: true,
  contentVersion: 'draft-2',
);

const _sixSteps = [
  StepSize.semitone,
  StepSize.wholeTone,
  StepSize.minorThird,
  StepSize.majorThird,
  StepSize.perfectFourth,
  StepSize.perfectFifth,
];
const _sevenSteps = [..._sixSteps, StepSize.octave];
const _nineSteps = [..._sevenSteps, StepSize.minorSixth, StepSize.majorSixth];
const _elevenSteps = [
  ..._nineSteps,
  StepSize.minorSeventh,
  StepSize.majorSeventh,
];
const _twelveSteps = [..._elevenSteps, StepSize.tritone];

/// Seviye 6: the six known intervals, now going down.
const draftIntervalSixDownLevel = StepSizeLevel(
  exerciseId: 'draft-interval-six-down',
  steps: _sixSteps,
  items: 6,
  direction: StepDirection.down,
);

/// Seviye 8: the octave joins (seven, up).
const draftIntervalOctaveLevel = StepSizeLevel(
  exerciseId: 'draft-interval-octave',
  steps: _sevenSteps,
  items: 6,
  newSteps: [StepSize.octave],
);

/// Seviye 9: the two sixths join (nine, up).
const draftIntervalSixthsLevel = StepSizeLevel(
  exerciseId: 'draft-interval-sixths',
  steps: _nineSteps,
  items: 6,
  newSteps: [StepSize.minorSixth, StepSize.majorSixth],
);

/// Seviye 10: nine intervals, each item up or down.
const draftIntervalNineMixedLevel = StepSizeLevel(
  exerciseId: 'draft-interval-nine-mixed',
  steps: _nineSteps,
  items: 6,
  newSteps: [],
  direction: StepDirection.mixed,
);

/// Seviye 11: the two sevenths join (eleven, up).
const draftIntervalSeventhsLevel = StepSizeLevel(
  exerciseId: 'draft-interval-sevenths',
  steps: _elevenSteps,
  items: 6,
  newSteps: [StepSize.minorSeventh, StepSize.majorSeventh],
);

/// Seviye 12: the tritone completes the twelve (up).
const draftIntervalTritoneLevel = StepSizeLevel(
  exerciseId: 'draft-interval-tritone',
  steps: _twelveSteps,
  items: 6,
  newSteps: [StepSize.tritone],
);

/// Seviye 15: all twelve, either direction, low, middle and high.
const draftIntervalTwelveMixedLevel = StepSizeLevel(
  exerciseId: 'draft-interval-twelve-mixed',
  steps: _twelveSteps,
  items: 6,
  newSteps: [],
  direction: StepDirection.mixed,
  register: StepRegister.all,
);

/// Every interval-choice level a package can name.
const stepSizeLevels = [
  draftStepSizeLevel,
  draftIntervalThirdsLevel,
  draftIntervalFifthLevel,
  draftIntervalFourthLevel,
  draftIntervalSixDownLevel,
  draftIntervalOctaveLevel,
  draftIntervalSixthsLevel,
  draftIntervalNineMixedLevel,
  draftIntervalSeventhsLevel,
  draftIntervalTritoneLevel,
  draftIntervalTwelveMixedLevel,
];

/// Middle C, where both unscored examples start.
const stepSizeExampleRoot = 261.63;

/// The example pair of [step] from [stepSizeExampleRoot]: Do–Re♭ or Do–Re;
/// with [down] the same pair the other way (Re♭–Do).
List<double> stepSizeExample(StepSize step, {bool down = false}) {
  final pair = [
    stepSizeExampleRoot,
    stepSizeExampleRoot * math.pow(2, step.semitones / 12).toDouble(),
  ];
  return down ? pair.reversed.toList() : pair;
}

class StepSizeItem {
  StepSizeItem({required this.lowHz, required this.step, this.down = false}) {
    if (!lowHz.isFinite || lowHz < 80 || highHz > 1200) {
      throw ArgumentError('Tone outside 80–1200 Hz');
    }
  }

  /// The lower tone of the pair.
  final double lowHz;
  final StepSize step;

  /// The second tone is the lower one.
  final bool down;
  double get highHz => lowHz * math.pow(2, step.semitones / 12).toDouble();
  double get firstHz => down ? highHz : lowHz;
  double get secondHz => down ? lowHz : highHz;
}

/// [item]'s two tones if the interval were [step]: same first tone, same
/// direction. Only where that would fall below 80 Hz (a wide step down in
/// the low register) the second tone stays and the first one moves.
(double, double) stepSizeAs(StepSizeItem item, StepSize step) {
  if (step == item.step) return (item.firstHz, item.secondHz);
  final ratio = math.pow(2, step.semitones / 12).toDouble();
  if (!item.down) return (item.firstHz, item.firstHz * ratio);
  final low = item.firstHz / ratio;
  return low >= 80
      ? (item.firstHz, low)
      : (item.secondHz * ratio, item.secondHz);
}

class StepSizeRound {
  StepSizeRound._(this.level, this.items);

  /// Comfortable A3–G4 start notes, so the pair never always starts on Do.
  static const bases = _middle;

  /// Each offered step the same number of times, in seeded random order,
  /// so always answering one step scores at chance. A round shorter than
  /// the answer list asks every new step, then others drawn at random.
  factory StepSizeRound.generate(
    StepSizeLevel level,
    math.Random rng, {
    int count = 4,
  }) {
    final steps = drawBalanced(level.steps, count, rng, fresh: level.newSteps);
    final downs = switch (level.direction) {
      StepDirection.up => List.filled(count, false),
      StepDirection.down => List.filled(count, true),
      StepDirection.mixed => [
        for (var i = 0; i < count; i++) i.isOdd,
      ]..shuffle(rng),
    };
    final bases = level.register.bases;
    return StepSizeRound._(level, [
      for (final (i, step) in steps.indexed)
        StepSizeItem(
          lowHz: bases[rng.nextInt(bases.length)],
          step: step,
          down: downs[i],
        ),
    ]);
  }

  final StepSizeLevel level;
  final List<StepSizeItem> items;
}

class StepSizeOutcome {
  StepSizeOutcome({
    required this.round,
    required List<StepSize?> answers,
    required List<int> plays,
  }) : answers = List.unmodifiable(answers),
       plays = List.unmodifiable(plays) {
    if (answers.length != round.items.length ||
        plays.length != round.items.length ||
        plays.any((p) => p < 0)) {
      throw ArgumentError('Answers/plays must match items');
    }
  }

  static const version = 'step-size-1';

  final StepSizeRound round;
  final List<StepSize?> answers;
  final List<int> plays;

  bool get measured => !answers.contains(null);
  int get correctCount => [
    for (var i = 0; i < answers.length; i++)
      if (answers[i] == round.items[i].step) i,
  ].length;

  ExerciseResult toResult({
    required String sessionId,
    required DateTime createdAt,
  }) {
    final total = round.items.length;
    return ExerciseResult(
      sessionId: sessionId,
      exerciseId: round.level.exerciseId,
      skill: Skill.interval,
      target: {
        'steps': [for (final s in round.level.steps) s.semitones],
        // PKG-02 levels keep exactly 'up', so their history stays one cohort.
        'direction': round.level.direction.name,
        if (round.level.direction == StepDirection.mixed)
          'down': [for (final i in round.items) i.down],
        if (round.level.register != StepRegister.middle)
          'register': round.level.register.name,
        'items': total,
      },
      measurements: {
        'dimension': 'perception',
        'correct': measured ? correctCount : null,
        'total': total,
        'referencePlays': plays.fold<int>(0, math.max),
      },
      scores: measured
          ? ExerciseScores(
              overall: ScoreMetric.measured(100 * correctCount / total),
              accuracy: ScoreMetric.measured(100 * correctCount / total),
              timing: const ScoreMetric.notApplicable(),
              stability: const ScoreMetric.notApplicable(),
              memory: const ScoreMetric.notApplicable(),
            )
          : const ExerciseScores(),
      measurementStatus: measured
          ? MeasurementStatus.valid
          : MeasurementStatus.invalid,
      contentVersion: round.level.contentVersion,
      createdAt: createdAt,
      provenance: const MeasurementProvenance(
        source: MeasurementSource.touch,
        analyzerVersion: version,
      ),
    );
  }
}
