import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/domain/audio/latency_estimator.dart';
import 'package:resonia/domain/audio/latency_measurement_session.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';

const maxInputBytes = 128 * 1024;
const maxEvents = 192;

/// Local instrument handoff, not a device adapter or an acceptance report.
Map<String, Object?> buildLatencyObservationReport(List<int> input) {
  if (input.length > maxInputBytes) throw const FormatException('Input budget');
  final root = _object(jsonDecode(utf8.decode(input)), const {
    'schemaVersion',
    'measurementId',
    'clockId',
    'route',
    'sampleRateHz',
    'measuredAtUtc',
    'method',
    'source',
    'events',
  });
  if (_value<int>(root, 'schemaVersion') != 1) {
    throw const FormatException('Unsupported schema version');
  }
  final timestamp = _value<String>(root, 'measuredAtUtc');
  final measuredAt = DateTime.tryParse(timestamp);
  if (measuredAt == null ||
      !measuredAt.isUtc ||
      measuredAt.toIso8601String() != timestamp) {
    throw const FormatException('Expected canonical UTC timestamp');
  }
  final events = _value<List<Object?>>(root, 'events');
  if (events.length > maxEvents) throw const FormatException('Event budget');
  final session = LatencyMeasurementSession(
    measurementId: _value<String>(root, 'measurementId'),
    clockId: _value<String>(root, 'clockId'),
    stamp: CalibrationStamp(
      route: _route(root['route']),
      sampleRateHz: _value<int>(root, 'sampleRateHz'),
      measuredAt: measuredAt,
    ),
    method: _enum(root, 'method', LatencyMethod.values),
    source: _enum(root, 'source', MeasurementSource.values),
  );
  // Validate even the tail after an invalidating event; malformed files
  // must never produce a partial diagnostic.
  for (final event in events) {
    final type = event is Map<String, Object?> ? event['type'] : null;
    switch (type) {
      case 'pair':
        final row = _object(event, const {'type', 'reference', 'response'});
        session.addPair(
          _observation(row['reference']),
          _observation(row['response']),
        );
      case 'context':
        final row = _object(event, const {
          'type',
          'clockId',
          'route',
          'sampleRateHz',
        });
        session.observeContext(
          clockId: _value<String>(row, 'clockId'),
          route: _route(row['route']),
          sampleRateHz: _value<int>(row, 'sampleRateHz'),
        );
      case 'interrupt':
        _object(event, const {'type'});
        session.interrupt();
      default:
        throw const FormatException('Unsupported event');
    }
  }
  return {
    'schemaVersion': 1,
    'measurementId': session.measurementId,
    'invalidation': session.invalidation?.name,
    'estimate': session.finish()?.toJson(),
    'deviceVerified': false,
    'correctionEnabled': false,
  };
}

Map<String, Object?> _object(Object? value, Set<String> keys) {
  if (value is! Map<String, Object?> ||
      value.length != keys.length ||
      !keys.every(value.containsKey)) {
    throw const FormatException('Unexpected object fields');
  }
  return value;
}

T _value<T>(Map<String, Object?> row, String key) {
  final value = row[key];
  if (value is T) return value;
  throw const FormatException('Unexpected field type');
}

T _enum<T extends Enum>(Map<String, Object?> row, String key, List<T> values) {
  final name = _value<String>(row, key);
  return values.firstWhere(
    (value) => value.name == name,
    orElse: () => throw const FormatException('Unexpected enum value'),
  );
}

AudioRouteSnapshot _route(Object? value) {
  final row = _object(value, const {'input', 'output', 'certainty'});
  return AudioRouteSnapshot(
    input: _enum(row, 'input', AudioRouteKind.values),
    output: _enum(row, 'output', AudioRouteKind.values),
    certainty: _enum(row, 'certainty', RouteCertainty.values),
  );
}

LatencyObservation _observation(Object? value) {
  final row = _object(value, const {
    'kind',
    'timestampUs',
    'measurementId',
    'clockId',
    'route',
    'sampleRateHz',
    'clockBasis',
  });
  return LatencyObservation(
    kind: _enum(row, 'kind', LatencyObservationKind.values),
    timestampUs: _value<int>(row, 'timestampUs'),
    measurementId: _value<String>(row, 'measurementId'),
    clockId: _value<String>(row, 'clockId'),
    route: _route(row['route']),
    sampleRateHz: _value<int>(row, 'sampleRateHz'),
    clockBasis: _enum(row, 'clockBasis', LatencyClockBasis.values),
  );
}

Future<void> main(List<String> args) async {
  if (args.isNotEmpty) {
    stderr.writeln(
      'Usage: dart run tool/benchmark/latency_observation_report.dart < observations.json',
    );
    exitCode = 64;
    return;
  }
  try {
    final input = BytesBuilder();
    await for (final chunk in stdin) {
      if (chunk.length > maxInputBytes - input.length) {
        throw const FormatException('Input budget');
      }
      input.add(chunk);
    }
    final report = buildLatencyObservationReport(input.takeBytes());
    stdout.writeln(jsonEncode(report));
    if (report['invalidation'] != null) exitCode = 65;
  } on FormatException {
    stderr.writeln('Invalid latency observation input.');
    exitCode = 65;
  } on ArgumentError {
    stderr.writeln('Invalid latency measurement context.');
    exitCode = 65;
  }
}
