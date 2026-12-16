import 'dart:math' as math;

import '../content/rhythm_patterns.dart' show ContentReviewStatus;
import '../models/exercise.dart';
import '../models/exercise_result.dart';
import '../models/measurement_provenance.dart';
import '../models/score_metric.dart';

/// Seviye 6+ melodic dictation as a package task (design doc 2026-12-04
/// §4.1, decisions D1–D4, K6). Each round uses a single key; the first
/// note is the tonic and is given and locked. A melody counts only
/// when every note is right (D2); the shared one-mistake criterion then
/// needs 3 of 4. Per-note marks are for display only and are aligned by
/// longest common subsequence, so one skipped note does not mark the rest
/// wrong (K6). Practice only: never part of a level check (D3).
class MelodicDictationLevel {
  const MelodicDictationLevel({
    required this.exerciseId,
    required this.notes,
    this.items = 4,
    this.maxListens,
    this.contentVersion = 'draft-1',
    this.review = ContentReviewStatus.draftAwaitingEducator,
    this.degreeAnswer = false,
    this.keys = const [MelodicDictationKey.cMajor],
  });
  final String exerciseId;

  /// From Seviye 8 (2026-12-09 revision): the learner may answer with
  /// degree numbers 1–7 instead of the keys. Only the labels and the input
  /// change; the stored answer stays a pitch class, so the stimulus, the
  /// scoring and [contentVersion] are the same.
  final bool degreeAnswer;
  final List<MelodicDictationKey> keys;

  /// Notes per melody, the given first note included.
  final int notes;

  /// Melodies per round.
  final int items;

  /// Listens allowed per melody; null = as many as wanted.
  final int? maxListens;
  final String contentVersion;
  final ContentReviewStatus review;
}

/// The ladder (D1): S6 3 notes, S7 4, S8 5, S10 6, S14 7, S17 7 with two
/// listens.
const melodicDictationLevels = [
  MelodicDictationLevel(exerciseId: 'draft-dictation-3', notes: 3),
  MelodicDictationLevel(exerciseId: 'draft-dictation-4', notes: 4),
  MelodicDictationLevel(
    exerciseId: 'draft-dictation-5',
    notes: 5,
    degreeAnswer: true,
  ),
  MelodicDictationLevel(
    exerciseId: 'draft-dictation-6',
    notes: 6,
    degreeAnswer: true,
    contentVersion: 'draft-2',
    keys: [MelodicDictationKey.gMajor, MelodicDictationKey.fMajor],
  ),
  MelodicDictationLevel(
    exerciseId: 'draft-dictation-7',
    notes: 7,
    degreeAnswer: true,
    contentVersion: 'draft-2',
    keys: _advancedDictationKeys,
  ),
  MelodicDictationLevel(
    exerciseId: 'draft-dictation-7-two-listens',
    notes: 7,
    maxListens: 2,
    degreeAnswer: true,
    contentVersion: 'draft-2',
    keys: _advancedDictationKeys,
  ),
];

/// MIDI of the original Do-major melodies' tonic (Do4).
const melodicDictationTonic = 60;

/// Do major's pitch classes, degree 1 to 7.
const melodicDictationMajor = [0, 2, 4, 5, 7, 9, 11];

enum MelodicDictationKey {
  cMajor('C', melodicDictationTonic),
  gMajor('G', 67),
  fMajor('F', 65),
  aMinor('Am', 57);

  const MelodicDictationKey(this.id, this.tonicMidi);
  final String id;
  final int tonicMidi;

  List<int> get scale =>
      this == aMinor ? const [0, 2, 3, 5, 7, 8, 10] : melodicDictationMajor;

  int pitchClass(int offset) => (tonicMidi + offset) % 12;
  int offsetFor(int pitchClass) => (pitchClass - tonicMidi) % 12;
}

const _advancedDictationKeys = [
  MelodicDictationKey.gMajor,
  MelodicDictationKey.fMajor,
  MelodicDictationKey.aMinor,
];

/// A diatonic melody represented by semitone offsets above the tonic.
List<int> melodicDictationMelody(
  math.Random random,
  int length, {
  MelodicDictationKey key = MelodicDictationKey.cMajor,
}) {
  final scale = key.scale;
  var degree = 0;
  final out = [scale[degree]];
  while (out.length < length) {
    final options = [
      for (final step in const [-3, -2, -1, 1, 2, 3])
        if (degree + step >= 0 && degree + step < scale.length) degree + step,
    ];
    degree = options[random.nextInt(options.length)];
    out.add(scale[degree]);
  }
  return out;
}

/// How one note of the target melody fared in an answer.
enum DictationMark { right, wrong, missing }

class DictationSlot {
  const DictationSlot(this.target, this.mark, {this.given});
  final int target;
  final DictationMark mark;

  /// The note written in its place; null when right or missing.
  final int? given;
}

class DictationAlignment {
  const DictationAlignment(this.slots, this.extra);

