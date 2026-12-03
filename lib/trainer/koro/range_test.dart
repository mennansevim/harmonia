import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import '../../application/koro_round_history.dart';
import '../../application/microphone_permission_recovery.dart';
import '../../domain/audio/audio_capture.dart';
import '../../domain/audio/live_pitch_tracker.dart';
import '../../domain/audio/target_pitch_analyzer.dart';
import '../../domain/analytics/product_event.dart';
import '../../domain/models/measurement_provenance.dart';
import '../../infrastructure/audio/plugin_audio_lab_backend.dart';
import '../../infrastructure/permissions/permission_handler_microphone_recovery.dart';
import '../../choir/app/choir_scope.dart';
import '../../choir/app/range_share_card.dart';
import '../app/scope.dart';
import '../domain/music.dart';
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

class MicRangeProbe implements RangeProbe, LivePitchProbe {
  MicRangeProbe() {
    _samples = _backend.liveSamples.listen(
      (chunk) => _tracker.add(chunk, 48000),
    );
  }
  final _backend = PluginAudioLabBackend(livePcm: true, voiceProcessing: true);
  final _pitch = StreamController<double?>.broadcast();
  late final _tracker = LivePitchTracker(
    onPitch: (hz) {
      if (!_pitch.isClosed) _pitch.add(hz);
    },
  );
  late final StreamSubscription<List<double>> _samples;

  @override
  Stream<double?> get livePitchHz => _pitch.stream;

  @override
  Stream<double> get levelDb => _backend.inputLevelDb;

  @override
  Future<bool> requestPermission() => _backend.requestMicrophonePermission();

  @override
  Future<RangeTake> record(Duration duration, {double? targetHz}) async {
    _tracker.reset();
    await _backend.startCapture();
    await Future<void>.delayed(duration);
    await _backend.stopCapture();
    final CapturedAudioSamples samples = await _backend.readRecording();
    try {
      final pcm = List<double>.unmodifiable(samples.samples);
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
      return evaluateRangeTake(result);
    } finally {
      await _backend.discardCapture();
    }
  }

