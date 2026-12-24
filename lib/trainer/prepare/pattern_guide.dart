import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../domain/audio/audio_session_port.dart';
import '../app/scope.dart';
import '../audio/trainer_audio.dart';
import '../domain/trainers.dart';

/// How a guide ended: the player reached its end, it could not play or was
/// cut off (a call, headphones), or the screen stopped it.
enum GuideEnd { completed, failed, stopped }

/// Plays note guides for a warm-up screen and says where in the guide it is
/// (the personal warm-up and the choir's). It stops the sound when the app
/// leaves the front, a call comes or the audio device changes, and when the
/// screen closes. The microphone is never opened.
mixin PatternGuide<T extends StatefulWidget>
    on State<T>, TickerProvider, WidgetsBindingObserver {
  TrainerAudio? _audio;
  SoundSpec? _spec;
  late final Ticker _ticker;
  Duration _elapsed = Duration.zero;
  int _epoch = 0;
  Timer? _rest;
  final _focusSubscriptions = <StreamSubscription<dynamic>>[];
  bool _focusReady = false;

  /// Replaces the platform's interruption signals when not null.
  Stream<void>? get guideInterruptions => null;

  /// The guide could not play to its end; cleared by the next one.
  bool guideFailed = false;

  /// What is sounding (or being sung back) now, and since when.
  SoundSpec? get guideSpec => _spec;
  Duration get guideElapsed => _elapsed;
  bool get guidePlaying => _spec != null;

  /// Seconds into what is sounding or being sung back; null while the sound
  /// is still being prepared and between two of them.
  double? get guideSeconds =>
      _spec == null || _preparing ? null : _elapsed.inMicroseconds / 1e6;
  bool _preparing = false;

  /// Called after something outside the screen stopped it: the app left the
  /// front, a call, headphones.
  void onGuideHalted() {}

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_tick);
    if (guideInterruptions case final events?) {
      _watch(events);
      _focusReady = true;
    } else if (TrainerScope.read(context).liveAudio &&
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.android)) {
      unawaited(_watchPlatformFocus(TrainerScope.read(context).audioSession));
    } else {
      _focusReady = true;
    }
  }

  Future<void> _watchPlatformFocus(AudioSessionPort? session) async {
    try {
      // Without a session there is no interruption monitor: no guide.
      if (session == null) throw StateError('No audio session');
      final events = await session.events();
      if (!mounted) return;
      _watch(events);
      _focusReady = true;
    } catch (_) {
      // Do not start a guide without an interruption monitor on mobile.
      _focusReady = false;
    }
  }

  void _watch<E>(Stream<E> stream) {
    _focusSubscriptions.add(
      stream.listen(
        (_) => _interrupt(),
        onError: (Object _) => _focusUnavailable(),
        onDone: _focusUnavailable,
      ),
    );
  }

  void _focusUnavailable() {
    _focusReady = false;
    _interrupt();
  }

  void _interrupt() {
    // A pause between two keys counts too: the next one must not start.
    if (!mounted) return;
    if (!guidePlaying && !(_rest?.isActive ?? false)) {
      // Nothing runs, but a touched note may still sound.
      if (_audio case final audio?) unawaited(audio.stop());
      return;
    }
    stopGuide();
    setState(() => guideFailed = true);
    onGuideHalted();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      stopGuide();
      onGuideHalted();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final subscription in _focusSubscriptions) {
      unawaited(subscription.cancel());
    }
    _rest?.cancel();
    _ticker.dispose();
    // Never leave guide tones sounding into a screen that opens the mic.
    final audio = _audio;
    if (audio != null) unawaited(audio.stop());
    super.dispose();
  }

  void _tick(Duration elapsed) {
    final spec = _spec;
    if (spec == null) return;
    if (elapsed.inMilliseconds / 1000 >= spec.durationSeconds) _ticker.stop();
    setState(() => _elapsed = elapsed);
  }

  void stopGuide() {
    _epoch++;
    _rest?.cancel();
    final audio = _audio;
    if (audio != null) unawaited(audio.stop());
    if (_ticker.isActive) _ticker.stop();
    if (mounted && _spec != null) setState(() => _spec = null);
  }

  void _begin(SoundSpec spec, {bool preparing = false}) {
    if (_ticker.isActive) _ticker.stop();
    setState(() {
      _preparing = preparing;
      _spec = spec;
      _elapsed = Duration.zero;
      guideFailed = false;
    });
    if (!preparing) _ticker.start();
  }

  void _finish({required bool failed}) {
    if (_ticker.isActive) _ticker.stop();
    setState(() {
      _spec = null;
      guideFailed = failed;
    });
  }

  /// Plays [spec] to its end. [evenLevels] and [recordedPiano] as in
  /// [TrainerAudio.play].
  Future<GuideEnd> playGuide(
    SoundSpec spec, {
    bool evenLevels = false,
    bool recordedPiano = false,
  }) async {
    if (!_focusReady) {
      setState(() => guideFailed = true);
      return GuideEnd.failed;
    }
    final audio = _audio = TrainerScope.read(context).audio;
    _rest?.cancel();
    final epoch = ++_epoch;
    _begin(spec, preparing: true);
    var completed = false;
    await audio.play(
      spec,
      evenLevels: evenLevels,
      recordedPiano: recordedPiano,
      // Position counts from the sound, not from the wait for it.
      onStarted: () {
        if (mounted && epoch == _epoch) _begin(spec);
      },
      onPresented: () => completed = true,
    );
    if (!mounted || epoch != _epoch) return GuideEnd.stopped;
    _finish(failed: !completed);
    return completed ? GuideEnd.completed : GuideEnd.failed;
  }

  /// [spec]'s time in silence, for singing it back. The future of a stopped
  /// one never completes.
  Future<void> singBack(SoundSpec spec) async {
    ++_epoch;
    _begin(spec);
    await restGuide(spec.durationSeconds);
    _finish(failed: false);
  }

  /// One recorded piano note, for a touched jelly. Only while no guide
  /// sounds; the next guide takes over from it.
  void touchNote(int midi) {
    if (!_focusReady) return;
    final audio = _audio = TrainerScope.read(context).audio;
    unawaited(
      audio.play(
        SoundSpec([
          ToneEvent(0, 0.9, [midi]),
        ]),
        recordedPiano: true,
      ),
    );
  }

  /// A pause; [stopGuide] cancels it, and its future then never completes.
  Future<void> restGuide(double seconds) {
    final done = Completer<void>();
    _rest?.cancel();
    _rest = Timer(
      Duration(milliseconds: (seconds * 1000).round()),
      done.complete,
    );
    return done.future;
  }
}
