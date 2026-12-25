import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../domain/audio/audio_capture.dart';
import '../domain/models/exercise_result.dart';
import '../domain/perception/melodic_contour.dart';
import '../domain/perception/meter_choice.dart';
import '../domain/perception/mixed_round.dart';
import '../domain/perception/pitch_comparison.dart';
import '../domain/perception/scale_choice.dart';
import '../domain/perception/scale_degree.dart';
import '../domain/perception/step_size.dart';
import '../infrastructure/audio/click_track.dart';
import '../infrastructure/audio/tone_clip.dart';
import 'result_history.dart';

/// One generated round of a "listen, then pick an answer" perception task.
/// The answers are option indexes; results go through the task's own
/// outcome type, so they land in the same cohort as before.
abstract interface class ListenChoiceRound {
  /// Questions in a package listening round (user decision 2026-12-03:
  /// eight was too long). Free practice keeps its own length.
  static const items = 4;

  int get length;
  int correctOf(int item);
  List<int> wavOf(int item);

  /// The item as it would sound if [option] were its answer, as close to
  /// the item as possible (same start, key or tempo). The right option
  /// gives [wavOf]. For comparing after a wrong answer; never scored.
  List<int> wavAs(int item, int option);

  /// [wavAs] as notes, for an instrument to sound; null when the item has
  /// no pitches (the metre's clicks).
  ToneClip? clipAs(int item, int option);

  /// The item's tones in Hz, in order (drawn after answering).
  List<double> notesOf(int item);

  /// Those tones if [option] were the answer, as [wavAs] plays them.
  List<double> notesAs(int item, int option);

  /// When each of [notesAs]'s tones starts in [wavAs], in seconds. Only the
  /// drawing reads it: nothing is timed or scored by it.
  List<double> onsetsAs(int item, int option);

  /// Time to answer once the item was first heard to its end; null = no
  /// limit (Seviye 16–17 "süreli" rounds: 15 s).
  Duration? get answerTime;

  /// [timedOut]: items whose time ran out unanswered; they count as
  /// answered wrong, so the round stays measured.
  ExerciseResult toResult(
    List<int?> answers,
    List<int> plays, {
    required String sessionId,
    required DateTime createdAt,
    List<bool>? timedOut,
  });
}

class MeterListenChoiceRound implements ListenChoiceRound {
  MeterListenChoiceRound(Random random) : round = MeterChoice(random);
  final MeterChoice round;

  /// Beats in a bar of [option].
  int beatsOf(int option) => SimpleMeter.values[option].beats;

  static List<int> reference(SimpleMeter meter, int spacing) =>
      renderClickTrack([
        for (var i = 0; i < 12; i++) i * spacing,
      ], accentedIndices: meter.downbeats).encode();

  @override
  int get length => round.items.length;
  @override
  Duration? get answerTime => null;
  @override
  int correctOf(int item) => round.items[item].$1.index;
  @override
  List<double> notesOf(int item) => const [];
  @override
  List<double> notesAs(int item, int option) => const [];

  /// The clicks: a metre has no pitches.
  @override
  List<double> onsetsAs(int item, int option) => [
    for (var i = 0; i < 12; i++) i * round.items[item].$2 / 1000,
  ];
  @override
  List<int> wavOf(int item) =>
      reference(round.items[item].$1, round.items[item].$2);
  @override
  List<int> wavAs(int item, int option) =>
      reference(SimpleMeter.values[option], round.items[item].$2);
  @override
  ToneClip? clipAs(int item, int option) => null;
  @override
  ExerciseResult toResult(
    List<int?> answers,
    List<int> plays, {
    required String sessionId,
    required DateTime createdAt,
    List<bool>? timedOut,
  }) =>
      round.result(answers, plays, sessionId: sessionId, createdAt: createdAt);
}

/// PERC-01 pairs: option 0 = the second tone is higher (daha tiz), option
/// 1 = it is lower (daha pes). Results are PitchComparisonOutcome results,
/// so [PitchComparisonMeasuredExercise] finds them. Two options: 8 items,
/// 7 right (2026-12-04 rule, applied to Seviye 1–2 on 2026-12-09).
class PitchPairRound implements ListenChoiceRound {
  PitchPairRound(PitchComparisonLevel level, Random rng)
    : round = PitchComparisonRound.generate(level, rng, count: items);

