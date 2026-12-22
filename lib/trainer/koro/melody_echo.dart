import 'dart:async';
import '../domain/skill_axes.dart';
import '../domain/pro_plan.dart';
import '../settings/premium_sheet.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../application/koro_round_history.dart';
import '../../application/melody_session.dart';
import '../../application/single_tone_session.dart';
import '../../domain/audio/audio_capture.dart';
import '../../domain/audio/live_pitch_tracker.dart';
import '../../domain/audio/pitch_sequence_alignment.dart';
import '../../domain/audio/recording_pitch_analyzer.dart';
import '../../domain/lang.dart';
import '../../domain/models/exercise.dart';
import '../../domain/models/koro_round_result.dart';
import '../../domain/models/measurement_provenance.dart';
import '../../infrastructure/audio/platform_recording_pitch_worker.dart';
import '../../infrastructure/audio/synthetic_melody_backend.dart';
import '../app/scope.dart';
import '../audio/trainer_audio.dart';
import '../domain/kept_takes.dart';
import '../domain/music.dart';
import '../domain/trainers.dart';
import '../ui/exercise_header.dart';
import '../ui/kit.dart';
import '../ui/motion.dart';
import '../ui/round_streak.dart';
import 'echo_end_detector.dart';
import 'echo_trace_layout.dart';
import 'kept_takes_view.dart';
import 'melody_echo_levels.dart';
import 'transition_drill.dart';
import 'your_turn.dart';

/// Melody echo: the reference plays first (notes light up), then the
/// microphone listens, then both shapes are compared note by note. A whole
/// melody matched by the existing exact sequence check moves to the next
/// level. It never reaches XP or mastery; eligible microphone rounds enter
/// shared history as device-unverified indicators with no overall score.
class MelodyEchoScreen extends StatefulWidget {
  const MelodyEchoScreen({
    super.key,
    this.backendFactory,
    this.worker,
    this.random,
    this.onRoundFinished,
    this.examMode = false,
    this.again,
    this.placement,
    this.onPlaced,
    this.lessonMelodyId,
    this.category,
    this.drillFirst = false,
    this.duelMelodyId,
    this.onDuelScored,
    this.feedsSkillAxis = true,
    this.part,
  });

  /// The part sung in the choir this was opened from; the personal choice
  /// otherwise. A measured range goes before either.
  final VoicePart? part;

  /// False on the programme's singing step (2026-12-09 revision): the
  /// round feeds no skill axis, so the step stays fully unscored.
  final bool feedsSkillAxis;

  /// A melody duel's turn (DUEL-01): this one melody in the learner's own
  /// range, like a lesson, without study aids. Only the first measured,
  /// aligned take is reported to [onDuelScored]; later takes are practice.
  final String? duelMelodyId;

  /// Notes sung right and the alignment's steps of the duel's take.
  final void Function(int right, int steps)? onDuelScored;

  bool get _inDuel => duelMelodyId != null;

  /// A phrase lesson's step: this one melody in the learner's range, with
  /// no level change and no "next melody" (the lesson leads on).
  final String? lessonMelodyId;

  /// Heading above the title; the choir's by default.
  final String? category;

  /// Opens "practise two notes" as soon as the screen is up.
  final bool drillFirst;

  bool get _inLesson => lessonMelodyId != null || duelMelodyId != null;

  /// No slow listening or two-note rehearsal on the exam route or in a duel.
  bool get _noAids => examMode || _inDuel;

  /// "Sing the same melody again" from the two-takes card: this exact
  /// melody, level and placed notes, so the new take shares its conditions.
  final KeptTake? again;

  /// This exact melody and placement (e.g. the mock exam's melody).
  final EchoPlacement? placement;

  /// Told which melody a finished round was sung on (the mock exam keeps
  /// it for "practise a hard step" afterwards).
  final ValueChanged<EchoPlacement>? onPlaced;

  /// Mock-exam station: no study aids (no slow listening).
  final bool examMode;
  final MelodyReferenceBackend Function(DiagnosticMelodyReference)?
  backendFactory;
  final RecordingPitchWorker Function()? worker;
  final math.Random? random;

  /// Called once per round when a measurement was taken (a round was done,
  /// not necessarily passed). Used by the exam route's echo step.
  final VoidCallback? onRoundFinished;
  @override
  State<MelodyEchoScreen> createState() => _MelodyEchoScreenState();
}

/// Synthetic reference timing: 600 ms tones with 200 ms gaps.
const _noteMs = 600, _slotMs = 800;

/// "Listen slowly" study playback: the same notes at half speed. It is a
/// separate listening aid, never the attempt's reference, so the measured
/// round, its window and level unlocks keep the normal tempo.
const echoSlowFactor = 2.0;

/// The current melody at [echoSlowFactor] slower, for listening only.
SoundSpec slowEchoSpec(List<int> notes) => SoundSpec([
  for (var i = 0; i < notes.length; i++)
    ToneEvent(
      i * _slotMs * echoSlowFactor / 1000,
      _noteMs * echoSlowFactor / 1000,
      [notes[i]],
    ),
]);

/// Two neighbouring notes of [notes] from [index], for the transition
/// rehearsal ([TransitionDrillSheet]); at [echoSlowFactor] when [slow].
/// Listening only, never a measured reference.
SoundSpec transitionEchoSpec(List<int> notes, int index, {bool slow = false}) {
  final f = slow ? echoSlowFactor : 1.0;
  return SoundSpec([
    for (var k = 0; k < 2; k++)
      ToneEvent(k * _slotMs * f / 1000, _noteMs * f / 1000, [notes[index + k]]),
  ]);
}

/// One echo melody exactly as it was placed: to sing or practise that very
/// melody again (after the mock exam, from a kept take).
class EchoPlacement {
  const EchoPlacement({
    required this.melodyId,
    required this.notes,
    required this.level,
  });
  final String melodyId;
  final List<int> notes;
  final int level;
}

/// Content version of the echo references (and of kept takes).
const echoContentVersion = 'echo-1';

