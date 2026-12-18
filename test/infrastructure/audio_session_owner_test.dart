// R12 (ASTRA-01): one owner of the platform audio session. Screens and
// engines get events and the route from AudioSessionPort; only these files
// may import the plugin.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _allowed = {
  // The owner.
  'lib/infrastructure/audio/platform_audio_session.dart',
  // Device type → route kind mapping (types only).
  'lib/infrastructure/audio/audio_route_mapping.dart',
  // Starter-triad QA entry point, not the app.
  'lib/main_starter_triad_qa.dart',
  // Old ResoniaApp shell, not reachable from main.dart (R9 deletes it).
  'lib/features/melody/melody_practice_screen.dart',
};

void main() {
  test('only the session owner imports audio_session', () {
    final importing = <String>{
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            f.readAsStringSync().contains('package:audio_session/'))
          f.path,
    };
    expect(importing, _allowed);
  });
}
