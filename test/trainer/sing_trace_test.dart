import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/audio/recording_pitch_analyzer.dart';
import 'package:resonia/trainer/learn/pitch_sing_card.dart';

const _rate = 16000;

List<double> _tone(double hz, double seconds) => [
  for (var i = 0; i < (_rate * seconds).round(); i++)
    0.3 * math.sin(2 * math.pi * hz * i / _rate),
];

void main() {
  final analyzer = RecordingPitchAnalyzer();
  const target = 261.63;

  test('on-target frames sit near the line and are not clamped', () {
    final e = analyzer.analyze(samples: _tone(target, 1), sampleRateHz: _rate);
    final points = singTracePoints(e, target);
    expect(points.length, greaterThan(2));
    for (final p in points) {
      expect(p.cents.abs(), lessThan(30));
      expect(p.clamped, isFalse);
    }
    for (var i = 1; i < points.length; i++) {
      expect(points[i].seconds, greaterThan(points[i - 1].seconds));
    }
  });

  test('an octave error lands at the chart edge, never near the target', () {
    final e = analyzer.analyze(
      samples: _tone(target * 2, 1),
      sampleRateHz: _rate,
    );
    final points = singTracePoints(e, target);
    expect(points, isNotEmpty);
    for (final p in points) {
      expect(p.clamped, isTrue);
      expect(p.cents, singTraceLimitCents);
    }
  });

  test('silence yields no points rather than zeros', () {
    final e = analyzer.analyze(
      samples: List.filled(_rate, 0.0),
      sampleRateHz: _rate,
    );
    expect(singTracePoints(e, target), isEmpty);
  });
}
