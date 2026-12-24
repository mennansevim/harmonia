import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/audio/audio_capture.dart';
import '../../infrastructure/audio/just_audio_clip_player.dart';
import '../domain/trainers.dart';
import '../../infrastructure/audio/pcm16_wav.dart';
import 'piano_notes.dart';
import 'piano_sampler.dart';
import 'synth.dart';
import 'ui_sounds.dart';

/// Plays trainer sounds. [playing] drives the wave animation; it flips back
/// after the rendered duration even when the platform player gives no event.
class TrainerAudio {
  TrainerAudio({
    ReferenceClipPlayer? player,
    this.synth = const TrainerSynth(),
    UiSounds? ui,
  })
    // ignore: prefer_initializing_formals
    : _player = player,
       ui = ui ?? UiSounds(),
       _silent = false;

  /// Silent instance for tests and previews.
  TrainerAudio.silent()
    : _player = null,
      synth = const TrainerSynth(),
      ui = UiSounds.silent(),
      _silent = true;

  ReferenceClipPlayer? _player;
  final TrainerSynth synth;

  /// Interface cues (taps, choices, steps); separate from reference audio.
  final UiSounds ui;
  final bool _silent;
  Timbre timbre = Timbre.piano;
  final ValueNotifier<bool> playing = ValueNotifier(false);

  /// Length of the sound [play] started last; the listen ring fills over it.
  Duration playLength = Duration.zero;
  Timer? _timer;
  int _epoch = 0;

  /// [onPresented] is for an explicit lesson demo. It observes successful
  /// player completion, not hearing, volume, or physical output.
  ///
  /// [onStarted] is when the prepared sound is handed to the speaker, for a
  /// scene that moves with it; device latency is not in it.
  ///
  /// [evenLevels] evens out the loudness of the recorded notes; for melodies
  /// where one loud or quiet note would be a false clue.
  Future<void> play(
    SoundSpec spec, {
    VoidCallback? onStarted,
    VoidCallback? onPresented,
    bool evenLevels = false,
    bool recordedPiano = false,
  }) async {
    final epoch = ++_epoch;
    _timer?.cancel();
    playLength = Duration(milliseconds: (spec.durationSeconds * 1000).round());
    playing.value = true;
    _timer = Timer(
      Duration(milliseconds: (spec.durationSeconds * 1000).round() + 150),
      () {
        if (epoch == _epoch) playing.value = false;
      },
    );
    if (_silent) {
      onStarted?.call();
      return;
    }
    try {
      final wav = (await render(
        spec,
        evenLevels: evenLevels,
        recordedPiano: recordedPiano,
      )).encode();
      // A newer sound or a stop arrived while the recording loaded.
      if (epoch != _epoch) return;
      final player = _player ??= JustAudioClipPlayer(fadeOnInterrupt: true);
      final handle = player is JustAudioClipPlayer
          ? await player.playWav(
              wav,
              naturalCompletion: onPresented != null,
              naturalCompletionTimeout: const Duration(seconds: 30),
            )
          : await player.playWav(wav);
      if (epoch == _epoch) onStarted?.call();
      if (onPresented != null) {
        await handle.completed.timeout(const Duration(seconds: 30));
        if (epoch == _epoch) onPresented();
      }
    } catch (_) {
      // Audio failure must never break the quiz; the UI stays usable.
      if (epoch == _epoch) playing.value = false;
    }
  }

  /// Recorded piano notes, used by [playNote] and [render] when cleared.
  PianoNoteBank notes = PianoNoteBank();

  PianoSampler? _sampler;
  PianoSampler get _piano =>
      _sampler?.bank == notes ? _sampler! : _sampler = PianoSampler(notes);

  /// What [play] sends to the speaker. With the piano timbre, single-note
  /// sounds come from the cleared piano recordings; chords, harmonic
  /// intervals and notes the recordings cannot reach stay on the synth as
  /// a whole, so one sound never mixes the two. [recordedPiano] asks for the
  /// recordings whatever timbre the learner chose for the exercises.
  Future<Pcm16Wav> render(
    SoundSpec spec, {
    bool evenLevels = false,
    bool recordedPiano = false,
  }) async {
    if (recordedPiano || timbre == Timbre.piano) {
      final recorded = await _piano.render(spec, evenLevels: evenLevels);
      if (recorded != null) return recorded;
    }
    return synth.render(spec, timbre);
  }

  /// Plays one piano note and completes when it has finished sounding, so a
  /// recording started afterwards does not capture the reference.
  Future<void> playNote(int midi, {double seconds = 1.3}) async {
    if (_silent) return;
    // Through the sampler, not the raw file: trimmed onset, eased start and
    // release, so a take that begins mid-attack does not pop.
    final recorded = await _piano.render(
      SoundSpec([
        ToneEvent(0, seconds, [midi]),
      ]),
    );
    if (recorded == null) {
      await play(
        SoundSpec([
          ToneEvent(0, seconds, [midi]),
        ]),
      );
      await Future<void>.delayed(
        Duration(milliseconds: (seconds * 1000).round() + 150),
      );
      return;
    }
    final epoch = ++_epoch;
    _timer?.cancel();
    playLength = Duration(milliseconds: (seconds * 1000).round());
    playing.value = true;
    try {
      _player ??= JustAudioClipPlayer(fadeOnInterrupt: true);
      final handle = await _player!.playWav(recorded.encode());
      await handle.completed.timeout(const Duration(seconds: 6));
    } catch (_) {
      // A failed reference must not hang the exercise.
    } finally {
      if (epoch == _epoch) playing.value = false;
    }
  }

  /// Plays a recording (a kept take) on the same player, so [stop], a newer
  /// sound and leaving the app end it like any other sound. Listening only.
  Future<void> playRecording(Pcm16Wav wav) async {
    final epoch = ++_epoch;
    _timer?.cancel();
    final ms = (wav.durationSeconds * 1000).round();
    playLength = Duration(milliseconds: ms);
    playing.value = true;
    _timer = Timer(Duration(milliseconds: ms + 150), () {
      if (epoch == _epoch) playing.value = false;
    });
    if (_silent) return;
    try {
      _player ??= JustAudioClipPlayer(fadeOnInterrupt: true);
      if (epoch != _epoch) return;
      await _player!.playWav(wav.encode());
    } catch (_) {
      if (epoch == _epoch) playing.value = false;
    }
  }

  Future<void> stop() async {
    _epoch++;
    _timer?.cancel();
    playing.value = false;
    if (_silent) return;
    try {
      await _player?.stop();
    } catch (_) {}
  }

  Future<void> dispose() async {
    _timer?.cancel();
    playing.dispose();
    await ui.close();
    try {
      await _player?.close();
    } catch (_) {}
  }
}
