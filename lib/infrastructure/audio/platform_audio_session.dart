import 'dart:async';
import 'dart:io';

import 'package:audio_session/audio_session.dart';

import '../../domain/audio/audio_session_port.dart';
import '../../domain/audio/capture_quality.dart';
import 'audio_route_mapping.dart';

/// [AudioSessionPort] over the audio_session plugin: the only place in the
/// app that opens the platform session.
///
/// The two recorders still set their microphone category differently, and
/// that is not changed here (it needs a device test first):
/// - exercises (`PluginAudioLabBackend`): [configureForExerciseCapture],
///   then the record plugin's default iOS options, which allow hands-free
///   Bluetooth (HFP) input;
/// - choir takes (`PluginTakeCapture`): no preset; the recorder's own iOS
///   options leave HFP out so earbuds stay on A2DP.
class PlatformAudioSession implements AudioSessionPort {
  PlatformAudioSession._();
  static final instance = PlatformAudioSession._();

  @override
  Future<Stream<AudioSessionEvent>> events() async =>
      _watch(await AudioSession.instance);

  static Stream<AudioSessionEvent> _watch(AudioSession session) {
    final subscriptions = <StreamSubscription<Object?>>[];
    late final StreamController<AudioSessionEvent> out;
    void closed() {
      if (!out.isClosed) unawaited(out.close());
    }

    out = StreamController<AudioSessionEvent>(
      onListen: () => subscriptions
        ..add(
          session.interruptionEventStream.listen(
            (event) {
              if (event.begin) {
                out.add(
                  const AudioSessionEvent(AudioSessionEventKind.focusLost),
                );
              }
            },
            onError: out.addError,
            onDone: closed,
          ),
        )
        ..add(
          session.becomingNoisyEventStream.listen(
            (_) => out.add(
              const AudioSessionEvent(AudioSessionEventKind.becameNoisy),
            ),
            onError: out.addError,
            onDone: closed,
          ),
        )
        ..add(
          session.devicesChangedEventStream.listen(
            (event) => out.add(
              AudioSessionEvent(
                AudioSessionEventKind.devicesChanged,
                devicesAddedOrRemoved:
                    event.devicesAdded.isNotEmpty ||
                    event.devicesRemoved.isNotEmpty,
              ),
            ),
            onError: out.addError,
            onDone: closed,
          ),
        ),
      onCancel: () async {
        for (final s in subscriptions) {
          await s.cancel();
        }
      },
    );
    return out.stream;
  }

  @override
  Future<AudioRouteSnapshot> currentRoute() async {
    final devices = await (await AudioSession.instance).getDevices();
    return routeFromDevices(devices, activeRouteReported: Platform.isIOS);
  }

  @override
  Future<void> configureForExerciseCapture() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
  }

  /// Whether another app is playing now. Reads only; opens nothing.
  Future<bool> otherAudioPlaying() async {
    if (Platform.isIOS) return AVAudioSession().isOtherAudioPlaying;
    if (Platform.isAndroid) return AndroidAudioManager().isMusicActive();
    return false;
  }

  /// Android attributes for a sound that follows the ringer mode; the media
  /// stream would play on a silenced phone.
  static const followsRingerMode = AndroidAudioAttributes(
    contentType: AndroidAudioContentType.sonification,
    usage: AndroidAudioUsage.assistanceSonification,
  );
}
