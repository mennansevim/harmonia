import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../application/single_tone_session.dart';
import '../../domain/audio/audio_capture.dart';
import '../../domain/audio/capture_quality.dart';
import '../../domain/audio/recording_pitch_analyzer.dart';
import '../../infrastructure/audio/pcm16_wav.dart';
import '../audio/synth.dart';
import '../domain/curriculum.dart';
import '../domain/music.dart';
import '../domain/trainers.dart';

/// Immutable reference for the optional "Söyle" step of a pitch lesson.
///
/// This identifies the generated reference but does not certify the learner's
/// voice, pitch accuracy, mastery or readiness. Instrument transposition only
/// changes the displayed note name; it must not silently move this sounding
/// target. A measured range may move it by whole octaves, and [octaveShift]
/// says so, so the card can tell the learner.
class TrainerPitchSingTarget {
  TrainerPitchSingTarget._({
    required this.nodeId,
    required this.itemId,
    required this.register,
    required this.midi,
    required this.timbre,
    this.octaveShift = 0,
  }) : frequencyHz = midiToHz(midi),
       contentVersion = 'trainer-synth-v1:${timbre.name}';

  factory TrainerPitchSingTarget.forNode({
    required LessonNode node,
    required String itemId,
    required Register register,
    VoicePart? voice,
    (int, int)? measuredRange,
    Timbre timbre = Timbre.piano,
  }) {
    if (node.trainer != TrainerKind.pitch ||
        node.kind == NodeKind.intro ||
        !node.items.contains(itemId) ||
        !node.registers.contains(register)) {
      throw ArgumentError('Target must belong to this pitch lesson');
    }
    final pitchClass = int.tryParse(itemId);
    if (pitchClass == null || pitchClass < 0 || pitchClass > 11) {
      throw ArgumentError('Pitch item must be in the 0–11 range');
    }
    final soundingRegister = voice?.fit(register) ?? register;
    final lessonMidi = soundingRegister.rootC + pitchClass;
    final midi = singableMidi(lessonMidi, measuredRange);
    return TrainerPitchSingTarget._(
      nodeId: node.id,
      itemId: itemId,
      register: soundingRegister,
      midi: midi,
      timbre: timbre,
      octaveShift: (midi - lessonMidi) ~/ 12,
    );
  }

  /// A single reference note outside any lesson (the mock exam's single-note
  /// station). The same range rule as [TrainerPitchSingTarget.forNode]: only
  /// the octave may move, and [octaveShift] says so.
  factory TrainerPitchSingTarget.standalone({
    required String id,
    required int midi,
    (int, int)? measuredRange,
    Timbre timbre = Timbre.piano,
  }) {
    if (midi < 0 || midi > 127) {
      throw ArgumentError('MIDI note must be in the 0–127 range');
    }
    final sung = singableMidi(midi, measuredRange);
    return TrainerPitchSingTarget._(
      nodeId: id,
      itemId: '${midi % 12}',
      register: sung < 54
          ? Register.low
          : sung < 66
          ? Register.medium
          : Register.high,
      midi: sung,
      timbre: timbre,
      octaveShift: (sung - midi) ~/ 12,
    );
  }

  /// [lessonMidi] moved by whole octaves into the learner's measured range:
  /// two semitones inside each edge when possible, else anywhere inside it.
  /// The nearest such octave wins (no ties: if the octaves above and below
  /// both fit a contiguous range, the note itself fits too). Unchanged
  /// without a range or when no octave fits. Only the octave moves, never
  /// the note.
  static int singableMidi(int lessonMidi, (int, int)? measuredRange) {
    if (measuredRange == null) return lessonMidi;
    final (low, high) = measuredRange;
    int? pick(int lo, int hi) {
      int? best;
      for (var m = lessonMidi % 12; m <= 127; m += 12) {
        if (m < lo || m > hi) continue;
        if (best == null ||
            (m - lessonMidi).abs() < (best - lessonMidi).abs()) {
          best = m;
        }
      }
      return best;
    }

    return pick(low + 2, high - 2) ?? pick(low, high) ?? lessonMidi;
  }

  final String nodeId;
  final String itemId;
  final Register register;
  final int midi;

  /// Whole octaves the measured range moved the lesson note (+ up, − down).
  final int octaveShift;
  final double frequencyHz;
  final Timbre timbre;
  final String contentVersion;
}