  @override
  Future<void> close() async {
    await _samples.cancel();
    await _tracker.close();
    await _pitch.close();
    await _backend.close();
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

  /// How long feedback stays before the next note.
  final Duration pause;
  @override
  State<RangeTestScreen> createState() => _RangeTestScreenState();
}

/// Long enough for the microphone to open and the singer to react after
/// the piano; leading silence is trimmed by [evaluateRangeEvidence].
const _takeLength = Duration(seconds: 3);

class _RangeTestScreenState extends State<RangeTestScreen>
    with SingleTickerProviderStateMixin {
  RangeProbe? _probe;
  _Stage _stage = _Stage.intro;
  RangeLadder? _ladder;
  RangeAttempt? _last;

  /// This run's score and its place among the learner's saved tests.
  RangeScore? _score;
  int? _rank, _tests;
  DateTime? _finishedAt;
  String? _failure;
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
  void dispose() {
    _run++;
    _levels?.cancel();
    _pitches?.cancel();
    _flash.dispose();
    _probe?.close();
    super.dispose();
  }

  RangeProbe _ensureProbe() => _probe ??= widget.probe ?? MicRangeProbe();

  Future<void> _play(int midi) =>
      (widget.playNote ?? TrainerScope.read(context).audio.playNote)(midi);

  Future<void> _start() async {
    final probe = _ensureProbe();
    bool granted;
    try {
      granted = await probe.requestPermission();
    } catch (_) {
      granted = false;
    }
    if (!mounted) return;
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

  Future<RangeTake> _take({int? targetMidi}) async {
    try {
      return await _ensureProbe().record(
        _takeLength,
        targetHz: targetMidi == null ? null : midiToHz(targetMidi),
      );
    } catch (_) {
      return RangeTake.failed(
        tr(
          'Kayıt başlatılamadı. Mikrofonu başka bir uygulama kullanıyor olabilir.',
          'Recording could not start. Another app may be using the microphone.',
        ),
      );
    }
  }

  /// A comfortable "aa" sets the first note, instead of asking for a voice
  /// group or gender.
  Future<void> _comfort() async {
    setState(() => _stage = _Stage.comfortListening);
    final take = await _take();
    if (!mounted) return;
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
      await _play(_ladder!.currentMidi);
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
      if (!_live(run)) return;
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
        _rank = personalRank(score.points, store.rangeScores);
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
    _run++;
    setState(() {
      _ladder = null;
      _last = null;
      _score = null;
      _rank = _tests = null;
    });
    unawaited(_comfort());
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
            'Başla\'ya basınca rahat bir "aa" söyle. Mikrofon gerekir.',
            'After Start, sing an easy "aa". A microphone is needed.',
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
            'Konuşur gibi, zorlamadan bir "aa" söyle. Başlangıç notasını bundan seçeriz.',
            'Sing an easy "aa", like speaking. We pick the starting note from it.',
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
        // Same shape as the lesson result: centred header, one hero with the
        // result, supporting cards, the actions pinned under the scroll.
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 24, 18, 16),
                children: [
                  if (mascotEnabled(context)) ...[
                    const Center(
                      child: PopIn(
                        child: MascotView(
                          MascotState.celebrate,
                          size: 92,
                          playClip: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    tr('SES ARALIĞI', 'VOCAL RANGE'),
                    textAlign: TextAlign.center,
                    style: TT.caps.copyWith(color: TC.koro),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr('Test tamamlandı', 'Test complete'),
                    textAlign: TextAlign.center,
                    style: TT.h2,
                  ),
                  const SizedBox(height: 18),
                  HeroCard(
                    ring: false,
                    padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
                    child: Column(
                      children: [
                        RangeDial(
                          low: low,
                          high: high,
                          notation: notation,
                          size: 260,
                          dark: true,
                          center: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${name(low)} – ${name(high)}',
                                key: const Key('range_result'),
                                textAlign: TextAlign.center,
                                style: TT.h2.copyWith(color: TC.onHero),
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
                        const SizedBox(height: 8),
                        Text(
                          tr(
                            '${bounds.semitones} yarım ses · yaklaşık ${bounds.octaves.toStringAsFixed(1)} oktav · ${_ladder!.reached.length} nota tutturuldu',
                            '${bounds.semitones} semitones · about ${bounds.octaves.toStringAsFixed(1)} octaves · ${_ladder!.reached.length} notes matched',
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: TC.heroMuted, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  // RANGE-INSIGHT: encouraging reference words, only for a
                  // valid learner-microphone result (never mock/unverified).
                  if (_score != null &&
                      RangeScore.isProgressEligible(_ladder!)) ...[
                    const SizedBox(height: 10),
                    _InsightCard(
                      insight: RangeInsight(
                        semitones: bounds.semitones,
                        matchedNotes: _ladder!.reached.length,
                      ),
                    ),
                  ],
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
                  ],
                  if (_score case final score?) ...[
                    _ScoreCard(score: score, rank: _rank, tests: _tests),
                    RangeLeaderboardCard(savedThisRun: _tests != null),
                    const SizedBox(height: 10),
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
                  AppCard(
                    radius: 18,
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                    child: KeyboardMap(
                      low: (low - 3).clamp(rangeLadderNotes.first, low),
                      high: (high + 3).clamp(high, rangeLadderNotes.last),
                      reached: _ladder!.reached.toSet(),
                      notation: notation,
                      bracket: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const SizedBox(height: 10),
                  Container(
                    key: const Key('range_practice_part'),
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    decoration: BoxDecoration(
                      color: TC.primarySoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('ÇALIŞMA ARALIĞI', 'PRACTICE RANGE'),
                          style: TT.caps.copyWith(fontSize: 10),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          store.part?.title ?? tr('Belirsiz', 'Unclear'),
                          style: TT.title.copyWith(color: TC.primary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tr(
                            'Dersler bu aralıkta çalar; Ayarlar\'dan değiştirebilirsin. Bu bir ses tipi kararı değildir: ses rengi, geçiş bölgeleri ve rahat tessitura ölçülmedi.',
                            'Lessons play in this range; you can change it in Settings. This is not a voice type: timbre, passaggi and comfortable tessitura were not measured.',
                          ),
                          style: TT.small,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  // The voice-part comparison is reference material, one tap
                  // away instead of a second chart on the page.
                  Theme(
                    data: Theme.of(
                      context,
                    ).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      key: const Key('range_parts'),
                      tilePadding: const EdgeInsets.symmetric(horizontal: 4),
                      childrenPadding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                      title: Text(
                        tr(
                          'SES GRUPLARIYLA KARŞILAŞTIR',
                          'COMPARE WITH VOICE PARTS',
                        ),
                        style: TT.caps,
                      ),
                      children: [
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

/// RANGE-04: how precisely the reached notes were matched (the range itself
/// is shown above and is not scored), the place among the learner's own
/// earlier tests and the published reference band; the calculation is one
/// tap away.
class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.insight});
  final RangeInsight insight;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      key: const Key('range_insight'),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(insight.headline, style: TT.h3),
          const SizedBox(height: 4),
          Text(
            insight.octaveLine,
            style: TT.body.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(insight.comparison, style: TT.body),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Ic.trendingUp, size: 18, color: TC.koro),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  insight.growthLine,
                  key: const Key('range_insight_growth'),
                  style: TT.small.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(insight.disclaimer, style: TT.small.copyWith(color: TC.muted)),
        ],
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.score, this.rank, this.tests});
  final RangeScore score;
  final int? rank, tests;

  static String _pct(double v) => '${v.round()}';

  @override
  Widget build(BuildContext context) {
    final parts = [
      (tr('İsabet', 'Accuracy'), score.accuracy),
      (tr('İlk denemede', 'First try'), score.firstTry),
    ];
    return AppCard(
      key: const Key('range_score'),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tr('EŞLEME GÖSTERGESİ', 'MATCH INDICATOR'),
                  style: TT.caps,
                ),
              ),
              IconButton(
                key: const Key('range_score_info'),
                tooltip: tr('Nasıl hesaplanır?', 'How is it calculated?'),
                icon: Icon(Ic.info, size: 20, color: TC.muted),
                visualDensity: VisualDensity.compact,
                onPressed: () => _explain(context),
              ),
            ],
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              Text(
                '${score.points}',
                key: const Key('range_score_points'),
                style: TT.h1,
              ),
              Text(' / 100', style: TT.body),
            ],
          ),
          if (rank != null && tests != null)
            Text(
              tests == 1
                  ? tr('İlk ölçümün', 'Your first measurement')
                  : tr(
                      'Kendi önceki ölçümlerinle karşılaştırma: $tests ölçüm içinde $rank. sıra.',
                      'Compared only with your earlier measurements: No. $rank of $tests.',
                    ),
              key: const Key('range_score_rank'),
              style: TT.small.copyWith(fontWeight: FontWeight.w800),
            ),
          const SizedBox(height: 10),
          for (final (label, value) in parts)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(width: 92, child: Text(label, style: TT.small)),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: value / 100,
                        minHeight: 6,
                        color: TC.primary,
                        backgroundColor: TC.line,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 36,
                    child: Text(
                      _pct(value),
                      textAlign: TextAlign.right,
                      style: TT.small,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            tr(
              'Bu testte ölçülen genişlik: ${score.semitones} yarım ses. Gün, ortam ve sesin rahatlığı sonucu değiştirebilir.',
              'Width measured in this test: ${score.semitones} semitones. The day, setting and vocal comfort can change the result.',
            ),
            key: const Key('range_score_band'),
            style: TT.small,
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              'Bu, ölçülen aralık — hassas eşleyebildiğin aralık; ses tipi veya yetenek değil.',
              'This is the measured range — the range you could match precisely; not a voice type or a measure of ability.',
            ),
            key: const Key('range_score_note'),
            style: TT.small,
          ),
        ],
      ),
    );
  }

  void _explain(BuildContext context) => showDialog<void>(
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
                'Eşleme = %62,5 isabet + %37,5 ilk denemede tutma. Aralığın '
                    'genişliği (${score.semitones} yarım ses) puana girmez; '
                    'yalnız hangi notaları hassas eşleyebildiğini gösterir.',
                'Match = 62.5% accuracy + 37.5% first try. The width of the '
                    'range (${score.semitones} semitones) is not in the score; '
                    'it only shows which notes you could match precisely.',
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
}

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
          '$note notasını "aa" ile 3 saniye tut',
          'Hold $note on "aa" for 3 seconds',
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
          'Aynı notayı "aa" diye 3 saniye tut.',
          'Hold the same note on "aa" for 3 seconds.',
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
      child: Icon(icon, color: TC.ink, size: 34),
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
