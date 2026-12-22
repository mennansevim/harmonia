import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import '../../application/koro_round_history.dart';
import '../../application/microphone_permission_recovery.dart';
import '../../domain/audio/audio_capture.dart';
import '../../domain/audio/capture_quality.dart';
import '../../domain/audio/live_pitch_tracker.dart';
import '../../domain/audio/target_pitch_analyzer.dart';
import '../../domain/analytics/product_event.dart';
import '../../domain/models/measurement_provenance.dart';
import '../../infrastructure/audio/just_audio_clip_player.dart';
import '../../infrastructure/audio/plugin_audio_lab_backend.dart';
import '../../infrastructure/permissions/permission_handler_microphone_recovery.dart';
import '../../choir/app/choir_scope.dart';
import '../../choir/app/range_share_card.dart';
import '../app/scope.dart';
import '../domain/music.dart';
import '../domain/trainers.dart';
import '../ui/audio_reactive_orb.dart';
import '../ui/first_time_tip.dart';
import '../ui/kit.dart';
import '../ui/motion.dart';
import '../ui/range_dial.dart';
import 'range_insight.dart';
import 'range_ladder.dart';
import 'range_leaderboard_view.dart';
import 'range_result_share.dart';
import 'range_score.dart';
import 'range_visuals.dart';
import 'pulse_chain.dart';
import 'particle_flow.dart';
import '../../domain/lang.dart';
import '../ui/mascot_clip.dart';
import '../ui/mascot_catalog.dart';
import '../ui/mascot_characters.dart';

/// One sung take reduced to a single representative pitch, or a reason why
/// no pitch is reported. Never a score.
class RangeTake {
  const RangeTake.pitch(
    double this.hz, {
    this.source = MeasurementSource.unverified,
    this.analyzerVersion = 'unknown',
  }) : failure = null;
  const RangeTake.failed(
    String this.failure, {
    this.source = MeasurementSource.unverified,
    this.analyzerVersion = 'unknown',
  }) : hz = null;
  final double? hz;
  final String? failure;
  final MeasurementSource source;
  final String analyzerVersion;
}

abstract interface class RangeProbe {
  Future<bool> requestPermission();
  Stream<double> get levelDb;

  /// [targetHz]: the note the singer repeats; null for the comfortable
  /// "aa" that only picks the first note.
  Future<RangeTake> record(Duration duration, {double? targetHz});
  Future<void> close();
}

/// A probe that can also show the pitch while a take runs. Display only:
/// the take is still judged on the whole recording by [record].
abstract interface class LivePitchProbe {
  /// Hz every ~20 ms during a take, null when no clear pitch is heard.
  Stream<double?> get livePitchHz;
}

class RangeCaptureCleanupFailure extends StateError {
  RangeCaptureCleanupFailure() : super('Range capture cleanup failed');
}

class RangeCaptureRouteChanged extends StateError {
  RangeCaptureRouteChanged() : super('Range capture route changed');
}

abstract interface class InterruptibleRangeProbe {
  Stream<AudioLabInterruption> get interruptions;
  Future<void> cancel();
}

/// PITCH-MPM-01: a take is judged the way the Agora Voice web range test
/// judges it — MPM frames around the target, the median of the clear ones.
/// The spread is kept for display, never a reason to reject a held note
/// (one octave-slipped frame used to fail a steady take as "wavered").
/// Too few clear frames is unmeasured, never guessed.
RangeTake evaluateRangeTake(TargetPitchResult result) {
  RangeTake failed(String message) => RangeTake.failed(
    message,
    source: result.provenance.source,
    analyzerVersion: result.provenance.analyzerVersion,
  );
  if (result.totalFrames == 0) {
    return failed(
      tr(
        'Kayıt çok kısa ya da okunamadı.',
        'The recording was too short or could not be read.',
      ),
    );
  }
  final hz = result.frequencyHz;
  if (hz == null) {
    return failed(
      tr(
        'Net bir ses duyulamadı. Biraz daha yüksek sesle, sabit tut.',
        'No clear voice was heard. A little louder, and hold it steady.',
      ),
    );
  }
  return RangeTake.pitch(
    hz,
    source: result.provenance.source,
    analyzerVersion: result.provenance.analyzerVersion,
  );
}

class MicRangeProbe
    implements RangeProbe, LivePitchProbe, InterruptibleRangeProbe {
  MicRangeProbe({AudioLabBackend? backend})
    : _backend =
          backend ??
          PluginAudioLabBackend(livePcm: true, voiceProcessing: true) {
    if (_backend is! AudioRecordingReader) {
      throw ArgumentError('Range capture must expose its owned PCM');
    }
    if (_backend case final LiveSampleSource live) {
      _samples = live.liveSamples.listen(
        (chunk) => _tracker.add(chunk, live.liveSampleRateHz),
      );
    }
  }
  final AudioLabBackend _backend;
  final _pitch = StreamController<double?>.broadcast();
  late final _tracker = LivePitchTracker(
    onPitch: (hz) {
      if (!_pitch.isClosed) _pitch.add(hz);
    },
  );
  StreamSubscription<List<double>>? _samples;
  Future<bool>? _permission;
  Future<RangeTake>? _take;
  Future<void>? _closing;
  Timer? _timer;
  Completer<void>? _wake;
  int _epoch = 0;
  bool _cleanupFailed = false;
  String? _sessionRoute;
  int? _sessionSampleRate;
  MeasurementSource? _sessionSource;

  void _resetSessionFormat() {
    _sessionRoute = null;
    _sessionSampleRate = null;
    _sessionSource = null;
  }

  @override
  Stream<double?> get livePitchHz => _pitch.stream;

  @override
  Stream<AudioLabInterruption> get interruptions => _backend.interruptions;

  @override
  Stream<double> get levelDb => switch (_backend) {
    final InputLevelSource levels => levels.inputLevelDb,
    _ => const Stream.empty(),
  };

  @override
  Future<bool> requestPermission() {
    if (_closing != null || _cleanupFailed || _take != null) {
      return Future.value(false);
    }
    return _permission ??= _backend
        .requestMicrophonePermission()
        .then((granted) {
          if (granted) _resetSessionFormat();
          return granted;
        })
        .whenComplete(() => _permission = null);
  }

  @override
  Future<RangeTake> record(Duration duration, {double? targetHz}) {
    if (_cleanupFailed) return Future.error(RangeCaptureCleanupFailure());
    if (_closing != null ||
        _cleanupFailed ||
        _take != null ||
        _permission != null) {
      return Future.error(StateError('Range probe is busy or closed'));
    }
    final epoch = ++_epoch;
    return _take = _record(
      duration,
      targetHz,
      epoch,
    ).whenComplete(() => _take = null);
  }

  void _requireCurrent(int epoch) {
    if (epoch != _epoch) throw StateError('Range take cancelled');
  }

  Future<AudioRouteSnapshot> _route() async {
    final backend = _backend;
    if (backend is! AudioRouteProbe) return const AudioRouteSnapshot.unknown();
    try {
      return await (backend as AudioRouteProbe).currentRoute();
    } catch (_) {
      return const AudioRouteSnapshot.unknown();
    }
  }

  Future<RangeTake> _record(
    Duration duration,
    double? targetHz,
    int epoch,
  ) async {
    _tracker.reset();
    final CapturedAudioSamples samples;
    try {
      final startRoute = await _route();
      _requireCurrent(epoch);
      if (_sessionRoute != null && _sessionRoute != startRoute.signature) {
        throw RangeCaptureRouteChanged();
      }
      await _backend.startCapture();
      _requireCurrent(epoch);
      final wake = _wake = Completer<void>();
      _timer = Timer(duration, wake.complete);
      await wake.future;
      _requireCurrent(epoch);
      final wav = await _backend.stopCapture();
      _requireCurrent(epoch);
      final endRoute = await _route();
      _requireCurrent(epoch);
      if (startRoute.signature != endRoute.signature) {
        throw RangeCaptureRouteChanged();
      }
      if (wav.sampleRateHz > 48000 ||
          wav.sampleCount <
              TargetPitchAnalyzer.windowFor(null, wav.sampleRateHz) ||
          (_sessionSampleRate != null &&
              _sessionSampleRate != wav.sampleRateHz)) {
        throw const FormatException(
          'Unsupported or changed range capture format',
        );
      }
      samples = await (_backend as AudioRecordingReader).readRecording();
      _requireCurrent(epoch);
      if (wav.sampleRateHz != samples.sampleRateHz ||
          wav.sampleCount != samples.samples.length) {
        throw const FormatException('Range capture metadata mismatch');
      }
      if (samples.source == MeasurementSource.touch ||
          (_sessionSource != null && _sessionSource != samples.source) ||
          samples.samples.any((x) => !x.isFinite || x.abs() > 1)) {
        throw const FormatException(
          'Invalid or changed range capture evidence',
        );
      }
      // Bind subsequent takes to the first accepted recording's format/origin.
      _sessionRoute ??= startRoute.signature;
      _sessionSampleRate ??= wav.sampleRateHz;
      _sessionSource ??= samples.source;
    } finally {
      _timer?.cancel();
      _wake = null;
      try {
        await _backend.discardCapture();
      } catch (_) {
        _cleanupFailed = true;
        throw RangeCaptureCleanupFailure();
      }
    }
    _requireCurrent(epoch);
    final pcm = samples.samples;
    final rate = samples.sampleRateHz;
    final source = samples.source;
    final result = await Isolate.run(
      () => TargetPitchAnalyzer().analyze(
        samples: pcm,
        sampleRateHz: rate,
        targetHz: targetHz,
        source: source,
      ),
      debugName: 'resonia-range-pitch',
    );
    _requireCurrent(epoch);
    return evaluateRangeTake(result);
  }

  @override
  Future<void> cancel() async {
    ++_epoch;
    _resetSessionFormat();
    _timer?.cancel();
    final wake = _wake;
    if (wake != null && !wake.isCompleted) wake.complete();
    try {
      await _permission;
    } catch (_) {}
    try {
      await _take;
    } catch (_) {
      // The cancelled take must not be published.
    }
    if (_cleanupFailed) throw RangeCaptureCleanupFailure();
  }

  @override
  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    try {
      try {
        await _permission;
      } catch (_) {}
      await cancel();
    } finally {
      try {
        await _samples?.cancel();
        await _tracker.close();
        await _pitch.close();
      } finally {
        await _backend.close();
      }
    }
  }
}

