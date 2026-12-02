import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/domain/audio/latency_estimator.dart';
import 'package:resonia/domain/audio/latency_measurement_session.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';

const _route = AudioRouteSnapshot(
  input: AudioRouteKind.builtIn,
  output: AudioRouteKind.wired,
);
const _changed = AudioRouteSnapshot(
  input: AudioRouteKind.builtIn,
  output: AudioRouteKind.bluetooth,
);
const _rate = 48000;
final _stamp = CalibrationStamp(
  route: _route,
  sampleRateHz: _rate,
  measuredAt: DateTime.utc(2026, 11, 29),
);

LatencyMeasurementSession _session({
  LatencyMethod method = LatencyMethod.tapAlignment,
}) => LatencyMeasurementSession(
  measurementId: 'run-1',
  clockId: 'clock-1',
  stamp: _stamp,
  method: method,
  source: MeasurementSource.synthetic,
);

LatencyObservation _event(
  LatencyObservationKind kind,
  int us, {
  String run = 'run-1',
  String clock = 'clock-1',
  AudioRouteSnapshot route = _route,
  int rate = _rate,
  LatencyClockBasis basis = LatencyClockBasis.observedSharedClock,
}) => LatencyObservation(
  kind: kind,
  timestampUs: us,
  measurementId: run,
  clockId: clock,
  route: route,
  sampleRateHz: rate,
  clockBasis: basis,
);

bool _pair(LatencyMeasurementSession run, int i) {
  final start = i * 1000000;
  return run.addPair(
    _event(LatencyObservationKind.heardReference, start),
    _event(
      run.method == LatencyMethod.loopback
          ? LatencyObservationKind.capturedReturn
          : LatencyObservationKind.tap,
      start + 30000,
    ),
  );
}

void main() {
  for (final method in LatencyMethod.values) {
    test('${method.name}: seals stable diagnostic without correction', () {
      final run = _session(method: method);
      for (var i = 0; i < 8; i++) {
        expect(_pair(run, i), isTrue);
      }
      final report = run.finish()!;
      expect(report.status, LatencyEstimateStatus.stableEstimate);
      expect(report.source, MeasurementSource.synthetic);
      expect(report.retainedMedianMs, 30);
      expect(report.toJson()['correctionEnabled'], isFalse);
      expect(run.trialCount, 8);
      expect(run.finish(), same(report));
      expect(_pair(run, 8), isFalse);
    });
  }

  test('a short run stays insufficient', () {
    final run = _session();
    expect(_pair(run, 0), isTrue);
    expect(run.finish()?.status, LatencyEstimateStatus.insufficientTrials);
  });

  final tap = LatencyObservationKind.tap;
  final returns = LatencyObservationKind.capturedReturn;
  final cases = [
    (
      _event(tap, 8030000, run: 'old-run'),
      LatencyMeasurementInvalidation.contextChanged,
    ),
    (
      _event(tap, 8030000, clock: 'clock-2'),
      LatencyMeasurementInvalidation.contextChanged,
    ),
    (
      _event(tap, 8030000, route: _changed),
      LatencyMeasurementInvalidation.contextChanged,
    ),
    (
      _event(tap, 8030000, rate: 44100),
      LatencyMeasurementInvalidation.contextChanged,
    ),
    (
      _event(tap, 8030000, basis: LatencyClockBasis.scheduledPlayback),
      LatencyMeasurementInvalidation.incompatibleObservation,
    ),
    (
      _event(returns, 8030000),
      LatencyMeasurementInvalidation.incompatibleObservation,
    ),
    (_event(tap, 7999999), LatencyMeasurementInvalidation.invalidTiming),
    (_event(tap, 8500001), LatencyMeasurementInvalidation.invalidTiming),
  ];
  for (final (index, (response, reason)) in cases.indexed) {
    test('invalid tail $index discards a stable prefix: ${reason.name}', () {
      final run = _session();
      for (var i = 0; i < 8; i++) {
        expect(_pair(run, i), isTrue);
      }
      expect(
        run.addPair(
          _event(LatencyObservationKind.heardReference, 8000000),
          response,
        ),
        isFalse,
      );
      expect(run.invalidation, reason);
      expect(run.trialCount, 0);
      expect(run.finish(), isNull);
      expect(_pair(run, 9), isFalse);
    });
  }

  test('a reset between pairs cannot be recovered by restoring the old ID', () {
    final run = _session();
    expect(_pair(run, 0), isTrue);
    run.observeContext(clockId: 'clock-2', route: _route, sampleRateHz: _rate);
    run.observeContext(clockId: 'clock-1', route: _route, sampleRateHz: _rate);
    expect(run.invalidation, LatencyMeasurementInvalidation.contextChanged);
    expect(_pair(run, 1), isFalse);
  });

  test('overlapping trials and interruption cannot produce a report', () {
    final run = _session();
    expect(_pair(run, 0), isTrue);
    expect(
      run.addPair(
        _event(LatencyObservationKind.heardReference, 20000),
        _event(tap, 50000),
      ),
      isFalse,
    );
    expect(run.invalidation, LatencyMeasurementInvalidation.invalidTiming);
    final interrupted = _session();
    expect(_pair(interrupted, 0), isTrue);
    interrupted.interrupt();
    expect(
      interrupted.invalidation,
      LatencyMeasurementInvalidation.interrupted,
    );
    expect(interrupted.finish(), isNull);
  });

  test('a 65th pair invalidates the bounded run', () {
    final run = _session();
    for (var i = 0; i < LatencyEstimator.maxTrials; i++) {
      expect(_pair(run, i), isTrue);
    }
    expect(_pair(run, LatencyEstimator.maxTrials), isFalse);
    expect(
      run.invalidation,
      LatencyMeasurementInvalidation.trialBudgetExceeded,
    );
    expect(run.finish(), isNull);
  });
}
