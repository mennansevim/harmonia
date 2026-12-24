import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import 'platform_audio_session.dart';

/// The short choir greeting at launch (KARSILAMA-01). Decoration only: it
/// never delays a screen, and a failure stays silent.
abstract interface class WelcomeSound {
  /// Whether this build carries the recording; known after [prepare].
  bool get available;

  Future<void> prepare();

  /// Starts the greeting once; true when it is sounding. [short] is only its
  /// last word, for launches after the day's first.
  Future<bool> play({bool short = false});

  /// Fades out and lets the player go. Safe at any time, also while loading.
  Future<void> stop();
}

class AssetWelcomeSound implements WelcomeSound {
  AssetWelcomeSound({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const asset = 'assets/audio/welcome/welcome.mp3';
  static const shortAsset = 'assets/audio/welcome/welcome_short.mp3';
  static const _fade = [0.7, 0.45, 0.25, 0.1, 0.0];

  final AssetBundle _bundle;
  Uint8List? _bytes, _shortBytes;
  Future<void>? _prepared;
  AudioPlayer? _player;
  Directory? _directory;
  bool _played = false;
  bool _stopped = false;

  @override
  bool get available => _bytes != null;

  @override
  Future<void> prepare() => _prepared ??= _prepare();

  Future<void> _prepare() async {
    if (kIsWeb) return;
    final (long, short) = await (_load(asset), _load(shortAsset)).wait;
    _bytes = long;
    _shortBytes = short;
  }

  Future<Uint8List?> _load(String asset) async {
    try {
      final data = await _bundle.load(asset);
      // Empty without the rights holders' permission (tool/welcome_gate).
      return data.lengthInBytes > 0 ? Uint8List.sublistView(data) : null;
    } catch (_) {
      // A checkout without the recording opens silently.
      return null;
    }
  }

  @override
  Future<bool> play({bool short = false}) async {
    await prepare();
    final bytes = short ? _shortBytes : _bytes;
    if (bytes == null || _played || _stopped) return false;
    _played = true;
    try {
      // Someone listening to music keeps it.
      if (await PlatformAudioSession.instance.otherAudioPlaying()) return false;
      final directory = _directory = await (await getTemporaryDirectory())
          .createTemp('resonia-welcome-');
      final file = File('${directory.path}/welcome.mp3');
      await file.writeAsBytes(bytes, flush: true);
      // Like the interface cues, this leaves the audio session alone. A
      // session configured here would stay for the exercises' reference
      // sounds and make them follow the silent switch too.
      final player = _player = AudioPlayer(
        handleInterruptions: false,
        handleAudioSessionActivation: false,
        androidApplyAudioAttributes: false,
      );
      if (Platform.isAndroid) {
        // Follows the ringer mode; the media stream would not.
        await player.setAndroidAudioAttributes(
          PlatformAudioSession.followsRingerMode,
        );
      }
      await player.setFilePath(file.path);
      if (_stopped) {
        await _release();
        return false;
      }
      unawaited(player.play().then((_) => _release(), onError: (_) {}));
      return true;
    } catch (_) {
      await _release();
      return false;
    }
  }

  @override
  Future<void> stop() async {
    if (_stopped) return;
    _stopped = true;
    final player = _player;
    if (player == null || !player.playing) return;
    try {
      for (final volume in _fade) {
        await player.setVolume(volume);
        await Future<void>.delayed(const Duration(milliseconds: 40));
      }
    } catch (_) {}
    await _release();
  }

  Future<void> _release() async {
    final player = _player, directory = _directory;
    _player = null;
    _directory = null;
    try {
      await player?.dispose();
    } catch (_) {}
    try {
      await directory?.delete(recursive: true);
    } catch (_) {}
  }
}
