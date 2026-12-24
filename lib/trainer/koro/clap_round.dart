import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;

import '../../domain/audio/audio_capture.dart';
import '../../domain/audio/event_rhythm_analyzer.dart';
import '../../domain/audio/rhythm_analyzer.dart';
import '../../domain/models/measurement_provenance.dart';
import '../../features/rhythm_imitation/jelly_scene.dart' show JellyVerdict;
import '../../infrastructure/audio/jelly_voices.dart';
import '../../infrastructure/audio/just_audio_clip_player.dart';
import '../ui/round_streak.dart';
import 'clap_ladder.dart';
import 'clap_listener.dart';
import 'clap_sound.dart';

/// Where a clap round stands. [handover]: the rhythm is over and the
/// microphone is opening; it is not the learner's turn yet.
enum ClapStep { ready, listening, handover, yourTurn, result, denied }

/// A matched clap this close to its beat is drawn as on the beat. Display
/// only: matching, the score and passing use the analyzer's own windows.
const clapGoodMs = 60;

/// Share of the rhythm that was caught; an extra clap costs like a miss.
double? clapRatio(ClapRhythm rhythm, RhythmAnalysisResult? r) => r == null
    ? null
    : roundRatio(
        right: r.matchedCount,
        expected: rhythm.beats.length,
        extra: r.extraCount,
      );

/// One verdict per beat of the rhythm, for the scene and the counts.
List<JellyVerdict> clapVerdicts(ClapRhythm rhythm, RhythmAnalysisResult r) {
  final out = List.filled(rhythm.beats.length, JellyVerdict.missed);
  for (final m in r.alignment) {
    if (!m.isMatched) continue;
    out[m.referenceIndex!] = m.offsetMs!.abs() <= clapGoodMs
        ? JellyVerdict.caught
        : JellyVerdict.shifted;
  }
  return out;
}

/// One round of clapping a rhythm back: the reference plays, the microphone
/// opens, the first clap starts the clock, and the claps are compared beat
/// by beat (±120 ms). It owns the player and the microphone and makes sure
/// both are closed again; levels, streaks and history are the screen's.
class ClapRoundController extends ChangeNotifier {
  ClapRoundController({
    required this._rhythm,
    required this.audible,
    required this.onJudged,
    this._player,
    ClapListener? listener,
  }) : _ear = listener {
    loadClapSample().then((s) => _sample = s);
    // A test player gets the fallback cue and no closing phrase.
    if (_player == null) JellyVoices.shared().then((v) => _voices = v);
  }

  /// False where sounds are off (tests): clips then end at once.
  final bool Function() audible;

  /// Called once per judged turn, before the result shows. Null when no
  /// clap was heard.
  final void Function(RhythmAnalysisResult? result) onJudged;

  ClapRhythm _rhythm;
  ClapRhythm get rhythm => _rhythm;

  ClapStep _step = ClapStep.ready;
  ClapStep get step => _step;

  /// True once the reference is really sounding.
  bool get started => _started;
  bool _started = false;

  final List<int> _claps = [];
  int get clapCount => _claps.length;

  /// Times the current rhythm was heard to the end.
  int get plays => _plays;
  int _plays = 0;

  RhythmAnalysisResult? _result;
  RhythmAnalysisResult? get result => _result;

  /// Learner span over reference span of the judged turn.
  double? get spanRatio => _spanRatio;
  double? _spanRatio;

  /// Claps of the judged turn that answered no beat, on the rhythm's time.
  List<int> get extrasMs => _extrasMs;
  List<int> _extrasMs = const [];

  bool get playbackFailed => _playbackFailed;
  bool _playbackFailed = false;

  /// The microphone or the player could not be closed: no new turn here.
  bool get cleanupFailed => _cleanupFailed;
  bool _cleanupFailed = false;

  /// Only the learner's own microphone may move progress.
  bool get progressEligible => isClapProgressEligible(source);
  MeasurementSource get source => _ear?.source ?? MeasurementSource.unverified;

  List<double>? _sample;
  JellyVoices? _voices;
  ReferenceClipPlayer? _player;
  ClapListener? _ear;
  StreamSubscription<AudioLabInterruption>? _earInterruptions;
  Timer? _finish, _pauseTimer, _resultSound;
  Completer<void>? _pause;
  Future<void>? _earOpening, _earStopping, _interruptCleanup;
  Future<bool>? _permissionOpening;
  bool _permissionPending = false;
  bool _active = true, _judging = false, _closed = false;

  /// Grows with every new, dropped or interrupted run: whatever still waits
  /// for an older one then does nothing.
  int _run = 0;

  bool _live(int run) => !_closed && run == _run;

  void _set(VoidCallback change) {
    if (_closed) return;
    change();
    notifyListeners();
  }

