import 'dart:async';
import 'dart:math' as math;

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/single_tone_session.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/domain/audio/recording_pitch_analyzer.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';

import '../support/fake_audio_lab_backend.dart';
import '../support/fake_recording_pitch_worker.dart';

const _rate = 16000;
const _c4 = 261.63;

List<double> _noise(double seconds, {double rms = 0.001, int seed = 5}) {
  var state = seed;
  final amp = rms * math.sqrt(3);
  return List.generate((seconds * _rate).round(), (_) {
    state = (state * 1103515245 + 12345) & 0x7fffffff;
    return amp * (state / 0x7fffffff * 2 - 1);
  });
}

List<double> _tone(double seconds, double hz) => List.generate(
  (seconds * _rate).round(),
  (i) => 0.2 * math.sin(2 * math.pi * hz * i / _rate),
);

List<double> _answer(double hz) => [..._noise(0.3), ..._tone(1.2, hz)];

Future<void> _settle([int ms = 30]) =>
    Future<void>.delayed(Duration(milliseconds: ms));

class _CancellableWorker extends FakeRecordingPitchWorker
    implements CancellableRecordingPitchWorker {
  int cancellations = 0;

  @override
  void cancelActiveAnalysis() {
    cancellations++;
    final pending = gate;
    gate = null;
    pending?.completeError(const RecordingPitchAnalysisCancelled());
  }
}

