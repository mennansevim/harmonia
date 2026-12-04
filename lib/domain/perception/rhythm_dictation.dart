import 'dart:math' as math;

import '../content/rhythm_patterns.dart' show ContentReviewStatus;
import '../models/exercise.dart';
import '../models/exercise_result.dart';
import '../models/measurement_provenance.dart';
import '../models/score_metric.dart';

/// Seviye 7+ rhythm dictation (design doc 2026-12-04 §4.2). One 4/4
/// measure is played as sustained tones after a four-click count-in, so a
/// half note and a quarter followed by a rest sound different. B1: pick
/// the measure from three drawings (6 items, 5 of 6). B2–B3: build it from
/// boxes on a four-beat grid (4 measures, each counts only when exactly
/// right, 3 of 4). Practice only: never part of a level check (D3).
///
/// Two answers are the same when they sound the same (same note starts
/// and lengths), not when the same boxes were used.
enum RhythmBox {
  quarter,
  twoEighths,
  half,
  quarterRest,
  dottedQuarterEighth,
  syncopation,
}

extension RhythmBoxInfo on RhythmBox {
  /// Beats the box fills.
  double get beats => switch (this) {
    RhythmBox.quarter || RhythmBox.twoEighths || RhythmBox.quarterRest => 1,
    RhythmBox.half ||
    RhythmBox.dottedQuarterEighth ||
    RhythmBox.syncopation => 2,
  };

  /// The notes inside the box: (start beat, length in beats).
  List<(double, double)> get notes => switch (this) {
    RhythmBox.quarter => const [(0, 1)],
    RhythmBox.twoEighths => const [(0, 0.5), (0.5, 0.5)],
    RhythmBox.half => const [(0, 2)],
    RhythmBox.quarterRest => const [],
    RhythmBox.dottedQuarterEighth => const [(0, 1.5), (1.5, 0.5)],
    RhythmBox.syncopation => const [(0, 0.5), (0.5, 1), (1.5, 0.5)],
  };
}

/// Beats in a measure.
const rhythmMeasureBeats = 4.0;

/// The notes of [boxes] laid end to end: (start beat, length).
List<(double, double)> measureNotes(List<RhythmBox> boxes) {
  final out = <(double, double)>[];
  var at = 0.0;
  for (final b in boxes) {
    for (final (start, length) in b.notes) {
      out.add((at + start, length));
    }
    at += b.beats;
  }
  return out;
}

double measureBeats(List<RhythmBox> boxes) =>
    boxes.fold(0.0, (a, b) => a + b.beats);

/// Whether [box] still fits after [boxes] in one measure.
bool boxFits(List<RhythmBox> boxes, RhythmBox box) =>
    measureBeats(boxes) + box.beats <= rhythmMeasureBeats;

/// [a] and [b] sound the same.
bool sameRhythm(List<RhythmBox> a, List<RhythmBox> b) {
  final x = measureNotes(a), y = measureNotes(b);
  if (x.length != y.length || measureBeats(a) != measureBeats(b)) {
    return false;
  }
  for (var i = 0; i < x.length; i++) {
    if (x[i] != y[i]) return false;
  }
  return true;
}

enum RhythmDictationMode { choose, build }

class RhythmDictationLevel {
  const RhythmDictationLevel({
    required this.exerciseId,
    required this.mode,
    required this.boxes,
    required this.items,
    this.contentVersion = 'draft-1',
    this.review = ContentReviewStatus.draftAwaitingEducator,
  });
  final String exerciseId;
  final RhythmDictationMode mode;

  /// The boxes measures are made of (and, to build, the palette).
  final List<RhythmBox> boxes;
  final int items;
  final String contentVersion;
  final ContentReviewStatus review;
}

/// B1 (Seviye 7): quarters, eighths and halves; pick one of three.
const draftRhythmDictationB1 = RhythmDictationLevel(
  exerciseId: 'draft-rhythm-dictation-b1',
  mode: RhythmDictationMode.choose,
  boxes: [RhythmBox.quarter, RhythmBox.twoEighths, RhythmBox.half],
  items: 6,
);

/// B2 (Seviye 12): build it; the quarter rest joins.
const draftRhythmDictationB2 = RhythmDictationLevel(
  exerciseId: 'draft-rhythm-dictation-b2',
  mode: RhythmDictationMode.build,
  boxes: [
    RhythmBox.quarter,
    RhythmBox.twoEighths,
    RhythmBox.half,
    RhythmBox.quarterRest,
  ],
  items: 4,
);

