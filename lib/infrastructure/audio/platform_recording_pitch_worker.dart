import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/audio/recording_pitch_analyzer.dart';
import '../../domain/models/measurement_provenance.dart';
import 'isolate_recording_pitch_worker.dart';

/// The recording analysis worker for this platform: a native isolate on
/// devices, and on the browser build (teacher review dashboard) the same
/// [RecordingPitchAnalyzer] on the page's own thread, since the web has no
/// `dart:isolate`. A deliberate, named choice per platform, not a fallback
/// after a failure: the analysis and its rules are identical.
CancellableRecordingPitchWorker platformRecordingPitchWorker() =>
    kIsWeb ? BrowserRecordingPitchWorker() : IsolateRecordingPitchWorker();

/// Runs the analysis after one event-loop turn, so the UI can show its
/// "analysing" state first. One request at a time; a cancel settles the
/// pending request with [RecordingPitchAnalysisCancelled].
class BrowserRecordingPitchWorker implements CancellableRecordingPitchWorker {
  Completer<RecordingPitchEvidence>? _active;

  @override
  Future<RecordingPitchEvidence> analyze({
    required List<double> samples,
    required int sampleRateHz,
    MeasurementSource source = MeasurementSource.unverified,
  }) async {
    if (_active != null) throw StateError('Recording analysis already running');
    final snapshot = List<double>.unmodifiable(samples);
    final job = _active = Completer<RecordingPitchEvidence>();
    Timer.run(() {
      if (job.isCompleted) return;
      try {
        job.complete(
          RecordingPitchAnalyzer().analyze(
            samples: snapshot,
            sampleRateHz: sampleRateHz,
            source: source,
          ),
        );
      } catch (error, stack) {
        job.completeError(error, stack);
      }
    });
    try {
      return await job.future;
    } finally {
      if (identical(_active, job)) _active = null;
    }
  }

  @override
  void cancelActiveAnalysis() {
    final job = _active;
    if (job == null || job.isCompleted) return;
    _active = null;
    job.completeError(const RecordingPitchAnalysisCancelled());
  }
}
