import 'dart:async';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';

class FakeAudioLabBackend implements AudioLabBackend, AudioRecordingReader {
  Completer<CapturedAudioSamples>? readGate;
  Completer<void>? readStarted;
  Object? readFailure;

  /// Optional PCM returned by readRecording; caller keeps `captured` in sync.
  List<double>? recordedSamples;
  MeasurementSource capturedSource = MeasurementSource.mock;
  @override
  Future<CapturedAudioSamples> readRecording() async {
    calls.add('read');
    if (readStarted case final started? when !started.isCompleted) {
      started.complete();
    }
    if (readFailure != null) throw readFailure!;
    return readGate == null
        ? CapturedAudioSamples(
            sampleRateHz: captured.sampleRateHz,
            samples: recordedSamples ?? List.filled(captured.sampleCount, 0),
            source: capturedSource,
          )
        : await readGate!.future;
  }

  final events = StreamController<AudioLabInterruption>.broadcast(sync: true);
  final calls = <String>[];
  bool permission = true;
  bool capturing = false;
  Completer<bool>? permissionGate;
  Completer<void>? permissionStarted;
  Completer<void>? startGate;
  Completer<void>? startStarted;
  Completer<PlaybackHandle>? playbackGate;
  Completer<CapturedAudio>? stopGate;
  Completer<void> playbackEnd = Completer();
  CapturedAudio captured = CapturedAudio(
    sampleRateHz: 44100,
    sampleCount: 44100,
  );
  Object? stopFailure;
  Object? stopPlaybackFailure;
  bool cleanupFails = false;
  @override
  Stream<AudioLabInterruption> get interruptions => events.stream;
  @override
  Future<bool> requestMicrophonePermission() async {
    calls.add('permission');
    if (permissionStarted case final started? when !started.isCompleted) {
      started.complete();
    }
    return permissionGate == null ? permission : await permissionGate!.future;
  }

  @override
  Future<void> startCapture() async {
    calls.add('start');
    capturing = true;
    if (startStarted case final started? when !started.isCompleted) {
      started.complete();
    }
    await startGate?.future;
  }

  @override
  Future<CapturedAudio> stopCapture() async {
    calls.add('stop');
    capturing = false;
    if (stopFailure != null) throw stopFailure!;
    return stopGate == null ? captured : await stopGate!.future;
  }

  @override
  Future<void> discardCapture() async {
    calls.add('discard');
    if (cleanupFails) throw StateError('cleanup failure');
    capturing = false;
  }

  @override
  Future<PlaybackHandle> playReference() async {
    calls.add('reference');
    return playbackGate == null
        ? PlaybackHandle(playbackEnd.future)
        : await playbackGate!.future;
  }

  @override
  Future<PlaybackHandle> playRecording() async {
    calls.add('replay');
    return PlaybackHandle(playbackEnd.future);
  }

  @override
  Future<void> stopPlayback() async {
    calls.add('stopPlayback');
    if (stopPlaybackFailure != null) throw stopPlaybackFailure!;
  }

  @override
  Future<void> close() async {
    calls.add('close');
    capturing = false;
    await events.close();
  }
}

class FakeRoutedAudioLabBackend extends FakeAudioLabBackend
    implements AudioRouteProbe, InputLevelSource {
  final levels = StreamController<double>.broadcast(sync: true);
  @override
  Stream<double> get inputLevelDb => levels.stream;

  @override
  MeasurementProvenance get inputLevelProvenance => const MeasurementProvenance(
    source: MeasurementSource.mock,
    analyzerVersion: 'fake-input-level-v1',
  );

  AudioRouteSnapshot route = const AudioRouteSnapshot(
    input: AudioRouteKind.builtIn,
    output: AudioRouteKind.wired,
  );
  Object? routeFailure;
  @override
  Future<AudioRouteSnapshot> currentRoute() async {
    calls.add('route');
    if (routeFailure != null) throw routeFailure!;
    return route;
  }

  /// Sets matching metadata + PCM for the next stop/read pair.
  void nextClip(
    List<double> samples, {
    int sampleRateHz = 16000,
    MeasurementSource source = MeasurementSource.mock,
  }) {
    recordedSamples = samples;
    capturedSource = source;
    captured = CapturedAudio(
      sampleRateHz: sampleRateHz,
      sampleCount: samples.length,
    );
  }
}