  /// Questions per round: two options, so P(≥7/8 | guessing) ≈ 3.5 %.
  static const items = 8;
  final PitchComparisonRound round;

  @override
  Duration? get answerTime => null;
  @override
  int get length => round.items.length;
  @override
  int correctOf(int item) =>
      round.items[item].correct == PitchAnswer.second ? 0 : 1;
  @override
  List<int> wavOf(int item) => wavAs(item, correctOf(item));

  @override
  List<int> wavAs(int item, int option) => clipAs(item, option).sine();

  @override
  ToneClip clipAs(int item, int option) {
    final [a, b] = notesAs(item, option);
    return tonePairClip(a, b);
  }

  @override
  List<double> notesOf(int item) => [
    round.items[item].firstHz,
    round.items[item].secondHz,
  ];

  /// The other direction by the same distance, from the same first tone.
  @override
  List<double> notesAs(int item, int option) {
    final i = round.items[item];
    return option == correctOf(item)
        ? notesOf(item)
        : [i.firstHz, i.firstHz * i.firstHz / i.secondHz];
  }

  @override
  List<double> onsetsAs(int item, int option) => tonePairOnsets;

  @override
  ExerciseResult toResult(
    List<int?> answers,
    List<int> plays, {
    required String sessionId,
    required DateTime createdAt,
    List<bool>? timedOut,
  }) => PitchComparisonOutcome(
    round: round,
    answers: [
      for (final a in answers)
        a == null ? null : (a == 0 ? PitchAnswer.second : PitchAnswer.first),
    ],
    plays: plays,
  ).toResult(sessionId: sessionId, createdAt: createdAt);
}

/// Questions in a motif-shape round: 8 with two shapes (up or down, the
/// two-option rule), 4 with four shapes (P(≥3/4 | guessing) ≈ 5 %).
int contourRoundItems(ContourLevel level) =>
    level.shapes.length == 2 ? 8 : ListenChoiceRound.items;

/// PKG-01 motif shapes: options are [ContourLevel.shapes] in order.
class ContourChoiceRound implements ListenChoiceRound {
  ContourChoiceRound(ContourLevel level, Random rng)
    : round = ContourRound.generate(
        level,
        rng,
        count: contourRoundItems(level),
      );
  final ContourRound round;

  @override
  Duration? get answerTime => null;
  @override
  int get length => round.items.length;
  @override
  int correctOf(int item) =>
      round.level.shapes.indexOf(round.items[item].shape);
  @override
  List<double> notesOf(int item) => round.items[item].hz;

  @override
  List<int> wavOf(int item) => contourClip(round.items[item].hz).sine();

  @override
  List<int> wavAs(int item, int option) => clipAs(item, option).sine();

  @override
  ToneClip clipAs(int item, int option) => contourClip(notesAs(item, option));

  @override
  List<double> notesAs(int item, int option) =>
      contourAs(round.level, round.items[item], round.level.shapes[option]);

  @override
  List<double> onsetsAs(int item, int option) => [
    for (var i = 0; i < round.items[item].hz.length; i++)
      i * (_contourNote + _contourGap),
  ];

  @override
  ExerciseResult toResult(
    List<int?> answers,
    List<int> plays, {
    required String sessionId,
    required DateTime createdAt,
    List<bool>? timedOut,
  }) => ContourOutcome(
    round: round,
    answers: [
      for (final a in answers) a == null ? null : round.level.shapes[a],
    ],
    plays: plays,
  ).toResult(sessionId: sessionId, createdAt: createdAt);
}

const _contourNote = 0.45, _contourGap = 0.12;

/// A short tune, 0.45 s a note.
ToneClip contourClip(List<double> hz) => ToneClip([
  for (final f in hz) (f, _contourNote),
], List.filled(hz.length, _contourGap));

/// PKG-02 whole tone or semitone: options are [StepSizeLevel.steps] in order.
class StepSizeChoiceRound implements ListenChoiceRound {
  StepSizeChoiceRound(StepSizeLevel level, Random rng)
    : round = StepSizeRound.generate(level, rng, count: level.items);
  final StepSizeRound round;

  @override
  Duration? get answerTime => null;
  @override
  int get length => round.items.length;
  @override
  int correctOf(int item) => round.level.steps.indexOf(round.items[item].step);
  @override
  List<double> notesOf(int item) => [
    round.items[item].firstHz,
    round.items[item].secondHz,
  ];

