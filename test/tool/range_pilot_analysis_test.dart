import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/benchmark/range_pilot_analysis.dart';

String row(
  String group,
  int run,
  int day, {
  String device = 'phone-a',
  int low = 50,
  int high = 70,
  String score = 'match-1,80,80,80',
  String educator = ',',
}) =>
    '$group,$device,$run,2026-12-0${day}T06:00:00.000Z,$low,$high,$score,$educator';

String report(List<String> rows) =>
    analyzeRangeTrialLog(utf8.encode([rangeTrialHeader, ...rows].join('\r\n')));

void main() {
  test('compares only same-device pairs, including exactly 24 hours', () {
    final result = report([
      row('paired', 2, 3, low: 49, high: 72, score: 'match-1,83,83,83'),
      row('paired', 1, 2, educator: '48,71'),
      row('changed', 1, 2),
      row('changed', 2, 3, device: 'phone-b'),
      row('same-day', 1, 2),
      row('same-day', 2, 2),
      row('missing', 1, 2),
    ]);
    expect(result, contains('at least 24 h): 1.'));
    expect(
      result,
      contains('incomplete 1; device changed 1; interval <24 h or reversed 1.'),
    );
    expect(result, contains('| Retest low | semitones | 1 | 1.00 |'));
    expect(result, contains('| Retest high | semitones | 1 | 2.00 |'));
    expect(result, contains('| Retest span | semitones | 1 | 3.00 |'));
    expect(result, contains('| Retest match-1 | points | 1 | 3.00 |'));
    expect(
      result,
      contains('| Declared educator low vs measured | semitones | 1 | 2.00 |'),
    );
    expect(result, isNot(contains('phone-a')));
  });

  test('missing or mixed score models do not erase valid range pairs', () {
    final result = report([
      row('mixed', 1, 2),
      row('mixed', 2, 3, score: 'future-2,80,80,80'),
      row('missing', 1, 2, score: ',,,'),
      row('missing', 2, 3),
    ]);
    expect(result, contains('at least 24 h): 2.'));
    expect(result, contains('| Retest match-1 | points | 0 | not available |'));
  });

  test('rejects ambiguous duplicates, invalid dates and partial numerics', () {
    final valid = row('a', 1, 2);
    for (final invalid in [
      valid,
      row('b', 1, 2, low: 72),
      row('b', 1, 2, score: 'match-1,80,NaN,80'),
      row('b', 1, 2, educator: '48,'),
      row('b', 1, 2).replaceFirst('12-02', '11-31'),
    ]) {
      expect(() => report([valid, invalid]), throwsFormatException);
    }
  });
}
