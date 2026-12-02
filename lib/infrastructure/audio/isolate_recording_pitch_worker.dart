import 'dart:async';
import 'dart:isolate';

import '../../domain/audio/recording_pitch_analyzer.dart';
import '../../domain/models/measurement_provenance.dart';

/// Native VM only; no silent main-isolate fallback for web/worker failures.
/// One request at a time per instance, with bounded input copied before await.
/// No IO, upload, microphone, scoring or automatic source classification.
///
/// The owner still uses an epoch to reject results already delivered to it.
class IsolateRecordingPitchWorker implements CancellableRecordingPitchWorker {
  _AnalysisJob? _active;

  @override
  Future<RecordingPitchEvidence> analyze({
    required List<double> samples,
    required int sampleRateHz,
    MeasurementSource source = MeasurementSource.unverified,
  }) async {
    if (_active != null) throw StateError('Recording analysis already running');
    // Never copy/transfer a recording outside the domain budget.
    if (sampleRateHz < 8000 ||
        sampleRateHz > 48000 ||
        samples.length >
            sampleRateHz * RecordingPitchAnalyzer.maxDurationSeconds) {
      return RecordingPitchAnalyzer().analyze(
        samples: samples,
        sampleRateHz: sampleRateHz,
        source: source,
      );
    }
    final snapshot = List<double>.unmodifiable(samples);
    final job = _active = _AnalysisJob();
    unawaited(job.start(snapshot, sampleRateHz, source));
    try {
      return await job.result.future;
    } finally {
      job.close();
      if (identical(_active, job)) _active = null;
    }
  }

  @override
  void cancelActiveAnalysis() {
    final job = _active;
    if (job == null || job.result.isCompleted) return;
    _active = null;
    job.close();
    job.result.completeError(const RecordingPitchAnalysisCancelled());
  }
}

typedef _Request = (SendPort, List<double>, int, MeasurementSource);

class _AnalysisJob {
  final result = Completer<RecordingPitchEvidence>();
  final _messages = ReceivePort();
  Isolate? _isolate;
  bool _closed = false;

  Future<void> start(
    List<double> samples,
    int sampleRateHz,
    MeasurementSource source,
  ) async {
    _messages.listen((message) {
      if (result.isCompleted) return;
      if (message is RecordingPitchEvidence) {
        result.complete(message);
      } else {
        result.completeError(
          StateError('Recording worker exited without evidence'),
        );
      }
    });
    try {
      final port = _messages.sendPort;
      final isolate = await Isolate.spawn(
        _analyze,
        (port, samples, sampleRateHz, source),
        debugName: 'resonia-recording-pitch',
        paused: true,
        onError: port,
        onExit: port,
      );
      if (_closed) {
        isolate.kill(priority: Isolate.immediate);
      } else {
        _isolate = isolate;
        isolate.resume(isolate.pauseCapability!);
      }
    } catch (error, stack) {
      if (!result.isCompleted) result.completeError(error, stack);
    }
  }

  void close() {
    if (_closed) return;
    _closed = true;
    _isolate?.kill(priority: Isolate.immediate);
    _messages.close();
  }
}

void _analyze(_Request request) {
  final (port, samples, sampleRateHz, source) = request;
  Isolate.exit(
    port,
    RecordingPitchAnalyzer().analyze(
      samples: samples,
      sampleRateHz: sampleRateHz,
      source: source,
    ),
  );
}
