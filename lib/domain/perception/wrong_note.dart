import 'dart:math' as math;

import 'famous_tunes.dart';

/// OYUN-HATA-01 "Yanlış notayı bul": a well-known melody is played with
/// exactly one note changed; the learner says which one. Deterministic: the
/// same seed gives the same round. Listening only, no microphone, and no
/// claim about singing.
class WrongNoteLevel {
  const WrongNoteLevel({
    required this.familiarOnly,
    required this.maxNotes,
    required this.minNotes,
    required this.steps,
    required this.inKey,
    required this.minSeconds,
  });

  /// Only tunes marked [FamousTune.familiar].
  final bool familiarOnly;
  final int minNotes, maxNotes;

  /// How far the wrong note may lie from the right one, in semitones,
  /// up or down.
  final List<int> steps;

  /// True: the wrong note still belongs to the key, so it does not stick
  /// out; false: it leaves the key.
  final bool inKey;

  /// Shorter notes are never the changed one: they pass too fast to judge.
  final double minSeconds;
}

/// Draft difficulty steps (developer proposal; educator review pending).
const List<WrongNoteLevel> wrongNoteLevels = [
  WrongNoteLevel(
    familiarOnly: true,
    minNotes: 7,
    maxNotes: 14,
    steps: [3, 4, 5, 6],
    inKey: false,
    minSeconds: 0.4,
  ),
  WrongNoteLevel(
    familiarOnly: false,
    minNotes: 7,
    maxNotes: 14,
    steps: [1, 2, 3],
    inKey: false,
    minSeconds: 0.3,
  ),
  WrongNoteLevel(
    familiarOnly: false,
    minNotes: 7,
    maxNotes: 14,
    steps: [2, 3, 4, 5],
    inKey: true,
    minSeconds: 0.3,
  ),
  WrongNoteLevel(
    familiarOnly: false,
    minNotes: 12,
    maxNotes: 16,
    steps: [1, 2],
    inKey: true,
    minSeconds: 0.25,
  ),
];

/// One question: [tune] moved by [transpose], with note [wrongIndex] changed.
class WrongNoteQuestion {
  WrongNoteQuestion._({
    required this.tune,
    required this.transpose,
    required this.wrongIndex,
    required int offset,
  }) : correct = [
         for (final n in tune.notes)
           TuneNote(n.midi + transpose, n.startBeat, n.beats),
       ] {
    played = [
      for (final (i, n) in correct.indexed)
        i == wrongIndex ? TuneNote(n.midi + offset, n.startBeat, n.beats) : n,
    ];
  }

  final FamousTune tune;

  /// Semitones the whole melody was moved, so a round does not always sit in
  /// the same key.
  final int transpose;

  /// 0-based; shown to the learner as [wrongNumber]. Rests are not counted.
  final int wrongIndex;
  final List<TuneNote> correct;
  late final List<TuneNote> played;

  int get wrongNumber => wrongIndex + 1;
  int get length => correct.length;
  int get rightMidi => correct[wrongIndex].midi;
  int get wrongMidi => played[wrongIndex].midi;

  double get secondsPerBeat => 60 / tune.bpm;

  /// Whether black keys are written with sharps in this question's key. A
  /// minor key spells like its relative major, except the raised seventh of
  /// a flat key (C♯ in D minor), which is always a sharp there.
  bool sharpFor(int midi) {
    final tonic = (tune.tonic + transpose) % 12;
    if (tune.minor && midi % 12 == (tonic + 11) % 12) return true;
    final major = tune.minor ? (tonic + 3) % 12 : tonic;
    return const {7, 2, 9, 4, 11, 6}.contains(major);
  }
}

/// The recorded piano has every note of this range (white keys, or a white
/// neighbour one semitone away). They go on to C7; the tunes stay here.
const wrongNoteLowest = 52, wrongNoteHighest = 79;

/// Every change [level] allows in [tune], as (note index, semitones).
List<(int, int)> wrongNoteOptions(FamousTune tune, WrongNoteLevel level) {
  final notes = tune.notes;
  if (level.familiarOnly && !tune.familiar) return const [];
  if (notes.length < level.minNotes || notes.length > level.maxNotes) {
    return const [];
  }
  if (level.inKey && tune.chromatic) return const [];
  final scale = tune.scale;
  final used = {for (final n in notes) n.midi % 12};
  return [
    // Never the first note: there is nothing before it to compare with.
    for (var i = 1; i < notes.length; i++)
      if (notes[i].beats * 60 / tune.bpm >= level.minSeconds)
        for (final step in level.steps)
          for (final offset in [step, -step])
            if (_fits(notes[i].midi + offset, scale, used, level.inKey))
              (i, offset),
  ];
}

bool _fits(int midi, Set<int> scale, Set<int> used, bool inKey) {
  if (midi < wrongNoteLowest || midi > wrongNoteHighest) return false;
  final pc = midi % 12;
  return inKey ? scale.contains(pc) : !scale.contains(pc) && !used.contains(pc);
}

/// [count] questions on different tunes. Tunes in [recent] (last played
/// round) are used only when the level has no others left.
List<WrongNoteQuestion> buildWrongNoteRound(
  int level,
  math.Random random, {
  int count = 6,
  Set<String> recent = const {},
}) {
  final rules = wrongNoteLevels[level];
  final pool = [
    for (final t in famousTunes)
      if (wrongNoteOptions(t, rules) case final options when options.isNotEmpty)
        (t, options),
  ]..shuffle(random);
  final ordered = [
    ...pool.where((e) => !recent.contains(e.$1.id)),
    ...pool.where((e) => recent.contains(e.$1.id)),
  ];
  return [
    for (final (tune, options) in ordered.take(count))
      _question(tune, options, random),
  ];
}

WrongNoteQuestion _question(
  FamousTune tune,
  List<(int, int)> options,
  math.Random random,
) {
  // The place first, then the size: a note with many possible changes is
  // not picked more often than one with few.
  final places = {for (final o in options) o.$1}.toList();
  final place = places[random.nextInt(places.length)];
  final offsets = [
    for (final o in options)
      if (o.$1 == place) o.$2,
  ];
  final offset = offsets[random.nextInt(offsets.length)];
  final midis = [
    for (final n in tune.notes) n.midi,
    tune.notes[place].midi + offset,
  ];
  final low = midis.reduce(math.min), high = midis.reduce(math.max);
  final moves = [
    for (var t = -3; t <= 3; t++)
      if (low + t >= wrongNoteLowest && high + t <= wrongNoteHighest) t,
  ];
  return WrongNoteQuestion._(
    tune: tune,
    transpose: moves[random.nextInt(moves.length)],
    wrongIndex: place,
    offset: offset,
  );
}
