import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/benchmark/latency_observation_report.dart';

const route = {'input': 'builtIn', 'output': 'wired', 'certainty': 'reported'};

Map<String, Object?> run(List<Object?> events) => {
  'schemaVersion': 1,
  'measurementId': 'test-run',
  'clockId': 'clock-1',
  'route': route,
  'sampleRateHz': 48000,
  'measuredAtUtc': '2026-11-30T05:00:00.000Z',
  'method': 'loopback',
  'source': 'synthetic',
  'events': events,
};

Map<String, Object?> pair(
  int i, {
  String responseBasis = 'observedSharedClock',
}) {
  Map<String, Object?> event(String kind, int time, String basis) => {
    'kind': kind,
    'timestampUs': time,
    'measurementId': 'test-run',
    'clockId': 'clock-1',
    'route': route,
    'sampleRateHz': 48000,
    'clockBasis': basis,
  };
  return {
    'type': 'pair',
    'reference': event('heardReference', i * 1000000, 'observedSharedClock'),
    'response': event('capturedReturn', i * 1000000 + 30000, responseBasis),
  };
}

Map<String, Object?> report(Map<String, Object?> input) =>
    buildLatencyObservationReport(utf8.encode(jsonEncode(input)));

void main() {
  test('prints a diagnostic without raw timestamps or device verification', () {
    final output = report(run(List.generate(8, pair)));
    final estimate = output['estimate'] as Map<String, Object?>;
    expect(output['measurementId'], 'test-run');
    expect(output['deviceVerified'], isFalse);
    expect(output['correctionEnabled'], isFalse);
    expect(estimate['source'], 'synthetic');
    expect(estimate['status'], 'stableEstimate');
    expect(estimate['retainedMedianMs'], 30);
    expect(jsonEncode(output), isNot(contains('timestampUs')));
  });

  test('context reset, interruption or scheduled event discards the run', () {
    for (final (tail, reason) in [
      (
        {
          'type': 'context',
          'clockId': 'clock-2',
          'route': route,
          'sampleRateHz': 48000,
        },
        'contextChanged',
      ),
      ({'type': 'interrupt'}, 'interrupted'),
      (pair(8, responseBasis: 'scheduledPlayback'), 'incompatibleObservation'),
    ]) {
      final output = report(run([...List.generate(8, pair), tail]));
      expect(output['invalidation'], reason);
      expect(output['estimate'], isNull);
    }
  });

  test('rejects unknown fields and malformed tail after interruption', () {
    expect(
      () => report({...run([]), 'audio': 'not allowed'}),
      throwsFormatException,
    );
    expect(
      () => report(
        run([
          {'type': 'interrupt'},
          {'type': 'pair'},
        ]),
      ),
      throwsFormatException,
    );
  });

  test('rejects malformed UTF-8, excess bytes and excess events', () {
    expect(() => buildLatencyObservationReport([255]), throwsFormatException);
    expect(
      () => buildLatencyObservationReport(List.filled(maxInputBytes + 1, 32)),
      throwsFormatException,
    );
    expect(
      () => report(run(List.filled(maxEvents + 1, {'type': 'interrupt'}))),
      throwsFormatException,
    );
  });

  test('rejects unsupported version, wrong field type and normalized date', () {
    for (final fields in [
      {'schemaVersion': 2},
      {'sampleRateHz': '48000'},
      {'measuredAtUtc': '2026-11-31T05:00:00.000Z'},
    ]) {
      expect(() => report({...run([]), ...fields}), throwsFormatException);
    }
  });
}
