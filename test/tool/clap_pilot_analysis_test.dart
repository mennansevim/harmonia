import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/benchmark/clap_pilot_analysis.dart';

String report(List<String> rows) =>
    analyzeClapTrialLog(utf8.encode([clapTrialHeader, ...rows].join('\r\n')));

String row(String id, String kind, String onsets, String ratio, bool passed) =>
    '$id,group-1,phone-1,wired,quiet,30,rhythm-1,$kind,$onsets,$ratio,$passed';

void main() {
  String controls(List<String> rows) => analyzeClapControlLog(
    utf8.encode([clapControlHeader, ...rows].join('\n')),
  );

  test('control rates count events, not multiple detections per event', () {
    final out = controls([
      'x,phone-1,wired,quiet,speech,30|110|220',
      'y,phone-1,wired,quiet,speech,none',
      for (var i = 0; i < 20; i++) 'c$i,phone-1,wired,quiet,cough,none',
    ]);
    expect(out, contains('| speech | 1 | 2 | 50.0% | 3 | below 20 |'));
    expect(out, contains('| cough | 0 | 20 | 0.0% | 0 | at least 20 |'));
    expect(out, contains('| footstep | 0 | 0 | — | 0 | below 20 |'));
    expect(out, isNot(contains('phone-1')));
    expect(out, contains('unverified'));
  });

  test('missing, invalid and duplicate observations cannot lower rates', () {
    const valid = 'x,phone-1,wired,quiet,tableTap,none';
    for (final bad in [
      valid,
      'y,phone-1,wired,quiet,clap,none',
      'y,phone-1,wired,quiet,footstep,',
      'y,phone-1,wired,quiet,footstep,20|10',
    ]) {
      expect(() => controls([valid, bad]), throwsFormatException);
    }
    expect(() => controls([]), throwsFormatException);
  });

  test('logged accepted counts and normal-only tempo are kept separate', () {
    final out = report([
      row('a', 'normal', '0|400', '0.9', true),
      row('b', 'normal', '0|500', '1.16', false),
      row('c', 'normal', '', '', false),
      row('d', 'shifted150', '0|500', '2.0', true),
      row('e', 'missing', '120', '', false),
    ]);
    expect(out, contains('| normal | 1 | 3 | 33.3% |'));
    expect(out, contains('| shifted150 | 1 | 1 | 100.0% |'));
    expect(out, contains('| extra | 0 | 0 | — |'));
    expect(out, contains('Normal trials with tempo ratio: 2/3'));
    expect(out, contains('Mean: 1.0300; population SD: 0.1300.'));
    expect(out, contains('Tempo deviation >5%: 2/2'));
    expect(out, contains('Tempo deviation >10%: 1/2'));
    expect(out, contains('Tempo deviation >15%: 1/2'));
    expect(out, contains('below 20 trials: 1'));
    expect(out, isNot(contains('group-1')));
    expect(out, isNot(contains('phone-1')));
    expect(out, contains('unverified'));
  });

  test('missing tempo evidence does not become zero', () {
    final out = report([row('a', 'normal', '1', '', false)]);
    expect(out, contains('Mean: not available; population SD: not available.'));
  });

  test(
    'rejects empty input, malformed or nonfinite rows and duplicate IDs',
    () {
      expect(() => report([]), throwsFormatException);
      final valid = row('a', 'normal', '0|400', '1', true);
      for (final bad in [
        valid,
        row('b', 'extra', '0|0', '', false),
        row('b', 'normal', '1', '1', true),
        row('b', 'normal', '0|500', 'NaN', true),
        row('b', 'normal', '0|500', 'Infinity', true),
        row('b', 'unknown', '0|500', '1', true),
        'b,group,phone,wired,quiet,25,rhythm,normal,0|500,1,true',
      ]) {
        expect(() => report([valid, bad]), throwsFormatException);
      }
      expect(
        () => analyzeClapTrialLog(List.filled(maxClapInputBytes + 1, 0)),
        throwsFormatException,
      );
    },
  );
}