  /// Another rhythm; the screen decides whether it plays at once.
  void select(ClapRhythm rhythm) {
    ++_run;
    _cancelTimers();
    _set(() {
      _rhythm = rhythm;
      _step = ClapStep.ready;
      _started = false;
      _playbackFailed = false;
      _result = null;
      _claps.clear();
      _plays = 0;
    });
  }

  void lifecycle(AppLifecycleState state) {
    // An OS permission prompt can briefly inactivate the app.
    if (state == AppLifecycleState.inactive && _permissionPending) return;
    _active = state == AppLifecycleState.resumed;
    if (_active) return;
    // The closing phrase of a judged turn does not play on in the background.
    if (_step == ClapStep.result) _player?.stop().ignore();
    _interrupt();
  }

  /// The app left the screen, or the audio route or focus changed: the turn
  /// is dropped unjudged and its claps are never counted as missed.
  void _interrupt() {
    _resultSound?.cancel();
    if (_closed || _interruptCleanup != null) return;
    if (!_permissionPending &&
        (_step == ClapStep.ready ||
            _step == ClapStep.denied ||
            _step == ClapStep.result)) {
      return;
    }
    ++_run;
    _cancelTimers();
    _set(() {
      _step = ClapStep.ready;
      _started = false;
      _playbackFailed = true;
      _claps.clear();
      _plays = 0;
      _result = null;
      _judging = false;
    });
    _beginCleanup();
  }

  void _beginCleanup() {
    if (_interruptCleanup != null) return;
    _interruptCleanup = _stopInterruptedTurn()
        .catchError((Object _) {
          _cleanupFailed = true;
        })
        .whenComplete(() {
          _interruptCleanup = null;
          _set(() {});
        });
  }

  Future<void> _stopInterruptedTurn() async {
    try {
      await _player?.stop();
    } finally {
      await _stopEar();
    }
  }

  Future<void> _stopEar() => _earStopping ??= _stopEarOnce().whenComplete(() {
    _earStopping = null;
  });

  Future<void> _stopEarOnce() async {
    try {
      await _permissionOpening;
      await _earOpening;
    } catch (_) {
      // A failed native start may still have acquired resources.
    }
    await _ear?.stop();
  }

  Future<void> _closeEar() async {
    try {
      await _stopEar();
    } finally {
      await _ear?.close();
    }
  }

  @override
  void dispose() {
    _closed = true;
    _run++;
    _cancelTimers();
    _earInterruptions?.cancel().ignore();
    _player?.close().ignore();
    final cleanup = _interruptCleanup ?? Future<void>.value();
    cleanup.then((_) => _closeEar()).ignore();
    super.dispose();
  }

  void _cancelTimers() {
    _finish?.cancel();
    _resultSound?.cancel();
    _pauseTimer?.cancel();
    final pause = _pause;
    _pause = null;
    if (pause != null && !pause.isCompleted) pause.complete();
  }

  /// Waits [length]; ends early (never hangs) when the run is dropped.
  Future<void> _wait(Duration length) {
    final pause = _pause = Completer<void>();
    _pauseTimer = Timer(length, () {
      if (!pause.isCompleted) pause.complete();
    });
    return pause.future;
  }

  Future<PlaybackHandle?> _playWav(List<int> bytes) async {
    if (!audible()) return PlaybackHandle(Future<void>.value());
    try {
      final player = _player ??= JustAudioClipPlayer(
        requireNaturalCompletion: true,
        naturalCompletionTimeout: const Duration(seconds: 40),
      );
      final handle = await player.playWav(bytes);
      handle.completed.ignore();
      return handle;
    } catch (_) {
      return null;
    }
  }

  Future<bool> _completed(PlaybackHandle? handle) async {
    if (handle == null) return false;
    try {
      await handle.completed;
      return true;
    } catch (_) {
      return false;
    }
  }

  void _rejectPlayback(int run) {
    if (!_live(run)) return;
    _cancelTimers();
    _beginCleanup();
    _set(() {
      _step = ClapStep.ready;
      _started = false;
      _playbackFailed = true;
    });
  }

