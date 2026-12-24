import 'dart:async';

import '../../domain/audio/audio_capture.dart';
import '../../domain/audio/clap_onset_detector.dart';
import '../../domain/models/measurement_provenance.dart';
import '../../infrastructure/audio/plugin_audio_lab_backend.dart';

/// Hears the learner's claps. [start] resolves once the microphone is
/// really open; [onClap] gets ms since then.
abstract interface class ClapListener {
  MeasurementSource get source;
  Future<bool> requestPermission();
  Future<void> start(void Function(int ms) onClap);
  Future<void> stop();
  Future<void> close();
}

/// Optional device interruption stream; a reported route or focus change
/// invalidates the turn, never masquerades as a learner's missed claps.
abstract interface class ClapInterruptionSource {
  Stream<AudioLabInterruption> get interruptions;
}

class MicClapListener implements ClapListener, ClapInterruptionSource {
  final _backend = PluginAudioLabBackend(livePcm: true);
  StreamSubscription<List<double>>? _samples;

  @override
  MeasurementSource get source => MeasurementSource.microphone;

  @override
  Stream<AudioLabInterruption> get interruptions => _backend.interruptions;

  @override
  Future<bool> requestPermission() => _backend.requestMicrophonePermission();

  @override
  Future<void> start(void Function(int ms) onClap) async {
    final detector = ClapOnsetDetector(onClap: onClap);
    await _samples?.cancel();
    _samples = _backend.liveSamples.listen(
      (chunk) => detector.add(chunk, _backend.liveSampleRateHz),
    );
    await _backend.startCapture();
  }

  /// Nothing is kept: the claps were the only thing read from the audio.
  @override
  Future<void> stop() async {
    await _samples?.cancel();
    _samples = null;
    await _backend.discardCapture();
  }

  @override
  Future<void> close() async {
    await _samples?.cancel();
    await _backend.close();
  }
}
