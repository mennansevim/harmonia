import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import 'click_track.dart';
import 'jelly_voices.dart';
import 'web_wav_source.dart';

/// Answers every tap with the sound of the beat it repeats. Feedback only:
/// tap times come from the pointer event, never from this sound.
abstract interface class TapSound {
  /// [note] is one of [JellyVoices.notes].
  void tap(String note);

  /// A short close after a measured round.
  void result({required bool passed});

  /// Ends a [result] still sounding, before the next reference.
  void stopResult();
  Future<void> close();
}

/// Preloaded players, two per note taken in turn: a fast tap does not cut
/// the previous note off, and no file is loaded at tap time. Without the
/// recorded notes every tap is the reference click.
class JustAudioTapSound implements TapSound {
  JustAudioTapSound(this._voices);

  static const _click = 'click';
  final Future<JellyVoices?> _voices;
  final _players = <String, List<AudioPlayer>>{};
  final _next = <String, int>{};
  Future<void>? _ready;
  Directory? _directory;
  bool _closed = false;

  Future<void> _load() async {
    final voices = await _voices;
    final wavs = <String, Uint8List>{
      if (voices != null)
        ...voices.wavs
      else
        _click: Uint8List.fromList(
          renderClickTrack(const [0], tailMs: 60).encode(),
        ),
    };
    if (!kIsWeb) {
      _directory = await (await getTemporaryDirectory()).createTemp(
        'resonia-tap-',
      );
    }
    for (final MapEntry(key: name, value: wav) in wavs.entries) {
      File? file;
      if (!kIsWeb) {
        file = File('${_directory!.path}/$name.wav');
        await file.writeAsBytes(wav, flush: true);
      }
      final copies = JellyVoices.notes.contains(name)
          ? 2
          : name == _click
          ? 3
          : 1;
      for (var i = 0; i < copies; i++) {
        if (_closed) return;
        final player = AudioPlayer(handleInterruptions: false);
        // Listed before it loads, so [close] always finds it.
        (_players[name] ??= []).add(player);
        if (file == null) {
          await player.setAudioSource(wavBytesSource(wav));
        } else {
          await player.setFilePath(file.path);
        }
      }
    }
  }

  /// Loads ahead of the first tap; safe to call more than once. Without a
  /// working player (no device audio) taps simply stay silent.
  Future<void> warmUp() => _ready ??= _load().catchError((Object _) {});

  void _play(String name) {
    warmUp();
    final players = _players[name] ?? _players[_click];
    if (players == null || players.isEmpty) return;
    final i = _next[name] ?? 0;
    _next[name] = i + 1;
    players[i % players.length]
      ..seek(Duration.zero)
      ..play();
  }

  @override
  void tap(String note) => _play(note);

  @override
  void result({required bool passed}) {
    final name = passed ? JellyVoices.passed : JellyVoices.notYet;
    if (_players.containsKey(name)) _play(name);
  }

  @override
  void stopResult() {
    for (final name in const [JellyVoices.passed, JellyVoices.notYet]) {
      for (final p in _players[name] ?? const <AudioPlayer>[]) {
        if (p.playing) p.pause().ignore();
      }
    }
  }

  @override
  Future<void> close() async {
    _closed = true;
    await _ready;
    for (final p in _players.values.expand((p) => p)) {
      await p.dispose();
    }
    _players.clear();
    try {
      await _directory?.delete(recursive: true);
    } catch (_) {}
  }
}