VoicePart? suggestPart(int low, int high) {
  if (high - low < 5) return null;
  VoicePart? best;
  var bestScore = -1.0;
  for (final p in VoicePart.values) {
    final overlap =
        (high < p.high ? high : p.high) - (low > p.low ? low : p.low);
    final centre = ((low + high) / 2 - (p.low + p.high) / 2).abs();
    final score = overlap - centre * 0.1;
    if (overlap > 0 && score > bestScore) {
      bestScore = score;
      best = p;
    }
  }
  return best;
}

enum _Stage {
  intro,
  denied,
  comfortListening,
  comfortFailed,
  referenceFailed,
  playing,
  listening,
  feedback,
  turn,
  result,
}

/// Separate voice-detection screen: play-and-listen range ladder (the
/// author's Agora method). Each piano note is played first, then the singer
/// repeats it; no gender or voice-group question is asked.
class RangeTestScreen extends StatefulWidget {
  const RangeTestScreen({
    super.key,
    this.probe,
    this.recovery,
    this.playNote,
    this.referencePlayer,
    this.pause = const Duration(milliseconds: 900),
    this.measuredByMicrophone,
  });
  final RangeProbe? probe;

  /// Whether the takes came from the device microphone. Only such a result
  /// may be shared with a choir; defaults to "the probe is the microphone".
  /// Tests that drive the screen with a scripted probe set it explicitly.
  final bool? measuredByMicrophone;
  final MicrophonePermissionRecovery? recovery;

  /// Plays one reference note and completes when it is over; defaults to
  /// the shared trainer audio (recorded piano when cleared, else synth).
  final Future<void> Function(int midi)? playNote;
  final ReferenceClipPlayer? referencePlayer;

  /// How long feedback stays before the next note.
  final Duration pause;
  @override
  State<RangeTestScreen> createState() => _RangeTestScreenState();
}

/// Long enough for the microphone to open and the singer to react after
/// the piano; leading silence is trimmed by [evaluateRangeEvidence].
const _takeLength = Duration(seconds: 3);

