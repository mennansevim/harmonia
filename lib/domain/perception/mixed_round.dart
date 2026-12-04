import 'dart:math' as math;

import '../content/rhythm_patterns.dart' show ContentReviewStatus;
import '../models/exercise.dart';
import '../models/exercise_result.dart';
import '../models/measurement_provenance.dart';
import '../models/score_metric.dart';
import 'balanced_draw.dart';
import 'scale_choice.dart';
import 'scale_degree.dart';
import 'step_size.dart';

/// Seviye 17 mixed hearing round (design doc 2026-12-04 §5.2): interval,
/// degree and scale items in one round, each kind equally often, each item
/// answered from its own kind's options. Chords join only once the
/// recordings are approved (K2a), so they are not in the pool. Untimed
/// first, then the same round with [secondsPerItem].
enum MixedKind { interval, degree, scale }

class MixedLevel {
  const MixedLevel({
    required this.exerciseId,
    required this.intervals,
    required this.degrees,
    required this.scales,
    this.items = 6,
    this.secondsPerItem,
    this.kinds = MixedKind.values,
    this.challengeId,
    this.contentVersion = 'draft-1',
    this.review = ContentReviewStatus.draftAwaitingEducator,
  });
  final String exerciseId;

  /// The kinds this round asks, balanced over it (the daily challenge's
  /// first tier asks intervals only). Pools of other kinds stay unused.
  final List<MixedKind> kinds;

  /// The daily challenge this round is (same items for everyone that day);
  /// null for a level step.
  final String? challengeId;

  /// The pools the items are drawn from (their own answers, direction,
  /// register and key changes).
  final StepSizeLevel intervals;
  final ScaleDegreeLevel degrees;
  final ScaleChoiceLevel scales;
  final int items;
  final int? secondsPerItem;
  final String contentVersion;
  final ContentReviewStatus review;

  /// Answers offered for a [kind] item, as option count.
  int optionCount(MixedKind kind) => switch (kind) {
    MixedKind.interval => intervals.steps.length,
    MixedKind.degree => degrees.degrees.length,
    MixedKind.scale => scales.scales.length,
  };
}

/// Seviye 17 step 1: twelve intervals either way in every register, ten
/// degrees, nine scales; no time limit.
const draftMixedLevel = MixedLevel(
  exerciseId: 'draft-mixed',
  intervals: draftIntervalTwelveMixedLevel,
  degrees: draftDegreeAlteredLevel,
  scales: draftScaleNineLevel,
);

/// Seviye 17 step 2: the same pools, 15 s per item once heard.
const draftMixedTimedLevel = MixedLevel(
  exerciseId: 'draft-mixed-timed',
  intervals: draftIntervalTwelveMixedLevel,
  degrees: draftDegreeAlteredLevel,
  scales: draftScaleNineLevel,
  secondsPerItem: timedSecondsPerItem,
);

const mixedLevels = [draftMixedLevel, draftMixedTimedLevel];

class MixedItem {
  MixedItem.interval(StepSizeItem this.interval)
    : kind = MixedKind.interval,
      degree = null,
      scale = null;
  MixedItem.degree(ScaleDegreeItem this.degree)
    : kind = MixedKind.degree,
      interval = null,
      scale = null;
  MixedItem.scale(ScaleChoiceItem this.scale)
    : kind = MixedKind.scale,
      interval = null,
      degree = null;
  final MixedKind kind;
  final StepSizeItem? interval;
  final ScaleDegreeItem? degree;
  final ScaleChoiceItem? scale;
}

class MixedRound {
  MixedRound._(this.level, this.items);

