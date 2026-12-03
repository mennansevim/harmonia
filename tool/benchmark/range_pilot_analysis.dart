import 'dart:convert';
import 'dart:io';

const rangeTrialHeader =
    'subjectGroup,device,run,recordedAtUtc,measuredLowMidi,measuredHighMidi,'
    'scoreModel,points,accuracy,firstTry,teacherLowMidi,teacherHighMidi';
const maxRangeInputBytes = 1024 * 1024;
final _token = RegExp(r'^[A-Za-z0-9_.-]{1,64}$');

typedef _Run = ({
  String device,
  DateTime at,
  int low,
  int high,
  String model,
  int? points,
});

/// Describes recorded measurements. No audio, acceptance or score computation.
String analyzeRangeTrialLog(List<int> bytes) {
  if (bytes.length > maxRangeInputBytes) {
    throw const FormatException('Input byte budget exceeded');
  }
  final lines = const LineSplitter().convert(utf8.decode(bytes));
  if (lines.length < 2 ||
      lines.length > 10001 ||
      lines.first != rangeTrialHeader) {
    throw const FormatException('Invalid header or row count');
  }
  final groups = <String, Map<int, _Run>>{};
  final lowerError = <int>[], upperError = <int>[];
  for (var i = 1; i < lines.length; i++) {
    Never bad() => throw FormatException(
      'Invalid or duplicate range row at line ${i + 1}',
    );
    int boundedInt(String value, int max) {
      final n = int.tryParse(value);
      if (n == null || n.toString() != value || n < 0 || n > max) bad();
      return n;
    }

    final c = lines[i].split(',');
    if (c.length != 12 || !c.take(2).every(_token.hasMatch)) bad();
    final index = boundedInt(c[2], 2);
    if (index == 0) bad();
    final at = DateTime.tryParse(c[3]);
    if (at == null || !at.isUtc || at.toIso8601String() != c[3]) bad();
    final low = boundedInt(c[4], 127), high = boundedInt(c[5], 127);
    if (low > high) bad();
    int? points;
    if (c.sublist(6, 10).any((v) => v.isNotEmpty)) {
      if (!_token.hasMatch(c[6])) bad();
      points = boundedInt(c[7], 100);
      for (final value in c.sublist(8, 10)) {
        final n = double.tryParse(value);
        if (n == null || !n.isFinite || n < 0 || n > 100) bad();
      }
    }
    final trials = groups.putIfAbsent(c[0], () => {});
    if (trials.containsKey(index)) bad();
    trials[index] = (
      device: c[1],
      at: at,
      low: low,
      high: high,
      model: c[6],
      points: points,
    );
    if (c[10].isNotEmpty || c[11].isNotEmpty) {
      final teacherLow = boundedInt(c[10], 127),
          teacherHigh = boundedInt(c[11], 127);
      if (teacherLow > teacherHigh) bad();
      lowerError.add((low - teacherLow).abs());
      upperError.add((high - teacherHigh).abs());
    }
  }

  var incomplete = 0, deviceChanged = 0, tooSoon = 0;
  final lowerDelta = <int>[],
      upperDelta = <int>[],
      spanDelta = <int>[],
      scoreDelta = <int>[];
  for (final runs in groups.values) {
    final a = runs[1], b = runs[2];
    if (a == null || b == null) {
      incomplete++;
    } else if (a.device != b.device) {
      deviceChanged++;
    } else if (b.at.difference(a.at) < const Duration(hours: 24)) {
      tooSoon++;
    } else {
      lowerDelta.add((a.low - b.low).abs());
      upperDelta.add((a.high - b.high).abs());
      spanDelta.add(((a.high - a.low) - (b.high - b.low)).abs());
      if (a.model == 'match-1' &&
          b.model == 'match-1' &&
          a.points != null &&
          b.points != null) {
        scoreDelta.add((a.points! - b.points!).abs());
      }
    }
  }
  String mean(List<int> values) => values.isEmpty
      ? 'not available'
      : (values.reduce((a, b) => a + b) / values.length).toStringAsFixed(2);
  return [
    '# Range pilot — descriptive test–retest log',
    '',
    'Declared participant groups: ${groups.length}.',
    'Comparable pairs (same declared device, at least 24 h): ${spanDelta.length}.',
    'Excluded groups: incomplete $incomplete; device changed $deviceChanged; interval <24 h or reversed $tooSoon.',
    '',
    '| Mean absolute difference | Unit | n | Value |',
    '|---|---|---:|---:|',
    for (final (label, unit, data) in [
      ('Retest low', 'semitones', lowerDelta),
      ('Retest high', 'semitones', upperDelta),
      ('Retest span', 'semitones', spanDelta),
      ('Retest match-1', 'points', scoreDelta),
      ('Declared educator low vs measured', 'semitones', lowerError),
      ('Declared educator high vs measured', 'semitones', upperError),
    ])
      '| $label | $unit | ${data.length} | ${mean(data)} |',
    '',
    'Educator comparisons are per recorded row (repeats are not independent). '
        'Origin, device, labels and scores are unverified; no acceptance verdict.',
    '',
  ].join('\n');
}

Future<void> main(List<String> args) async {
  if (args.isNotEmpty) {
    stderr.writeln(
      'Usage: dart tool/benchmark/range_pilot_analysis.dart < range_trials.csv',
    );
    exitCode = 64;
    return;
  }
  try {
    final bytes = <int>[];
    await for (final chunk in stdin) {
      if (chunk.length > maxRangeInputBytes - bytes.length) {
        throw const FormatException('Input byte budget exceeded');
      }
      bytes.addAll(chunk);
    }
    stdout.write(analyzeRangeTrialLog(bytes));
  } on FormatException catch (error) {
    stderr.writeln('range_pilot: ${error.message}');
    exitCode = 2;
  }
}