/// Optional, unscored pitch-production diagnostic for a trainer lesson.
///
/// It deliberately exposes the existing SESSION-01 outcome instead of an
/// accuracy/pass model. Nothing here can complete a node, mutate TrainerStore,
/// write history or unlock content. BENCH/VAD and physical-device gates remain
/// mandatory before a product score can be introduced.
class TrainerPitchSingSession extends ChangeNotifier {
  factory TrainerPitchSingSession({
    required TrainerPitchSingTarget target,
    required AudioLabBackend capture,
    required ReferenceClipPlayer referencePlayer,
    required RecordingPitchWorker worker,
    TrainerSynth synth = const TrainerSynth(),
    Duration responseDelay = const Duration(milliseconds: 500),
    Duration responseWindow = const Duration(seconds: 4),
    Duration calibrationDuration = const Duration(seconds: 2),
    DateTime Function()? clock,
  }) {
    final reference = synth.render(
      SoundSpec([
        ToneEvent(0, 1.3, [target.midi]),
      ]),
      target.timbre,
    );
    final backend = _TrainerPitchBackend(
      capture: capture,
      player: referencePlayer,
      referenceBytes: reference.encode(),
    );
    return TrainerPitchSingSession._(
      target,
      Duration(
        microseconds:
            reference.samples.length * 1000000 ~/ reference.sampleRateHz,
      ),
      capture,
      backend,
      SingleToneSessionController(
        backend: backend,
        worker: worker,
        targetHz: target.frequencyHz,
        responseDelay: responseDelay,
        responseWindow: responseWindow,
        calibrationDuration: calibrationDuration,
        clock: clock,
      ),
    );
  }

  TrainerPitchSingSession._(
    this.target,
    this.referenceDuration,
    this._capture,
    this._backend,
    this._session,
  ) {
    _backend.onInterruption = _onInterruption;
    _session.addListener(_changed);
  }

  static const scoringEnabled = false;

  final TrainerPitchSingTarget target;

  /// How long the reference sounds. Display only: the round itself waits for
  /// the player, never for this.
  final Duration referenceDuration;
  final AudioLabBackend _capture;
  final _TrainerPitchBackend _backend;
  final SingleToneSessionController _session;

  /// The learner's last answer take, kept in memory only so they can listen
  /// back. Never written to history, never uploaded; replaced by the next
  /// attempt and dropped when the session closes (leaving the lesson).
  CapturedAudioSamples? _take;

  /// True when a finished attempt left a take to listen to and no attempt
  /// is running (playback must never overlap the microphone).
  bool get canListenBack => _take != null && canStart;

  /// Display-only live input level while the microphone runs, or null when
  /// the capture backend has none. Never part of the outcome or a score.
  Stream<double>? get liveInputLevelDb => switch (_capture) {
    final InputLevelSource source => source.inputLevelDb,
    _ => null,
  };

  /// Display-only raw samples for a live pitch hint, or null when the
  /// capture backend has none. The outcome still comes only from the whole
  /// recording analysis.
  LiveSampleSource? get liveSampleSource => switch (_capture) {
    final LiveSampleSource source => source,
    _ => null,
  };
  bool _closed = false;
  bool _turnActive = false;
  int _turnEpoch = 0;

  SingleToneSessionPhase get phase => _session.phase;
  NoiseFloorCalibration? get calibration => _session.calibration;
  SingleToneSessionOutcome? get diagnosticOutcome => _session.outcome;
  bool get canStart => !_closed && !_turnActive && _session.canStart;
  bool get canFinishResponse => !_closed && _session.canFinishResponse;

  void _changed() {
    if (!_closed) notifyListeners();
  }

  Future<void> calibrate() => _runTurn(_session.calibrate);

  Future<void> startAttempt() =>
      _runTurn(_session.startAttempt, keepTake: true);

  Future<void> _runTurn(
    Future<void> Function() action, {
    bool keepTake = false,
  }) async {
    if (!canStart) return;
    _turnActive = true;
    final epoch = ++_turnEpoch;
    _forgetTake();
    try {
      await _backend.stopReferencePlayer();
      if (_closed || epoch != _turnEpoch) return;
      await action();
      final take = _backend.lastRead;
      if (!_closed &&
          epoch == _turnEpoch &&
          keepTake &&
          take != null &&
          take.samples.isNotEmpty &&
          _session.phase == SingleToneSessionPhase.finished &&
          _session.outcome?.retryReason != SessionRetryReason.interrupted &&
          _session.outcome?.retryReason != SessionRetryReason.cleanupFailed) {
        _take = take;
      }
    } finally {
      _backend.forgetRead();
      _turnActive = false;
      _changed();
    }
  }

  /// Plays the last take through the reference player. Practice listening
  /// only: no analysis, no score, nothing stored.
  Future<void> listenBack() async {
    final take = _take;
    if (!canListenBack || take == null) return;
    final wav = Pcm16Wav(
      sampleRateHz: take.sampleRateHz,
      samples: [for (final s in take.samples) s.clamp(-1.0, 1.0)],
    );
    await _backend.listenBack(
      wav.encode(),
      isCurrent: () => canListenBack && identical(_take, take),
    );
  }

  void _forgetTake() {
    _take = null;
    _backend.forgetRead();
  }