  @override
  List<int> wavOf(int item) => wavAs(item, correctOf(item));

  @override
  List<int> wavAs(int item, int option) => clipAs(item, option).sine();

  @override
  ToneClip clipAs(int item, int option) {
    final [a, b] = notesAs(item, option);
    return round.level.tonicContext
        ? tonicThenPairClip(a, b)
        : tonePairClip(a, b);
  }

  @override
  List<double> notesAs(int item, int option) {
    final (a, b) = stepSizeAs(round.items[item], round.level.steps[option]);
    return [a, b];
  }

  @override
  List<double> onsetsAs(int item, int option) =>
      round.level.tonicContext ? tonicThenPairOnsets : tonePairOnsets;

  @override
  ExerciseResult toResult(
    List<int?> answers,
    List<int> plays, {
    required String sessionId,
    required DateTime createdAt,
    List<bool>? timedOut,
  }) => StepSizeOutcome(
    round: round,
    answers: [for (final a in answers) a == null ? null : round.level.steps[a]],
    plays: plays,
  ).toResult(sessionId: sessionId, createdAt: createdAt);
}

/// Seviye 3–5 tonic context (2026-12-09 revision): the major arpeggio
/// 1-3-5-8-5-3-1 on the first tone sets the key, a short silence, then the
/// pair. The question still asks for the interval between the two tones.
List<int> renderTonicThenPair(double firstHz, double secondHz) =>
    tonicThenPairClip(firstHz, secondHz).sine();

ToneClip tonicThenPairClip(double firstHz, double secondHz) {
  double up(int semis) => firstHz * pow(2, semis / 12).toDouble();
  final context = [
    for (final s in const [0, 4, 7, 12, 7, 4, 0]) up(s),
  ];
  return ToneClip(
    [for (final hz in context) (hz, 0.22), (firstHz, 0.6), (secondHz, 0.6)],
    [
      for (var i = 0; i < context.length - 1; i++) 0.03,
      tonicContextGap,
      0.08,
      0.1,
    ],
  );
}

/// Two tones, as [renderTonePair] plays them.
ToneClip tonePairClip(double firstHz, double secondHz) =>
    ToneClip([(firstHz, 0.6), (secondHz, 0.6)], const [0.3, 0.2]);

/// Where the pair's two tones start: alone, and after the tonic context.
const tonePairOnsets = [0.0, 0.9];
final tonicThenPairOnsets = () {
  final t = tonicThenPairClip(440, 440);
  return [t.startOf(t.tones.length - 2), t.startOf(t.tones.length - 1)];
}();

/// Silence between the tonic context and the interval pair, in seconds.
const tonicContextGap = 0.7;

/// Seviye 6+ scale degree: options are [ScaleDegreeLevel.degrees] in order.
/// Each item is the melodic context, about a second of silence, then the
/// target note on its own (K3).
class ScaleDegreeChoiceRound implements ListenChoiceRound {
  ScaleDegreeChoiceRound(ScaleDegreeLevel level, Random rng)
    : round = ScaleDegreeRound.generate(level, rng);
  final ScaleDegreeRound round;

  @override
  Duration? get answerTime => round.level.secondsPerItem == null
      ? null
      : Duration(seconds: round.level.secondsPerItem!);
  @override
  int get length => round.items.length;
  @override
  int correctOf(int item) =>
      round.level.degrees.indexOf(round.items[item].degree);
  @override
  List<double> notesOf(int item) => [
    round.items[item].tonicHz,
    round.items[item].targetHz,
  ];

  @override
  List<int> wavOf(int item) => renderDegreeItem(round.items[item]);

  @override
  List<int> wavAs(int item, int option) =>
      renderDegreeItem(_degreeAs(round.items[item], option));

  @override
  ToneClip clipAs(int item, int option) =>
      degreeClip(_degreeAs(round.items[item], option));

  @override
  List<double> notesAs(int item, int option) =>
      _degreeNotes(_degreeAs(round.items[item], option));

  /// The key from the start, then the target after its silence.
  @override
  List<double> onsetsAs(int item, int option) =>
      _degreeOnsets(_degreeAs(round.items[item], option));

  ScaleDegreeItem _degreeAs(ScaleDegreeItem item, int option) =>
      _asDegree(item, round.level.degrees[option]);