  /// One per target note, in order.
  final List<DictationSlot> slots;

  /// Answer notes with no target note to stand for.
  final int extra;
  int get right => slots.where((s) => s.mark == DictationMark.right).length;
  int get missing => slots.where((s) => s.mark == DictationMark.missing).length;
}

/// Display marks for [answer] against [target]: the longest common
/// subsequence is right; between two right notes, notes are paired in
/// order as wrong, the target's left over are missing and the answer's
/// left over extra. Passing never reads this: a melody passes only when
/// the answer equals the target exactly.
DictationAlignment alignDictation(List<int> answer, List<int> target) {
  final n = target.length, m = answer.length;
  final lcs = List.generate(n + 1, (_) => List.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      lcs[i][j] = target[i] == answer[j]
          ? lcs[i + 1][j + 1] + 1
          : math.max(lcs[i + 1][j], lcs[i][j + 1]);
    }
  }
  final pairs = <(int, int)>[];
  var i = 0, j = 0;
  while (i < n && j < m) {
    if (target[i] == answer[j]) {
      pairs.add((i, j));
      i++;
      j++;
    } else if (lcs[i + 1][j] >= lcs[i][j + 1]) {
      i++;
    } else {
      j++;
    }
  }
  final slots = <DictationSlot>[];
  var extra = 0;
  var ti = 0, aj = 0;
  for (final (pi, pj) in [...pairs, (n, m)]) {
    final gapT = pi - ti, gapA = pj - aj;
    for (var k = 0; k < gapT; k++) {
      slots.add(
        k < gapA
            ? DictationSlot(
                target[ti + k],
                DictationMark.wrong,
                given: answer[aj + k],
              )
            : DictationSlot(target[ti + k], DictationMark.missing),
      );
    }
    if (gapA > gapT) extra += gapA - gapT;
    if (pi < n) slots.add(DictationSlot(target[pi], DictationMark.right));
    ti = pi + 1;
    aj = pj + 1;
  }
  return DictationAlignment(List.unmodifiable(slots), extra);
}

class MelodicDictationRound {
  MelodicDictationRound._(this.level, this.key, this.melodies);

  factory MelodicDictationRound.generate(
    MelodicDictationLevel level,
    math.Random rng,
  ) {
    final keys = level.keys;
    final key = keys.length == 1 ? keys.single : keys[rng.nextInt(keys.length)];
    return MelodicDictationRound._(level, key, [
      for (var i = 0; i < level.items; i++)
        melodicDictationMelody(rng, level.notes, key: key),
    ]);
  }

  final MelodicDictationLevel level;
  final MelodicDictationKey key;

  /// Semitone offsets above the tonic, one list per melody.
  final List<List<int>> melodies;
}

class MelodicDictationOutcome {
  MelodicDictationOutcome({
    required this.round,
    required List<List<int>?> answers,
    required List<int> plays,
  }) : answers = List.unmodifiable(answers),
       plays = List.unmodifiable(plays) {
    if (answers.length != round.melodies.length ||
        plays.length != round.melodies.length ||
        plays.any((p) => p < 0)) {
      throw ArgumentError('Answers/plays must match melodies');
    }
    final max = round.level.maxListens;
    if (max != null && plays.any((p) => p > max)) {
      throw ArgumentError('More listens than allowed');
    }
  }

  static const version = 'melodic-dictation-1';

  final MelodicDictationRound round;

  /// Null = the melody was not checked.
  final List<List<int>?> answers;
  final List<int> plays;

  bool get measured => !answers.contains(null);

  bool isRight(int i) {
    final a = answers[i], t = round.melodies[i];
    if (a == null || a.length != t.length) return false;
    for (var k = 0; k < t.length; k++) {
      if (a[k] != t[k]) return false;
    }
    return true;
  }

  int get correctCount => [
    for (var i = 0; i < answers.length; i++)
      if (isRight(i)) i,
  ].length;

  /// Aligned right notes over all melodies (display, never passing).
  int get notesRight => [
    for (var i = 0; i < answers.length; i++)
      alignDictation(answers[i] ?? const [], round.melodies[i]).right,
  ].fold(0, (a, b) => a + b);

  ExerciseResult toResult({
    required String sessionId,
    required DateTime createdAt,
  }) {
    final total = round.melodies.length;
    return ExerciseResult(
      sessionId: sessionId,
      exerciseId: round.level.exerciseId,
      skill: Skill.melody,
      target: {
        'notes': round.level.notes,
        'key': round.key.id,
        'firstNoteGiven': true,
        'maxListens': round.level.maxListens,
        'items': total,
      },
      measurements: {
        'dimension': 'perception',
        'correct': measured ? correctCount : null,
        'total': total,
        'referencePlays': plays.fold<int>(0, math.max),
        'notesRight': measured ? notesRight : null,
        'notesTotal': total * round.level.notes,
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
