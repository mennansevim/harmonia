import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/audio/audio_capture.dart';
import 'clip_playback_queue.dart';
import 'natural_clip_completion.dart';
import 'web_wav_source.dart';

/// Writes each clip to its own temp directory and plays it; only that file
/// and directory are ever deleted. Device latency is NOT measured here.
class JustAudioClipPlayer implements ReferenceClipPlayer {
  /// [fadeOnInterrupt]: a clip still sounding is turned down over ~30 ms
  /// before the next one or a stop, instead of being cut mid-waveform (an
  /// audible pop). Off by default so measured flows keep exact start
  /// timing; trainer listening sounds turn it on.
  JustAudioClipPlayer({
    this.fadeOnInterrupt = false,
    this.requireNaturalCompletion = false,
    this.naturalCompletionTimeout = const Duration(seconds: 15),
  });

  final bool fadeOnInterrupt;
  final bool requireNaturalCompletion;
  final Duration naturalCompletionTimeout;
  AudioPlayer? _player;
  Directory? _directory;
  final _queue = ClipPlaybackQueue();

  File get _file => File('${_directory!.path}/clip.wav');

  Future<void> _quiet() async {
    final player = _player;
    if (player == null) return;
    if (fadeOnInterrupt && player.playing) {
      for (final v in const [0.6, 0.3, 0.1, 0.0]) {
        await player.setVolume(v);
        await Future<void>.delayed(const Duration(milliseconds: 8));
      }
    }
    await player.stop();
    if (fadeOnInterrupt) await player.setVolume(1);
  }

  @override
  Future<PlaybackHandle> playWav(
    List<int> wavBytes, {
    bool naturalCompletion = false,
    Duration? naturalCompletionTimeout,
  }) => _queue.prepare((requireCurrent) async {
    if (!kIsWeb) {
      _directory ??= await (await getTemporaryDirectory()).createTemp(
        'resonia-clip-',
      );
      requireCurrent();
    }
    final player = _player ??= AudioPlayer(handleInterruptions: false);
    await _quiet();
    requireCurrent();
    if (kIsWeb) {
      await player.setAudioSource(wavBytesSource(wavBytes));
    } else {
      await _file.writeAsBytes(wavBytes, flush: true);
      requireCurrent();
      await player.setFilePath(_file.path);
    }
    requireCurrent();
    final completed = requireNaturalCompletion || naturalCompletion
        ? confirmNaturalClipCompletion(
            states: player.processingStateStream,
            play: player.play,
            timeout: naturalCompletionTimeout ?? this.naturalCompletionTimeout,
          ).then<void>((_) => requireCurrent())
        : player.play();
    completed.ignore();
    return PlaybackHandle(completed);
  });

  @override
  Future<void> stop() => _queue.stop(_quiet);

  @override
  Future<void> close() => _queue.close(_dispose);

  Future<void> _dispose() async {
    Object? failure;
    try {
      await _player?.dispose();
    } catch (e) {
      failure = e;
    }
    final dir = _directory;
    if (dir != null) {
      try {
        if (await _file.exists()) await _file.delete();
        await dir.delete();
      } catch (e) {
        failure ??= e;
      }
    }
    if (failure != null) throw failure;
  }
}