  @override
  ExerciseResult toResult(
    List<int?> answers,
    List<int> plays, {
    required String sessionId,
    required DateTime createdAt,
    List<bool>? timedOut,
  }) => ScaleDegreeOutcome(
    round: round,
    answers: [
      for (final a in answers) a == null ? null : round.level.degrees[a],
    ],
    plays: plays,
    timedOut: timedOut,
  ).toResult(sessionId: sessionId, createdAt: createdAt);
}

/// The context (0.35 s notes), [degreeContextGap] of silence, the target.
List<int> renderDegreeItem(ScaleDegreeItem item) => degreeClip(item).sine();

ToneClip degreeClip(ScaleDegreeItem item) {
  final context = item.contextHz;
  return ToneClip(
    [for (final hz in context) (hz, 0.35), (item.targetHz, 0.9)],
    [for (var i = 0; i < context.length - 1; i++) 0.05, degreeContextGap, 0.1],
  );
}

List<double> _degreeNotes(ScaleDegreeItem item) => [
  item.tonicHz,
  item.targetHz,
];

List<double> _degreeOnsets(ScaleDegreeItem item) {
  final t = degreeClip(item);
  return [0, t.startOf(t.tones.length - 1)];
}

/// [item]'s key and context, then [degree] as the target.
ScaleDegreeItem _asDegree(ScaleDegreeItem item, int degree) => ScaleDegreeItem(
  tonicHz: item.tonicHz,
  degree: degree,
  contextEnd: item.contextEnd,
);

/// Seviye 9+ scales: options are [ScaleChoiceLevel.scales] in order.
class ScaleChoiceChoiceRound implements ListenChoiceRound {
  ScaleChoiceChoiceRound(ScaleChoiceLevel level, Random rng)
    : round = ScaleChoiceRound.generate(level, rng);
  final ScaleChoiceRound round;

  @override
  Duration? get answerTime => round.level.secondsPerItem == null
      ? null
      : Duration(seconds: round.level.secondsPerItem!);
  @override
  int get length => round.items.length;
  @override
  int correctOf(int item) =>
      round.level.scales.indexOf(round.items[item].scale);
  @override
  List<double> notesOf(int item) => round.items[item].hz;

  @override
  List<int> wavOf(int item) => renderScale(round.items[item].hz);

  @override
  List<int> wavAs(int item, int option) => renderScale(notesAs(item, option));

  @override
  ToneClip clipAs(int item, int option) => scaleClip(notesAs(item, option));

  @override
  List<double> notesAs(int item, int option) =>
      _scaleAs(round.items[item], round.level.scales[option]);

  @override
  List<double> onsetsAs(int item, int option) =>
      _scaleOnsets(notesAs(item, option));

  @override
  ExerciseResult toResult(
    List<int?> answers,
    List<int> plays, {
    required String sessionId,
    required DateTime createdAt,
    List<bool>? timedOut,
  }) => ScaleChoiceOutcome(
    round: round,
    answers: [
      for (final a in answers) a == null ? null : round.level.scales[a],
    ],
    plays: plays,
    timedOut: timedOut,
  ).toResult(sessionId: sessionId, createdAt: createdAt);
}

const _scaleNote = 0.3, _scaleGap = 0.04;

/// A scale going up, 0.3 s a note.
List<int> renderScale(List<double> hz) => scaleClip(hz).sine();

ToneClip scaleClip(List<double> hz) => ToneClip([
  for (final f in hz) (f, _scaleNote),
], List.filled(hz.length, _scaleGap));

List<double> _scaleOnsets(List<double> hz) => [
  for (var i = 0; i < hz.length; i++) i * (_scaleNote + _scaleGap),
];

/// [scale] from [item]'s first note.
List<double> _scaleAs(ScaleChoiceItem item, ScaleKind scale) =>
    ScaleChoiceItem(rootHz: item.rootHz, scale: scale).hz;

/// Seviye 17 mixed round: each item is an interval, degree or scale
/// question; [correctOf] is the index within that item's own kind's
/// options ([MixedLevel.optionCount]).
class MixedChoiceRound implements ListenChoiceRound {
  MixedChoiceRound(MixedLevel level, Random rng)
    : round = MixedRound.generate(level, rng);
  final MixedRound round;