/// B3 (Seviye 15): + the dotted quarter and the syncopation.
const draftRhythmDictationB3 = RhythmDictationLevel(
  exerciseId: 'draft-rhythm-dictation-b3',
  mode: RhythmDictationMode.build,
  boxes: [
    RhythmBox.quarter,
    RhythmBox.twoEighths,
    RhythmBox.half,
    RhythmBox.quarterRest,
    RhythmBox.dottedQuarterEighth,
    RhythmBox.syncopation,
  ],
  items: 4,
);

const rhythmDictationLevels = [
  draftRhythmDictationB1,
  draftRhythmDictationB2,
  draftRhythmDictationB3,
];

/// A random measure from [boxes]. It never starts with a rest (nothing
/// would mark where it begins) and, when the palette has them, uses at
/// least one of [RhythmBox.dottedQuarterEighth] / [RhythmBox.syncopation]
/// or a rest, so the level's new boxes come up.
List<RhythmBox> randomMeasure(List<RhythmBox> boxes, math.Random rng) {
  const special = {
    RhythmBox.quarterRest,
    RhythmBox.dottedQuarterEighth,
    RhythmBox.syncopation,
  };
  final wantsSpecial = boxes.any(special.contains);
  for (var attempt = 0; attempt < 200; attempt++) {
    final out = <RhythmBox>[];
    while (measureBeats(out) < rhythmMeasureBeats) {
      final fits = [
        for (final b in boxes)
          if (boxFits(out, b) && !(out.isEmpty && b == RhythmBox.quarterRest))
            b,
      ];
      out.add(fits[rng.nextInt(fits.length)]);
    }
    if (!wantsSpecial || out.any(special.contains)) return out;
  }
  throw StateError('No measure found');
}

/// The measure as sound: four count-in clicks, then the notes.
const rhythmDictationBpm = 72;
double get rhythmDictationBeatSeconds => 60 / rhythmDictationBpm;

class RhythmDictationItem {
  RhythmDictationItem(this.measure, {this.options = const []}) {
    if (measureBeats(measure) != rhythmMeasureBeats) {
      throw ArgumentError('A measure has four beats');
    }
  }
  final List<RhythmBox> measure;

  /// Choose mode: three measures, [measure] among them; empty to build.
  final List<List<RhythmBox>> options;
  int get answerIndex => options.indexWhere((o) => sameRhythm(o, measure));
}

class RhythmDictationRound {
  RhythmDictationRound._(this.level, this.items);

  factory RhythmDictationRound.generate(
    RhythmDictationLevel level,
    math.Random rng,
  ) {
    final items = <RhythmDictationItem>[];
    final used = <List<RhythmBox>>[];
    for (var i = 0; i < level.items; i++) {
      var m = randomMeasure(level.boxes, rng);
      // Vary the round: no two items sound the same when avoidable.
      for (var t = 0; t < 20 && used.any((u) => sameRhythm(u, m)); t++) {
        m = randomMeasure(level.boxes, rng);
      }
      used.add(m);
      if (level.mode == RhythmDictationMode.build) {
        items.add(RhythmDictationItem(m));
        continue;
      }
      final options = [m];
      for (var t = 0; t < 200 && options.length < 3; t++) {
        final o = randomMeasure(level.boxes, rng);
        if (!options.any((x) => sameRhythm(x, o))) options.add(o);
      }
      options.shuffle(rng);
      items.add(RhythmDictationItem(m, options: options));
    }
    return RhythmDictationRound._(level, items);
  }

  final RhythmDictationLevel level;
  final List<RhythmDictationItem> items;
}

class RhythmDictationOutcome {
  RhythmDictationOutcome({
    required this.round,
    required List<List<RhythmBox>?> answers,
    required List<int> plays,
  }) : answers = List.unmodifiable(answers),
       plays = List.unmodifiable(plays) {
    if (answers.length != round.items.length ||
        plays.length != round.items.length ||
        plays.any((p) => p < 0)) {
      throw ArgumentError('Answers/plays must match items');
    }
  }

  static const version = 'rhythm-dictation-1';

  final RhythmDictationRound round;

  /// The chosen or built measure per item; null = not answered.
  final List<List<RhythmBox>?> answers;
  final List<int> plays;

  bool get measured => !answers.contains(null);
  bool isRight(int i) {
    final a = answers[i];
    return a != null && sameRhythm(a, round.items[i].measure);
  }

  int get correctCount => [
    for (var i = 0; i < answers.length; i++)
      if (isRight(i)) i,
  ].length;

  ExerciseResult toResult({
    required String sessionId,
    required DateTime createdAt,
  }) {
    final total = round.items.length;
    return ExerciseResult(
      sessionId: sessionId,
      exerciseId: round.level.exerciseId,
      skill: Skill.rhythm,
      target: {
        'mode': round.level.mode.name,
        'boxes': [for (final b in round.level.boxes) b.name],
        'bpm': rhythmDictationBpm,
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