  /// Listen, then the learner's turn, as one run.
  Future<void> listen() async {
    if (_closed ||
        !_active ||
        _permissionPending ||
        _interruptCleanup != null ||
        _cleanupFailed) {
      return;
    }
    final run = ++_run;
    _judging = false;
    _cancelTimers();
    final ear = _ear ??= MicClapListener();
    if (ear is ClapInterruptionSource) {
      _earInterruptions ??= (ear as ClapInterruptionSource).interruptions
          .listen((_) => _interrupt(), onError: (Object _) => _interrupt());
    }
    bool granted;
    _permissionPending = true;
    try {
      granted = await (_permissionOpening = ear.requestPermission());
    } catch (_) {
      granted = false;
    } finally {
      _permissionPending = false;
      _permissionOpening = null;
    }
    if (!_live(run)) return;
    if (!granted) {
      _set(() => _step = ClapStep.denied);
      return;
    }
    _set(() {
      _playbackFailed = false;
      _step = ClapStep.listening;
      _started = false;
      _result = null;
      _claps.clear();
    });
    final onsets = [for (final o in _rhythm.onsetsMs) o + clapLeadInMs];
    final reference = await _playWav(
      renderClapTrack(onsets, clap: _sample).encode(),
    );
    if (!_live(run)) return;
    if (reference == null) return _rejectPlayback(run);
    _set(() => _started = true);
    // The last bounce is seen out even when the clip reports its end first.
    final seen = _wait(Duration(milliseconds: onsets.last + 500));
    final heard = await _completed(reference);
    if (!_live(run)) return;
    if (!heard) return _rejectPlayback(run);
    await seen;
    if (!_live(run)) return;
    _plays++;
    await _handOver(run);
  }

  Future<void> _handOver(int run) async {
    _set(() => _step = ClapStep.handover);
    // Heard before the microphone opens, so the cue is never taken for a
    // clap.
    final cue = await _playWav(renderHandover(_voices).encode());
    if (!await _completed(cue)) return _rejectPlayback(run);
    if (!_live(run)) return;
    await _wait(const Duration(milliseconds: 300));
    if (!_live(run)) return;
    try {
      final opening = _earOpening = _ear!.start((ms) => _onClap(run, ms));
      await opening;
    } catch (_) {
      _rejectPlayback(run);
      return;
    } finally {
      _earOpening = null;
    }
    if (!_live(run)) return;
    // No clock yet: the turn waits for the learner, and the first clap
    // starts the timing (see [_armFinish]).
    _set(() => _step = ClapStep.yourTurn);
  }

  void _onClap(int run, int ms) {
    if (!_live(run) || _step != ClapStep.yourTurn || _judging) return;
    _set(() => _claps.add(ms));
    // Every clap is in: judge now, so a sound after the last clap (an echo,
    // a stray clap) is never counted as extra.
    if (_claps.length >= _rhythm.beats.length) {
      _judge(run);
    } else {
      _armFinish(run);
    }
  }

  /// Ends the turn 2.5 s after the last clap once the learner has started.
  /// Before the first clap nothing runs; [finish] still ends it.
  void _armFinish(int run) {
    _finish?.cancel();
    _finish = Timer(const Duration(milliseconds: 2500), () => _judge(run));
  }

  /// "I am done".
  void finish() => _judge(_run);

  Future<void> _judge(int run) async {
    _finish?.cancel();
    if (!_live(run) || _step != ClapStep.yourTurn || _judging) return;
    _judging = true;
    if (!await _stopForResult(run)) return;
    final reference = _rhythm.onsetsMs;
    final claps = _claps.take(256).toList();
    final answer = normalizeClapTempo(reference, claps);
    final result = claps.isEmpty
        ? null
        : await EventRhythmAnalyzer().analyze(
            RhythmAnalysisRequest(
              expectedOnsetsMs: reference,
              userOnsetsMs: answer,
            ),
          );
    if (!_live(run)) return;
    onJudged(result);
    _set(() {
      _result = result;
      _spanRatio = clapSpanRatio(reference, claps);
      _extrasMs = [
        for (final m in result?.alignment ?? const <RhythmEventMatch>[])
          if (m.isExtra) answer[m.userIndex!],
      ];
      _step = ClapStep.result;
    });
  }

  /// "Listen once more" in the learner's turn: the turn is dropped unjudged
  /// and the microphone closes before the rhythm plays again.
  Future<void> relisten() async {
    if (_judging || !_active || _step != ClapStep.yourTurn) return;
    final run = ++_run;
    _finish?.cancel();
    _judging = true;
    if (!await _stopForResult(run)) return;
    await listen();
  }

  Future<bool> _stopForResult(int run) async {
    try {
      await _stopEar();
    } catch (_) {
      _cleanupFailed = true;
      if (_live(run)) {
        _set(() {
          _step = ClapStep.ready;
          _started = false;
          _claps.clear();
          _result = null;
        });
      }
      return false;
    }
    return _live(run);
  }

  /// A short recorded phrase after a judged turn; the microphone is closed
  /// by then. Nothing plays without the recordings.
  void playResult({required bool passed}) {
    final wav = _voices?.wavs[passed ? JellyVoices.passed : JellyVoices.notYet];
    if (wav == null) return;
    final run = _run;
    _resultSound?.cancel();
    _resultSound = Timer(Duration(milliseconds: passed ? 350 : 150), () {
      if (_live(run) && _active && _step == ClapStep.result) _playWav(wav);
    });
  }
}
