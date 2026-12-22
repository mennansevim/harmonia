import 'capture_quality.dart';

/// What the platform's audio session reports while a sound plays or the
/// microphone is open.
enum AudioSessionEventKind {
  /// Another app or a call took the audio (an interruption began).
  focusLost,

  /// Headphones were pulled out ("becoming noisy").
  becameNoisy,

  /// An audio device appeared or went away.
  devicesChanged,
}

class AudioSessionEvent {
  const AudioSessionEvent(this.kind, {this.devicesAddedOrRemoved = false});
  final AudioSessionEventKind kind;

  /// For [AudioSessionEventKind.devicesChanged]: the report listed at least
  /// one added or removed device. Some listeners react only then.
  final bool devicesAddedOrRemoved;
}

/// The one owner of the platform audio session (R12). Exercises, the choir
/// take engine and the guided warm-up read the same events and route from
/// here instead of each opening the session themselves.
///
/// Device-unverified: category, Bluetooth and interruption behaviour must
/// be checked on a real phone (AUDIO_TESTING.md, device day list).
abstract interface class AudioSessionPort {
  /// A stream of session events; throws when the session cannot be opened.
  /// Each call gives its own stream: cancelling it stops only that watch.
  /// Interruption ends are not reported. A platform stream error arrives as
  /// a stream error, and the stream closes if the platform stops reporting.
  Future<Stream<AudioSessionEvent>> events();

  /// The route sound and the microphone use now (iOS: the active route;
  /// Android: inferred from the device list).
  Future<AudioRouteSnapshot> currentRoute();

  /// The session preset the exercise capture backend has always set before
  /// opening the recorder: the plain playback ("music") preset. The record
  /// plugin then sets its own recording category when capture starts.
  Future<void> configureForExerciseCapture();
}
