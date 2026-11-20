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
    final backend = _TrainerPitchBackend(
      capture: capture,
      player: referencePlayer,
      referenceBytes: synth
          .render(
            SoundSpec([
              ToneEvent(0, 1.3, [target.midi]),
            ]),
            target.timbre,
          )
          .encode(),
    );
    return TrainerPitchSingSession._(
      target,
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
    this._capture,
    this._backend,
    this._session,
  ) {
    _session.addListener(_changed);
  }

  static const scoringEnabled = false;

  final TrainerPitchSingTarget target;
  final AudioLabBackend _capture;
  final _TrainerPitchBackend _backend;
  final SingleToneSessionController _session;

  /// The learner's last answer take, kept in memory only so they can listen
  /// back. Never written to history, never uploaded; replaced by the next
  /// attempt and dropped when the session closes (leaving the lesson).
  CapturedAudioSamples? _take;

  /// True when a finished attempt left a take to listen to and no attempt
  /// is running (playback must never overlap the microphone).
  bool get canListenBack => !_closed && _take != null && _session.canStart;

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

  SingleToneSessionPhase get phase => _session.phase;
  NoiseFloorCalibration? get calibration => _session.calibration;
  SingleToneSessionOutcome? get diagnosticOutcome => _session.outcome;
  bool get canStart => !_closed && _session.canStart;
  bool get canFinishResponse => !_closed && _session.canFinishResponse;

  void _changed() {
    if (!_closed) notifyListeners();
  }

  Future<void> calibrate() async {
    if (_closed) return;
    await _dropTake();
    await _session.calibrate();
    // The calibration read is room noise, not a take.
    _backend.lastRead = null;
  }

  Future<void> startAttempt() async {
    if (_closed) return;
    await _dropTake();
    await _session.startAttempt();
    if (_closed) return;
    final take = _backend.lastRead;
    _backend.lastRead = null;
    if (take != null &&
        take.samples.isNotEmpty &&
        _session.phase == SingleToneSessionPhase.finished) {
      _take = take;
      notifyListeners();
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
    await _backend.player.playWav(wav.encode());
  }

  Future<void> _dropTake() async {
    final had = _take != null;
    _take = null;
    _backend.lastRead = null;
    await _backend.player.stop();
    if (had && !_closed) notifyListeners();
  }

  void finishResponse() {
    if (!_closed) _session.finishResponse();
  }

  Future<void> cancel() async {
    if (!_closed) await _session.cancel();
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _take = null;
    _backend.lastRead = null;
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

  void _ensureOpen() {
    if (_closing != null) throw StateError('Trainer pitch session closed');
  }

  @override
  Stream<AudioLabInterruption> get interruptions => capture.interruptions;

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

  @override
  Future<CapturedAudioSamples> readRecording() async {
    _ensureOpen();
    final pcm = await (capture as AudioRecordingReader).readRecording();
    lastRead = pcm;
    return pcm;
  }

  @override
  Future<void> discardCapture() => capture.discardCapture();

  @override
  Future<PlaybackHandle> playReference() {
    _ensureOpen();
    return player.playWav(_referenceBytes);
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
      await player.stop();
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
      await player.close();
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