  /// Kinds balanced over the round; each kind's items come from its own
  /// generator, so they keep its balance rules and key changes.
  factory MixedRound.generate(MixedLevel level, math.Random rng) {
    final kinds = drawBalanced(level.kinds, level.items, rng);
    int count(MixedKind k) => kinds.where((x) => x == k).length;
    final intervals = count(MixedKind.interval) == 0
        ? <StepSizeItem>[]
        : StepSizeRound.generate(
            level.intervals,
            rng,
            count: math.max(count(MixedKind.interval), 2),
          ).items;
    final degrees = count(MixedKind.degree) == 0
        ? <ScaleDegreeItem>[]
        : ScaleDegreeRound.generate(level.degrees, rng).items;
    final scales = count(MixedKind.scale) == 0
        ? <ScaleChoiceItem>[]
        : ScaleChoiceRound.generate(level.scales, rng).items;
    var a = 0, b = 0, c = 0;
    return MixedRound._(level, [
      for (final k in kinds)
        switch (k) {
          MixedKind.interval => MixedItem.interval(intervals[a++]),
          MixedKind.degree => MixedItem.degree(degrees[b++]),
          MixedKind.scale => MixedItem.scale(scales[c++]),
        },
    ]);
  }

  final MixedLevel level;
  final List<MixedItem> items;

  /// The option index of [item]'s answer within its kind's options.
  int correctOf(int item) {
    final i = items[item];
    return switch (i.kind) {
      MixedKind.interval => level.intervals.steps.indexOf(i.interval!.step),
      MixedKind.degree => level.degrees.degrees.indexOf(i.degree!.degree),
      MixedKind.scale => level.scales.scales.indexOf(i.scale!.scale),
    };
  }
}

class MixedOutcome {
  MixedOutcome({
    required this.round,
    required List<int?> answers,
    required List<int> plays,
    List<bool>? timedOut,
  }) : answers = List.unmodifiable(answers),
       plays = List.unmodifiable(plays),
       timedOut = List.unmodifiable(
         timedOut ?? List.filled(answers.length, false),
       ) {
    if (answers.length != round.items.length ||
        plays.length != round.items.length ||
        this.timedOut.length != round.items.length ||
        plays.any((p) => p < 0)) {
      throw ArgumentError('Answers/plays must match items');
    }
    for (var i = 0; i < answers.length; i++) {
      final a = answers[i];
      if (a != null &&
          (a < 0 || a >= round.level.optionCount(round.items[i].kind))) {
        throw ArgumentError('Answer outside the item options');
      }
      if (this.timedOut[i] &&
          (a != null || round.level.secondsPerItem == null)) {
        throw ArgumentError('Only an unanswered timed item can time out');
      }
    }
  }

  static const version = 'mixed-round-1';

  final MixedRound round;

  /// Option index within each item's own kind; null = not answered.
  final List<int?> answers;
  final List<int> plays;
  final List<bool> timedOut;

  bool get measured => [
    for (var i = 0; i < answers.length; i++) answers[i] != null || timedOut[i],
  ].every((x) => x);

  int get correctCount => [
    for (var i = 0; i < answers.length; i++)
      if (answers[i] == round.correctOf(i)) i,
  ].length;

  ExerciseResult toResult({
    required String sessionId,
    required DateTime createdAt,
  }) {
    final total = round.items.length;
    final level = round.level;
    return ExerciseResult(
      sessionId: sessionId,
      exerciseId: level.exerciseId,
      skill: Skill.interval,
      target: {
        'kinds': [for (final i in round.items) i.kind.name],
        'pools': {
          if (level.kinds.contains(MixedKind.interval))
            'interval': level.intervals.exerciseId,
          if (level.kinds.contains(MixedKind.degree))
            'degree': level.degrees.exerciseId,
          if (level.kinds.contains(MixedKind.scale))
            'scale': level.scales.exerciseId,
        },
        if (level.challengeId != null) 'challengeId': level.challengeId,
        if (level.secondsPerItem != null)
          'secondsPerItem': level.secondsPerItem,
        'items': total,
      },
      measurements: {
        'dimension': 'perception',
        'correct': measured ? correctCount : null,
        'total': total,
        'referencePlays': plays.fold<int>(0, math.max),
        if (level.secondsPerItem != null)
          'timedOut': timedOut.where((t) => t).length,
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
      contentVersion: level.contentVersion,
      createdAt: createdAt,
      provenance: const MeasurementProvenance(
        source: MeasurementSource.touch,
        analyzerVersion: version,
      ),
    );
  }
}
