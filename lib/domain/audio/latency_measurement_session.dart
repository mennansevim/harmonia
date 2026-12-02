import '../models/measurement_provenance.dart';
import 'capture_quality.dart';
import 'latency_estimator.dart';

enum LatencyObservationKind { heardReference, tap, capturedReturn }

enum LatencyMeasurementInvalidation {
  contextChanged,
  incompatibleObservation,
  invalidTiming,
  trialBudgetExceeded,
  interrupted,
}

/// A physically observed endpoint as declared by an external instrument.
/// The session checks the declaration; it cannot prove the event occurred.
class LatencyObservation {
  const LatencyObservation({
    required this.kind,
    required this.timestampUs,
    required this.measurementId,
    required this.clockId,
    required this.route,
    required this.sampleRateHz,
    required this.clockBasis,
  });

  final LatencyObservationKind kind;
  final int timestampUs;
  final String measurementId;
  final String clockId;
  final AudioRouteSnapshot route;
  final int sampleRateHz;
  final LatencyClockBasis clockBasis;
}

/// CAL-03b local input boundary; no audio/native clock adapter or correction.
/// Pairing must come from the instrument, never from learner responses.
/// An invalid event discards the entire run, including any clean prefix.
class LatencyMeasurementSession {
  LatencyMeasurementSession({
    required this.measurementId,
    required this.clockId,
    required this.stamp,
    required this.method,
    required this.source,
  }) {
    final token = RegExp(r'^[a-zA-Z0-9_-]{1,64}$');
    if (!token.hasMatch(measurementId) ||
        !token.hasMatch(clockId) ||
        stamp.route.certainty != RouteCertainty.reported ||
        stamp.route.input == AudioRouteKind.unknown ||
        stamp.route.output == AudioRouteKind.unknown) {
      throw ArgumentError('Invalid latency measurement context');
    }
  }

  final String measurementId, clockId;
  final CalibrationStamp stamp;
  final LatencyMethod method;
  final MeasurementSource source;
  final _trials = <LatencyTrial>[];
  LatencyMeasurementInvalidation? _invalidation;
  LatencyEstimate? _result;
  int? _lastResponseUs;

  LatencyMeasurementInvalidation? get invalidation => _invalidation;
  LatencyEstimate? get finishedEstimate => _result;
  bool get isOpen => _invalidation == null && _result == null;
  int get trialCount => _result?.trialCount ?? _trials.length;

  bool _matches(String clock, AudioRouteSnapshot route, int rate) =>
      clock == clockId &&
      route.signature == stamp.route.signature &&
      rate == stamp.sampleRateHz;

  /// Call on every observed context change, even between paired trials.
  /// The clock ID must change after a native clock reset.
  void observeContext({
    required String clockId,
    required AudioRouteSnapshot route,
    required int sampleRateHz,
  }) {
    if (!_matches(clockId, route, sampleRateHz)) {
      _invalidate(LatencyMeasurementInvalidation.contextChanged);
    }
  }

  void interrupt() => _invalidate(LatencyMeasurementInvalidation.interrupted);

  bool _invalidate(LatencyMeasurementInvalidation reason) {
    if (isOpen) {
      _invalidation = reason;
      _trials.clear();
    }
    return false;
  }

  bool addPair(LatencyObservation reference, LatencyObservation response) {
    if (!isOpen) return false;
    if (_trials.length >= LatencyEstimator.maxTrials) {
      return _invalidate(LatencyMeasurementInvalidation.trialBudgetExceeded);
    }
    for (final event in [reference, response]) {
      if (event.measurementId != measurementId ||
          !_matches(event.clockId, event.route, event.sampleRateHz)) {
        return _invalidate(LatencyMeasurementInvalidation.contextChanged);
      }
      if (event.clockBasis != LatencyClockBasis.observedSharedClock) {
        return _invalidate(
          LatencyMeasurementInvalidation.incompatibleObservation,
        );
      }
    }
    final expectedResponse = switch (method) {
      LatencyMethod.tapAlignment => LatencyObservationKind.tap,
      LatencyMethod.loopback => LatencyObservationKind.capturedReturn,
    };
    if (reference.kind != LatencyObservationKind.heardReference ||
        response.kind != expectedResponse) {
      return _invalidate(
        LatencyMeasurementInvalidation.incompatibleObservation,
      );
    }
    final start = reference.timestampUs, end = response.timestampUs;
    if (start < 0 ||
        end > LatencyEstimator.maxTimestampUs ||
        end < start ||
        end - start > LatencyEstimator.maxOffsetMs * 1000 ||
        (_lastResponseUs != null && start <= _lastResponseUs!)) {
      return _invalidate(LatencyMeasurementInvalidation.invalidTiming);
    }
    _trials.add(
      LatencyTrial(
        referenceTimestampUs: start,
        responseTimestampUs: end,
        referenceClockId: clockId,
        responseClockId: clockId,
        routeSignature: stamp.route.signature,
        sampleRateHz: stamp.sampleRateHz,
      ),
    );
    _lastResponseUs = end;
    return true;
  }

  /// Seals the run and drops raw observations. The resulting statistics are
  /// still diagnostic; a stable synthetic run cannot become device evidence.
  LatencyEstimate? finish() {
    if (!isOpen) return _result;
    _result = LatencyEstimator.estimate(
      trials: _trials,
      stamp: stamp,
      method: method,
      source: source,
      clockBasis: LatencyClockBasis.observedSharedClock,
    );
    _trials.clear();
    return _result;
  }
}
