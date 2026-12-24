import 'dart:convert';
import 'dart:io';

/// Flutter asset transformer for `assets/audio/welcome/` (KARSILAMA-01).
/// The choir recording may reach a store only with the rights holders'
/// written permission. Until then debug builds and the iOS beta channel
/// (TestFlight, user decision 2026-12-23) carry it; every other build gets
/// an empty file, which the app treats as "no welcome sound".
/// `--permission=granted` in pubspec.yaml opens it everywhere.
void main(List<String> args) {
  String? value(String name) => args
      .where((a) => a.startsWith('--$name='))
      .map((a) => a.substring(name.length + 3))
      .firstOrNull;
  final input = value('input'), output = value('output');
  if (input == null || output == null) {
    stderr.writeln('welcome_gate needs --input and --output');
    exitCode = 64;
    return;
  }
  final env = Platform.environment;
  final open =
      value('permission') == 'granted' ||
      env['FLUTTER_BUILD_MODE'] == 'debug' ||
      _isBeta(env['DART_DEFINES']);
  File(output).writeAsBytesSync(open ? File(input).readAsBytesSync() : []);
}

/// Xcode hands a build its dart-defines as comma-separated base64. Gradle
/// does not, so an Android release stays closed.
bool _isBeta(String? defines) {
  for (final define in (defines ?? '').split(',')) {
    try {
      if (utf8.decode(base64.decode(define)) == 'RESONIA_CHANNEL=beta') {
        return true;
      }
    } on FormatException {
      continue;
    }
  }
  return false;
}
