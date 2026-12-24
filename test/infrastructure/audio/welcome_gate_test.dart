import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// KARSILAMA-01: which builds may carry the uncleared choir recording.
void main() {
  late Directory dir;
  late File input, output;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('welcome-gate-');
    input = File('${dir.path}/in.mp3')..writeAsBytesSync([1, 2, 3]);
    output = File('${dir.path}/out.mp3');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<List<int>> run(
    Map<String, String> env, {
    String permission = 'pending',
  }) async {
    // Next to the test runner's engine: <flutter>/bin/cache/dart-sdk/bin/dart.
    final root = Platform.environment['FLUTTER_ROOT'];
    final result = await Process.run(
      root == null ? 'dart' : '$root/bin/cache/dart-sdk/bin/dart',
      [
        'tool/welcome_gate/bin/welcome_gate.dart',
        '--input=${input.path}',
        '--output=${output.path}',
        '--permission=$permission',
      ],
      environment: {'FLUTTER_BUILD_MODE': '', 'DART_DEFINES': '', ...env},
    );
    expect(result.exitCode, 0, reason: '${result.stderr}');
    return output.readAsBytesSync();
  }

  String defines(List<String> values) =>
      values.map((v) => base64.encode(utf8.encode(v))).join(',');

  test('debug and the iOS beta channel carry the recording', () async {
    expect(await run({'FLUTTER_BUILD_MODE': 'debug'}), [1, 2, 3]);
    expect(
      await run({
        'FLUTTER_BUILD_MODE': 'release',
        'DART_DEFINES': defines(['A=b', 'RESONIA_CHANNEL=beta']),
      }),
      [1, 2, 3],
    );
  });

  test('any other build gets an empty file', () async {
    expect(await run({}), isEmpty);
    expect(await run({'FLUTTER_BUILD_MODE': 'profile'}), isEmpty);
    expect(
      await run({
        'FLUTTER_BUILD_MODE': 'release',
        'DART_DEFINES': defines(['RESONIA_CHANNEL=dev', 'X=beta']),
      }),
      isEmpty,
    );
  });

  test('written permission opens every build', () async {
    expect(
      await run({'FLUTTER_BUILD_MODE': 'release'}, permission: 'granted'),
      [1, 2, 3],
    );
  });

  test('the app still asks for the pending gate', () {
    // Changes together with the permission note in the asset's README.
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains("args: ['--permission=pending']"),
    );
  });
}