void main() {
  late FakeRoutedAudioLabBackend backend;
  late FakeRecordingPitchWorker worker;
  late SingleToneSessionController session;
  var now = DateTime.utc(2026, 10, 11, 12);

  SingleToneSessionController build({
    Duration window = const Duration(milliseconds: 5),
  }) => SingleToneSessionController(
    backend: backend,
    worker: worker,
    targetHz: _c4,
    responseDelay: const Duration(milliseconds: 1),
    responseWindow: window,
    calibrationDuration: const Duration(milliseconds: 1),
    clock: () => now,
  );

  setUp(() {
    now = DateTime.utc(2026, 10, 11, 12);
    backend = FakeRoutedAudioLabBackend();
    worker = FakeRecordingPitchWorker();
    session = build();
  });
  tearDown(() async {
    await session.close();
    session.dispose();
  });

  Future<void> calibrate() async {
    backend.nextClip(_noise(2));
    await session.calibrate();
    expect(session.calibration!.isUsable, isTrue);
    expect(session.phase, SingleToneSessionPhase.idle);
  }

  Future<SingleToneSessionOutcome> attempt(List<double> answer) async {
    backend.nextClip(answer);
    final run = session.startAttempt();
    await _settle(5);
    backend.playbackEnd.complete();
    await run;
    return session.outcome!;
  }

  test('without calibration nothing plays or records', () async {
    await session.startAttempt();
    expect(
      session.outcome!.retryReason,
      SessionRetryReason.calibrationRequired,
    );
    expect(backend.calls, isNot(contains('permission')));
    expect(backend.calls, isNot(contains('reference')));
    expect(SingleToneSessionOutcome.scoringEnabled, isFalse);
  });

  test(
    'idle route event requires calibration even on the same signature',
    () async {
      await calibrate();
      final route = backend.route.signature;
      var updates = 0;
      session.addListener(() => updates++);
      backend.calls.clear();

      backend.events.add(AudioLabInterruption.routeChanged);
      expect(backend.route.signature, route);
      expect(session.phase, SingleToneSessionPhase.idle);
      expect(session.calibration, isNull);
      expect(updates, 1);
      expect(backend.calls, isEmpty);

      await session.startAttempt();
      expect(
        session.outcome!.retryReason,
        SessionRetryReason.calibrationRequired,
      );
      expect(backend.calls, isNot(contains('reference')));
      expect(backend.calls, isNot(contains('start')));
      expect(worker.calls, 0);
    },
  );

  test('capture opens only after the reference ends; raw answer deleted '
      'before analysis', () async {
    await calibrate();
    backend.calls.clear();
    worker.gate = Completer();
    backend.nextClip(_answer(_c4));
    final run = session.startAttempt();
    await _settle(5);
    expect(session.phase, SingleToneSessionPhase.referencePlaying);
    expect(backend.calls, isNot(contains('start')));
    backend.playbackEnd.complete();
    await _settle();
    expect(session.phase, SingleToneSessionPhase.analyzing);
    final order = backend.calls;
    expect(
      order.sublist(order.indexOf('reference')),
      containsAllInOrder(['reference', 'start', 'stop', 'read', 'discard']),
    );
    expect(order.last, 'discard');
    worker.gate!.complete(
      RecordingPitchAnalyzer().analyze(
        samples: _answer(_c4),
        sampleRateHz: _rate,
        source: MeasurementSource.mock,
      ),
    );
    await run;
    final o = session.outcome!;
    expect(o.needsRetry, isFalse);
    expect(o.quality!.status, CaptureQualityStatus.usable);
    expect(o.deviation!.absoluteCents.abs(), lessThan(20));
  });

  test(
    'wrong octave keeps its octave offset; nothing is marked success',
    () async {
      await calibrate();
      final o = await attempt(_answer(_c4 / 2));
      expect(o.needsRetry, isFalse);
      expect(o.deviation!.octaveOffset, -1);
      expect(o.deviation!.absoluteCents, closeTo(-1200, 20));
    },
  );

  test('silent answer is a neutral quality retry; worker never runs', () async {
    await calibrate();
    final o = await attempt(_noise(1.5));
    expect(o.retryReason, SessionRetryReason.quality);
    expect(o.quality!.status, CaptureQualityStatus.insufficientActivity);
    expect(o.evidence, isNull);
    expect(worker.calls, 0);
    expect(backend.calls.last, 'discard');
  });

  test('loudspeaker: immediate energy is a suspected reference tail', () async {
    backend.route = const AudioRouteSnapshot(
      input: AudioRouteKind.builtIn,
      output: AudioRouteKind.builtIn,
    );
    await calibrate();
    final o = await attempt(_tone(1.5, _c4));
    expect(o.routeDecision, RouteDecision.sequentialOnly);
    expect(o.quality!.status, CaptureQualityStatus.suspectedReferenceTail);
    expect(worker.calls, 0);
  });

  test(
    'route change or expiry after calibration requires recalibration',
    () async {
      await calibrate();
      backend.route = const AudioRouteSnapshot(
        input: AudioRouteKind.builtIn,
        output: AudioRouteKind.bluetooth,
      );
      await session.startAttempt();
      expect(
        session.outcome!.retryReason,
        SessionRetryReason.calibrationRequired,
      );
      backend.route = const AudioRouteSnapshot(
        input: AudioRouteKind.builtIn,
        output: AudioRouteKind.wired,
      );
      now = now.add(const Duration(minutes: 31));
      await session.startAttempt();
      expect(
        session.outcome!.retryReason,
        SessionRetryReason.calibrationRequired,
      );
    },
  );

  for (final calibrating in [true, false]) {
    test(
      'silent route drift during permission (calibrating=$calibrating)',
      () async {
        if (!calibrating) await calibrate();
        backend.calls.clear();
        backend.permissionGate = Completer<bool>();
        backend.permissionStarted = Completer<void>();
        final run = calibrating ? session.calibrate() : session.startAttempt();
        await backend.permissionStarted!.future;
        backend.route = const AudioRouteSnapshot(
          input: AudioRouteKind.builtIn,
          output: AudioRouteKind.bluetooth,
        );
        backend.permissionGate!.complete(true);
        await run;
        expect(session.outcome?.retryReason, SessionRetryReason.interrupted);
        expect(session.calibration, isNull);
        expect(backend.calls, isNot(contains('reference')));
        expect(backend.calls, isNot(contains('start')));
        expect(worker.calls, 0);
      },
    );
  }

  for (final unavailable in [false, true]) {
    test(
      'silent route drift after reference (probe unavailable=$unavailable)',
      () async {
        await calibrate();
        backend.calls.clear();
        session.addListener(() {
          if (session.phase == SingleToneSessionPhase.waiting) {
            if (unavailable) {
              backend.routeFailure = StateError('route unavailable');
            } else {
              backend.route = const AudioRouteSnapshot(
                input: AudioRouteKind.builtIn,
                output: AudioRouteKind.bluetooth,
              );
            }
          }
        });
        backend.playbackEnd.complete();
        await session.startAttempt();
        expect(session.outcome?.retryReason, SessionRetryReason.interrupted);
        expect(session.calibration, isNull);
        expect(backend.calls, contains('reference'));
        expect(backend.calls, isNot(contains('start')));
        expect(worker.calls, 0);
      },
    );
  }

  test('silent route drift at capture end invalidates the result', () async {
    await calibrate();
    backend.calls.clear();
    session.addListener(() {
      if (session.phase == SingleToneSessionPhase.assessing) {
        backend.route = const AudioRouteSnapshot(
          input: AudioRouteKind.builtIn,
          output: AudioRouteKind.bluetooth,
        );
      }
    });
    final result = await attempt(_answer(_c4));
    expect(result.retryReason, SessionRetryReason.interrupted);
    expect(session.calibration, isNull);
    expect(result.evidence, isNull);
    expect(worker.calls, 0);
    expect(backend.calls, isNot(contains('read')));
    expect(backend.calls.last, 'discard');
  });

  test(
    'calibration is discarded if its closing route becomes unknown',
    () async {
      backend.nextClip(_noise(2));
      final stopped = backend.stopGate = Completer<CapturedAudio>();
      final run = session.calibrate();
      await _settle();
      expect(backend.calls, contains('stop'));
      backend.routeFailure = StateError('route probe unavailable');
      stopped.complete(backend.captured);
      await run;
      expect(session.calibration, isNull);
      expect(session.outcome?.retryReason, SessionRetryReason.interrupted);
      expect(backend.calls, isNot(contains('read')));
      expect(backend.calls.last, 'discard');
    },
  );

  test('sample-rate change is caught by the quality gate', () async {
    await calibrate();
    backend.nextClip(
      List.generate(
        48000,
        (i) => 0.2 * math.sin(2 * math.pi * _c4 * i / 48000),
      ),
      sampleRateHz: 48000,
    );
    final run = session.startAttempt();
    await _settle(5);
    backend.playbackEnd.complete();
    await run;
    final o = session.outcome!;
    expect(o.retryReason, SessionRetryReason.quality);
    expect(o.quality!.calibrationState, CalibrationState.sampleRateChanged);
    expect(o.quality!.status, CaptureQualityStatus.calibrationRequired);
    expect(worker.calls, 0);
  });

  test('permission denial stops before the reference plays', () async {
    await calibrate();
    backend.calls.clear();
    backend.permission = false;
    await session.startAttempt();
    expect(session.outcome!.retryReason, SessionRetryReason.permissionDenied);
    expect(backend.calls, isNot(contains('reference')));
  });

  test(
    'cancel during a reference that never completes returns to idle',
    () async {
      await calibrate();
      backend.calls.clear();
      final run = session.startAttempt();
      await _settle(5);
      expect(session.phase, SingleToneSessionPhase.referencePlaying);
      await session.cancel();
      await run;
      expect(session.phase, SingleToneSessionPhase.idle);
      expect(session.outcome, isNull);
      expect(backend.calls, isNot(contains('start')));
      expect(backend.calls, containsAllInOrder(['stopPlayback', 'discard']));
    },
  );

  test(
    'missing reference completion ends in a neutral retry without capture',
    () {
      fakeAsync((time) {
        final audio = FakeRoutedAudioLabBackend()..nextClip(_noise(2));
        final pitch = FakeRecordingPitchWorker();
        final tone = SingleToneSessionController(
          backend: audio,
          worker: pitch,
          targetHz: _c4,
          calibrationDuration: const Duration(milliseconds: 1),
        );
        unawaited(tone.calibrate());
        time.elapse(const Duration(milliseconds: 1));
        expect(tone.calibration?.isUsable, isTrue);
        audio.calls.clear();

        unawaited(tone.startAttempt());
        time.elapse(const Duration(seconds: 14));
        expect(tone.phase, SingleToneSessionPhase.referencePlaying);
        time.elapse(const Duration(seconds: 1));
        expect(tone.outcome?.retryReason, SessionRetryReason.interrupted);
        expect(tone.outcome?.evidence, isNull);
        expect(
          audio.calls,
          containsAllInOrder(['reference', 'stopPlayback', 'discard']),
        );
        expect(audio.calls, isNot(contains('start')));
        expect(pitch.calls, 0);

        final staleEnd = audio.playbackEnd;
        audio.playbackEnd = Completer();
        unawaited(tone.startAttempt());
        time.flushMicrotasks();
        staleEnd.complete();
        time.elapse(const Duration(seconds: 1));
        expect(tone.phase, SingleToneSessionPhase.referencePlaying);
        expect(audio.calls, isNot(contains('start')));
        tone.dispose();
        time.flushMicrotasks();
      });
    },
  );

  test('rejected reference completion never opens the response mic', () async {
    await calibrate();
    backend.calls.clear();
    final run = session.startAttempt();
    await Future<void>.delayed(Duration.zero);
    expect(session.phase, SingleToneSessionPhase.referencePlaying);
    backend.playbackEnd.completeError(StateError('Playback did not end'));
    await run;
    expect(session.outcome?.needsRetry, isTrue);
    expect(session.outcome?.evidence, isNull);
    expect(backend.calls, containsAllInOrder(['reference', 'stopPlayback']));
    expect(backend.calls, isNot(contains('start')));
    expect(worker.calls, 0);
  });

  test('interruption while answering discards and reports neutrally', () async {
    final s = build(window: const Duration(seconds: 5));
    backend.nextClip(_noise(2));
    await s.calibrate();
    backend.nextClip(_answer(_c4));
    final run = s.startAttempt();
    await _settle(5);
    backend.playbackEnd.complete();
    await _settle();
    expect(s.phase, SingleToneSessionPhase.responding);
    backend.events.add(AudioLabInterruption.routeChanged);
    await run;
    await _settle();
    expect(s.outcome!.retryReason, SessionRetryReason.interrupted);
    expect(s.calibration, isNull);
    expect(backend.capturing, isFalse);
    expect(worker.calls, 0);
    await s.close();
    s.dispose();
  });

  test('cancel queues discard behind a pending native capture start', () async {
    await calibrate();
    backend.calls.clear();
    backend.nextClip(_answer(_c4));
    final gate = backend.startGate = Completer<void>();
    final run = session.startAttempt();
    await _settle(5);
    backend.playbackEnd.complete();
    await _settle();
    expect(backend.calls, contains('start'));
    final cancel = session.cancel();
    try {
      await _settle(0);
      expect(backend.calls, isNot(contains('discard')));
      expect(session.canStart, isFalse);
    } finally {
      gate.complete();
    }
    await cancel;
    await run;
    expect(backend.calls, containsAllInOrder(['start', 'discard']));
    expect(backend.capturing, isFalse);
    expect(session.canStart, isTrue);
    expect(worker.calls, 0);
  });

  test('close waits for an active read and never analyzes late PCM', () async {
    await calibrate();
    backend.calls.clear();
    backend.nextClip(_answer(_c4));
    final gate = backend.readGate = Completer<CapturedAudioSamples>();
    final run = session.startAttempt();
    await _settle(5);
    backend.playbackEnd.complete();
    await _settle();
    expect(backend.calls, contains('read'));
    final closing = session.close();
    try {
      expect(session.close(), same(closing));
      await _settle(0);
      expect(backend.calls, isNot(contains('close')));
    } finally {
      gate.complete(
        CapturedAudioSamples(
          sampleRateHz: _rate,
          samples: _answer(_c4),
          source: MeasurementSource.mock,
        ),
      );
    }
    await closing;
    await run;
    expect(backend.calls, containsAllInOrder(['read', 'close']));
    expect(session.outcome, isNull);
    expect(worker.calls, 0);
  });

  test(
    'synchronous cancel on reference notification wakes playback wait',
    () async {
      await calibrate();
      Future<void>? cancelling;
      session.addListener(() {
        if (session.phase == SingleToneSessionPhase.referencePlaying) {
          cancelling = session.cancel();
        }
      });
      await session.startAttempt().timeout(const Duration(seconds: 2));
      await cancelling;
      expect(backend.playbackEnd.isCompleted, isFalse);
      expect(session.phase, SingleToneSessionPhase.idle);
      expect(session.outcome, isNull);
    },
  );

  test('finishResponse ends the answer window early', () async {
    final s = build(window: const Duration(seconds: 9));
    backend.nextClip(_noise(2));
    await s.calibrate();
    backend.nextClip(_answer(_c4));
    final run = s.startAttempt();
    await _settle(5);
    backend.playbackEnd.complete();
    await _settle();
    expect(s.canFinishResponse, isTrue);
    s.finishResponse();
    await run.timeout(const Duration(seconds: 1));
    expect(s.outcome!.needsRetry, isFalse);
    await s.close();
    s.dispose();
  });

  test('late worker result after interruption cannot publish', () async {
    await calibrate();
    worker.gate = Completer();
    backend.nextClip(_answer(_c4));
    final run = session.startAttempt();
    await _settle(5);
    backend.playbackEnd.complete();
    await _settle();
    expect(session.phase, SingleToneSessionPhase.analyzing);
    backend.events.add(AudioLabInterruption.audioFocusLost);
    await _settle();
    expect(session.outcome!.retryReason, SessionRetryReason.interrupted);
    expect(session.canStart, isFalse, reason: 'bounded worker still busy');
    worker.gate!.complete(
      RecordingPitchAnalyzer().analyze(
        samples: _answer(_c4),
        sampleRateHz: _rate,
      ),
    );
    await run;
    expect(session.outcome!.retryReason, SessionRetryReason.interrupted);
    expect(session.outcome!.evidence, isNull);
    expect(session.canStart, isTrue);
  });

  for (final exit in ['cancel', 'interrupt', 'close']) {
    test('$exit settles running DSP without a failure outcome', () async {
      await session.close();
      session.dispose();
      backend = FakeRoutedAudioLabBackend();
      final cancellable = _CancellableWorker()..gate = Completer();
      worker = cancellable;
      session = build();
      await calibrate();
      final started = Completer<void>();
      void onPhase() {
        if (session.phase == SingleToneSessionPhase.analyzing &&
            !started.isCompleted) {
          started.complete();
        }
      }

      session.addListener(onPhase);
      backend.nextClip(_answer(_c4));
      final run = session.startAttempt();
      await _settle(5);
      backend.playbackEnd.complete();
      await started.future.timeout(const Duration(seconds: 2));
      session.removeListener(onPhase);
      expect(cancellable.calls, 1);
      switch (exit) {
        case 'cancel':
          await session.cancel();
        case 'interrupt':
          backend.events.add(AudioLabInterruption.audioFocusLost);
        case 'close':
          await session.close();
      }
      await run.timeout(const Duration(seconds: 2));
      await _settle(0);
      expect(cancellable.cancellations, 1);
      if (exit == 'interrupt') {
        expect(session.outcome?.retryReason, SessionRetryReason.interrupted);
      } else {
        expect(session.outcome, isNull);
        expect(
          session.phase,
          exit == 'close'
              ? SingleToneSessionPhase.closed
              : SingleToneSessionPhase.idle,
        );
      }
      if (exit != 'close') {
        expect(session.canStart, isTrue);
        backend.playbackEnd = Completer<void>();
        expect((await attempt(_answer(_c4))).evidence, isNotNull);
      }
    });
  }

  test('cancel from analyzing phase listener never starts DSP', () async {
    await calibrate();
    Future<void>? cancellation;
    session.addListener(() {
      if (session.phase == SingleToneSessionPhase.analyzing &&
          cancellation == null) {
        cancellation = session.cancel();
      }
    });
    backend.nextClip(_answer(_c4));
    final run = session.startAttempt();
    await _settle(5);
    backend.playbackEnd.complete();
    await run;
    await cancellation;
    expect(worker.calls, 0);
    expect(session.outcome, isNull);
    expect(session.canStart, isTrue);
  });

  test('worker failure is an analysis retry, not a score', () async {
    await calibrate();
    worker.failure = StateError('isolate died');
    final o = await attempt(_answer(_c4));
    expect(o.retryReason, SessionRetryReason.analysisFailed);
    expect(o.quality!.allowsAnalysis, isTrue);
  });

  for (final (label, rate, seconds, source) in [
    ('source', _rate, 1.5, MeasurementSource.microphone),
    ('rate', _rate * 2, 1.5, MeasurementSource.mock),
    ('sample count', _rate, 1.0, MeasurementSource.mock),
  ]) {
    test('mismatched worker $label never becomes a deviation', () async {
      await calibrate();
      worker.gate = Completer()
        ..complete(
          RecordingPitchAnalyzer().analyze(
            samples: _tone(seconds, _c4),
            sampleRateHz: rate,
            source: source,
          ),
        );
      final rejected = await attempt(_answer(_c4));
      expect(rejected.retryReason, SessionRetryReason.analysisFailed);
      expect(rejected.quality!.allowsAnalysis, isTrue);
      expect(rejected.evidence, isNull);
      expect(rejected.deviation, isNull);
      expect(session.canStart, isTrue);

      worker.gate = null;
      backend.playbackEnd = Completer<void>();
      final retried = await attempt(_answer(_c4));
      expect(retried.needsRetry, isFalse);
      expect(retried.evidence!.provenance.source, MeasurementSource.mock);
      expect(retried.deviation, isNotNull);
    });
  }

  test('idle cancellation blocks a new attempt until cleanup', () async {
    await calibrate();
    backend.calls.clear();
    final cancelling = session.cancel();
    expect(session.canStart, isFalse);
    await session.startAttempt().timeout(const Duration(seconds: 2));
    await cancelling;
    expect(backend.calls, ['stopPlayback', 'discard']);
    expect(session.canStart, isTrue);
  });

  test('metadata mismatch or capture error fails closed', () async {
    await calibrate();
    backend.stopFailure = const FormatException('bad wav');
    final o = await attempt(_answer(_c4));
    expect(o.retryReason, SessionRetryReason.captureFailed);
    expect(backend.capturing, isFalse);
  });

  for (final exit in ['cancel', 'interrupt', 'capture error']) {
    test('$exit with failed cleanup locks the audio session', () async {
      await calibrate();
      backend.nextClip(_answer(_c4));
      backend.cleanupFails = true;
      final playing = Completer<void>();
      session.addListener(() {
        if (session.phase == SingleToneSessionPhase.referencePlaying &&
            !playing.isCompleted) {
          playing.complete();
        }
      });
      final run = session.startAttempt();
      await playing.future;
      switch (exit) {
        case 'cancel':
          await session.cancel();
        case 'interrupt':
          backend.events.add(AudioLabInterruption.routeChanged);
          await _settle();
        case 'capture error':
          backend.playbackEnd.complete();
      }
      await run;
      expect(session.phase, SingleToneSessionPhase.finished);
      expect(session.outcome?.retryReason, SessionRetryReason.cleanupFailed);
      expect(session.outcome?.evidence, isNull);
      expect(session.calibration, isNull);
      expect(worker.calls, 0);
      expect(session.canStart, isFalse);

      // Even if the fake backend later recovers, this controller has
      // uncertain resource ownership and cannot open a second capture.
      backend.cleanupFails = false;
      backend.calls.clear();
      await session.cancel();
      await session.calibrate();
      await session.startAttempt();
      expect(backend.calls, isEmpty);
      expect(session.outcome?.retryReason, SessionRetryReason.cleanupFailed);
    });
  }

  test('constructor rejects non-reader backends and bad targets', () {
    expect(
      () => SingleToneSessionController(
        backend: _NoReader(),
        worker: worker,
        targetHz: _c4,
      ),
      throwsArgumentError,
    );
    expect(
      () => SingleToneSessionController(
        backend: FakeAudioLabBackend(),
        worker: worker,
        targetHz: double.nan,
      ),
      throwsArgumentError,
    );
  });
}

class _NoReader implements AudioLabBackend {
  @override
  Stream<AudioLabInterruption> get interruptions => const Stream.empty();
  @override
  Future<void> close() async {}
  @override
  Future<void> discardCapture() async {}
  @override
  Future<PlaybackHandle> playRecording() async =>
      PlaybackHandle(Future.value());
  @override
  Future<PlaybackHandle> playReference() async =>
      PlaybackHandle(Future.value());
  @override
  Future<bool> requestMicrophonePermission() async => true;
  @override
  Future<void> startCapture() async {}
  @override
  Future<CapturedAudio> stopCapture() async =>
      CapturedAudio(sampleRateHz: _rate, sampleCount: _rate);
  @override
  Future<void> stopPlayback() async {}
}