class _RangeTestScreenState extends State<RangeTestScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  RangeProbe? _probe;
  ReferenceClipPlayer? _player;
  _Stage _stage = _Stage.intro;
  RangeLadder? _ladder;
  RangeAttempt? _last;

  /// This run's score and its place among the learner's saved tests.
  RangeScore? _score;
  int? _tests;
  DateTime? _finishedAt;
  String? _failure;
  bool _referenceCleanupFailed = false;
  bool _active = true;
  bool _permissionPending = false;
  Future<void>? _interruptCleanup;
  StreamSubscription<AudioLabInterruption>? _interruptions;
  double _level = -60;
  StreamSubscription<double>? _levels;
  StreamSubscription<double?>? _pitches;

  /// Live display trace of the current take (MIDI, null = unpitched).
  final List<double?> _trace = [];

  /// The newest live estimate and a count of all estimates this take. The
  /// marker follows these, not [_trace]: the trace stops at
  /// [rangeTracePoints], and a full trace once froze the marker and let it
  /// fade while the singer was still holding the note.
  double? _livePitch;
  int _pitchSerial = 0;
  late final AnimationController _flash;

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _active = state == null || state == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    // Decode the mascot clips' first frames now, so none appears late.
    final store = TrainerScope.read(context).store;
    if (store.showMascot) {
      MascotClipView.warmUp(resolveMascot(store.mascotId, store.ownedMascots));
    }
    _flash = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  bool _skip = false;
  int _run = 0;
  bool _saved = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive && _permissionPending) return;
    _active = state == AppLifecycleState.resumed;
    if (!_active) _interrupt();
  }

  void _interrupt({String? failure}) {
    if (!mounted || _interruptCleanup != null) return;
    if (!_permissionPending &&
        !const {
          _Stage.comfortListening,
          _Stage.playing,
          _Stage.listening,
          _Stage.feedback,
          _Stage.turn,
        }.contains(_stage)) {
      return;
    }
    ++_run;
    _flash.stop();
    setState(() {
      _ladder = null;
      _last = null;
      _score = null;
      _skip = false;
      _failure =
          failure ??
          tr(
            'Ölçüm kesildi. Bu deneme kaydedilmedi.',
            'The measurement was interrupted. This attempt was not saved.',
          );
      _stage = _Stage.referenceFailed;
    });
    _interruptCleanup = _releaseInterruptedRun()
        .catchError((Object _) {
          _referenceCleanupFailed = true;
          _failure = tr(
            'Ses kaynakları kapatılamadı. Ekranı kapatıp yeniden aç.',
            'Audio cleanup failed. Close and reopen this screen.',
          );
        })
        .whenComplete(() {
          _interruptCleanup = null;
          if (mounted) setState(() {});
        });
  }

  Future<void> _releaseInterruptedRun() async {
    final probe = _probe;
    await Future.wait<void>([
      if (_player != null) _player!.stop(),
      if (probe is InterruptibleRangeProbe)
        (probe as InterruptibleRangeProbe).cancel()
      else if (probe != null)
        probe.close().then((_) => throw RangeCaptureCleanupFailure()),
    ]);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _interruptions?.cancel().ignore();
    _run++;
    _levels?.cancel();
    _pitches?.cancel();
    _flash.dispose();
    _player?.close().ignore();
    final cleanup = _interruptCleanup ?? Future<void>.value();
    cleanup.then((_) async => _probe?.close()).ignore();
    super.dispose();
  }

  RangeProbe _ensureProbe() {
    final probe = _probe ??= widget.probe ?? MicRangeProbe();
    if (probe is InterruptibleRangeProbe) {
      _interruptions ??= (probe as InterruptibleRangeProbe).interruptions
          .listen((_) => _interrupt(), onError: (Object _) => _interrupt());
    }
    return probe;
  }

  Future<void> _play(int midi, int run) async {
    if (widget.playNote case final play?) {
      await play(midi);
      return;
    }
    final audio = TrainerScope.read(context).audio;
    final wav = await audio.render(
      SoundSpec([
        ToneEvent(0, 1.3, [midi]),
      ]),
    );
    if (!_live(run)) return;
    final player = _player ??=
        widget.referencePlayer ??
        JustAudioClipPlayer(requireNaturalCompletion: true);
    final handle = await player.playWav(wav.encode());
    await handle.completed;
  }

  Future<void> _start() async {
    if (!_active ||
        _permissionPending ||
        _interruptCleanup != null ||
        _referenceCleanupFailed) {
      return;
    }
    final run = ++_run;
    final probe = _ensureProbe();
    bool granted;
    _permissionPending = true;
    try {
      granted = await probe.requestPermission();
    } catch (_) {
      granted = false;
    } finally {
      _permissionPending = false;
    }
    if (!_live(run)) return;
    if (!granted) {
      setState(() => _stage = _Stage.denied);
      return;
    }
    _levels ??= probe.levelDb.listen((db) {
      if (mounted) setState(() => _level = db);
    });
    if (probe is LivePitchProbe) {
      _pitches ??= (probe as LivePitchProbe).livePitchHz.listen((hz) {
        if (!mounted || _stage != _Stage.listening) return;
        final midi = hz == null ? null : hzToMidi(hz);
        setState(() {
          _livePitch = midi;
          _pitchSerial++;
          if (_trace.length < rangeTracePoints) _trace.add(midi);
        });
      });
    }
    // "Başla" starts at once (user decision 2026-11-22): no second page
    // and second tap before the comfortable "aa" is heard.
    await _comfort();
  }

  Future<RangeTake?> _take({int? targetMidi}) async {
    final run = _run;
    try {
      return await _ensureProbe().record(
        _takeLength,
        targetHz: targetMidi == null ? null : midiToHz(targetMidi),
      );
    } on RangeCaptureRouteChanged {
      if (_live(run)) _interrupt();
      return null;
    } on RangeCaptureCleanupFailure {
      if (_live(run)) {
        setState(() {
          _referenceCleanupFailed = true;
          _failure = tr(
            'Ses kaynakları kapatılamadı. Ekranı kapatıp yeniden aç.',
            'Audio cleanup failed. Close and reopen this screen.',
          );
          _stage = _Stage.referenceFailed;
        });
      }
      return null;
    } catch (_) {
      // Transport/decoder errors aren't measured misses. In particular they
      // must not end a direction and save earlier reached notes as a range.
      if (_live(run)) {
        _interrupt(
          failure: tr(
            'Kayıt işlenemedi. Bu deneme kaydedilmedi; yeniden dene.',
            'The recording could not be processed. This attempt was not saved; try again.',
          ),
        );
      }
      return null;
    }
  }

  /// A comfortable "aa" sets the first note, instead of asking for a voice
  /// group or gender.
  Future<void> _comfort() async {
    if (!_active || _interruptCleanup != null || _referenceCleanupFailed) {
      return;
    }
    final run = ++_run;
    setState(() => _stage = _Stage.comfortListening);
    final take = await _take();
    if (!_live(run) || take == null) return;
    if (take.hz == null) {
      setState(() {
        _failure = take.failure;
        _stage = _Stage.comfortFailed;
      });
      return;
    }
    _begin(startFromComfort(take.hz));
  }

  void _begin(int startMidi) {
    if (!_active || _interruptCleanup != null || _referenceCleanupFailed) {
      return;
    }
    _ladder = RangeLadder.start(startMidi);
    _last = null;
    _saved = false;
    _loop(++_run);
  }

  bool _live(int run) => mounted && run == _run;

  Future<void> _loop(int run) async {
    while (_live(run) && !_ladder!.done) {
      if (_consumeSkip()) {
        if (_ladder!.done) break;
        await _turn(run);
        continue;
      }
      setState(() => _stage = _Stage.playing);
      try {
        await _play(_ladder!.currentMidi, run);
      } catch (_) {
        if (!_live(run)) return;
        try {
          await _player?.stop();
        } catch (_) {
          // No microphone may be opened after a failed reference.
          if (!_live(run)) return;
          setState(() {
            _failure = tr(
              'Ses kaynakları kapatılamadı. Ekranı kapatıp yeniden aç.',
              'Audio cleanup failed. Close and reopen this screen.',
            );
            _referenceCleanupFailed = true;
            _stage = _Stage.referenceFailed;
          });
          return;
        }
        if (!_live(run)) return;
        setState(() {
          _failure = tr(
            'Referans tamamlanmadı. Bu ölçüm kaydedilmedi.',
            'The reference did not finish. This measurement was not saved.',
          );
          _stage = _Stage.referenceFailed;
        });
        return;
      }
      if (!_live(run)) return;
      if (_consumeSkip()) {
        if (_ladder!.done) break;
        await _turn(run);
        continue;
      }
      setState(() {
        _trace.clear();
        _livePitch = null;
        _stage = _Stage.listening;
      });
      final take = await _take(targetMidi: _ladder!.currentMidi);
      if (!_live(run) || take == null) return;
      if (_consumeSkip()) {
        if (_ladder!.done) break;
        await _turn(run);
        continue;
      }
      final before = _ladder!.direction;
      setState(() {
        _ladder = _ladder!.record(
          take.hz,
          source: take.source,
          analyzerVersion: take.analyzerVersion,
        );
        _last = _ladder!.log.last;
        _failure = take.failure;
        _stage = _Stage.feedback;
      });
      if (_last!.judgement.match == RangeMatch.matched) {
        _flash.forward(from: 0);
      }
      await Future<void>.delayed(widget.pause);
      if (!_live(run)) return;
      if (!_ladder!.done && _ladder!.direction != before) await _turn(run);
    }
    if (_live(run)) _finish();
  }

  Future<void> _turn(int run) async {
    setState(() => _stage = _Stage.turn);
    await Future<void>.delayed(widget.pause * 2);
  }

  bool _consumeSkip() {
    if (!_skip) return false;
    _skip = false;
    _ladder = _ladder!.skipDirection();
    return true;
  }

  void _finish() {
    final bounds = _ladder!.bounds;
    if (bounds != null && !_saved) {
      _saved = true;
      final store = TrainerScope.of(context).store;
      _finishedAt = store.now.toUtc();
      final score = _score = RangeScore.of(_ladder!);
      final progressEligible = RangeScore.isProgressEligible(_ladder!);
      if (progressEligible) {
        store.koroRange = '${bounds.lowMidi}-${bounds.highMidi}';
        store.markVoiceDone();
        // The measured range picks the practice register; nobody is asked
        // for a voice group. Settings can still change it.
        final part = suggestPart(bounds.lowMidi, bounds.highMidi);
        if (part != null) store.voicePart = part.name;
      }
      if (score != null && progressEligible) {
        store.addRangeScore(
          score.points,
          lowMidi: bounds.lowMidi,
          highMidi: bounds.highMidi,
        );
        _tests = store.rangeScores.length;
        final id = newKoroRoundId();
        unawaited(
          recordKoroRound(
            TrainerScope.read(context).history,
            score.toResult(
              ladder: _ladder!,
              sessionId: id,
              createdAt: _finishedAt!,
            ),
            attemptId: id,
          ),
        );
      }
      if (progressEligible) store.save();
    }
    setState(() => _stage = _Stage.result);
  }

  void _restart() {
    if (!_active ||
        _permissionPending ||
        _interruptCleanup != null ||
        _referenceCleanupFailed) {
      return;
    }
    _run++;
    setState(() {
      _ladder = null;
      _last = null;
      _score = null;
      _tests = null;
      _skip = false;
    });
    unawaited(_start());
  }

  double get _progress => switch (_stage) {
    _Stage.intro || _Stage.denied => 0.05,
    _Stage.comfortListening || _Stage.comfortFailed => 0.15,
    _Stage.result => 1,
    _ => _ladder?.direction == RangeDirection.down ? 0.66 : 0.4,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TC.canvas,
    body: SafeArea(
      child: Column(
        children: [
          TopBar(
            title: tr('Ses aralığı', 'Vocal range'),
            progress: _progress,
            progressColor: TC.koro,
          ),
          Expanded(child: _body()),
        ],
      ),
    ),
  );

  Future<void> _openSettings() async {
    try {
      await (widget.recovery ?? const PermissionHandlerMicrophoneRecovery())
          .openAppSettings();
    } catch (_) {
      // The page already spells out the manual path to the setting.
    }
  }

  Widget _body() {
    final notation = TrainerScope.of(context).store.notation;
    String name(int midi) => PitchClass.midiName(midi, notation);
    switch (_stage) {
      case _Stage.intro:
        return _Page(
          icon: Ic.mic,
          hero: mascotEnabled(context)
              ? const PopIn(
                  child: MascotView(
                    MascotState.listening,
                    size: 112,
                    still: true,
                  ),
                )
              : null,
          title: tr('Ses aralığını bul', 'Find your range'),
          body: tr(
            'Başla\'ya basınca rahat bir "yaa" söyle. Mikrofon gerekir.',
            'After Start, sing an easy "yah". A microphone is needed.',
          ),
          footer: const _RangeIntroSteps(),
          button: tr('Başla', 'Start'),
          onPressed: _start,
          secondary: tr('Şimdi değil', 'Not now'),
          onSecondary: () => Navigator.maybePop(context),
        );
      case _Stage.denied:
        return _Page(
          icon: Ic.lock,
          title: tr('Mikrofon izni gerekli', 'Microphone permission needed'),
          body: tr(
            'Ses aralığını ölçmek için mikrofon izni ver. iOS Ayarlar > Vocalart > Mikrofon\'dan açabilirsin.',
            'Allow the microphone to measure your range. You can turn it on in iOS Settings > Vocalart > Microphone.',
          ),
          // A denied prompt never reappears on iOS: retrying alone is a dead end.
          button: tr('Ayarları aç', 'Open Settings'),
          onPressed: _openSettings,
          secondary: tr('Tekrar dene', 'Try again'),
          onSecondary: _start,
        );
      case _Stage.comfortListening:
        return _Page(
          icon: Ic.audioLines,
          hero: AudioReactiveOrb(
            key: const Key('range_orb'),
            phase: OrbPhase.listening,
            levelDb: _level,
            style: OrbStyle.dots,
          ),
          title: tr('Dinliyorum…', 'Listening…'),
          body: tr(
            'Konuşur gibi, zorlamadan bir "yaa" söyle. Başlangıç notasını bundan seçeriz.',
            'Sing an easy "yah", like speaking. We pick the starting note from it.',
          ),
          footer: _LevelBar(db: _level),
        );
      case _Stage.comfortFailed:
        return _Page(
          icon: Ic.circleHelp,
          title: tr('Ölçülemedi', 'Not measured'),
          body: _failure ?? '',
          button: tr('Tekrar söyle', 'Sing again'),
          onPressed: _comfort,
          secondary: tr(
            '${name(neutralStartMidi)} notasından başla',
            'Start from ${name(neutralStartMidi)}',
          ),
          onSecondary: () => _begin(neutralStartMidi),
        );
      case _Stage.referenceFailed:
        return _Page(
          icon: Ic.circleHelp,
          title: tr('Ölçülemedi', 'Not measured'),
          body: _failure ?? '',
          button: _referenceCleanupFailed
              ? tr('Kapat', 'Close')
              : tr('Tekrar dene', 'Try again'),
          onPressed: _referenceCleanupFailed
              ? () => Navigator.maybePop(context)
              : _restart,
        );
      case _Stage.playing:
      case _Stage.listening:
      case _Stage.feedback:
      case _Stage.turn:
        // RANGE-MASCOT-OFF: no mascot while measuring; it pulled the eye
        // off the note lane (user decision 2026-11-24). Intro and result
        // keep theirs.
        return _LadderView(
          ladder: _ladder!,
          stage: _stage,
          last: _last,
          failure: _failure,
          level: _level,
          livePitch: _livePitch,
          pitchSerial: _pitchSerial,
          flash: _flash,
          notation: notation,
          onSkip: _stage == _Stage.playing || _stage == _Stage.listening
              ? () => setState(() => _skip = true)
              : null,
          skipping: _skip,
        );
      case _Stage.result:
        final bounds = _ladder?.bounds;
        if (bounds == null) {
          return _Page(
            icon: Ic.moveVertical,
            title: tr('Aralık çıkmadı', 'No range yet'),
            body: tr(
              'En az iki notayı aynı oktavda tutturmak gerekiyor. Bu deneme kaydedilmedi. Sessiz bir yerde, telefonu yüz hizasında tutup tekrar dene.',
              'At least two notes must be matched in the same octave. This attempt was not saved. Try again somewhere quiet, phone at face height.',
            ),
            button: tr('Tekrar dene', 'Try again'),
            onPressed: _restart,
            secondary: tr('Kapat', 'Close'),
            onSecondary: () => Navigator.maybePop(context),
          );
        }
        final store = TrainerScope.of(context).store;
        final low = bounds.lowMidi;
        final high = bounds.highMidi;
        // Short: a compact header and the dial, then the results grouped
        // as story cards the learner swipes (design E "Hikâye", 2026-12-06);
        // the keyboard and voice parts stay one tap away.
        final eligible =
            _score != null && RangeScore.isProgressEligible(_ladder!);
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                children: [
                  if (mascotEnabled(context)) ...[
                    const Center(
                      child: PopIn(
                        child: MascotView(
                          MascotState.celebrate,
                          size: 64,
                          playClip: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  Text(
                    tr('Test tamamlandı', 'Test complete'),
                    textAlign: TextAlign.center,
                    style: TT.h2,
                  ),
                  const SizedBox(height: 12),
                  HeroCard(
                    ring: false,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                    child: Column(
                      children: [
                        RangeDial(
                          low: low,
                          high: high,
                          notation: notation,
                          size: 210,
                          dark: true,
                          center: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${name(low)} – ${name(high)}',
                                key: const Key('range_result'),
                                textAlign: TextAlign.center,
                                style: TT.h3.copyWith(color: TC.onHero),
                              ),
                              if (store.part case final part?)
                                Text(
                                  part.title,
                                  style: TextStyle(
                                    color: TC.heroMuted,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          tr(
                            '${bounds.semitones} yarım ses · ${_octaves(bounds.semitones)} oktav',
                            '${bounds.semitones} semitones · ${_octaves(bounds.semitones)} octaves',
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: TC.heroMuted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ResultStories(
                    pages: [
                      if (_score case final score?) _PointsPage(score: score),
                      if (_score != null)
                        _tests == null
                            ? _StoryText(
                                key: const Key('range_leader_unsaved'),
                                title: tr('Sıralama', 'Ranking'),
                                body: tr(
                                  'Bu deneme kaydedilmedi; sıralamaya girmez.',
                                  'This attempt was not saved; it is not ranked.',
                                ),
                              )
                            : const RangeRankStory(),
                      if (eligible)
                        _InsightPage(
                          insight: RangeInsight(
                            semitones: bounds.semitones,
                            matchedNotes: _ladder!.reached.length,
                          ),
                        ),
                      _StoryText(
                        key: const Key('range_practice_part'),
                        title: tr('Çalışma aralığın', 'Practice range'),
                        headline:
                            store.part?.title ?? tr('Belirsiz', 'Unclear'),
                        body: tr(
                          'Dersler bu aralıkta çalar; Ayarlar\'dan değiştirebilirsin. Ses tipi kararı değildir.',
                          'Lessons play in this range; change it in Settings. Not a voice type.',
                        ),
                      ),
                    ],
                  ),
                  if (_score case final score?) ...[
                    const SizedBox(height: 10),
                    SoftButton(
                      key: const Key('range_public_card_open'),
                      label: tr('Sonuç kartını paylaş', 'Share result card'),
                      onPressed: () {
                        final research = TrainerScope.of(context).research;
                        research?.record(ProductEventName.rangeShareCardOpened);
                        showTrainerSheet<void>(
                          context,
                          (_) => RangeResultShareSheet(
                            result: RangeShareSnapshot(
                              lowMidi: low,
                              highMidi: high,
                              matchScore: score.points,
                            ),
                            notation: notation,
                            appLink: configuredRangeAppLink(),
                            onShareRequested: () => research?.record(
                              ProductEventName.rangeShareRequested,
                            ),
                          ),
                        );
                      },
                    ),
                    if (ChoirScope.maybeOf(context) != null &&
                        (widget.measuredByMicrophone ??
                            _probe is MicRangeProbe))
                      RangeShareCard(
                        lowMidi: low,
                        highMidi: high,
                        matchScore: score.points,
                        modelVersion: rangeScoreModelVersion,
                        measuredAt: _finishedAt ?? store.now,
                      ),
                  ],
                  const SizedBox(height: 4),
                  // Keyboard and voice parts: reference, one tap away.
                  Theme(
                    data: Theme.of(
                      context,
                    ).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      key: const Key('range_parts'),
                      tilePadding: const EdgeInsets.symmetric(horizontal: 4),
                      childrenPadding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                      title: Text(tr('Ayrıntılar', 'Details'), style: TT.title),
                      children: [
                        KeyboardMap(
                          low: (low - 3).clamp(rangeLadderNotes.first, low),
                          high: (high + 3).clamp(high, rangeLadderNotes.last),
                          reached: _ladder!.reached.toSet(),
                          notation: notation,
                          bracket: true,
                        ),
                        const SizedBox(height: 12),
                        _RangeChart(low: low, high: high, notation: notation),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BigButton(
                    label: tr('Bitti', 'Done'),
                    onPressed: () => Navigator.pop(context),
                  ),
                  TextLink(
                    tr('Testi tekrarla', 'Repeat the test'),
                    onTap: _restart,
                  ),
                ],
              ),
            ),
          ],
        );
    }
  }
}

String _pct(double v) => '${v.round()}';

String _octaves(int semitones) =>
    (semitones / 12).toStringAsFixed(1).replaceAll('.', tr(',', '.'));

/// The result as story cards: segments on top, swipe or tap the right half
/// to go on. Every page is built (no lazy pages), so each stays findable.
class _ResultStories extends StatefulWidget {
  const _ResultStories({required this.pages});
  final List<Widget> pages;

  @override
  State<_ResultStories> createState() => _ResultStoriesState();
}

class _ResultStoriesState extends State<_ResultStories> {
  final _scroll = ScrollController();
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final w = _scroll.position.viewportDimension;
      if (w <= 0) return;
      final p = (_scroll.offset / w).round().clamp(0, widget.pages.length - 1);
      if (p != _page) setState(() => _page = p);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _go(int p, double width) {
    final to = p.clamp(0, widget.pages.length - 1) * width;
    if (ResoniaMotion.reduced(context)) {
      _scroll.jumpTo(to);
    } else {
      _scroll.animateTo(
        to,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.pages.length;
    final on = TC.contrastOn(TC.primary);
    return Container(
      key: const Key('range_stories'),
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 10),
      decoration: BoxDecoration(
        color: TC.primary,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: TC.primaryDeep, offset: const Offset(0, 3)),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ExcludeSemantics(
                  child: Row(
                    children: [
                      for (var i = 0; i < n; i++) ...[
                        if (i > 0) const SizedBox(width: 4),
                        Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: 3,
                            decoration: BoxDecoration(
                              color: on.withValues(alpha: i <= _page ? 1 : .3),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTapUp: (d) =>
                    _go(d.localPosition.dx > w / 2 ? _page + 1 : _page - 1, w),
                child: SingleChildScrollView(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  physics: const PageScrollPhysics(),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < n; i++)
                          SizedBox(
                            width: w,
                            child: ExcludeSemantics(
                              excluding: i != _page,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: DefaultTextStyle.merge(
                                  style: TextStyle(color: on),
                                  child: widget.pages[i],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr('${_page + 1} / $n', '${_page + 1} / $n'),
                        style: TT.small.copyWith(
                          color: on.withValues(alpha: .8),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    if (_page < n - 1)
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 150),
                        child: Semantics(
                          button: true,
                          child: InkWell(
                            key: const Key('range_stories_next'),
                            onTap: () => _go(_page + 1, w),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 12,
                              ),
                              child: Text(
                                tr('Sağa kaydır', 'Swipe'),
                                style: TT.small.copyWith(
                                  color: on,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A story page's small title line.
class _StoryTitle extends StatelessWidget {
  const _StoryTitle(this.text, {this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          text,
          style: TT.small.copyWith(
            color: TC.contrastOn(TC.primary).withValues(alpha: .8),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      ?trailing,
    ],
  );
}

class _StoryText extends StatelessWidget {
  const _StoryText({
    super.key,
    required this.title,
    required this.body,
    this.headline,
  });
  final String title, body;
  final String? headline;

  @override
  Widget build(BuildContext context) {
    final on = TC.contrastOn(TC.primary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StoryTitle(title),
        const SizedBox(height: 6),
        if (headline != null)
          Text(headline!, style: TT.h2.copyWith(color: on, height: 1.1)),
        const SizedBox(height: 4),
        Text(
          body,
          style: TT.small.copyWith(color: on, fontSize: 13.5, height: 1.35),
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// Range points first, then its two halves: width and match.
class _PointsPage extends StatelessWidget {
  const _PointsPage({required this.score});
  final RangeScore score;

  @override
  Widget build(BuildContext context) {
    final on = TC.contrastOn(TC.primary);
    final total = rangePoints(
      semitones: score.semitones,
      matchScore: score.points,
    );
    Widget row(String label, String value, {Key? key}) => Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TT.small.copyWith(color: on.withValues(alpha: .85)),
            ),
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150),
            child: Text(
              value,
              key: key,
              textAlign: TextAlign.right,
              style: TT.small.copyWith(color: on, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    return Column(
      key: const Key('range_score'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StoryTitle(
          tr('Aralık puanı', 'Range points'),
          trailing: IconButton(
            key: const Key('range_score_info'),
            tooltip: tr('Nasıl hesaplanır?', 'How is it calculated?'),
            icon: Icon(Ic.info, size: 20, color: on),
            visualDensity: VisualDensity.compact,
            onPressed: () => _explainScore(context, score),
          ),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Text(
              '$total',
              key: const Key('range_points'),
              style: TT.h1.copyWith(color: on, height: 1),
            ),
            Text(
              ' / 100',
              style: TT.body.copyWith(color: on.withValues(alpha: .8)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        row(
          tr('Genişlik', 'Width'),
          tr('${score.semitones} yarım ses', '${score.semitones} semitones'),
        ),
        row(
          tr('Eşleme (temizlik)', 'Match (cleanness)'),
          '${score.points}',
          key: const Key('range_score_points'),
        ),
      ],
    );
  }
}

/// The encouraging reading, short: headline, octaves and the growth hint.
class _InsightPage extends StatelessWidget {
  const _InsightPage({required this.insight});
  final RangeInsight insight;

  @override
  Widget build(BuildContext context) {
    final on = TC.contrastOn(TC.primary);
    return Column(
      key: const Key('range_insight'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StoryTitle(tr('Yorum', 'Reading')),
        const SizedBox(height: 6),
        Text(insight.headline, style: TT.h3.copyWith(color: on)),
        const SizedBox(height: 2),
        Text(
          insight.octaveLine,
          style: TT.small.copyWith(color: on, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          insight.growthLine,
          key: const Key('range_insight_growth'),
          style: TT.small.copyWith(
            color: on.withValues(alpha: .9),
            fontSize: 12.5,
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

void _explainScore(BuildContext context, RangeScore score) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    key: const Key('range_score_explain'),
    backgroundColor: TC.card,
    title: Text(tr('Puan nasıl hesaplanır?', 'How is the score calculated?')),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in [
            tr(
              'Aralık puanı = yarısı genişlik (36 yarım ses, yani 3 oktav '
                  'tam puan), yarısı eşleme puanı. Sıralama kendi '
                  'testlerin arasında bu puanla yapılır.',
              'Range points = half width (36 semitones, three octaves, is '
                  'full), half match score. Your own tests are ranked by it.',
            ),
            tr(
              'Eşleme = %62,5 isabet + %37,5 ilk denemede tutma. Aralığın '
                  'genişliği (${score.semitones} yarım ses) eşleme puanına '
                  'girmez; aralık puanına girer.',
              'Match = 62.5% accuracy + 37.5% first try. The width of the '
                  'range (${score.semitones} semitones) is not in the score; '
                  'it is in the range points.',
            ),
            tr(
              'İsabet: tutturulan notaların çalınan notaya ortalama '
                  'yakınlığı; tam isabet 100, 40 cent sınırı 0 → '
                  '${_pct(score.accuracy)}.',
              'Accuracy: average closeness of matched notes to the played '
                  'note; exact is 100, the 40-cent limit is 0 → '
                  '${_pct(score.accuracy)}.',
            ),
            tr(
              'İlk denemede: ölçülmüş bir ıskalama olmadan tutturulan '
                  'notaların oranı → ${_pct(score.firstTry)}. Ölçülemeyen '
                  'kayıt aleyhine sayılmaz.',
              'First try: share of matched notes with no measured miss '
                  'before → ${_pct(score.firstTry)}. An unmeasured take does '
                  'not count against you.',
            ),
            tr(
              'Yanlış oktav, ıskalanan veya ölçülemeyen nota asla '
                  'tutturulmuş sayılmaz.',
              'A note in the wrong octave, missed or unmeasured never '
                  'counts as matched.',
            ),
            tr(
              'Karşılaştırma yalnız bu telefondaki kendi önceki '
                  'denemelerinle; başka kullanıcılarla değil.',
              'The comparison is only with your own earlier tests on this '
                  'phone, not with other users.',
            ),
            tr(
              'Araştırma bağlamı sonuç kartında bir hedef veya etiket olarak '
                  'kullanılmaz. Yayımlanmış özetlerde eğitimsiz yetişkinler '
                  'için $rangeTypicalLow–$rangeTypicalHigh yarım ses ve küçük '
                  'bir 1972 çalışmasında şarkıcılar için yaklaşık '
                  '$rangeSingerAverage yarım ses bildirilmiştir. Bunlar bir '
                  'sıralama, ses tipi, yetenek veya eğitmen değerlendirmesi değildir.',
              'Research context is not used as a target or label on the result '
                  'card. Published summaries report $rangeTypicalLow–$rangeTypicalHigh '
                  'semitones for untrained adults and about $rangeSingerAverage '
                  'for singers in a small 1972 study. These are not a ranking, '
                  'voice type, measure of ability or teacher assessment.',
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(line, style: TT.body),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(tr('Tamam', 'OK')),
      ),
    ],
  ),
);

/// The running ladder: what to do now, the note, and the staircase.
class _LadderView extends StatelessWidget {
  const _LadderView({
    required this.ladder,
    required this.stage,
    required this.last,
    required this.failure,
    required this.level,
    required this.livePitch,
    required this.pitchSerial,
    required this.flash,
    required this.notation,
    required this.onSkip,
    required this.skipping,
  });
  final RangeLadder ladder;
  final _Stage stage;
  final RangeAttempt? last;
  final String? failure;
  final double level;
  final double? livePitch;
  final int pitchSerial;
  final Animation<double> flash;
  final NoteNotation notation;
  final VoidCallback? onSkip;
  final bool skipping;

  String _feedback() {
    final a = last;
    if (a == null) return '';
    final j = a.judgement;
    final retry =
        a.attempt < rangeAttemptsPerNote && ladder.currentMidi == a.targetMidi;
    final again = retry ? tr(' Bir kez daha.', ' One more try.') : '';
    return switch (j.match) {
      RangeMatch.matched => tr(
        'Tuttu · %${j.closeness!.round()} yakın',
        'Matched · ${j.closeness!.round()}% close',
      ),
      RangeMatch.octaveOff => tr(
        'Doğru nota, ${j.octave.abs()} oktav ${j.octave < 0 ? 'pes' : 'tiz'}. Bu deneme aralığa eklenmedi.$again',
        'Right note, ${j.octave.abs()} octave${j.octave.abs() > 1 ? 's' : ''} ${j.octave < 0 ? 'low' : 'high'}. This try was not added to the range.$again',
      ),
      RangeMatch.missed => tr(
        '${j.cents! > 0 ? 'Tiz' : 'Pes'} kaldı (${j.cents!.abs().round()} sent).$again',
        'A little ${j.cents! > 0 ? 'high' : 'low'} (${j.cents!.abs().round()} cents).$again',
      ),
      RangeMatch.unmeasured =>
        '${failure ?? tr('Ölçülemedi.', 'Not measured.')}$again',
    };
  }

  @override
  Widget build(BuildContext context) {
    final up = ladder.direction == RangeDirection.up;
    final (icon, title) = switch (stage) {
      _Stage.playing => (Ic.volume2, tr('Dinle', 'Listen')),
      _Stage.listening => (Ic.mic, tr('Şimdi sen söyle', 'Now you sing')),
      _Stage.turn => (Ic.arrowDown, tr('Şimdi pese doğru', 'Now going down')),
      _ => (
        last?.judgement.match == RangeMatch.matched ? Ic.check : Ic.circleHelp,
        _feedback(),
      ),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Tag(
            up
                ? tr(
                    'TİZE DOĞRU · ${ladder.reached.length} NOTA',
                    'GOING UP · ${ladder.reached.length} NOTES',
                  )
                : tr(
                    'PESE DOĞRU · ${ladder.reached.length} NOTA',
                    'GOING DOWN · ${ladder.reached.length} NOTES',
                  ),
            color: TC.koro,
          ),
          Expanded(
            // When it is the singer's turn the stage grows: the note name
            // steps back, the waves take the room the progress chain gave
            // up, and a timer counts the take. The chain returns after.
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: stage == _Stage.listening ? 1 : 0),
              duration: ResoniaMotion.reduced(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 550),
              curve: Curves.easeInOutCubic,
              builder: (context, sing, _) => FitOrScroll(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Transform.scale(
                      scale: 1 - 0.3 * sing,
                      child: Text(
                        PitchClass.midiName(ladder.currentMidi, notation),
                        key: const Key('range_note'),
                        style: TT.display,
                      ),
                    ),
                    Opacity(
                      opacity: 1 - 0.4 * sing,
                      child: Text(
                        tr(
                          '${ladder.attempt}. deneme',
                          'Attempt ${ladder.attempt}',
                        ),
                        style: TT.small,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // One slot as tall as the singer's cue, so "Listen",
                    // the cue and the verdict swap without moving the page.
                    Semantics(
                      liveRegion: true,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 84),
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: ResoniaMotion.medium,
                            transitionBuilder: (child, a) => FadeTransition(
                              opacity: a,
                              child: ScaleTransition(
                                scale: Tween(begin: 0.92, end: 1.0).animate(a),
                                child: child,
                              ),
                            ),
                            child: stage == _Stage.listening
                                ? _TurnCue(
                                    key: const ValueKey('cue'),
                                    note: PitchClass.midiName(
                                      ladder.currentMidi,
                                      notation,
                                    ),
                                  )
                                : Row(
                                    key: ValueKey(title),
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(icon, size: 22, color: TC.ink),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          title,
                                          key: const Key('range_title'),
                                          textAlign: TextAlign.center,
                                          style: TT.h3,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AnimatedBuilder(
                      animation: flash,
                      builder: (context, _) {
                        final f = Curves.easeOut.transform(
                          1 - (flash.value - 0.15).abs().clamp(0.0, 1.0),
                        );
                        final shown = flash.isAnimating ? f : 0.0;
                        // During feedback the ladder has already moved on:
                        // keep the judged note in view until the next one.
                        final judged = stage == _Stage.feedback && last != null
                            ? last!.targetMidi
                            : ladder.currentMidi;
                        return Column(
                          children: [
                            ParticleFlow(
                              target: judged,
                              notation: notation,
                              pitchMidi: stage == _Stage.listening
                                  ? livePitch
                                  : null,
                              pitchSerial: pitchSerial,
                              holdSeconds: _takeLength.inMilliseconds / 1000,
                              levelDb: level,
                              listening: stage == _Stage.listening,
                              reference: stage == _Stage.playing,
                              flash: shown,
                              height: 230 + 62 * sing,
                            ),
                            const SizedBox(height: 14),
                            // Chain and timer share one slot, so the screen
                            // never jumps between the two.
                            SizedBox(
                              height: 106 - 62 * sing,
                              child: Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.topCenter,
                                children: [
                                  if (sing < 0.99)
                                    Opacity(
                                      opacity: 1 - sing,
                                      child: Transform.translate(
                                        offset: Offset(0, 30 * sing),
                                        child: _LadderChain(
                                          ladder: ladder,
                                          stage: stage,
                                          last: last,
                                          target: judged,
                                          notation: notation,
                                        ),
                                      ),
                                    ),
                                  if (stage == _Stage.listening)
                                    Opacity(
                                      opacity: sing,
                                      child: _TakeTimer(
                                        key: ValueKey(ladder.log.length),
                                        length: _takeLength,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          OutlinedButton.icon(
            key: const Key('range_skip'),
            onPressed: skipping ? null : onSkip,
            icon: const Icon(Ic.skipForward),
            label: Text(
              up
                  ? tr('Tizde sınırım bu, pese geç', 'My top is here, go down')
                  : tr('Peste sınırım bu, bitir', 'My bottom is here, finish'),
            ),
          ),
        ],
      ),
    );
  }
}

/// The singer's cue: what to do now, said plainly.
class _TurnCue extends StatelessWidget {
  const _TurnCue({super.key, required this.note});
  final String note;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.fromLTRB(16, 9, 20, 9),
        decoration: BoxDecoration(
          color: TC.coralSoft,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Ic.mic, size: 20, color: TC.coralDeep),
            const SizedBox(width: 8),
            Text(
              tr('Şimdi sen söyle', 'Now you sing'),
              key: const Key('range_title'),
              style: TT.h3.copyWith(color: TC.coralDeep),
            ),
          ],
        ),
      ),
      const SizedBox(height: 6),
      Text(
        tr(
          '$note notasını "yaa" ile 3 saniye tut',
          'Hold $note on "yah" for 3 seconds',
        ),
        textAlign: TextAlign.center,
        style: TT.small,
      ),
    ],
  );
}

/// Counts the take down so the singer knows how long to hold. Display only:
/// the recording itself runs for [length] regardless.
class _TakeTimer extends StatefulWidget {
  const _TakeTimer({super.key, required this.length});
  final Duration length;
  @override
  State<_TakeTimer> createState() => _TakeTimerState();
}

class _TakeTimerState extends State<_TakeTimer>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: widget.length)
    ..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, _) {
      final left = (widget.length.inMilliseconds * (1 - _c.value) / 1000)
          .toStringAsFixed(1);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: ProgressBar(value: _c.value, color: TC.coral, height: 6),
          ),
          const SizedBox(height: 8),
          Text(
            tr('${left.replaceAll('.', ',')} sn', '$left s'),
            style: TT.small.copyWith(
              fontWeight: FontWeight.w800,
              color: TC.coralDeep,
            ),
          ),
        ],
      );
    },
  );
}

/// The run as a pulse chain: reached notes lit, misses marked, the target
/// timed, and the direction shown by light running towards it.
class _LadderChain extends StatelessWidget {
  const _LadderChain({
    required this.ladder,
    required this.stage,
    required this.last,
    required this.target,
    required this.notation,
  });
  final RangeLadder ladder;
  final _Stage stage;
  final RangeAttempt? last;
  final int target;
  final NoteNotation notation;
  @override
  Widget build(BuildContext context) {
    final touched = {
      ...ladder.reached,
      for (final a in ladder.log) a.targetMidi,
      ladder.currentMidi,
      ladder.startMidi,
    };
    var lo = touched.reduce(math.min) - 2, hi = touched.reduce(math.max) + 2;
    // At least an octave and a bit, so a short run still reads as a range.
    while (hi - lo < 14) {
      lo--;
      hi++;
    }
    final judged = last?.judgement.match;
    return PulseChain(
      low: lo,
      high: hi,
      start: ladder.startMidi,
      marks: chainMarks(ladder.log),
      attempts: ladder.log.length,
      notation: notation,
      target: stage == _Stage.turn ? null : target,
      up: ladder.direction == RangeDirection.up,
      phase: switch (stage) {
        _Stage.playing => ChainPhase.piano,
        _Stage.listening => ChainPhase.listening,
        _Stage.turn => ChainPhase.turn,
        _ => ChainPhase.feedback,
      },
      result: switch (judged) {
        null => null,
        RangeMatch.matched => ChainMark.matched,
        RangeMatch.octaveOff => ChainMark.octave,
        _ => ChainMark.missed,
      },
      listenFor: _takeLength,
    );
  }
}

/// DESIGN-20 the range test's how-to as three numbered steps and two
/// plain rules, instead of one centred paragraph.
class _RangeIntroSteps extends StatelessWidget {
  const _RangeIntroSteps();
  @override
  Widget build(BuildContext context) {
    final steps = [
      (
        Ic.headphones,
        tr('Dinle', 'Listen'),
        tr('Piyano bir nota çalar.', 'The piano plays a note.'),
      ),
      (
        Ic.mic,
        tr('Söyle', 'Sing'),
        tr(
          'Aynı notayı "yaa" diye 3 saniye tut.',
          'Hold the same note on "yah" for 3 seconds.',
        ),
      ),
      (
        Ic.moveVertical,
        tr('Yüksel, sonra in', 'Up, then down'),
        tr(
          'Önce tize, sonra pese gideriz. İki denemede tutmayan yönde dururuz.',
          'We go up, then down. A direction stops after two missed tries.',
        ),
      ),
    ];
    final rules = [
      (
        Ic.shield,
        tr(
          'Kayıtlar cihazından çıkmaz, analizden sonra silinir.',
          'Recordings stay on your device and are deleted after analysis.',
        ),
      ),
      (
        Ic.info,
        tr(
          'Yanlış oktavdaki nota sayılmaz. Sonuç ses tipini söylemez; onu eğitmenin ya da koro şefin belirler.',
          'A note in the wrong octave does not count. The result is not a voice type; a teacher or conductor decides that.',
        ),
      ),
    ];
    // The how-to steps are shown once, in a "Biliyor musunuz?" box; the
    // privacy and scoring rules below stay on every visit.
    return Column(
      key: const Key('range_intro_steps'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FirstTimeTip(
          id: 'range',
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, (icon, title, body)) in steps.indexed)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i == steps.length - 1 ? 0 : 10,
                  ),
                  child: Row(
                    children: [
                      TintIcon(icon, tint: i, size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${i + 1}. $title',
                              style: TT.title.copyWith(fontSize: 15),
                            ),
                            const SizedBox(height: 2),
                            Text(body, style: TT.small),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        for (final (icon, text) in rules)
          Padding(
            padding: const EdgeInsets.only(bottom: 6, left: 4, right: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(icon, size: 15, color: TC.faint),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(text, style: TT.small)),
              ],
            ),
          ),
      ],
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({
    required this.icon,
    required this.title,
    required this.body,
    this.button,
    this.onPressed,
    this.footer,
    this.secondary,
    this.onSecondary,
    this.hero,
  });
  final IconData icon;

  /// Replaces the icon tile, e.g. with the listening orb.
  final Widget? hero;
  final String title;
  final String body;
  final String? button;
  final VoidCallback? onPressed;
  final Widget? footer;
  final String? secondary;
  final VoidCallback? onSecondary;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
    child: Column(
      children: [
        Expanded(
          child: FitOrScroll(
            // A hero sits at a fixed top slot so the orb does not jump
            // when the text or the buttons under it change between pages.
            child: Column(
              mainAxisAlignment: hero == null
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                if (hero != null) const SizedBox(height: 28),
                hero ?? _IconTile(icon),
                SizedBox(height: hero == null ? 18 : 6),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    title,
                    key: const Key('range_title'),
                    textAlign: TextAlign.center,
                    style: TT.display,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: TT.body.copyWith(color: TC.muted),
                ),
                if (footer != null) ...[const SizedBox(height: 20), footer!],
              ],
            ),
          ),
        ),
        if (button != null) BigButton(label: button!, onPressed: onPressed),
        if (secondary != null) TextLink(secondary!, onTap: onSecondary!),
      ],
    ),
  );
}

/// The lime tile the choir screens use for a page's one picture.
class _IconTile extends StatelessWidget {
  const _IconTile(this.icon);
  final IconData icon;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 72,
      height: 86,
      decoration: BoxDecoration(
        color: TC.sun,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Icon(icon, color: TC.onSun, size: 34),
    ),
  );
}

class _LevelBar extends StatelessWidget {
  const _LevelBar({required this.db});
  final double db;
  @override
  Widget build(BuildContext context) {
    final v = ((db + 60) / 60).clamp(0.0, 1.0);
    return Column(
      children: [
        Text(tr('GİRİŞ SEVİYESİ', 'INPUT LEVEL'), style: TT.caps),
        const SizedBox(height: 8),
        ProgressBar(value: v, color: v > 0.92 ? TC.red : TC.koro, height: 10),
        const SizedBox(height: 6),
        Text(
          tr(
            'Yalnız gösterge; ses kalitesi ölçümü değildir.',
            'An indicator only; not a measure of voice quality.',
          ),
          style: TT.small,
        ),
      ],
    );
  }
}

class _RangeChart extends StatelessWidget {
  const _RangeChart({
    required this.low,
    required this.high,
    required this.notation,
  });
  final int low;
  final int high;
  final NoteNotation notation;
  @override
  Widget build(BuildContext context) {
    const min = 36;
    const max = 86;
    double x(int midi, double w) => w * (midi - min) / (max - min);
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        return Column(
          children: [
            for (final p in VoicePart.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    SizedBox(width: 64, child: Text(p.name, style: TT.small)),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, c2) => SizedBox(
                          height: 14,
                          child: Stack(
                            children: [
                              Positioned(
                                left: x(p.low, c2.maxWidth),
                                width:
                                    x(p.high, c2.maxWidth) -
                                    x(p.low, c2.maxWidth),
                                top: 3,
                                height: 8,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: TC.line,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Row(
              children: [
                SizedBox(
                  width: 64,
                  child: Text(tr('Sen', 'You'), style: TT.title),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c2) => SizedBox(
                      height: 18,
                      child: Stack(
                        children: [
                          Positioned(
                            left: x(low.clamp(min, max), c2.maxWidth),
                            width:
                                (x(high.clamp(min, max), c2.maxWidth) -
                                        x(low.clamp(min, max), c2.maxWidth))
                                    .clamp(4.0, w),
                            top: 2,
                            height: 14,
                            child: Container(
                              decoration: BoxDecoration(
                                color: TC.koro,
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