  void _onInterruption() {
    if (_closed) return;
    final hadTake = _take != null;
    ++_turnEpoch;
    _forgetTake();
    // The inner controller handles active capture/reference/analysis, but
    // doesn't own trainer replay or the stop-before-start preparation.
    if (phase == SingleToneSessionPhase.idle ||
        phase == SingleToneSessionPhase.finished) {
      if (hadTake || _turnActive) {
        unawaited(
          _backend.stopReferencePlayer().catchError((Object _) {
            debugPrint('Lesson replay interruption cleanup failed.');
          }),
        );
      }
      if (hadTake) _changed();
    }
  }

  void finishResponse() {
    if (!_closed) _session.finishResponse();
  }

  Future<void> cancel() async {
    if (_closed) return;
    ++_turnEpoch;
    _forgetTake();
    await _session.cancel();
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    ++_turnEpoch;
    _forgetTake();
    _backend.onInterruption = null;
    _session.removeListener(_changed);
    await _session.close();
  }

  @override
  void dispose() {
    unawaited(close());
    _session.dispose();
    super.dispose();
  }
}

/// Keeps generated reference playback separate from the microphone adapter.
/// Both resources are exclusively owned and are closed exactly once.
class _TrainerPitchBackend
    implements AudioLabBackend, AudioRecordingReader, AudioRouteProbe {
  _TrainerPitchBackend({
    required this.capture,
    required this.player,
    required List<int> referenceBytes,
  }) : _referenceBytes = List.unmodifiable(referenceBytes) {
    if (capture is! AudioRecordingReader) {
      throw ArgumentError('Capture backend must expose owned recording PCM');
    }
  }

  final AudioLabBackend capture;
  final ReferenceClipPlayer player;
  final List<int> _referenceBytes;
  Future<void>? _closing;
  Future<void> _playerTail = Future.value();

  // Queue the native command, not the playback-completion future.
  Future<T> _playerCommand<T>(Future<T> Function() action) {
    final result = _playerTail.then((_) => action());
    _playerTail = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  Future<void> stopReferencePlayer() => _playerCommand(player.stop);

  Future<void> listenBack(
    List<int> wavBytes, {
    required bool Function() isCurrent,
  }) => _playerCommand(() async {
    if (_closing == null && isCurrent()) await player.playWav(wavBytes);
  });

  void _ensureOpen() {
    if (_closing != null) throw StateError('Trainer pitch session closed');
  }

  VoidCallback? onInterruption;

  @override
  Stream<AudioLabInterruption> get interruptions =>
      capture.interruptions.transform(
        StreamTransformer.fromHandlers(
          handleData: (event, sink) {
            onInterruption?.call();
            sink.add(event);
          },
          handleError: (error, stack, sink) {
            onInterruption?.call();
            sink.addError(error, stack);
          },
        ),
      );

  @override
  Future<bool> requestMicrophonePermission() {
    _ensureOpen();
    return capture.requestMicrophonePermission();
  }

  @override
  Future<void> startCapture() {
    _ensureOpen();
    return capture.startCapture();
  }

  @override
  Future<CapturedAudio> stopCapture() {
    _ensureOpen();
    return capture.stopCapture();
  }

  /// The most recent PCM read for analysis; the session keeps it only as the
  /// listen-back take (calibration reads are cleared). Memory only.
  CapturedAudioSamples? lastRead;
  int _readEpoch = 0;

  void forgetRead() {
    ++_readEpoch;
    lastRead = null;
  }

  @override
  Future<CapturedAudioSamples> readRecording() async {
    _ensureOpen();
    final epoch = _readEpoch;
    final pcm = await (capture as AudioRecordingReader).readRecording();
    if (epoch == _readEpoch) lastRead = pcm;
    return pcm;
  }

  @override
  Future<void> discardCapture() => capture.discardCapture();

  @override
  Future<PlaybackHandle> playReference() {
    _ensureOpen();
    return _playerCommand(() => player.playWav(_referenceBytes));
  }

  @override
  Future<PlaybackHandle> playRecording() {
    _ensureOpen();
    return capture.playRecording();
  }

  @override
  Future<AudioRouteSnapshot> currentRoute() {
    _ensureOpen();
    final probe = capture;
    return probe is AudioRouteProbe
        ? (probe as AudioRouteProbe).currentRoute()
        : Future.value(const AudioRouteSnapshot.unknown());
  }

  @override
  Future<void> stopPlayback() async {
    try {
      await stopReferencePlayer();
    } finally {
      await capture.stopPlayback();
    }
  }

  @override
  Future<void> close() => _closing ??= _closeBoth();

  Future<void> _closeBoth() async {
    Object? failure;
    StackTrace? failureStack;
    try {
      await _playerCommand(player.close);
    } catch (error, stack) {
      failure = error;
      failureStack = stack;
    }
    try {
      await capture.close();
    } catch (error, stack) {
      failure ??= error;
      failureStack ??= stack;
    }
    if (failure != null) Error.throwWithStackTrace(failure, failureStack!);
  }
}
