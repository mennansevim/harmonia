// The native AAC codec with the real platform code:
//   flutter test integration_test/audio_codec_test.dart -d <device-id>
// A synthetic tone, not a singer: proves the WAV shrinks to a playable M4A
// and decodes back with its length and loudness outline intact.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:resonia/choir/app/piece_audio.dart';
import 'package:resonia/choir/audio/audio_codec.dart';
import 'package:resonia/choir/audio/wav_io.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a WAV take shrinks to M4A and decodes back', (tester) async {
    final dir = await Directory.systemTemp.createTemp('codec');
    addTearDown(() => dir.delete(recursive: true));
    const rate = 44100;
    const seconds = 20;
    // 220 Hz, silent first half, loud second half: the outline must show it.
    final samples = Int16List(rate * seconds);
    for (var i = rate * seconds ~/ 2; i < samples.length; i++) {
      samples[i] = (sin(2 * pi * 220 * i / rate) * 20000).round();
    }
    final wav = File('${dir.path}/take.wav');
    await wav.writeAsBytes(encodeWav(samples, rate));
    final m4a = '${dir.path}/take.m4a';

    const codec = PlatformAudioCodec();
    await codec.compress(wav.path, m4a);

    final wavBytes = await wav.length();
    final m4aBytes = await File(m4a).length();
    // ignore: avoid_print
    print('codec: WAV $wavBytes B → M4A $m4aBytes B');
    expect(m4aBytes, lessThan(wavBytes ~/ 5));
    final head = await File(m4a).openRead(4, 8).first;
    expect(String.fromCharCodes(head), 'ftyp');

    final player = AudioPlayer();
    addTearDown(player.dispose);
    final length = await player.setFilePath(m4a);
    expect(length!.inMilliseconds, closeTo(seconds * 1000, 200));

    final back = '${dir.path}/back.wav';
    await codec.decodeToWav(m4a, back);
    final decoded = readWav(await File(back).readAsBytes());
    expect(decoded.durationMs, closeTo(seconds * 1000, 200));

    final peaks = await peaksOfFile(m4a, 10, codec: codec);
    expect(peaks, hasLength(10));
    expect(peaks.take(4).reduce(max), lessThan(0.05));
    expect(peaks.skip(6).reduce(min), greaterThan(0.3));
  });
}
