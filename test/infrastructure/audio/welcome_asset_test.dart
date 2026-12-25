import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/infrastructure/audio/welcome_sound.dart';

/// KARSILAMA-02: the launch greeting is the app's own piano melody. The choir
/// recording it replaced has no written permission and must not come back.
void main() {
  const melody = {
    AssetWelcomeSound.asset:
        '56a4cb1843f4fe888d28766671b9d51e2a85a6e11d2012fdca9def85a1ab6f76',
    AssetWelcomeSound.shortAsset:
        'b5035d70ec13e432e22c6e7a5be7c9eeb9e6f12d73446088e512dfc36a2cbe71',
  };

  for (final MapEntry(key: path, value: hash) in melody.entries) {
    test('$path is the cleared piano melody', () {
      expect(sha256.convert(File(path).readAsBytesSync()).toString(), hash);
      expect(File('pubspec.yaml').readAsStringSync(), contains('- $path'));
    });
  }
}
