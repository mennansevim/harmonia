import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/audio/audio_capture.dart';
import '../domain/audio/capture_quality.dart';
import '../domain/audio/pitch_deviation.dart';
import '../domain/audio/recording_pitch_analyzer.dart';

class _CaptureRouteChanged implements Exception {
  const _CaptureRouteChanged();
}

enum SingleToneSessionPhase {
  idle,
  calibrating,
  preparing,
  referencePlaying,
  waiting,
  responding,
  assessing,
  analyzing,
  finished,
  closed,
}

/// Every reason is a neutral retry, never a student error or a zero score.
enum SessionRetryReason {
  calibrationRequired,
  permissionDenied,
  routeUnsupported,
  interrupted,
  captureFailed,
  cleanupFailed,
  quality,
  analysisFailed,
}

class SingleToneSessionOutcome {
  const SingleToneSessionOutcome._({
    this.retryReason,
    this.quality,
    this.evidence,
    this.deviation,
    required this.routeDecision,
  });

  /// SESSION-01 produces no score or success until VAD-01 + BENCH-01 pass and
  /// a reviewed decision connects CORE-01. Do not flip without that evidence.
  static const scoringEnabled = false;

  final SessionRetryReason? retryReason;
  final CaptureQualityReport? quality;
  final RecordingPitchEvidence? evidence;

  /// Representative observed Hz vs target, octave preserved. Diagnostic only.
  final PitchDeviation? deviation;
  final RouteDecision routeDecision;

  bool get needsRetry => retryReason != null;
}

/// Product single-tone attempt: reference → wait → answer window → quality
/// gate → unscored diagnostics or neutral retry. Capture never overlaps the
/// reference, the raw answer is deleted right after it is read (ADR-003) and
/// a cancelled attempt cannot publish late results.
class SingleToneSessionController extends ChangeNotifier {
  SingleToneSessionController({
    required this.backend,
    required this.worker,
    required this.targetHz,
    this.responseDelay = const Duration(milliseconds: 500),
    this.responseWindow = const Duration(seconds: 4),
    this.calibrationDuration = const Duration(seconds: 2),
    this.referenceDeadline = const Duration(seconds: 15),
    DateTime Function()? clock,
    this.calibration,
  }) : _now = clock ?? DateTime.now {
    if (!targetHz.isFinite || targetHz <= 0) {
      throw ArgumentError('Target must be a finite positive frequency');
    }
    if (responseWindow <= Duration.zero ||
        responseWindow > const Duration(seconds: 10) ||
        responseDelay.isNegative ||
        calibrationDuration < const Duration(milliseconds: 1) ||
        referenceDeadline <= Duration.zero) {
      throw ArgumentError('Invalid session timing');
    }
    if (backend is! AudioRecordingReader) {
      throw ArgumentError('Session backend must expose its recording PCM');
    }
    _interruptions = backend.interruptions.listen(
      (event) => _interrupt(
        invalidateCalibration: event == AudioLabInterruption.routeChanged,
      ),
      onError: (Object _) => _interrupt(),
    );
  }

  final AudioLabBackend backend;
  final RecordingPitchWorker worker;
  final double targetHz;
  final Duration responseDelay;
  final Duration responseWindow;
  final Duration calibrationDuration;
  final Duration referenceDeadline;
  final DateTime Function() _now;
  late final StreamSubscription<AudioLabInterruption> _interruptions;

  SingleToneSessionPhase phase = SingleToneSessionPhase.idle;
  NoiseFloorCalibration? calibration;
  SingleToneSessionOutcome? outcome;
  int _epoch = 0;
  Timer? _timer;
  Completer<void>? _wake;
  bool _workerBusy = false;
  bool _cancelling = false;
  bool _cleanupFailed = false;
  Future<void> _mediaTail = Future.value();
  Future<void>? _closing;

  bool get _closed => phase == SingleToneSessionPhase.closed;
  bool get canStart =>
      !_workerBusy &&
      !_cancelling &&
      !_cleanupFailed &&
      (phase == SingleToneSessionPhase.idle ||
          phase == SingleToneSessionPhase.finished);
  bool get canFinishResponse => phase == SingleToneSessionPhase.responding;

  bool _current(int epoch) => !_closed && epoch == _epoch;

