import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

const clapTrialHeader =
    'trialId,subjectGroup,device,route,room,distanceCm,rhythmId,instructed,'
    'detectedOnsetsMs,spanRatio,passedByRule';
const maxClapInputBytes = 1024 * 1024;
const clapControlHeader = 'eventId,device,route,room,stimulus,detectedOnsetsMs';
const instructions = ['normal', 'shifted150', 'missing', 'extra'];
const controlStimuli = ['speech', 'cough', 'tableTap', 'footstep'];
final _token = RegExp(r'^[A-Za-z0-9_.-]{1,64}$');

List<String> _checkedLines(List<int> bytes, String header) {
  if (bytes.length > maxClapInputBytes) {
    throw const FormatException('Input byte budget exceeded');
  }
  final lines = const LineSplitter().convert(utf8.decode(bytes));
  if (lines.isEmpty || lines.first != header || lines.length > 10001) {
    throw const FormatException('Invalid header or row budget');
  }
  if (lines.length == 1) throw const FormatException('No recorded rows');
  return lines;
}

int _onsetCount(String value, Never Function() bad) {
  final onsets = value.isEmpty ? const <String>[] : value.split('|');
  if (onsets.length > 256) bad();
  var previous = -1;
  for (final onset in onsets) {
    final t = int.tryParse(onset);
    if (t == null || t.toString() != onset || t <= previous || t > 120000) {
      bad();
    }
    previous = t;
  }
  return onsets.length;
}

/// Analyzes the protocol's local clap trial log, not audio. The app's logged
/// rule outcome is summarized as supplied, never inferred from onset counts.
String analyzeClapTrialLog(List<int> bytes) {
  final lines = _checkedLines(bytes, clapTrialHeader);
  final tally = {for (final kind in instructions) kind: (count: 0, passed: 0)};
  final ids = <String>{}, groups = <String>{};
  final conditions = <(String, String, String, int), int>{};
  final ratios = <double>[];
  for (var i = 1; i < lines.length; i++) {
    Never bad() =>
        throw FormatException('Invalid or duplicate trial at line ${i + 1}');
    final c = lines[i].split(',');
    if (c.length != 11 ||
        ![...c.take(5), c[6]].every(_token.hasMatch) ||
        !ids.add(c[0]) ||
        !instructions.contains(c[7])) {
      bad();
    }
    final distance = switch (c[5]) {
      '30' => 30,
      '60' => 60,
      '100' => 100,
      _ => bad(),
    };
    final passed = switch (c[10]) {
      'true' => true,
      'false' => false,
      _ => bad(),
    };
    final onsetCount = _onsetCount(c[8], bad);
    final ratio = c[9].isEmpty ? null : double.tryParse(c[9]);
    if (c[9].isNotEmpty &&
        (ratio == null ||
            !ratio.isFinite ||
            ratio <= 0 ||
            ratio > 120000 ||
            onsetCount < 2)) {
      bad();
    }
    final kind = c[7];
    final old = tally[kind]!;
    tally[kind] = (count: old.count + 1, passed: old.passed + (passed ? 1 : 0));
    groups.add(c[1]);
    final condition = (c[2], c[3], c[4], distance);
    conditions.update(condition, (count) => count + 1, ifAbsent: () => 1);
    if (kind == 'normal' && ratio != null) ratios.add(ratio);
  }
  final mean = ratios.isEmpty
      ? null
      : ratios.reduce((a, b) => a + b) / ratios.length;
  final sd = mean == null
      ? null
      : math.sqrt(
          ratios.fold(0.0, (sum, ratio) {
                final delta = ratio - mean;
                return sum + delta * delta;
              }) /
              ratios.length,
        );
  String value(double? x) => x == null ? 'not available' : x.toStringAsFixed(4);
  return [
    '# Clap pilot — descriptive trial log',
    '',
    'Declared participant groups: ${groups.length}.',
    'Observed condition cells: ${conditions.length}; below 20 trials: '
        '${conditions.values.where((n) => n < 20).length}. Unobserved cells are not counted.',
    '',
    '| Instruction | Logged accepted | Trials | Rate |',
    '|---|---:|---:|---:|',
    for (final MapEntry(:key, :value) in tally.entries)
      '| $key | ${value.passed} | ${value.count} | '
          '${value.count == 0 ? '—' : (100 * value.passed / value.count).toStringAsFixed(1)}${value.count == 0 ? '' : '%'} |',
    '',
    'Normal trials with tempo ratio: ${ratios.length}/${tally['normal']!.count}.',
    'Mean: ${value(mean)}; population SD: ${value(sd)}.',
    for (final percent in [5, 10, 15])
      'Tempo deviation >$percent%: ${ratios.where((r) => r < 1 - percent / 100 || r > 1 + percent / 100).length}/${ratios.length}.',
    '',
    'Origin and logged outcomes are unverified. No WAV, detector, device '
        'acceptance or false-trigger control events are evaluated.',
    '',
  ].join('\n');
}

