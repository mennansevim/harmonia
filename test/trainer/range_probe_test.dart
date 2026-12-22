import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';
import 'package:resonia/trainer/koro/range_test.dart';

import '../support/fake_audio_lab_backend.dart';

void main() {
  test(
    'cancelling a pending start discards after the native start settles',
    () {
      fakeAsync((time) {
        final backend = FakeAudioLabBackend()..startGate = Completer<void>();
        final probe = MicRangeProbe(backend: backend);
        Object? failure;
        probe
            .record(const Duration(seconds: 3))
            .then<void>(
              (_) => fail('Cancelled take must not return a result'),
              onError: (Object error) => failure = error,
            );
        time.flushMicrotasks();
        expect(backend.calls, ['start']);
        var cancelled = false;
        unawaited(probe.cancel().then((_) => cancelled = true));
        time.flushMicrotasks();
        expect(cancelled, isFalse);
        expect(backend.calls, ['start']);
        backend.startGate!.complete();
        time.flushMicrotasks();
        expect(failure, isA<StateError>());
        expect(cancelled, isTrue);
        expect(backend.calls, ['start', 'discard']);
        expect(backend.capturing, isFalse);
        unawaited(probe.close());
        time.flushMicrotasks();
        expect(backend.calls.last, 'close');
      });
    },
  );

  test('close cancels a recording timer without reading a partial take', () {
    fakeAsync((time) {
      final backend = FakeAudioLabBackend();
      final probe = MicRangeProbe(backend: backend);
      probe.record(const Duration(seconds: 3)).ignore();
      time.flushMicrotasks();
      expect(backend.capturing, isTrue);
      final close = probe.close();
      expect(probe.close(), same(close));
      time.flushMicrotasks();
      expect(backend.calls, ['start', 'discard', 'close']);
      time.elapse(const Duration(seconds: 4));
      expect(backend.calls, ['start', 'discard', 'close']);
    });
  });

  test('a failed PCM read still discards its recording', () async {
    final backend = FakeAudioLabBackend()..readFailure = StateError('Read');
    final probe = MicRangeProbe(backend: backend);
    await expectLater(probe.record(Duration.zero), throwsStateError);
    expect(backend.calls, ['start', 'stop', 'read', 'discard']);
    await probe.close();
  });

  test('mismatched PCM dimensions are rejected and discarded', () async {
    final backend = FakeAudioLabBackend()..recordedSamples = [0.0];
    final probe = MicRangeProbe(backend: backend);
    await expectLater(probe.record(Duration.zero), throwsFormatException);
    expect(backend.calls, ['start', 'stop', 'read', 'discard']);
    await probe.close();
  });

  for (final loseProbe in [false, true]) {
    test(
      'closing route mismatch discards without PCM read (missing: $loseProbe)',
      () {
        fakeAsync((time) {
          final backend = FakeRoutedAudioLabBackend();
          final probe = MicRangeProbe(backend: backend);
          Object? failure;
          probe
              .record(const Duration(seconds: 3))
              .then<void>(
                (_) => fail('Changed route must not return a pitch'),
                onError: (Object error) => failure = error,
              );
          time.flushMicrotasks();
          expect(backend.calls, ['route', 'start']);
          if (loseProbe) {
            backend.routeFailure = StateError('Route unavailable');
          } else {
            backend.route = const AudioRouteSnapshot(
              input: AudioRouteKind.builtIn,
              output: AudioRouteKind.bluetooth,
            );
          }
          time.elapse(const Duration(seconds: 3));
          expect(failure, isA<RangeCaptureRouteChanged>());
          expect(backend.calls, ['route', 'start', 'stop', 'route', 'discard']);
          expect(backend.capturing, isFalse);
          unawaited(probe.close());
          time.flushMicrotasks();
        });
      },
    );
  }

  test(
    'cleanup failure blocks another take, but close still releases',
    () async {
      final backend = FakeAudioLabBackend()..cleanupFails = true;
      final probe = MicRangeProbe(backend: backend);
      await expectLater(probe.record(Duration.zero), throwsStateError);
      await expectLater(probe.record(Duration.zero), throwsStateError);
      expect(backend.calls.where((call) => call == 'start'), hasLength(1));
      await expectLater(probe.close(), throwsStateError);
      expect(backend.calls.last, 'close');
    },
  );

  test('a changed route between takes requires a new range session', () async {
    final backend = FakeRoutedAudioLabBackend()
      ..nextClip(List.filled(16000, 0.0));
    final probe = MicRangeProbe(backend: backend);
    expect(await probe.requestPermission(), isTrue);
    final first = await probe.record(Duration.zero);
    expect(first.hz, isNull, reason: 'intentional synthetic silence');
    backend.calls.clear();
    backend.route = const AudioRouteSnapshot(
      input: AudioRouteKind.builtIn,
      output: AudioRouteKind.bluetooth,
    );
    await expectLater(
      probe.record(Duration.zero),
      throwsA(isA<RangeCaptureRouteChanged>()),
    );
    expect(backend.calls, ['route', 'discard']);
    // A fresh explicit start may establish another route, not inherit it.
    expect(await probe.requestPermission(), isTrue);
    backend.calls.clear();
    final restarted = await probe.record(Duration.zero);
    expect(restarted.hz, isNull);
    expect(backend.calls, [
      'route',
      'start',
      'stop',
      'route',
      'read',
      'discard',
    ]);
    await probe.close();
  });

  test(
    'changed sample rate requires a new range session before PCM read',
    () async {
      final backend = FakeRoutedAudioLabBackend()
        ..nextClip(List.filled(16000, 0.0));
      final probe = MicRangeProbe(backend: backend);
      await probe.requestPermission();
      await probe.record(Duration.zero);
      backend.nextClip(List.filled(48000, 0.0), sampleRateHz: 48000);
      backend.calls.clear();
      await expectLater(probe.record(Duration.zero), throwsFormatException);
      expect(backend.calls, ['route', 'start', 'stop', 'route', 'discard']);
      await probe.requestPermission();
      final fresh = await probe.record(Duration.zero);
      expect(fresh.hz, isNull);
      await probe.close();
    },
  );

  test(
    'a change in PCM origin cannot mix evidence in the same range',
    () async {
      final backend = FakeRoutedAudioLabBackend()
        ..nextClip(List.filled(16000, 0.0), source: MeasurementSource.mock);
      final probe = MicRangeProbe(backend: backend);
      await probe.record(Duration.zero);
      backend.capturedSource = MeasurementSource.microphone;
      backend.calls.clear();
      await expectLater(probe.record(Duration.zero), throwsFormatException);
      expect(backend.calls.last, 'discard');
      await probe.close();
    },
  );

  for (final invalid in [double.nan, double.infinity, 1.01]) {
    test(
      'invalid PCM $invalid is a technical failure and is discarded',
      () async {
        final samples = List<double>.filled(16000, 0)..[100] = invalid;
        final backend = FakeRoutedAudioLabBackend()..nextClip(samples);
        final probe = MicRangeProbe(backend: backend);
        await expectLater(probe.record(Duration.zero), throwsFormatException);
        expect(backend.calls.last, 'discard');
        await probe.close();
      },
    );
  }

  for (final sampleRate in [16000, 96000]) {
    test(
      'empty or unsupported-rate PCM is rejected before read ($sampleRate)',
      () async {
        final backend = FakeRoutedAudioLabBackend()
          ..nextClip(
            List.filled(sampleRate == 16000 ? 0 : 96000, 0.0),
            sampleRateHz: sampleRate,
          );
        final probe = MicRangeProbe(backend: backend);
        await expectLater(probe.record(Duration.zero), throwsFormatException);
        expect(backend.calls, ['route', 'start', 'stop', 'route', 'discard']);
        await probe.close();
      },
    );
  }
}
