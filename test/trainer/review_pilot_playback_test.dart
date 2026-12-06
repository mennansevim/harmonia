import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/trainer/audio/synth.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/audio/ui_sounds.dart';
import 'package:resonia/trainer/domain/trainers.dart';

class _Player implements ReferenceClipPlayer {
  final handoff = Completer<void>();
  final completion = Completer<void>();

  @override
  Future<PlaybackHandle> playWav(List<int> wavBytes) async {
    handoff.complete();
    return PlaybackHandle(completion.future);
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> close() async {}
}

void main() {
  final demo = SoundSpec([
    ToneEvent(0, 0.05, [60]),
  ]);

  test('observes only current playback that completes successfully', () async {
    for (final result in ['completed', 'stopped', 'failed']) {
      final player = _Player();
      final audio = TrainerAudio(player: player, ui: UiSounds.silent())
        ..timbre = Timbre.sine;
      try {
        var notified = 0;
        final run = audio.play(demo, onPresented: () => notified++);
        await player.handoff.future;
        expect(notified, 0);
        if (result == 'stopped') await audio.stop();
        if (result == 'failed') {
          player.completion.completeError(StateError('fake playback failure'));
        } else {
          player.completion.complete();
        }
        await run;
        expect(notified, result == 'completed' ? 1 : 0);
      } finally {
        await audio.dispose();
      }
    }
  });

  test('silent previews never report a presentation', () async {
    final audio = TrainerAudio.silent();
    try {
      await audio.play(
        demo,
        onPresented: () => fail('unexpected presentation'),
      );
    } finally {
      await audio.dispose();
    }
  });
}
