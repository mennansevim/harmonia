import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'yin_pitch_frame_analyzer.dart';

/// Display-only live pitch from microphone chunks: averaged down to 16 kHz,
/// one experimental YIN frame every 20 ms over the last 64 ms. It draws the
/// singer's trace while a take runs; it never decides a take. Judgements stay
/// on the whole-recording analysis.
class LivePitchTracker {
  LivePitchTracker({required this.onPitch}) {
    _ready = _startWorker();
  }

  /// Called for analyzed hops with Hz, or null for silence/unpitched frames.
  final void Function(double? hz) onPitch;

  static const rateHz = 16000, frameSamples = 1024, hopSamples = 320;
  final _ring = Float64List(frameSamples);
  final _frame = Float64List(frameSamples);
  double _sum = 0;
  int _count = 0, _sinceHop = 0, _head = 0, _filled = 0;
  late final Future<void> _ready;
  final _handshake = Completer<SendPort?>();
  ReceivePort? _receive;
  Isolate? _isolate;
  SendPort? _send;
  Float64List? _pending;
  bool _busy = false, _closed = false;
  int _epoch = 0, _job = 0;
  Completer<void>? _idle;

  /// Completes when the current worker job and latest coalesced frame finish.
  /// This is a diagnostic/test synchronization point, not a recording gate.
  Future<void> get idle async {
    await _ready;
    await (_idle?.future ?? Future<void>.value());
  }

  Future<void> _startWorker() async {
    final receive = _receive = ReceivePort();
    receive.listen((message) {
      if (message is SendPort) {
        if (!_handshake.isCompleted) _handshake.complete(message);
        return;
      }
      if (message is! List<Object?> || message.length != 3 || _closed) return;
      final epoch = message[0] as int;
      final job = message[1] as int;
      final hz = message[2] as double?;
      if (!_busy || job != _job) return;
      _busy = false;
      if (epoch == _epoch) onPitch(hz);
      final next = _pending;
      _pending = null;
      if (next == null) {
        _idle?.complete();
        _idle = null;
      } else {
        _submit(next);
      }
    });
    final isolate = await Isolate.spawn(
      _livePitchWorker,
      receive.sendPort,
      debugName: 'resonia-live-pitch',
    );
    final send = await _handshake.future;
    if (_closed) {
      isolate.kill(priority: Isolate.immediate);
      return;
    }
    _isolate = isolate;
    _send = send;
    final next = _pending;
    _pending = null;
    if (next != null) _submit(next);
  }

  void reset() {
    _epoch++;
    _head = 0;
    _filled = 0;
    _sum = 0;
    _count = 0;
    _sinceHop = 0;
    _pending = null;
    if (!_busy) {
      _idle?.complete();
      _idle = null;
    }
  }

  /// [samples] in −1…1 at [sampleRateHz] (a whole multiple of 16 kHz is
  /// averaged exactly; other rates use the nearest whole factor).
  void add(List<double> samples, int sampleRateHz) {
    if (_closed) return;
    final factor = (sampleRateHz / rateHz).round().clamp(1, 6);
    for (final s in samples) {
      _sum += s;
      if (++_count < factor) continue;
      _ring[_head] = _sum / factor;
      _head = (_head + 1) % frameSamples;
      if (_filled < frameSamples) _filled++;
      _sum = 0;
      _count = 0;
      if (++_sinceHop >= hopSamples && _filled == frameSamples) {
        _sinceHop = 0;
        for (var i = 0; i < frameSamples; i++) {
          _frame[i] = _ring[(_head + i) % frameSamples];
        }
        _queueFrame(Float64List.fromList(_frame));
      }
    }
  }

  void _queueFrame(Float64List frame) {
    if (_closed) return;
    if (_send == null || _busy) {
      // Audio can arrive faster than a low-end device analyzes it. Keep only
      // the newest complete frame so memory is bounded and stale UI work does
      // not accumulate behind the microphone.
      _pending = frame;
      _idle ??= Completer<void>();
      return;
    }
    _submit(frame);
  }

  void _submit(Float64List frame) {
    if (_closed || _send == null) return;
    _busy = true;
    _idle ??= Completer<void>();
    _send!.send(<Object>[_epoch, ++_job, frame]);
  }

  /// Invalidates pending callbacks and terminates the native worker.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _epoch++;
    _pending = null;
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _send = null;
    _receive?.close();
    _receive = null;
    if (!_handshake.isCompleted) _handshake.complete(null);
    if (_idle != null && !_idle!.isCompleted) _idle!.complete();
    _idle = null;
  }
}

void _livePitchWorker(SendPort owner) {
  final inbox = ReceivePort();
  final analyzer = YinPitchFrameAnalyzer(
    minFrequencyHz: 60,
    maxFrequencyHz: 1100,
  );
  owner.send(inbox.sendPort);
  inbox.listen((message) {
    if (message is! List<Object> || message.length != 3) return;
    final epoch = message[0] as int;
    final job = message[1] as int;
    final frame = message[2] as Float64List;
    final estimate = analyzer.analyze(
      frame,
      sampleRateHz: LivePitchTracker.rateHz,
    );
    owner.send(<Object?>[
      epoch,
      job,
      estimate.status == PitchFrameStatus.pitched ? estimate.frequencyHz : null,
    ]);
  });
}
