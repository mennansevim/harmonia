import 'latency_estimator.dart';
import 'latency_measurement_session.dart';

enum LatencyRepeatStatus {
  openRun,
  invalidatedRun,
  repeatedIdentity,
  incompatibleRuns,
  nonChronologicalRuns,
  unstableOrInsufficientRun,
  compared,
}

/// Compares two separately labelled, sealed diagnostic runs without pooling
/// their trials. Different IDs and times do not prove physical independence.
/// The median difference is an observed repeat discrepancy, not a confidence
/// interval, clock uncertainty, or a calibration correction.
class LatencyRepeatComparison {
  const LatencyRepeatComparison._(
    this.status, {
    this.first,
    this.second,
    this.medianDifferenceMs,
  });

  final LatencyRepeatStatus status;
  final LatencyEstimate? first, second;
  final double? medianDifferenceMs;

  static LatencyRepeatComparison compare(
    LatencyMeasurementSession first,
    LatencyMeasurementSession second,
  ) {
    if (first.measurementId == second.measurementId) {
      return const LatencyRepeatComparison._(
        LatencyRepeatStatus.repeatedIdentity,
      );
    }
    if (first.invalidation != null || second.invalidation != null) {
      return const LatencyRepeatComparison._(
        LatencyRepeatStatus.invalidatedRun,
      );
    }
    if (first.isOpen || second.isOpen) {
      return const LatencyRepeatComparison._(LatencyRepeatStatus.openRun);
    }
    if (first.method != second.method ||
        first.source != second.source ||
        first.stamp.route.signature != second.stamp.route.signature ||
        first.stamp.sampleRateHz != second.stamp.sampleRateHz) {
      return const LatencyRepeatComparison._(
        LatencyRepeatStatus.incompatibleRuns,
      );
    }
    if (!second.stamp.measuredAt.isAfter(first.stamp.measuredAt)) {
      return const LatencyRepeatComparison._(
        LatencyRepeatStatus.nonChronologicalRuns,
      );
    }
    final a = first.finishedEstimate!;
    final b = second.finishedEstimate!;
    if (a.status != LatencyEstimateStatus.stableEstimate ||
        b.status != LatencyEstimateStatus.stableEstimate) {
      return LatencyRepeatComparison._(
        LatencyRepeatStatus.unstableOrInsufficientRun,
        first: a,
        second: b,
      );
    }
    return LatencyRepeatComparison._(
      LatencyRepeatStatus.compared,
      first: a,
      second: b,
      medianDifferenceMs: (b.retainedMedianMs! - a.retainedMedianMs!).abs(),
    );
  }

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'status': status.name,
    'first': first?.toJson(),
    'second': second?.toJson(),
    'medianDifferenceMs': medianDifferenceMs,
    'correctionEnabled': false,
  };
}