/// Listening time: 8 s up to five notes, 9 s for six to eight (6.4 s of
/// reference). Under the analyzer's 10 s recording limit either way.
Duration _windowFor(int notes) => Duration(seconds: notes > 5 ? 9 : 8);

class _MelodyEchoScreenState extends State<MelodyEchoScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final math.Random _random = widget.random ?? math.Random();
  late final AnimationController _tick = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );
  final Stopwatch _phaseClock = Stopwatch();
  MelodySessionController? _session;

  /// The open backend's kept take, for "listen to your take" (practice
  /// listening only; never analysed again or stored).
  ReplayableTakeSource? _takes;
  Future<void>? _closing;
  SingleToneSessionPhase? _seenPhase;
  EchoMelody? _melody;

  /// The duel's take, once measured (first aligned take only).
  ({int right, int steps})? _duelScored;
  List<int> _notes = const [];
  int _level = 0;

  /// The Premium sheet already shown in this visit.
  bool _sheetShown = false;
  bool _started = false;
  bool _counted = false;
  final RoundStreak _streak = RoundStreak();
  bool _reported = false;

  /// Whole octaves the melody is moved after a take sung an octave away, so
  /// the next try sits where this voice actually is.
  int _octave = 0;
  int? _octaveHint;

  /// Live display trace of the current answer: ms of captured audio, MIDI
  /// or null. Never scored; the take is judged after it ends.
  final List<(int, double?)> _trace = [];
  StreamSubscription<List<double>>? _live;

  /// Ends listening shortly after the singer stops, instead of always
  /// waiting out the whole window. Timing only; never part of the score.
  EchoEndDetector _end = EchoEndDetector(expectedNotes: 1);
  late final LivePitchTracker _tracker = LivePitchTracker(
    onPitch: (hz) {
      final s = _session;
      if (!mounted || s?.phase != SingleToneSessionPhase.responding) return;
      if (_end.add(hz == null ? null : hzToMidi(hz))) s!.finishResponse();
      if (_trace.length > 600) return;
      setState(
        () => _trace.add((
          // One estimate per 20 ms of captured audio: time from samples,
          // not the wall clock, so UI jank cannot bend the trace.
          _trace.length * 20,
          hz == null ? null : hzToMidi(hz),
        )),
      );
    },
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_melody == null) {
      final store = TrainerScope.read(context).store;
      _level = store.melodyEchoLevel.clamp(0, store.playableMelodyLevel);
      if (!_pickAgain() && !_pickLesson()) _pick();
      if (widget.drillFirst && !widget._noAids) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_openDrill());
        });
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed &&
        state != AppLifecycleState.inactive) {
      unawaited(_session?.cancel());
      _stopSlow();
    }
  }

  /// The player a slow study playback started on, so leaving the screen (or
  /// the app) stops it before any other screen opens the microphone.
  TrainerAudio? _slowAudio;

  void _stopSlow() {
    final audio = _slowAudio;
    _slowAudio = null;
    if (audio != null) unawaited(audio.stop());
  }

  @override
  void dispose() {
    _stopSlow();
    WidgetsBinding.instance.removeObserver(this);
    _tick.dispose();
    _live?.cancel();
    unawaited(_tracker.close());
    final s = _session;
    s?.removeListener(_changed);
    s?.dispose();
    super.dispose();
  }

  /// Places [MelodyEchoScreen.again] as it was kept; false when that
  /// melody is no longer in the levels (the conditions then differ).
  bool _pickAgain() {
    final again =
        widget.placement ??
        switch (widget.again) {
          final t? => EchoPlacement(
            melodyId: t.melodyId,
            notes: t.notes,
            level: t.level,
          ),
          null => null,
        };
    if (again == null) return false;
    for (final (i, level) in echoLevels.indexed) {
      for (final m in level.melodies) {
        if (m.id == again.melodyId) {
          _level = i;
          _melody = m;
          _notes = List.of(again.notes);
          return true;
        }
      }
    }
    return false;
  }

  /// Places [MelodyEchoScreen.lessonMelodyId] in the learner's range,
  /// unshifted, so every visit of the lesson sounds alike.
  bool _pickLesson() {
    final id = widget.lessonMelodyId ?? widget.duelMelodyId;
    if (id == null) return false;
    final found = echoMelodyById(id);
    if (found == null) return false;
    final (i, m) = found;
    final store = TrainerScope.read(context).store;
    final (low, high) = echoRange(store.koroRange, widget.part ?? store.part);
    _level = i;
    _melody = m;
    _place(placeMelody(m, low, high, shift: 0));
    return true;
  }

  void _pick() {
    final store = TrainerScope.read(context).store;
    final (low, high) = echoRange(store.koroRange, widget.part ?? store.part);
    final melody = pickEchoMelody(_random, _level, after: _melody?.id);
    _melody = melody;
    _place(placeMelody(melody, low, high, shift: _random.nextInt(5) - 2));
  }

  /// Applies [_octave] while it keeps the reference inside E2–C6.
  void _place(List<int> notes) {
    final moved = [for (final n in notes) n + 12 * _octave];
    final fits = moved.every((n) => n >= 40 && n <= 84);
    _notes = fits ? moved : notes;
    if (!fits) _octave = 0;
  }

  /// The reference is bound to its backend, so a new melody needs a new
  /// session. The old one must finish closing before the next opens.
  void _retire() {
    final old = _session;
    _session = null;
    _takes = null;
    _live?.cancel();
    _live = null;
    if (old == null) return;
    old.removeListener(_changed);
    _closing = old.close().whenComplete(old.dispose);
  }

  Future<MelodySessionController> _open() async {
    await _closing;
    final reference = DiagnosticMelodyReference(
      id: 'echo-${_melody!.id}',
      contentVersion: echoContentVersion,
      frequenciesHz: [for (final m in _notes) midiToHz(m)],
    );
    final backend =
        widget.backendFactory?.call(reference) ??
        SyntheticMelodyBackend.mobile(reference);
    _takes = backend is ReplayableTakeSource
        ? backend as ReplayableTakeSource
        : null;
    if (backend case final LiveSampleSource live) {
      _live = live.liveSamples.listen(
        (chunk) => _tracker.add(chunk, live.liveSampleRateHz),
      );
    }
    final session = MelodySessionController(
      backend: backend,
      worker: widget.worker?.call() ?? platformRecordingPitchWorker(),
      responseWindow: _windowFor(_notes.length),
    );
    session.addListener(_changed);
    return _session = session;
  }

  void _changed() {
    final s = _session;
    if (!mounted || s == null) return;
    if (s.phase != _seenPhase) {
      _seenPhase = s.phase;
      _phaseClock
        ..reset()
        ..start();
      final animated = {
        SingleToneSessionPhase.calibrating,
        SingleToneSessionPhase.referencePlaying,
        SingleToneSessionPhase.responding,
      }.contains(s.phase);
      animated ? _tick.repeat() : _tick.stop();
      if (s.phase == SingleToneSessionPhase.responding) {
        _trace.clear();
        _tracker.reset();
        _end = EchoEndDetector(expectedNotes: _notes.length);
        HapticFeedback.heavyImpact();
      }
    }
    final outcome = s.outcome;
    if (outcome != null && !_counted) _octaveHint = _octaveAway(outcome);
    if (outcome != null &&
        !_reported &&
        !outcome.needsRetry &&
        outcome.alignment != null) {
      _reported = true;
      if (outcome.isProgressEligible) {
        final a = outcome.alignment!;
        // Only the learner's own microphone take on the duel's melody.
        if (widget._inDuel &&
            _duelScored == null &&
            _melody!.id == widget.duelMelodyId &&
            outcome.segments!.provenance.source ==
                MeasurementSource.microphone &&
            a.status == PitchSequenceStatus.aligned &&
            a.steps.isNotEmpty) {
          _duelScored = (
            right: a.count(PitchSequenceStepKind.correct),
            steps: a.steps.length,
          );
          widget.onDuelScored?.call(_duelScored!.right, _duelScored!.steps);
        }
        _streak.record(_passed(outcome));
        widget.onRoundFinished?.call();
        widget.onPlaced?.call(
          EchoPlacement(
            melodyId: _melody!.id,
            notes: List.unmodifiable(_notes),
            level: _level,
          ),
        );
        final id = newKoroRoundId();
        unawaited(
          recordKoroRound(
            TrainerScope.read(context).history,
            KoroRoundResult.melody(
              sessionId: id,
              exerciseId: 'melody-echo-${_melody!.id}',
              contentVersion: outcome.reference.contentVersion,
              difficulty: _level + 1,
              referenceNotes: outcome.reference.frequenciesHz.length,
              referencePlays: outcome.referencePlays,
              alignment: outcome.alignment!,
              provenance: outcome.segments!.provenance,
              createdAt: DateTime.now().toUtc(),
              mode: widget.examMode
                  ? ExerciseMode.recallExam
                  : ExerciseMode.choirPractice,
            ),
            attemptId: id,
          ),
        );
        // ADR-049: the learner's own microphone round feeds the Hafıza axis
        // (not on the programme's unscored singing step).
        if (widget.feedsSkillAxis ? _ratio(outcome) : null case final ratio?) {
          TrainerScope.read(
            context,
          ).store.recordMicRound(SkillAxis.memory, ratio);
        }
      }
    }
    if (outcome != null &&
        !_counted &&
        !widget._inLesson &&
        outcome.isProgressEligible &&
        _passed(outcome)) {
      _counted = true;
      final store = TrainerScope.read(context).store;
      if (_level + 1 > store.melodyEchoLevel &&
          _level + 1 < echoLevels.length) {
        store.melodyEchoLevel = _level + 1;
        store.save();
      }
    }
    setState(() {});
  }

  /// Plays [slowEchoSpec] for study. Practice only: hidden on the exam route
  /// and while a round is running.
  void _listenSlowly() {
    if (_notes.isEmpty) return;
    final audio = _slowAudio = TrainerScope.read(context).audio;
    unawaited(audio.play(slowEchoSpec(_notes)));
  }

  /// Plays one transition of the rehearsal sheet on the same player as the
  /// slow listening, so leaving the screen or the app stops it too.
  void _playTransition(int index, {required bool slow}) {
    if (index < 0 || index + 1 >= _notes.length) return;
    final audio = _slowAudio = TrainerScope.read(context).audio;
    unawaited(audio.play(transitionEchoSpec(_notes, index, slow: slow)));
  }

  /// Opens the two-note rehearsal. Practice only; "back to the whole
  /// melody" starts the normal round, which stops any study playback first.
  Future<void> _openDrill() async {
    final notation = TrainerScope.read(context).store.notation;
    final outcome = _session?.phase == SingleToneSessionPhase.finished
        ? _session?.outcome
        : null;
    final back = await showTrainerSheet<bool>(
      context,
      (_) => TransitionDrillSheet(
        notes: _notes,
        notation: notation,
        onPlay: _playTransition,
        suggested: transitionSuggestionEnabled && outcome != null
            ? suggestTransition(_transitionNotes(outcome))
            : null,
      ),
    );
    _stopSlow();
    if (back == true && mounted) await _go();
  }

  /// The take of this round was kept on the device.
  bool _keptThisRound = false;

  /// Keeps this round's take on the device, on the learner's explicit
  /// choice, after saying where it stays. Never on the exam route.
  Future<void> _keepTake() async {
    final store = TrainerScope.read(context).keptTakes;
    final take = _takes?.lastTake;
    final melody = _melody;
    if (store == null || take == null || melody == null || widget.examMode) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    List<KeptTake> kept;
    try {
      kept = await store.list();
    } catch (_) {
      kept = const [];
    }
    if (!mounted) return;
    final plan = planKeep(
      kept,
      melodyId: melody.id,
      contentVersion: echoContentVersion,
      notes: _notes,
    );
    final ok = await showTrainerSheet<bool>(
      context,
      (context) => KeepTakeSheet(plan: plan, kept: kept),
    );
    if (ok != true || !mounted) return;
    try {
      final now = DateTime.now();
      await store.keep(
        KeptTake(
          id: 'take-${now.microsecondsSinceEpoch}',
          melodyId: melody.id,
          melodyName: melody.name,
          contentVersion: echoContentVersion,
          notes: List.unmodifiable(_notes),
          level: _level,
          recordedAt: now,
          sampleRateHz: take.sampleRateHz,
        ),
        take.samples,
      );
      // Only after the new take is safely kept do the old ones go, so a
      // full device never costs the learner a take they had.
      if (plan is KeepOtherMelody) {
        for (final t in kept) {
          await store.delete(t.id);
        }
      } else if (plan case KeepAllowed(:final replaces?)) {
        await store.delete(replaces);
      }
      if (!mounted) return;
      setState(() => _keptThisRound = true);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Cihazında saklandı. Gelişim sekmesinde dinleyebilir ya da silebilirsin.',
              'Kept on your device. Listen to it or delete it in Progress.',
            ),
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Kayıt saklanamadı; cihazda yer kalmamış olabilir. Dersin etkilenmedi.',
              'The take could not be kept; the device may be full. Your lesson is not affected.',
            ),
          ),
        ),
      );
    }
  }

  Future<void> _go() async {
    // A study playback must never be heard by the microphone.
    await TrainerScope.read(context).audio.stop();
    await _takes?.stopTake();
    if (!mounted) return;
    final s = _session ?? await _open();
    if (!mounted || !s.canStart) return;
    _takes?.forgetTake();
    setState(() {
      _started = true;
      _keptThisRound = false;
      _counted = false;
      _reported = false;
      _octaveHint = null;
    });
    final stale =
        s.calibration?.isUsable != true ||
        s.outcome?.retryReason == SessionRetryReason.calibrationRequired;
    if (stale) {
      await s.calibrate();
      // The calibration read is room noise, not a take.
      _takes?.forgetTake();
      if (!mounted || _session != s || s.calibration?.isUsable != true) {
        return;
      }
    }
    await s.startAttempt();
  }

  /// Whole octaves between this take and the reference when most notes
  /// were sung an octave away (an octave error never counts as matched;
  /// this only moves the next try into the singer's octave).
  static int? _octaveAway(MelodySessionOutcome o) {
    final cents = [
      for (final s in o.alignment?.steps ?? const <PitchSequenceStep>[])
        ?s.absoluteCents,
    ]..sort();
    if (cents.length < 2) return null;
    final median = cents[cents.length ~/ 2];
    final octaves = (median / 1200).round();
    return octaves != 0 && (median - octaves * 1200).abs() < 350
        ? octaves
        : null;
  }

  /// Same melody, moved by [_octaveHint] octaves, in a fresh session.
  void _transpose() {
    final shift = _octaveHint;
    if (shift == null) return;
    _retire();
    setState(() {
      _octave += shift;
      _octaveHint = null;
      _place([for (final n in _notes) n - 12 * (_octave - shift)]);
    });
    unawaited(_go());
  }

  void _another() {
    _retire();
    final store = TrainerScope.read(context).store;
    // A reached level past the free ones stays saved; without Premium the
    // learner keeps playing the last free level and sees the sheet once.
    if (store.melodyEchoLevel > store.playableMelodyLevel &&
        _level == store.playableMelodyLevel &&
        !_sheetShown) {
      _sheetShown = true;
      unawaited(
        showPremiumSheet(
          context,
          lead: ProFeature.melodyEcho,
          source: 'melody_echo',
        ),
      );
    }
    setState(() {
      _level = store.melodyEchoLevel.clamp(0, store.playableMelodyLevel);
      _pick();
    });
    unawaited(_go());
  }

  @override
  Widget build(BuildContext context) {
    final s = _session;
    final phase = s?.phase ?? SingleToneSessionPhase.idle;
    final outcome = phase == SingleToneSessionPhase.finished
        ? s?.outcome
        : null;
    final calibrationFailed =
        phase == SingleToneSessionPhase.idle &&
        s?.calibration != null &&
        s!.calibration!.isUsable != true;
    final notation = TrainerScope.of(context).store.notation;
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            ExerciseHeader(
              title: tr('Ezgi tekrarı', 'Melody echo'),
              category: widget.category ?? tr('Koro · Ezgi', 'Choir · Melody'),
              progress: (_level + 1) / echoLevels.length,
              progressColor: TC.koro,
              onInfo: () => showExerciseInfoSheet(
                context,
                title: tr('Bu egzersiz hakkında', 'About this exercise'),
                paragraphs: [
                  tr(
                    'Taslak içerik: ezgiler ve geçme ölçütü eğitimci onayı bekliyor.',
                    'Draft content: the melodies and pass criterion await educator approval.',
                  ),
                  tr(
                    'Önce ezgiyi dinle, sonra notaları aynı sırayla söyle. Mikrofon yalnız sıra sende iken açılır.',
                    'Listen to the melody first, then sing the notes in the same order. The microphone opens only on your turn.',
                  ),
                  tr(
                    'Zorlandığın iki notayı “İki notayı çalış” ile ayrıca dinleyip söyleyebilirsin; bu prova ölçülmez ve seviyeyi etkilemez. Sınav istasyonunda kapalıdır.',
                    'With “Practise two notes” you can hear and sing a hard step on its own; it is not measured and does not affect your level. It is off on the exam station.',
                  ),
                  tr(
                    'Sonuç, notaların sırasını karşılaştıran cihaz-doğrulanmamış bir göstergedir; genel puan, XP veya ustalık üretmez.',
                    'The result is a device-unverified indicator that compares note order; it produces no overall score, XP, or mastery.',
                  ),
                ],
              ),
              chips: [
                ExerciseChip(
                  tr(
                    'SEVİYE ${_level + 1}/${echoLevels.length} · ${echoLevels[_level].title.toUpperCase()}',
                    'LEVEL ${_level + 1}/${echoLevels.length} · ${echoLevels[_level].title.toUpperCase()}',
                  ),
                  key: const Key('echo_level_chip'),
                ),
                ExerciseChip(
                  tr('Taslak', 'Draft'),
                  key: const Key('echo_draft_label'),
                  warn: true,
                ),
                if (outcome != null && _streak.active && _passed(outcome))
                  PopIn(
                    key: ValueKey('echo_streak_${_streak.count}'),
                    child: StreakChip(
                      key: const Key('echo_streak'),
                      count: _streak.count,
                      percent: ratioPercent(_ratio(outcome)!),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: FitOrScroll(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: AnimatedBuilder(
                    animation: _tick,
                    builder: (context, _) => Column(
                      children: [
                        AppCard(
                          key: const Key('echo_stage'),
                          radius: 24,
                          padding: const EdgeInsets.fromLTRB(14, 16, 14, 18),
                          child: Column(
                            children: [
                              Text(
                                _melody!.name,
                                key: const Key('echo_melody'),
                                style: TT.h2,
                              ),
                              const SizedBox(height: 22),
                              _EchoGraph(
                                notes: _notes,
                                notation: notation,
                                active:
                                    phase ==
                                        SingleToneSessionPhase.referencePlaying
                                    ? _activeNote()
                                    : null,
                                revealed: switch (phase) {
                                  SingleToneSessionPhase.referencePlaying =>
                                    math.min(
                                      _notes.length,
                                      _phaseClock.elapsedMilliseconds ~/
                                              _slotMs +
                                          1,
                                    ),
                                  SingleToneSessionPhase.preparing => 0,
                                  _ => _notes.length,
                                },
                                trace: _trace,
                                verdicts: outcome == null
                                    ? null
                                    : _verdicts(outcome),
                              ),
                              const SizedBox(height: 22),
                              if (phase ==
                                  SingleToneSessionPhase.responding) ...[
                                YourTurnCue(
                                  action: tr('Söyle!', 'Sing!'),
                                  detail: tr(
                                    'Aynı sırayla · susunca kendiliğinden biter',
                                    'Same order · ends when you stop',
                                  ),
                                ),
                                const SizedBox(height: 14),
                                ProgressBar(
                                  value:
                                      (_phaseClock.elapsedMilliseconds /
                                              _windowFor(
                                                _notes.length,
                                              ).inMilliseconds)
                                          .clamp(0.0, 1.0),
                                  color: TC.koro,
                                  height: 10,
                                ),
                              ] else ...[
                                Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    _title(phase, outcome, calibrationFailed),
                                    key: const Key('echo_status'),
                                    textAlign: TextAlign.center,
                                    style: TT.h3,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _subtitle(phase, outcome, calibrationFailed),
                                  textAlign: TextAlign.center,
                                  style: TT.small,
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (outcome != null) ..._comparison(outcome),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              // Large text can make the actions taller than the room left
              // under the stage: they scroll instead of overflowing.
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.42,
                ),
                child: SingleChildScrollView(
                  child: Column(children: _buttons(s, phase, outcome)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int? _activeNote() {
    final ms = _phaseClock.elapsedMilliseconds;
    final i = ms ~/ _slotMs;
    if (i >= _notes.length || ms % _slotMs > _noteMs) return null;
    return i;
  }

  /// Share of the melody sung right: correct notes over every step of the
  /// alignment (missing, wrong pitch, wrong octave and extra notes count
  /// against it). Null when there is no usable alignment.
  static double? _ratio(MelodySessionOutcome o) {
    final a = o.alignment;
    if (o.needsRetry || a == null || a.status != PitchSequenceStatus.aligned) {
      return null;
    }
    return roundRatio(
      right: a.count(PitchSequenceStepKind.correct),
      expected: a.steps.length,
    );
  }

  /// The learner's success bar (Settings); at 100 % every note must be
  /// right, the original whole-sequence rule. A wrong octave never counts.
  bool _passed(MelodySessionOutcome o) =>
      meetsPassBar(_ratio(o), TrainerScope.read(context).store.passPercent);

  String _title(
    SingleToneSessionPhase phase,
    MelodySessionOutcome? outcome,
    bool calibrationFailed,
  ) {
    if (calibrationFailed) return tr('Ortam çok gürültülü', 'Too noisy here');
    if (outcome != null) {
      if (outcome.needsRetry) return tr('Ölçüm alınamadı', 'No measurement');
      if (outcome.alignment == null) {
        return tr('Sesini duyamadım', 'I could not hear you');
      }
      return _passed(outcome)
          ? tr('Ezgiyi tuttun', 'You matched the melody')
          : tr('Henüz tam değil', 'Not quite yet');
    }
    return switch (phase) {
      SingleToneSessionPhase.idle => tr(
        'Önce dinle, sonra aynısını söyle',
        'Listen first, then sing it back',
      ),
      SingleToneSessionPhase.calibrating => tr('Sessiz kal', 'Stay quiet'),
      SingleToneSessionPhase.preparing ||
      SingleToneSessionPhase.referencePlaying => tr('Dinle', 'Listen'),
      SingleToneSessionPhase.waiting => tr('Hazırlan…', 'Get ready…'),
      SingleToneSessionPhase.responding => tr(
        'Şimdi sen söyle',
        'Now you sing',
      ),
      SingleToneSessionPhase.assessing || SingleToneSessionPhase.analyzing =>
        tr('Karşılaştırılıyor…', 'Comparing…'),
      _ => '',
    };
  }

  String _subtitle(
    SingleToneSessionPhase phase,
    MelodySessionOutcome? outcome,
    bool calibrationFailed,
  ) {
    if (calibrationFailed) {
      return tr('Sessiz bir yerde tekrar dene.', 'Try again somewhere quiet.');
    }
    if (outcome != null) {
      if (outcome.needsRetry) return _retry(outcome.retryReason!);
      if (outcome.alignment == null) {
        return tr(
          'Mikrofon açıkken ezgiyi biraz daha yüksek sesle söyle.',
          'Sing the melody a little louder while the microphone is on.',
        );
      }
      if (_passed(outcome)) {
        final store = TrainerScope.of(context).store;
        if (store.melodyEchoLevel > store.playableMelodyLevel &&
            _level == store.playableMelodyLevel) {
          return tr(
            'Sonraki seviye Premium’da; bu seviyede yeni ezgilerle devam edebilirsin.',
            'The next level is in Premium; you can keep going here with new melodies.',
          );
        }
        return store.melodyEchoLevel > _level
            ? tr(
                'Seviye ${store.melodyEchoLevel + 1} açıldı.',
                'Level ${store.melodyEchoLevel + 1} unlocked.',
              )
            : tr('Bu seviyeden yeni bir ezgi dene.', 'Try a new melody here.');
      }
      if (_octaveHint case final o?) {
        return tr(
          'Ezgiyi ${o.abs()} oktav ${o < 0 ? 'pes' : 'tiz'} söyledin; oktav farkı tuttu sayılmaz. Ezgiyi senin oktavına taşıyabilirim.',
          'You sang it ${o.abs()} octave${o.abs() > 1 ? 's' : ''} ${o < 0 ? 'lower' : 'higher'}; an octave off does not count. I can move the melody to your octave.',
        );
      }
      return tr(
        'Renkli notalara bakıp bir kez daha dinle.',
        'Check the coloured notes and listen once more.',
      );
    }
    return switch (phase) {
      SingleToneSessionPhase.idle => tr(
        '${_notes.length} nota. Notalar yanarken çalar; sonra mikrofon açılır.',
        '${_notes.length} notes. They light up as they play, then the microphone opens.',
      ),
      SingleToneSessionPhase.calibrating => tr(
        'Ortamı 2 saniye dinliyorum.',
        'Listening to the room for 2 seconds.',
      ),
      SingleToneSessionPhase.preparing ||
      SingleToneSessionPhase.referencePlaying ||
      SingleToneSessionPhase.waiting => tr(
        'Mikrofon kapalı.',
        'Microphone off.',
      ),
      SingleToneSessionPhase.responding => tr(
        'Aynı sırayla söyle. Mikrofon açık.',
        'Sing them in the same order. Microphone on.',
      ),
      _ => '',
    };
  }

  /// What each reference note got, from the exact sequence alignment.
  List<_Verdict> _verdicts(MelodySessionOutcome o) {
    final steps = o.alignment?.steps ?? const <PitchSequenceStep>[];
    return [
      for (var i = 0; i < _notes.length; i++)
        () {
          final step = steps.where((s) => s.referenceIndex == i).firstOrNull;
          if (step == null || o.needsRetry) return const _Verdict.unknown();
          switch (step.kind) {
            case PitchSequenceStepKind.correct:
              return const _Verdict(_Mark.correct);
            case PitchSequenceStepKind.wrongOctave:
              return const _Verdict(_Mark.octave);
            case PitchSequenceStepKind.missing:
            case PitchSequenceStepKind.extra:
              return const _Verdict(_Mark.missing);
            case PitchSequenceStepKind.wrongPitch:
              final cents = step.absoluteCents;
              return _Verdict(
                cents == null || cents > 0 ? _Mark.sharp : _Mark.flat,
                cents: cents?.abs(),
              );
          }
        }(),
    ];
  }

  /// The last round per note for [suggestTransition]: only a measured,
  /// aligned take; anything else is unclear.
  List<TransitionNote> _transitionNotes(MelodySessionOutcome o) {
    if (o.needsRetry || o.alignment?.status != PitchSequenceStatus.aligned) {
      return [for (final _ in _notes) TransitionNote.unclear];
    }
    return [
      for (final v in _verdicts(o))
        switch (v.mark) {
          _Mark.correct => TransitionNote.matched,
          _Mark.sharp || _Mark.flat => TransitionNote.off,
          _ => TransitionNote.unclear,
        },
    ];
  }

  List<Widget> _comparison(MelodySessionOutcome o) {
    final alignment = o.alignment;
    final extra = alignment?.count(PitchSequenceStepKind.extra) ?? 0;
    return [
      if (extra > 0) ...[
        const SizedBox(height: 8),
        Text(
          tr(
            'Fazladan $extra ses duyuldu; ezgide olmayan sesler de sayılır.',
            '$extra extra note${extra > 1 ? 's' : ''} heard; notes outside the melody count too.',
          ),
          textAlign: TextAlign.center,
          style: TT.small,
        ),
      ],
    ];
  }

  List<Widget> _buttons(
    MelodySessionController? s,
    SingleToneSessionPhase phase,
    MelodySessionOutcome? outcome,
  ) {
    if (s != null && s.canFinishResponse) {
      return [
        BigButton(
          key: const Key('echo_finish'),
          label: tr('Bitirdim', 'I am done'),
          icon: Ic.check,
          onPressed: s.finishResponse,
        ),
      ];
    }
    final ready = s == null || s.canStart;
    if (!ready) return const [];
    return [
      ..._roundButtons(s, outcome),
      // Study aids share one row so the action column stays short.
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          ..._listenBackLink(outcome),
          ..._keepLink(outcome),
          ..._slowLink(),
          ..._drillLink(),
        ],
      ),
    ];
  }

  /// After a finished round with a kept take: hear yourself back. Practice
  /// listening only, hidden on the exam route.
  List<Widget> _listenBackLink(MelodySessionOutcome? outcome) =>
      widget.examMode || outcome == null || _takes?.lastTake == null
      ? const []
      : [
          TextLink(
            tr('Kaydını dinle', 'Listen to your take'),
            key: const Key('echo_listen_back'),
            onTap: () => unawaited(_takes?.playTake()),
          ),
        ];

  /// After a measured microphone round: keep this take on the device for
  /// "hear two takes". Practice only; hidden on the exam route.
  List<Widget> _keepLink(MelodySessionOutcome? outcome) {
    final take = _takes?.lastTake;
    if (widget.examMode ||
        _keptThisRound ||
        outcome == null ||
        outcome.needsRetry ||
        outcome.alignment == null ||
        take == null ||
        take.source != MeasurementSource.microphone ||
        TrainerScope.read(context).keptTakes == null) {
      return const [];
    }
    return [
      TextLink(
        tr('Bu denemeyi cihazımda sakla', 'Keep this take on my device'),
        key: const Key('echo_keep'),
        onTap: () => unawaited(_keepTake()),
      ),
    ];
  }

  /// Study aid only off the exam route; a measured round never uses it.
  List<Widget> _slowLink() => widget._noAids || _notes.isEmpty
      ? const []
      : [
          TextLink(
            tr('Yavaş dinle', 'Listen slowly'),
            key: const Key('echo_slow'),
            onTap: _listenSlowly,
          ),
        ];

  /// Two-note rehearsal: a study aid off the exam route only.
  List<Widget> _drillLink() => widget._noAids || _notes.length < 2
      ? const []
      : [
          TextLink(
            tr('İki notayı çalış', 'Practise two notes'),
            key: const Key('echo_drill'),
            onTap: () => unawaited(_openDrill()),
          ),
        ];

  List<Widget> _roundButtons(
    MelodySessionController? s,
    MelodySessionOutcome? outcome,
  ) {
    if (!_started) {
      return [
        BigButton(
          key: const Key('echo_start'),
          label: tr('Dinle ve başla', 'Listen and start'),
          icon: Ic.volume2,
          onPressed: _go,
        ),
      ];
    }
    // A duel's take is in: back to the duel, no retry for the score.
    if (_duelScored != null) {
      return [
        BigButton(
          key: const Key('echo_duel_back'),
          label: tr('Düelloya dön', 'Back to the duel'),
          icon: Ic.arrowRight,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ];
    }
    // A lesson keeps the octave move; only "next melody" is left out.
    if (widget._inLesson &&
        (_octaveHint == null || (outcome != null && _passed(outcome)))) {
      return [
        if (outcome != null && _passed(outcome))
          BigButton(
            key: const Key('echo_lesson_back'),
            label: tr('Derse dön', 'Back to the lesson'),
            icon: Ic.arrowRight,
            onPressed: () => Navigator.of(context).pop(),
          )
        else
          BigButton(
            key: const Key('echo_retry'),
            label: tr('Tekrar dinle ve söyle', 'Listen and sing again'),
            icon: Ic.rotateCcw,
            onPressed: _go,
          ),
        if (outcome != null && _passed(outcome))
          TextLink(
            tr('Bunu tekrar söyle', 'Sing this again'),
            key: const Key('echo_again'),
            onTap: _go,
          ),
      ];
    }
    if (outcome != null && _passed(outcome)) {
      return [
        BigButton(
          key: const Key('echo_next'),
          label: tr('Sonraki ezgi', 'Next melody'),
          icon: Ic.arrowRight,
          onPressed: _another,
        ),
        TextLink(
          tr('Bunu tekrar söyle', 'Sing this again'),
          key: const Key('echo_again'),
          onTap: _go,
        ),
      ];
    }
    if (_octaveHint != null) {
      return [
        BigButton(
          key: const Key('echo_transpose'),
          label: tr(
            'Oktavıma taşı ve tekrar dinle',
            'Move to my octave and listen',
          ),
          icon: Ic.moveVertical,
          onPressed: _transpose,
        ),
        TextLink(
          tr('Aynı oktavda tekrar dene', 'Try again in this octave'),
          key: const Key('echo_retry'),
          onTap: _go,
        ),
      ];
    }
    return [
      BigButton(
        key: const Key('echo_retry'),
        label: tr('Tekrar dinle ve söyle', 'Listen and sing again'),
        icon: Ic.rotateCcw,
        onPressed: _go,
      ),
      TextLink(
        tr('Başka ezgi', 'Another melody'),
        key: const Key('echo_other'),
        onTap: _another,
      ),
    ];
  }
}

String _retry(SessionRetryReason reason) => switch (reason) {
  SessionRetryReason.calibrationRequired => tr(
    'Ortamı yeniden dinlemem gerekiyor; tekrar dene.',
    'I need to listen to the room again; try again.',
  ),
  SessionRetryReason.permissionDenied => tr(
    'Mikrofon izni yok. Telefon ayarlarından Vocalart için mikrofonu aç.',
    'No microphone permission. Allow it for Vocalart in your phone settings.',
  ),
  SessionRetryReason.routeUnsupported => tr(
    'Bu ses çıkışı desteklenmiyor. Kablolu kulaklıkla dene.',
    'This audio output is not supported. Try wired headphones.',
  ),
  SessionRetryReason.interrupted => tr(
    'Deneme kesildi.',
    'The attempt was interrupted.',
  ),
  SessionRetryReason.captureFailed || SessionRetryReason.analysisFailed => tr(
    'Kayıt işlenemedi; tekrar dene.',
    'The recording could not be processed; try again.',
  ),
  SessionRetryReason.cleanupFailed => tr(
    'Ses kaynakları kapatılamadı. Çalışmayı kapatıp yeniden aç.',
    'Audio resources could not be closed. Close and reopen the exercise.',
  ),
  SessionRetryReason.quality => tr(
    'Kayıt net değildi. Sessiz bir yerde, mikrofon açıldıktan sonra söyle. Bu senin hatan değil.',
    'The recording was not clear. Sing somewhere quiet, after the microphone opens. This is not your mistake.',
  ),
};

enum _Mark { correct, sharp, flat, octave, missing, unknown }

class _Verdict {
  const _Verdict(this.mark, {this.cents});
  const _Verdict.unknown() : mark = _Mark.unknown, cents = null;
  final _Mark mark;
  final double? cents;

  String get label => switch (mark) {
    _Mark.correct => tr('Tuttu', 'Matched'),
    // Past a few semitones the number stops helping; say where it went.
    _Mark.sharp =>
      cents == null || cents! >= 250
          ? tr('Çok tiz', 'Too high')
          : tr('${cents!.round()} sent tiz', '${cents!.round()} c sharp'),
    _Mark.flat =>
      cents == null || cents! >= 250
          ? tr('Çok pes', 'Too low')
          : tr('${cents!.round()} sent pes', '${cents!.round()} c flat'),
    _Mark.octave => tr('Oktav farkı', 'Octave off'),
    _Mark.missing => tr('Duyulmadı', 'Not heard'),
    _Mark.unknown => '',
  };
}

(Color, Color) _markColors(_Mark mark) => switch (mark) {
  _Mark.correct => (TC.sun, TC.limeDeep),
  _Mark.sharp || _Mark.flat => (TC.coralSoft, TC.coralDeep),
  _Mark.octave => (TC.warnSoft, TC.warn),
  _Mark.missing || _Mark.unknown => (TC.card, TC.muted),
};

/// What the melody should be and what was sung, on one graph. Each note is
/// a band in its own slot (lit while the reference plays); the live trace is
/// drawn over them while singing, each held note in its own slot
/// ([echoTraceX]) since only note order and pitch are compared, never timing. On the result the
/// bands take the comparison's colours. Display only.
class _EchoGraph extends StatelessWidget {
  const _EchoGraph({
    required this.notes,
    required this.notation,
    required this.active,
    required this.revealed,
    required this.trace,
    required this.verdicts,
  });
  final List<int> notes;
  final NoteNotation notation;
  final int? active;
  final int revealed;
  final List<(int, double?)> trace;
  final List<_Verdict>? verdicts;

  @override
  Widget build(BuildContext context) => Semantics(
    label: [
      for (var i = 0; i < notes.length; i++)
        '${PitchClass.midiName(notes[i], notation)}'
            '${verdicts == null ? '' : ' ${verdicts![i].label}'}',
    ].join(', '),
    child: ExcludeSemantics(
      child: Column(
        children: [
          SizedBox(
            height: 190,
            width: double.infinity,
            child: CustomPaint(
              painter: _EchoPainter(
                notes: notes,
                active: active,
                revealed: revealed,
                trace: trace,
                verdicts: verdicts,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < notes.length; i++)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        PitchClass.midiName(notes[i], notation),
                        style: TT.small.copyWith(
                          fontWeight: FontWeight.w700,
                          color: i < revealed ? TC.ink : TC.faint,
                        ),
                      ),
                      if (verdicts != null)
                        Text(
                          verdicts![i].label,
                          key: Key('echo_verdict_$i'),
                          textAlign: TextAlign.center,
                          style: TT.small.copyWith(
                            color: _markColors(verdicts![i].mark).$2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _EchoPainter extends CustomPainter {
  _EchoPainter({
    required this.notes,
    required this.active,
    required this.revealed,
    required this.trace,
    required this.verdicts,
  });
  final List<int> notes;
  final int? active;
  final int revealed;
  final List<(int, double?)> trace;
  final List<_Verdict>? verdicts;

  @override
  void paint(Canvas canvas, Size size) {
    final lo = notes.reduce(math.min) - 2.5, hi = notes.reduce(math.max) + 2.5;
    final span = math.max(7.0, hi - lo), mid = (lo + hi) / 2;
    final ps = size.height / span;
    double y(double m) =>
        (size.height / 2 - (m - mid) * ps).clamp(4.0, size.height - 4);
    final slot = size.width / notes.length;
    // Faint semitone grid.
    final grid = Paint()
      ..color = TC.line.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    for (var m = (mid - span / 2).ceil(); m <= mid + span / 2; m++) {
      canvas.drawLine(
        Offset(0, y(m.toDouble())),
        Offset(size.width, y(m.toDouble())),
        grid,
      );
    }
    for (var i = 0; i < notes.length; i++) {
      if (i >= revealed) continue;
      final r = RRect.fromLTRBR(
        slot * i + slot * 0.08,
        y(notes[i] + 0.5),
        slot * (i + 1) - slot * 0.08,
        y(notes[i] - 0.5),
        Radius.circular(ps / 2),
      );
      final on = active == i;
      var (fill, border) = verdicts == null
          ? (on ? TC.koro : TC.primarySoft, TC.koro)
          : _markColors(verdicts![i].mark);
      if (on) {
        canvas.drawRRect(
          r.inflate(4),
          Paint()
            ..color = TC.koro.withValues(alpha: 0.3)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
      }
      canvas.drawRRect(r, Paint()..color = fill);
      canvas.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = border,
      );
    }
    final first = trace.indexWhere((p) => p.$2 != null);
    if (first < 0) return;
    final x = echoTraceX(
      trace,
      notes: notes.length,
      width: size.width,
      live: verdicts == null,
      noteMs: _noteMs,
      slotMs: _slotMs,
    );
    int slotAt(double px) => (px / slot).floor().clamp(0, notes.length - 1);
    bool hit(double px, double m) => (m - notes[slotAt(px)]).abs() < 0.5;
    final glow = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 11
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final line = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    for (var i = first + 1; i < trace.length; i++) {
      final a = trace[i - 1], b = trace[i];
      if (a.$2 == null || b.$2 == null) continue;
      final pa = Offset(x(a.$1), y(a.$2!)), pb = Offset(x(b.$1), y(b.$2!));
      final colour = hit(pb.dx, b.$2!) ? TC.teal : TC.koro;
      glow.color = colour.withValues(alpha: 0.35);
      line.color = colour;
      canvas.drawLine(pa, pb, glow);
      canvas.drawLine(pa, pb, line);
    }
    if (verdicts != null) return;
    final last = trace.lastIndexWhere((p) => p.$2 != null);
    final head = Offset(x(trace[last].$1), y(trace[last].$2!));
    final ok = hit(head.dx, trace[last].$2!);
    canvas.drawCircle(
      head,
      12,
      Paint()
        ..color = (ok ? TC.sunInk : TC.koro).withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(head, 7, Paint()..color = ok ? TC.sunInk : TC.koro);
    canvas.drawCircle(
      head,
      7,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = TC.ink,
    );
  }

  @override
  bool shouldRepaint(_EchoPainter old) => true;
}