/// One isolated non-clap control per row. Multiple detections describe the
/// same event: count it once in the rate, and separately report total onsets.
String analyzeClapControlLog(List<int> bytes) {
  final lines = _checkedLines(bytes, clapControlHeader);
  final ids = <String>{};
  final tally = {
    for (final kind in controlStimuli)
      kind: (events: 0, triggered: 0, onsets: 0),
  };
  for (var i = 1; i < lines.length; i++) {
    Never bad() =>
        throw FormatException('Invalid or duplicate control at line ${i + 1}');
    final c = lines[i].split(',');
    if (c.length != 6 ||
        !c.take(4).every(_token.hasMatch) ||
        !ids.add(c[0]) ||
        !tally.containsKey(c[4])) {
      bad();
    }
    if (c[5].isEmpty) bad(); // Missing observation is not a true negative.
    final n = c[5] == 'none' ? 0 : _onsetCount(c[5], bad);
    final old = tally[c[4]]!;
    tally[c[4]] = (
      events: old.events + 1,
      triggered: old.triggered + (n > 0 ? 1 : 0),
      onsets: old.onsets + n,
    );
  }
  return [
    '# Clap pilot — descriptive false-trigger control log',
    '',
    '| Stimulus | Events with detection | Events | Rate | Logged onsets | Coverage |',
    '|---|---:|---:|---:|---:|---|',
    for (final MapEntry(:key, :value) in tally.entries)
      '| $key | ${value.triggered} | ${value.events} | '
          '${value.events == 0 ? '—' : '${(100 * value.triggered / value.events).toStringAsFixed(1)}%'} | '
          '${value.onsets} | ${value.events < 20 ? 'below 20' : 'at least 20'} |',
    '',
    'One event contributes at most once to the rate. Counts are descriptive; '
        'origin, event isolation, detector output and device conditions are unverified. '
        'No audio is read and no acceptance verdict is issued.',
    '',
  ].join('\n');
}

Future<void> main(List<String> args) async {
  final controls = args.length == 1 && args[0] == '--controls';
  if (args.isNotEmpty && !controls) {
    stderr.writeln(
      'Usage: dart tool/benchmark/clap_pilot_analysis.dart '
      '[--controls] < clap_log.csv',
    );
    exitCode = 64;
    return;
  }
  try {
    final bytes = <int>[];
    await for (final chunk in stdin) {
      if (chunk.length > maxClapInputBytes - bytes.length) {
        throw const FormatException('Input byte budget exceeded');
      }
      bytes.addAll(chunk);
    }
    stdout.write(
      controls ? analyzeClapControlLog(bytes) : analyzeClapTrialLog(bytes),
    );
  } on FormatException catch (error) {
    stderr.writeln('clap_pilot: ${error.message}');
    exitCode = 2;
  }
}
