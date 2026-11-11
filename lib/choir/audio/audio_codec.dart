import 'dart:io';

import 'package:flutter/services.dart';

/// Shrinks choir audio before it goes to the choir's Drive, and opens a
/// shrunk file again for the loudness outline. A recorded WAV is about
/// 5.3 MB a minute; AAC at 96 kbps is about 0.7 MB.
abstract interface class AudioCodec {
  /// Writes [wavPath] as AAC in an M4A file at [m4aPath]. Throws when the
  /// platform cannot; the caller then keeps the WAV.
  Future<void> compress(String wavPath, String m4aPath);

  /// Writes any file the platform can decode as mono PCM16 WAV at [wavPath].
  Future<void> decodeToWav(String path, String wavPath);
}

/// AVAudioFile on iOS, MediaCodec on Android (`AudioCodec.swift`,
/// `AudioCodec.kt`).
class PlatformAudioCodec implements AudioCodec {
  const PlatformAudioCodec();

  static const _channel = MethodChannel('vocalart/audio_codec');

  @override
  Future<void> compress(String wavPath, String m4aPath) =>
      _run('compress', wavPath, m4aPath);

  @override
  Future<void> decodeToWav(String path, String wavPath) =>
      _run('decode', path, wavPath);

  Future<void> _run(String method, String from, String to) async {
    await _channel.invokeMethod<void>(method, {'from': from, 'to': to});
    if (!await File(to).exists() || await File(to).length() == 0) {
      throw const FileSystemException('Codec wrote nothing');
    }
  }
}