  @override
  Duration? get answerTime => round.level.secondsPerItem == null
      ? null
      : Duration(seconds: round.level.secondsPerItem!);
  @override
  int get length => round.items.length;
  MixedKind kindOf(int item) => round.items[item].kind;
  @override
  int correctOf(int item) => round.correctOf(item);
  @override
  List<double> notesOf(int item) {
    final i = round.items[item];
    return switch (i.kind) {
      MixedKind.interval => [i.interval!.firstHz, i.interval!.secondHz],
      MixedKind.degree => [i.degree!.tonicHz, i.degree!.targetHz],
      MixedKind.scale => i.scale!.hz,
    };
  }

  @override
  List<int> wavOf(int item) {
    final i = round.items[item];
    return switch (i.kind) {
      MixedKind.interval => renderTonePair(
        i.interval!.firstHz,
        i.interval!.secondHz,
      ).encode(),
      MixedKind.degree => renderDegreeItem(i.degree!),
      MixedKind.scale => renderScale(i.scale!.hz),
    };
  }

  ScaleDegreeItem _degreeAs(int item, int option) =>
      _asDegree(round.items[item].degree!, round.level.degrees.degrees[option]);

  @override
  List<double> notesAs(int item, int option) {
    final i = round.items[item];
    switch (i.kind) {
      case MixedKind.interval:
        final (a, b) = stepSizeAs(
          i.interval!,
          round.level.intervals.steps[option],
        );
        return [a, b];
      case MixedKind.degree:
        return _degreeNotes(_degreeAs(item, option));
      case MixedKind.scale:
        return _scaleAs(i.scale!, round.level.scales.scales[option]);
    }
  }

  @override
  List<double> onsetsAs(int item, int option) => switch (kindOf(item)) {
    MixedKind.interval => tonePairOnsets,
    MixedKind.degree => _degreeOnsets(_degreeAs(item, option)),
    MixedKind.scale => _scaleOnsets(notesAs(item, option)),
  };

  @override
  List<int> wavAs(int item, int option) => clipAs(item, option).sine();

  @override
  ToneClip clipAs(int item, int option) {
    switch (kindOf(item)) {
      case MixedKind.interval:
        final [a, b] = notesAs(item, option);
        return tonePairClip(a, b);
      case MixedKind.degree:
        return degreeClip(_degreeAs(item, option));
      case MixedKind.scale:
        return scaleClip(notesAs(item, option));
    }
  }

  @override
  ExerciseResult toResult(
    List<int?> answers,
    List<int> plays, {
    required String sessionId,
    required DateTime createdAt,
    List<bool>? timedOut,
  }) => MixedOutcome(
    round: round,
    answers: answers,
    plays: plays,
    timedOut: timedOut,
  ).toResult(sessionId: sessionId, createdAt: createdAt);
}

/// After a wrong answer: the learner's own answer or the right one.
enum CompareSide { chosen, correct }

/// What the speaker is really playing now: the item itself, an example, or
/// one side of a comparison.
enum ListenSound { item, example, chosen, correct }

enum ListenChoicePhase { idle, playing, answering, feedback, finished, closed }

/// One round: play → answer → feedback → next; recorded once at the end.
/// Answers open only after the item has been heard once. Leaving early
/// records nothing (no success, no failure).
class ListenChoiceController extends ChangeNotifier {
  ListenChoiceController({
    required this.player,
    this.ownsPlayer = false,
    required this.newRound,
    this.tones,
    this.history,
    Random? random,
    DateTime Function()? clock,
    String Function()? newAttemptId,
  }) : _random = random ?? Random(),
       _now = clock ?? DateTime.now,
       _newAttemptId = newAttemptId ?? _randomId {
    _start();
  }

  static String _randomId() =>
      '${DateTime.now().microsecondsSinceEpoch}-'
      '${Random.secure().nextInt(1 << 32).toRadixString(16)}';

  final ReferenceClipPlayer player;
  final bool ownsPlayer;
  final ListenChoiceRound Function(Random rng) newRound;

  /// The instrument the questions sound on; null = the plain sine.
  final ToneRenderer? tones;
  final ResultHistoryRepository? history;
  final Random _random;
  final DateTime Function() _now;
  final String Function() _newAttemptId;

  late ListenChoiceRound round;
  late List<int?> answers;
  late List<int> plays;

  /// Per item: the answer time ran out (timed rounds only).
  late List<bool> timedOut;

