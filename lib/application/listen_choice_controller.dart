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

  /// The item's tones in Hz, in order (drawn as its shape after answering).
  List<double> notesOf(int item);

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
  List<int> wavOf(int item) =>
      reference(round.items[item].$1, round.items[item].$2);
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
  List<int> wavOf(int item) {
    final i = round.items[item];
    return renderTonePair(i.firstHz, i.secondHz).encode();
  }

  @override
  List<double> notesOf(int item) => [
    round.items[item].firstHz,
    round.items[item].secondHz,
  ];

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
  List<int> wavOf(int item) => renderToneSequence([
    for (final hz in round.items[item].hz) (hz, 0.45),
  ], gapsAfter: List.filled(round.items[item].hz.length, 0.12)).encode();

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
  List<int> wavOf(int item) => round.level.tonicContext
      ? renderTonicThenPair(
          round.items[item].firstHz,
          round.items[item].secondHz,
        )
      : renderTonePair(
          round.items[item].firstHz,
          round.items[item].secondHz,
        ).encode();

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
List<int> renderTonicThenPair(double firstHz, double secondHz) {
  double up(int semis) => firstHz * pow(2, semis / 12).toDouble();
  final context = [
    for (final s in const [0, 4, 7, 12, 7, 4, 0]) up(s),
  ];
  return renderToneSequence(
    [for (final hz in context) (hz, 0.22), (firstHz, 0.6), (secondHz, 0.6)],
    gapsAfter: [
      for (var i = 0; i < context.length - 1; i++) 0.03,
      tonicContextGap,
      0.08,
      0.1,
    ],
  ).encode();
}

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
List<int> renderDegreeItem(ScaleDegreeItem item) {
  final context = item.contextHz;
  return renderToneSequence(
    [for (final hz in context) (hz, 0.35), (item.targetHz, 0.9)],
    gapsAfter: [
      for (var i = 0; i < context.length - 1; i++) 0.05,
      degreeContextGap,
      0.1,
    ],
  ).encode();
}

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

/// A scale going up, 0.3 s a note.
List<int> renderScale(List<double> hz) => renderToneSequence([
  for (final f in hz) (f, 0.3),
], gapsAfter: List.filled(hz.length, 0.04)).encode();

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

enum ListenChoicePhase { idle, playing, answering, feedback, finished, closed }

/// One round: play → answer → feedback → next; recorded once at the end.
/// Answers open only after the item has been heard once. Leaving early
/// records nothing (no success, no failure).
class ListenChoiceController extends ChangeNotifier {
  ListenChoiceController({
    required this.player,
    this.ownsPlayer = false,
    required this.newRound,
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
    ++_extraEpoch;
    extraPlaying = false;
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
    _start();
    _set(ListenChoicePhase.idle);
  }

  Future<void> play() async {
    if (!canPlay) return;
    final epoch = ++_epoch;
    playbackFailed = false;
    _set(ListenChoicePhase.playing);
    try {
      final wav = round.wavOf(index);
      lastSoundLength = _lengthOf(wav);
      final handle = await player.playWav(wav);
      handle.completed.ignore();
      if (epoch != _epoch || _closed) return;
      await handle.completed;
    } catch (_) {
      if (epoch != _epoch || _closed) return;
      playbackFailed = true;
    }
    if (epoch != _epoch || _closed) return;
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
  Future<void> replayAfterAnswer() =>
      phase == ListenChoicePhase.feedback ? _extra(round.wavOf(index)) : _done;

  /// Plays an unscored example before answering (the "listen first"
  /// panel). Not counted and never in the result.
  Future<void> playExample(List<int> wav) =>
      phase == ListenChoicePhase.idle || phase == ListenChoicePhase.answering
      ? _extra(wav)
      : _done;

  static final Future<void> _done = Future<void>.value();

  Future<void> _extra(List<int> wav) async {
    if (!_audioActive || extraPlaying || _closed) return;
    final extra = ++_extraEpoch;
    extraPlaying = true;
    lastSoundLength = _lengthOf(wav);
    notifyListeners();
    try {
      final handle = await player.playWav(wav);
      await handle.completed;
    } catch (_) {
      // An extra listen failing changes nothing in the round.
    }
    if (_closed || extra != _extraEpoch) return;
    extraPlaying = false;
    notifyListeners();
  }

  /// Invalidates a pending listen before asking the player to stop: a
  /// stopped playback future may still resolve as if it had finished.
  void setAudioActive(bool active) {
    if (_closed || _audioActive == active) return;
    _audioActive = active;
    if (!active) {
      ++_extraEpoch;
      extraPlaying = false;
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
    ++_extraEpoch;
    extraPlaying = false;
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
