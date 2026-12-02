import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/domain/audio/latency_estimator.dart';
import 'package:resonia/domain/audio/latency_measurement_session.dart';
import 'package:resonia/domain/audio/latency_repeat_comparison.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';

const _wired = AudioRouteSnapshot(
  input: AudioRouteKind.builtIn,
  output: AudioRouteKind.wired,
);

LatencyMeasurementSession run(
  String id,
  int minute, {
  int count = 8,
  int offsetUs = 30000,
  bool seal = true,
  LatencyMethod method = LatencyMethod.loopback,
  MeasurementSource source = MeasurementSource.synthetic,
  AudioRouteSnapshot route = _wired,
  int rate = 48000,
}) {
  final session = LatencyMeasurementSession(
    measurementId: id,
    clockId: 'clock-$id',
    stamp: CalibrationStamp(
      route: route,
      sampleRateHz: rate,
      measuredAt: DateTime.utc(2026, 11, 29, 12, minute),
    ),
    method: method,
    source: source,
  );
  LatencyObservation event(LatencyObservationKind kind, int time) =>
      LatencyObservation(
        kind: kind,
        timestampUs: time,
        measurementId: id,
        clockId: session.clockId,
        route: route,
        sampleRateHz: rate,
        clockBasis: LatencyClockBasis.observedSharedClock,
      );
  for (var i = 0; i < count; i++) {
    final start = i * 1000000;
    expect(
      session.addPair(
        event(LatencyObservationKind.heardReference, start),
        event(
          method == LatencyMethod.loopback
              ? LatencyObservationKind.capturedReturn
              : LatencyObservationKind.tap,
          start + offsetUs,
        ),
      ),
      isTrue,
    );
  }
  if (seal) session.finish();
  return session;
}

void main() {
  test('separate clocks and synthetic runs keep both distributions', () {
    final a = run('a', 0);
    final b = run('b', 1, offsetUs: 51000);
    final comparison = LatencyRepeatComparison.compare(a, b);
    expect(comparison.status, LatencyRepeatStatus.compared);
    expect(comparison.medianDifferenceMs, 21);
    expect(comparison.first, same(a.finishedEstimate));
    expect(comparison.second, same(b.finishedEstimate));
    expect(comparison.first?.trialCount, 8);
    expect(comparison.second?.source, MeasurementSource.synthetic);
    expect(comparison.toJson()['correctionEnabled'], isFalse);
  });

  test('does not seal an open run or compare a cancelled run', () {
    final a = run('a', 0);
    final b = run('b', 1, seal: false);
    expect(
      LatencyRepeatComparison.compare(a, b).status,
      LatencyRepeatStatus.openRun,
    );
    expect(b.isOpen, isTrue);
    b.interrupt();
    expect(
      LatencyRepeatComparison.compare(a, b).status,
      LatencyRepeatStatus.invalidatedRun,
    );
  });

  test('rejects duplicate identity and equal or reversed time', () {
    final a = run('a', 1);
    for (final (b, reason) in [
      (run('a', 2), LatencyRepeatStatus.repeatedIdentity),
      (run('b', 1), LatencyRepeatStatus.nonChronologicalRuns),
      (run('b', 0), LatencyRepeatStatus.nonChronologicalRuns),
    ]) {
      final result = LatencyRepeatComparison.compare(a, b);
      expect(result.status, reason);
      expect(result.medianDifferenceMs, isNull);
    }
  });

  test('does not mix pipeline, provenance, route or sample rate', () {
    final a = run('a', 0);
    for (final b in [
      run('b', 1, method: LatencyMethod.tapAlignment),
      run('b', 1, source: MeasurementSource.mock),
      run('b', 1, rate: 44100),
      run(
        'b',
        1,
        route: const AudioRouteSnapshot(
          input: AudioRouteKind.builtIn,
          output: AudioRouteKind.bluetooth,
        ),
      ),
    ]) {
      final result = LatencyRepeatComparison.compare(a, b);
      expect(result.status, LatencyRepeatStatus.incompatibleRuns);
      expect(result.medianDifferenceMs, isNull);
    }
  });

  test('missing trials preserve diagnostics without a repeat discrepancy', () {
    final result = LatencyRepeatComparison.compare(
      run('a', 0),
      run('b', 1, count: 5),
    );
    expect(result.status, LatencyRepeatStatus.unstableOrInsufficientRun);
    expect(result.medianDifferenceMs, isNull);
    expect(result.second?.status, LatencyEstimateStatus.insufficientTrials);
  });
}