  /// Per item: milliseconds from the moment answers opened (the item heard
  /// to its end) to the answer; a timeout counts the whole limit. Measured
  /// on every round, timed or not; it ranks attempts (time beside
  /// accuracy) and never changes whether a round is clean.
  late List<int?> answerMs;
  DateTime? _answersOpenedAt;

  /// When the current item's answer time ends; null = not running.
  DateTime? deadline;
  Timer? _timer;

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    deadline = null;
  }

  void _startTimer() {
    final limit = round.answerTime;
    if (limit == null || deadline != null) return;
    final item = index;
    deadline = _now().add(limit);
    _timer = Timer(limit, () => _timeUp(item));
  }

  /// The time ran out unanswered: the item counts as wrong, any sound
  /// still playing for it is cut.
  void _timeUp(int item) {
    _timer = null;
    if (_closed || item != index || answers[item] != null) return;
    if (phase != ListenChoicePhase.answering &&
        phase != ListenChoicePhase.playing) {
      return;
    }
    ++_epoch;
    _cutExtra();
    timedOut[item] = true;
    answerMs[item] = round.answerTime!.inMilliseconds;
    deadline = null;
    unawaited(player.stop().catchError((_) {}));
    _set(ListenChoicePhase.feedback);
  }

  int index = 0;
  ListenChoicePhase phase = ListenChoicePhase.idle;
  bool _heard = false;
  bool playbackFailed = false;
  int _epoch = 0;
  bool _audioActive = true;

  /// The sound that has really started (its clip is running, not only asked
  /// for) and how many have started so far, so a drawing can follow it.
  /// Display only: listens, answer time and results never read them.
  ListenSound? sounding;
  int soundsStarted = 0;

  void _sounds(ListenSound sound) {
    sounding = sound;
    soundsStarted++;
    notifyListeners();
  }

  /// Length of the sound started last (the listen ring fills over it).
  Duration lastSoundLength = Duration.zero;

  /// 16-bit mono WAV at 48 kHz, as `Pcm16Wav.encode` writes it.
  static Duration _lengthOf(List<int> wav) => Duration(
    microseconds: ((wav.length - 44).clamp(0, 1 << 30) / 96000 * 1e6).round(),
  );

  /// The finished round's result and what the history did with it.
  ExerciseResult? result;
  RecordOutcome? recordOutcome;
  bool historyFailed = false;

  bool get _closed => phase == ListenChoicePhase.closed;
  bool get canPlay =>
      _audioActive &&
      !extraPlaying &&
      (phase == ListenChoicePhase.idle || phase == ListenChoicePhase.answering);
  bool get canAnswer =>
      !extraPlaying &&
      phase == ListenChoicePhase.answering &&
      _heard &&
      !timedOut[index];
  int get correctCount => [
    for (var i = 0; i < answers.length; i++)
      if (answers[i] == round.correctOf(i)) i,
  ].length;
  bool get lastCorrect => answers[index] == round.correctOf(index);

  void _set(ListenChoicePhase next) {
    if (_closed) return;
    phase = next;
    if (next == ListenChoicePhase.playing) sounding = null;
    notifyListeners();
  }

  void _start() {
    round = newRound(_random);
    answers = List.filled(round.length, null);
    plays = List.filled(round.length, 0);
    timedOut = List.filled(round.length, false);
    answerMs = List.filled(round.length, null);
    _answersOpenedAt = null;
    _stopTimer();
    index = 0;
    _heard = false;
    result = null;
    recordOutcome = null;
    historyFailed = false;
    playbackFailed = false;
  }

  /// A fresh round after a finished one.
  void restart() {
    if (phase != ListenChoicePhase.finished) return;
    ++_epoch;
    stopCompare();
    _start();
    _set(ListenChoicePhase.idle);
  }

  /// [item] as if [option] were its answer, on [tones] where it has pitches.
  FutureOr<List<int>> _soundAs(int item, int option) {
    final render = tones,
        clip = render == null ? null : round.clipAs(item, option);
    if (render == null || clip == null) return round.wavAs(item, option);
    return soundOf(clip, render);
  }

  Future<void> play() async {
    if (!canPlay) return;
    final epoch = ++_epoch;
    playbackFailed = false;
    _set(ListenChoicePhase.playing);
    try {
      final sound = _soundAs(index, round.correctOf(index));
      final wav = sound is List<int> ? sound : await sound;
      // Left, cut or timed out while the sound was being made.
      if (epoch != _epoch || _closed) return;
      lastSoundLength = _lengthOf(wav);
      final handle = await player.playWav(wav);
      handle.completed.ignore();
      if (epoch != _epoch || _closed) return;
      _sounds(ListenSound.item);
      await handle.completed;
    } catch (_) {
      if (epoch != _epoch || _closed) return;
      playbackFailed = true;
    }
    if (epoch != _epoch || _closed) return;
    sounding = null;
    if (!playbackFailed) {
      plays[index]++;
      _heard = true;
    }
    // The answer clock starts once the item was heard to its end; so does
    // the answer stopwatch (a long scale is not slower than a short step).
    if (_heard) {
      _answersOpenedAt ??= _now();
      _startTimer();
    }
    _set(_heard ? ListenChoicePhase.answering : ListenChoicePhase.idle);
  }

  /// Busy with a sound that is not a counted listen (an example, or the
  /// item again after answering).
  bool extraPlaying = false;

  /// Separates a cut extra sound's late completion from the current one.
  int _extraEpoch = 0;

  /// Plays the answered item once more. Not counted as a listen and not
  /// part of the result: the answer is already given.
  Future<void> replayAfterAnswer() => phase == ListenChoicePhase.feedback
      ? _extra(() => _soundAs(index, round.correctOf(index)))
      : _done;

  /// The side of the wrong-answer comparison sounding now.
  CompareSide? comparing;

  /// A wrong pick can be compared with the right answer; a right one or a
  /// timeout has nothing to compare.
  bool get canCompare =>
      phase == ListenChoicePhase.feedback &&
      answers[index] != null &&
      !lastCorrect;

  /// Plays the item as the learner answered it, or as it was. Not counted
  /// and never in the result. Tapping while a sound plays switches to the
  /// new one (the player cuts the old clip).
  Future<void> compare(CompareSide side) {
    if (!canCompare || !_audioActive) return _done;
    _cutExtra();
    final option = side == CompareSide.chosen
        ? answers[index]!
        : round.correctOf(index);
    return _extra(() => _soundAs(index, option), side: side);
  }

  /// The items the finished round got wrong (a timeout too), in order.
  List<int> get missedItems => phase == ListenChoicePhase.finished
      ? [
          for (var i = 0; i < answers.length; i++)
            if (answers[i] != round.correctOf(i)) i,
        ]
      : const [];

  /// Plays a missed item on the result: as it was, or as the learner
  /// answered it (a timeout has no answer to play). Changes neither the
  /// result nor the listen counts.
  Future<void> compareMiss(int item, CompareSide side) {
    if (!missedItems.contains(item) || !_audioActive) return _done;
    final option = side == CompareSide.chosen
        ? answers[item]
        : round.correctOf(item);
    if (option == null) return _done;
    _cutExtra();
    return _extra(() => _soundAs(item, option), side: side);
  }

  /// Ends a comparison still sounding (the learner moved on from it).
  void stopCompare() {
    if (comparing == null) return;
    _cutExtra();
    player.stop().ignore();
    if (!_closed) notifyListeners();
  }

  /// Drops the running extra sound's claim; its late end changes nothing.
  void _cutExtra() {
    ++_extraEpoch;
    extraPlaying = false;
    comparing = null;
    sounding = null;
  }

  /// Plays an unscored example before answering (the "listen first"
  /// panel). Not counted and never in the result.
  Future<void> playExample(FutureOr<List<int>> Function() wav) =>
      phase == ListenChoicePhase.idle || phase == ListenChoicePhase.answering
      ? _extra(wav)
      : _done;

  static final Future<void> _done = Future<void>.value();

  Future<void> _extra(
    FutureOr<List<int>> Function() make, {
    CompareSide? side,
  }) async {
    if (!_audioActive || extraPlaying || _closed) return;
    final extra = ++_extraEpoch, item = index;
    extraPlaying = true;
    comparing = side;
    try {
      final sound = make();
      if (sound is List<int>) lastSoundLength = _lengthOf(sound);
      notifyListeners();
      final wav = sound is List<int> ? sound : await sound;
      // Left or cut while the sound was being made: it never starts.
      if (_closed || extra != _extraEpoch) return;
      if (item != index) {
        _cutExtra();
        notifyListeners();
        return;
      }
      lastSoundLength = _lengthOf(wav);
      final handle = await player.playWav(wav);
      if (!_closed && extra == _extraEpoch) {
        _sounds(switch (side) {
          CompareSide.chosen => ListenSound.chosen,
          CompareSide.correct => ListenSound.correct,
          null =>
            phase == ListenChoicePhase.feedback
                ? ListenSound.item
                : ListenSound.example,
        });
      }
      await handle.completed;
    } catch (_) {
      // An extra listen failing changes nothing in the round.
    }
    if (_closed || extra != _extraEpoch) return;
    extraPlaying = false;
    comparing = null;
    sounding = null;
    notifyListeners();
  }

  /// Invalidates a pending listen before asking the player to stop: a
  /// stopped playback future may still resolve as if it had finished.
  void setAudioActive(bool active) {
    if (_closed || _audioActive == active) return;
    _audioActive = active;
    if (!active) {
      _cutExtra();
      if (phase == ListenChoicePhase.playing) {
        ++_epoch;
        playbackFailed = true;
        phase = _heard ? ListenChoicePhase.answering : ListenChoicePhase.idle;
      }
      player.stop().ignore();
    }
    notifyListeners();
  }

  void answer(int option) {
    if (!canAnswer) return;
    _stopTimer();
    answers[index] = option;
    final opened = _answersOpenedAt;
    if (opened != null) {
      answerMs[index] = _now()
          .difference(opened)
          .inMilliseconds
          .clamp(0, 1 << 30);
    }
    _set(ListenChoicePhase.feedback);
  }

  /// Moves on. With [autoPlay] the next item starts sounding by itself, as
  /// an ordinary counted listen; the last item only finishes the round.
  Future<void> next({bool autoPlay = false}) async {
    if (phase != ListenChoicePhase.feedback) return;
    _stopTimer();
    // A comparison left behind must not sound over the next item or the
    // result, nor keep its listen button closed.
    if (comparing != null) {
      _cutExtra();
      player.stop().ignore();
    }
    if (index < round.length - 1) {
      index++;
      _heard = false;
      _answersOpenedAt = null;
      // An uncounted replay still sounding must not block the new item
      // (the player cuts it when the new clip starts).
      if (autoPlay && extraPlaying) {
        ++_extraEpoch;
        extraPlaying = false;
      }
      sounding = null;
      _set(ListenChoicePhase.idle);
      if (autoPlay) await play();
      return;
    }
    final epoch = ++_epoch;
    final id = _newAttemptId();
    final r = _withAnswerTimes(
      round.toResult(
        answers,
        plays,
        sessionId: id,
        createdAt: _now().toUtc(),
        timedOut: round.answerTime == null ? null : timedOut,
      ),
    );
    result = r;
    _set(ListenChoicePhase.finished);
    final store = history;
    if (store == null) return;
    try {
      final saved = await store.record(
        ResultHistoryEntry(attemptId: id, result: r),
      );
      if (epoch != _epoch || _closed) return;
      recordOutcome = saved;
    } catch (_) {
      if (epoch != _epoch || _closed) return;
      historyFailed = true;
    }
    notifyListeners();
  }

  /// A measured round carries its answer times; an unmeasured one stays
  /// as it was (no time without a whole round).
  ExerciseResult _withAnswerTimes(ExerciseResult r) {
    if (!r.isValid || answerMs.any((ms) => ms == null)) return r;
    final times = [for (final ms in answerMs) ms!];
    return ExerciseResult(
      sessionId: r.sessionId,
      exerciseId: r.exerciseId,
      skill: r.skill,
      target: r.target,
      measurements: {
        ...r.measurements,
        'answerMs': times,
        'totalAnswerMs': times.fold<int>(0, (a, b) => a + b),
      },
      scores: r.scores,
      createdAt: r.createdAt,
      errors: r.errors,
      provenance: r.provenance,
      measurementStatus: r.measurementStatus,
      exerciseMode: r.exerciseMode,
      difficulty: r.difficulty,
      contentVersion: r.contentVersion,
      scoringVersion: r.scoringVersion,
    );
  }

  /// Leaves the round and releases owned resources; unfinished work is not saved.
  Future<void> close() async {
    if (_closed) return;
    _stopTimer();
    ++_epoch;
    _cutExtra();
    phase = ListenChoicePhase.closed;
    try {
      if (ownsPlayer) {
        await player.close();
      } else {
        await player.stop();
      }
    } catch (_) {}
  }
}