  // Native commands can finish after cancellation. Cleanup must follow the
  // command that acquired the resource, not race it. Playback completion,
  // permission dialogs and DSP never hold this queue.
  Future<T> _media<T>(Future<T> Function() action) {
    final result = _mediaTail.then((_) => action());
    _mediaTail = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  Future<void> _checkRoute(int epoch, AudioRouteSnapshot expected) async {
    if (!_current(epoch)) return;
    final route = await _route();
    if (_current(epoch) && route.signature != expected.signature) {
      throw const _CaptureRouteChanged();
    }
  }

  Future<void> _startCapture(int epoch, AudioRouteSnapshot expected) =>
      _media(() async {
        // The permission dialog/reference may have changed the route without
        // delivering an interruption event. Check again before opening the mic.
        await _checkRoute(epoch, expected);
        if (_current(epoch)) await backend.startCapture();
      });

  Future<CapturedAudioSamples?> _finishCapture(
    int epoch,
    AudioRouteSnapshot startRoute,
  ) => _media(() async {
    if (!_current(epoch)) return null;
    final wav = await backend.stopCapture();
    if (!_current(epoch)) return null;
    final endRoute = await _route();
    if (!_current(epoch)) return null;
    if (endRoute.signature != startRoute.signature) {
      await backend.discardCapture();
      throw const _CaptureRouteChanged();
    }
    final pcm = await (backend as AudioRecordingReader).readRecording();
    if (!_current(epoch)) return null;
    await backend.discardCapture();
    if (pcm.sampleRateHz != wav.sampleRateHz ||
        pcm.samples.length != wav.sampleCount) {
      throw const FormatException('Capture metadata mismatch');
    }
    return pcm;
  });

  void _set(SingleToneSessionPhase next) {
    if (_closed) return;
    phase = next;
    notifyListeners();
  }

  Future<AudioRouteSnapshot> _route() async {
    final probe = backend;
    if (probe is! AudioRouteProbe) return const AudioRouteSnapshot.unknown();
    try {
      return await (probe as AudioRouteProbe).currentRoute();
    } catch (_) {
      return const AudioRouteSnapshot.unknown();
    }
  }

  /// Waits [duration] unless cancelled or woken early (finishResponse).
  Future<void> _sleep(Duration duration) {
    final wake = _wake = Completer<void>();
    _timer = Timer(duration, () {
      if (!wake.isCompleted) wake.complete();
    });
    return wake.future;
  }

  void _wakeUp() {
    _timer?.cancel();
    final wake = _wake;
    if (wake != null && !wake.isCompleted) wake.complete();
  }

  Future<void> _cleanup() async {
    try {
      await backend.stopPlayback();
    } finally {
      await backend.discardCapture();
    }
  }

  void _finish(int epoch, SingleToneSessionOutcome result) {
    if (epoch != _epoch || _closed) return;
    outcome = result;
    _set(SingleToneSessionPhase.finished);
  }

  SingleToneSessionOutcome _retry(
    SessionRetryReason reason,
    RouteDecision route, {
    CaptureQualityReport? quality,
  }) => SingleToneSessionOutcome._(
    retryReason: reason,
    routeDecision: route,
    quality: quality,
  );

  Future<bool> _permission(int epoch, RouteDecision route) async {
    if (!_current(epoch)) return false;
    final allowed = await backend.requestMicrophonePermission();
    if (epoch != _epoch || _closed) return false;
    if (!allowed) {
      _finish(epoch, _retry(SessionRetryReason.permissionDenied, route));
    }
    return allowed;
  }

  /// Records requested silence for the noise floor and deletes the clip.
  Future<void> calibrate() async {
    if (!canStart) return;
    final epoch = ++_epoch;
    outcome = null;
    calibration = null;
    _set(SingleToneSessionPhase.calibrating);
    final route = await _route();
    final decision = RoutePolicy.assess(route, CapturePurpose.pitchResponse);
    try {
      if (!await _permission(epoch, decision)) return;
      await _startCapture(epoch, route);
      if (epoch != _epoch || _closed) return;
      await _sleep(calibrationDuration);
      if (epoch != _epoch || _closed) return;
      final pcm = await _finishCapture(epoch, route);
      if (pcm == null || !_current(epoch)) return;
      calibration = NoiseFloorCalibrator.measure(
        samples: pcm.samples,
        sampleRateHz: pcm.sampleRateHz,
        route: route,
        measuredAt: _now(),
      );
      _set(SingleToneSessionPhase.idle);
    } on _CaptureRouteChanged {
      _rejectRouteChange(epoch);
    } catch (_) {
      if (!_current(epoch)) return;
      await _safeCleanup();
      _finish(
        epoch,
        _retry(_afterCleanup(SessionRetryReason.captureFailed), decision),
      );
    }
  }

  /// One attempt. Calibration must be usable for the current route/age; the
  /// sample-rate binding is re-checked by the quality gate after capture.
  Future<void> startAttempt() async {
    if (!canStart) return;
    final epoch = ++_epoch;
    outcome = null;
    _set(SingleToneSessionPhase.preparing);
    final route = await _route();
    if (epoch != _epoch || _closed) return;
    final decision = RoutePolicy.assess(route, CapturePurpose.pitchResponse);
    if (decision == RouteDecision.unsupported) {
      _finish(epoch, _retry(SessionRetryReason.routeUnsupported, decision));
      return;
    }
    final c = calibration;
    final calibrated =
        c != null &&
        c.isUsable &&
        c.stamp.stateFor(
              currentRoute: route,
              currentSampleRateHz: c.stamp.sampleRateHz,
              now: _now(),
            ) ==
            CalibrationState.valid;
    if (!calibrated) {
      _finish(epoch, _retry(SessionRetryReason.calibrationRequired, decision));
      return;
    }
    try {
      // Ask before the reference so a permission dialog never splits
      // listening from answering.
      if (!await _permission(epoch, decision)) return;
      final handle = await _media(() async {
        await _checkRoute(epoch, route);
        return _current(epoch) ? await backend.playReference() : null;
      });
      if (handle == null || !_current(epoch)) return;
      // Use the same cancellable timer as the response window, so an
      // interruption releases the wait without leaving a deadline running.
      final deadline = _sleep(referenceDeadline);
      final playback = Future.any<bool>([
        handle.completed.then((_) => true),
        deadline.then((_) => false),
      ]);
      _set(SingleToneSessionPhase.referencePlaying);
      final bool completed;
      try {
        completed = await playback;
      } finally {
        if (_current(epoch)) _wakeUp();
      }
      if (!_current(epoch)) return;
      if (!completed) {
        await _safeCleanup();
        _finish(
          epoch,
          _retry(_afterCleanup(SessionRetryReason.interrupted), decision),
        );
        return;
      }
      final delay = _sleep(responseDelay);
      _set(SingleToneSessionPhase.waiting);
      await delay;
      if (epoch != _epoch || _closed) return;
      await _startCapture(epoch, route);
      if (epoch != _epoch || _closed) return;
      final window = _sleep(responseWindow);
      _set(SingleToneSessionPhase.responding);
      await window;
      if (epoch != _epoch || _closed) return;
      _set(SingleToneSessionPhase.assessing);
      final pcm = await _finishCapture(epoch, route);
      if (pcm == null || !_current(epoch)) return;
      final quality = CaptureQualityAssessor.assess(
        samples: pcm.samples,
        sampleRateHz: pcm.sampleRateHz,
        route: route,
        now: _now(),
        calibration: c,
      );
      if (!quality.allowsAnalysis) {
        _finish(
          epoch,
          _retry(SessionRetryReason.quality, decision, quality: quality),
        );
        return;
      }
      _set(SingleToneSessionPhase.analyzing);
      await _analyze(epoch, pcm, quality, decision);
    } on _CaptureRouteChanged {
      _rejectRouteChange(epoch);
    } catch (_) {
      if (!_current(epoch)) return;
      await _safeCleanup();
      _finish(
        epoch,
        _retry(_afterCleanup(SessionRetryReason.captureFailed), decision),
      );
    }
  }

  void _rejectRouteChange(int epoch) {
    if (!_current(epoch)) return;
    calibration = null;
    _finish(
      epoch,
      _retry(SessionRetryReason.interrupted, RouteDecision.unverified),
    );
  }

  Future<void> _analyze(
    int epoch,
    CapturedAudioSamples pcm,
    CaptureQualityReport quality,
    RouteDecision decision,
  ) async {
    // Phase listeners can synchronously cancel before the worker is invoked.
    if (epoch != _epoch || _closed) return;
    _workerBusy = true;
    try {
      final evidence = await worker.analyze(
        samples: pcm.samples,
        sampleRateHz: pcm.sampleRateHz,
        source: pcm.source,
      );
      if (!_current(epoch)) return;
      if (evidence.provenance.source != pcm.source ||
          evidence.sampleRateHz != pcm.sampleRateHz ||
          evidence.sampleCount != pcm.samples.length) {
        _finish(
          epoch,
          _retry(SessionRetryReason.analysisFailed, decision, quality: quality),
        );
        return;
      }
      final hz = evidence.representativeFrequencyHz;
      _finish(
        epoch,
        SingleToneSessionOutcome._(
          quality: quality,
          evidence: evidence,
          deviation: hz == null
              ? null
              : PitchDeviation(detectedHz: hz, targetHz: targetHz),
          routeDecision: decision,
        ),
      );
    } catch (_) {
      _finish(
        epoch,
        _retry(SessionRetryReason.analysisFailed, decision, quality: quality),
      );
    } finally {
      _workerBusy = false;
      if (!_closed) notifyListeners();
    }
  }

  /// Ends the answer window early; the recording is assessed as usual.
  void finishResponse() {
    if (phase == SingleToneSessionPhase.responding) _wakeUp();
  }

  Future<void> _safeCleanup() async {
    try {
      await _media(_cleanup);
    } catch (_) {
      // Ownership is uncertain. Require a new controller rather than
      // opening another microphone or player on this backend.
      _cleanupFailed = true;
      calibration = null;
    }
  }

  SessionRetryReason _afterCleanup(SessionRetryReason fallback) =>
      _cleanupFailed ? SessionRetryReason.cleanupFailed : fallback;

  void _interrupt({bool invalidateCalibration = false}) {
    if (_closed) return;
    final invalidated = invalidateCalibration && calibration != null;
    if (invalidated) calibration = null;
    final active = const {
      SingleToneSessionPhase.calibrating,
      SingleToneSessionPhase.preparing,
      SingleToneSessionPhase.referencePlaying,
      SingleToneSessionPhase.waiting,
      SingleToneSessionPhase.responding,
      SingleToneSessionPhase.assessing,
      SingleToneSessionPhase.analyzing,
    }.contains(phase);
    if (!active) {
      if (invalidated) notifyListeners();
      return;
    }
    final epoch = ++_epoch;
    _cancelAnalysis();
    _wakeUp();
    outcome = null;
    unawaited(
      _safeCleanup().then((_) {
        if (epoch != _epoch || _closed) return;
        _cancelling = false;
        outcome = _retry(
          _afterCleanup(SessionRetryReason.interrupted),
          RouteDecision.unverified,
        );
        _set(SingleToneSessionPhase.finished);
      }),
    );
  }

  void _cancelAnalysis() {
    final activeWorker = worker;
    if (_workerBusy && activeWorker is CancellableRecordingPitchWorker) {
      activeWorker.cancelActiveAnalysis();
    }
  }

  /// User cancel: stops audio and analysis, deletes capture, returns to idle.
  Future<void> cancel() async {
    if (_closed || _cleanupFailed) return;
    final epoch = ++_epoch;
    _cancelling = true;
    _cancelAnalysis();
    _wakeUp();
    outcome = null;
    await _safeCleanup();
    if (!_current(epoch)) return;
    _cancelling = false;
    if (_cleanupFailed) {
      _finish(
        epoch,
        _retry(SessionRetryReason.cleanupFailed, RouteDecision.unverified),
      );
    } else {
      _set(SingleToneSessionPhase.idle);
    }
  }

  Future<void> close() {
    if (_closing case final closing?) return closing;
    ++_epoch;
    _cancelAnalysis();
    _wakeUp();
    phase = SingleToneSessionPhase.closed;
    return _closing = _media(() async {
      try {
        await _interruptions.cancel();
      } finally {
        await backend.close();
      }
    });
  }

  @override
  void dispose() {
    unawaited(
      close().catchError((Object _) {
        debugPrint('Session cleanup failed; retry device resource check.');
      }),
    );
    super.dispose();
  }
}
