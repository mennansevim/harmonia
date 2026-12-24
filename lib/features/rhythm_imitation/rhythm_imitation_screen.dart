import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/resonia_theme.dart';
import '../../app/ui/jelly.dart';
import '../../application/result_history.dart';
import '../../application/rhythm_imitation_controller.dart';
import '../../domain/audio/audio_capture.dart';
import '../../domain/audio/rhythm_imitation.dart';
import '../../domain/content/draft_micro_lessons.dart';
import '../../domain/content/rhythm_concepts.dart';
import '../../domain/content/rhythm_patterns.dart';
import '../../domain/models/exercise_protocol.dart';
import '../../infrastructure/audio/click_track.dart';
import '../../infrastructure/audio/jelly_voices.dart';
import '../../infrastructure/audio/tap_sound.dart';
import '../../infrastructure/audio/just_audio_clip_player.dart';
import '../common/ui/resonia_ui.dart';
import '../learning/next_step_text.dart';
import '../learning/micro_lesson_screen.dart';
import 'jelly_scene.dart';
import 'transient_alignment.dart';
import '../../domain/lang.dart';
import '../../domain/learning/rhythm_next_step.dart';
import '../../trainer/ui/exercise_header.dart';
import '../../trainer/ui/kit.dart';
import '../../trainer/ui/rhythm_track.dart';

class RhythmImitationScreen extends StatefulWidget {
  const RhythmImitationScreen({
    super.key,
    this.player,
    this.patterns,
    this.history,
    this.initialPatternId,
    this.retentionCheck = false,
    this.tapSound,
    this.voices,
    this.title,
    this.passPercent,
    this.onLevelPassed,
    this.packageStep = false,
    this.inCheck = false,
  });

  /// One step of a learning package: a finished step offers "Devam et"
  /// (pops true) instead of the free-practice ways on.
  final bool packageStep;

  /// A part of a level check: the first valid round counts, so after one
  /// there is nothing to retry.
  final bool inCheck;

  /// Ladder mode when set (see [RhythmImitationController.ladderPassPercent]):
  /// the 4–16 beat ladder, one passing attempt opens the next level.
  final int? passPercent;
  final void Function(int index)? onLevelPassed;

  /// The click heard on each tap. Defaults to the device player only when
  /// the real reference player is used (tests inject their own players).
  final TapSound? tapSound;

  /// The recorded notes of the reference; null loads the app's own with the
  /// device player and keeps the plain click with an injected [player].
  final JellyVoices? voices;
  final String? initialPatternId;
  final bool retentionCheck;
  final ReferenceClipPlayer? player;
  final ResultHistoryRepository? history;
  final List<RhythmPattern>? patterns;

  /// Top bar title; "Rhythm echo" by default.
  final String? title;
  @override
  State<RhythmImitationScreen> createState() => _RhythmImitationScreenState();
}

class _RhythmImitationScreenState extends State<RhythmImitationScreen>
    with WidgetsBindingObserver {
  late final List<RhythmPattern> patterns = orderedEasyToHard(
    widget.patterns ??
        (widget.passPercent == null
            ? draftRhythmPatterns
            : rhythmLadderPatterns),
  );
  late final RhythmImitationController controller;
  TapSound? _tapSound;
  bool _details = false;

  late JellyVoices? _voices = widget.voices;
  Timer? _resultSound;

  /// The scene keeps its state when the playing page turns into the result.
  final _scene = GlobalKey();
  final _page = ScrollController();
  RhythmImitationPhase? _seenPhase;

  @override
  void initState() {
    super.initState();
    final initial = patterns.firstWhere(
      (p) => p.exercise.exercise.id == widget.initialPatternId,
      orElse: () => patterns.first,
    );
    controller = RhythmImitationController(
      player:
          widget.player ??
          JustAudioClipPlayer(
            requireNaturalCompletion: true,
            // The reference clock allows onsets through 30 seconds.
            naturalCompletionTimeout: const Duration(seconds: 40),
          ),
      renderReference: _renderReference,
      initialPattern: initial,
      history: widget.history,
      catalog: patterns,
      ladderPassPercent: widget.passPercent,
      onLevelPassed: widget.onLevelPassed,
    )..retentionCheck = widget.retentionCheck;
    controller.addListener(_onPhase);
    _tapSound =
        widget.tapSound ??
        (widget.player == null
            ? (JustAudioTapSound(JellyVoices.shared())..warmUp())
            : null);
    if (_voices == null && widget.player == null) {
      JellyVoices.shared().then((voices) {
        if (mounted) _voices = voices;
      });
    }
    WidgetsBinding.instance.addObserver(this);
  }

  /// Bar starts sound higher only in package practice. Do not change checks,
  /// retention, short corrections or non-programme practice.
  bool get _accented =>
      widget.packageStep &&
      !widget.inCheck &&
      !controller.retentionCheck &&
      !controller.isGuided;

  /// The note of beat [index], the same for the reference and the learner's
  /// tap. Metre patterns stay on one note: there a tune would read as bar
  /// starts, which only the accent may show.
  String _noteOf(int index) {
    final id = controller.pattern.exercise.exercise.id;
    final changing = id == changingMeterConceptId;
    if (!changing && !aksakPreviewGroups.containsKey(id)) {
      return JellyVoices.noteAt(index, controller.expectedTaps);
    }
    return changing && _accented && changingMeterAccents.contains(index)
        ? 'C5'
        : 'E4';
  }

  List<int> _renderReference(List<int> onsets) {
    final exercise = controller.pattern.exercise;
    final id = exercise.exercise.id;
    final voices = _voices;
    final groups = _accented ? aksakPreviewGroups[id] : null;
    final tail = JellyVoices.tailMs(60000 / _quarterBpm(exercise.protocol));
    if (groups != null) {
      return renderGroupedRhythmPreview(
        onsets,
        groups: groups,
        eighthBpm: exercise.protocol.tempoBpm,
        plainVoice: voices?.samplesOf('E4'),
        accentVoice: voices?.samplesOf('C5'),
        voiceTailMs: tail,
      ).encode();
    }
    if (voices != null) {
      return renderVoiceTrack(
        onsets,
        (i) => voices.samplesOf(_noteOf(i)),
        tailMs: tail,
      ).encode();
    }
    return renderClickTrack(
      onsets,
      accentedIndices: _accented && id == changingMeterConceptId
          ? changingMeterAccents
          : const {},
    ).encode();
  }

  /// A short close after a measured, scored round; silent otherwise.
  void _onPhase() {
    final phase = controller.phase;
    if (phase == _seenPhase) return;
    _seenPhase = phase;
    _quietResult();
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow(phase));
    final o = controller.outcome;
    if (phase != RhythmImitationPhase.finished ||
        o == null ||
        !o.isMeasured ||
        controller.isGuided) {
      return;
    }
    final passed = _caught(controller, o);
    final sound = _tapSound;
    if (sound == null) return;
    _resultSound = Timer(
      Duration(milliseconds: passed ? 350 : 150),
      () => sound.result(passed: passed),
    );
  }

  /// On a small screen or with large text the page scrolls: bring the
  /// jellies in while they matter and the verdict once it is there.
  void _follow(RhythmImitationPhase phase) {
    if (!mounted || controller.phase != phase || !_page.hasClients) return;
    final to = switch (phase) {
      RhythmImitationPhase.listening ||
      RhythmImitationPhase.awaitingTaps => _page.position.maxScrollExtent,
      RhythmImitationPhase.finished => 0.0,
      _ => null,
    };
    if (to == null || (_page.offset - to).abs() < 1) return;
    if (ResoniaMotion.reduced(context)) {
      _page.jumpTo(to);
    } else {
      _page.animateTo(
        to,
        duration: ResoniaMotion.medium,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _quietResult() {
    _resultSound?.cancel();
    _resultSound = null;
    _tapSound?.stopResult();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _quietResult();
      unawaited(controller.cancel());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.removeListener(_onPhase);
    _resultSound?.cancel();
    _page.dispose();
    controller.dispose();
    _tapSound?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        final finished = c.phase == RhythmImitationPhase.finished;
        final selectable =
            c.phase == RhythmImitationPhase.idle ||
            c.phase == RhythmImitationPhase.awaitingTaps ||
            c.phase == RhythmImitationPhase.finished;
        final index = patterns.indexOf(c.pattern);
        final protocol = c.pattern.exercise.protocol;
        final o = c.outcome;
        // The package page is over once a round counts: any valid one in a
        // check, a clean one in practice.
        final stepDone =
            widget.packageStep &&
            finished &&
            o != null &&
            !c.isGuided &&
            !c.historyFailed &&
            (widget.inCheck ? o.isMeasured : _clean(o));
        // A history still writing must finish before the page closes, or the
        // package would not see the round.
        final saved = widget.history == null || c.recordOutcome != null;
        return Scaffold(
          backgroundColor: TC.canvas,
          body: SafeArea(
            child: Column(
              children: [
                ExerciseHeader(
                  title: widget.title ?? tr('Ritim tekrarı', 'Rhythm echo'),
                  category: tr('Kulak eğitimi, ritim', 'Ear training, rhythm'),
                  progress: (index + 1) / patterns.length,
                  progressColor: TC.koro,
                  onInfo: () => showExerciseInfoSheet(
                    context,
                    title: tr('Bu egzersiz hakkında', 'About this exercise'),
                    paragraphs: [
                      if (c.pattern.review !=
                          ContentReviewStatus.educatorApproved)
                        tr(
                          'Taslak içerik: desenler ve geçme ölçütü eğitimci onayı bekliyor.',
                          'Draft content: the patterns and the pass criterion await educator approval.',
                        ),
                      tr(
                        'Zamanlama, ekrana bastığın an ölçülür. Ses ve titreşim yalnız geri bildirimdir, ölçümü geciktirmez.',
                        'Timing is taken the moment you press the screen. The sound and vibration are only feedback and never delay it.',
                      ),
                      tr(
                        'Referans çalarken yapılan dokunuşlar değerlendirilmez. Sonuç yalnız bu cihazdaki geçmişe kaydedilir.',
                        'Taps made while the reference plays are not assessed. Results are saved only to the history on this device.',
                      ),
                    ],
                  ),
                  chips: [
                    // One pattern (a package step): no "level 1/1" and no
                    // picker; the step title says what it is.
                    if (patterns.length > 1)
                      ExerciseChip(
                        tr(
                          'Seviye ${index + 1}/${patterns.length}',
                          'Level ${index + 1}/${patterns.length}',
                        ),
                      ),
                    if (c.pattern.review !=
                        ContentReviewStatus.educatorApproved)
                      ExerciseChip(
                        tr(
                          'Taslak, eğitimci onayı bekliyor',
                          'Draft, awaiting educator approval',
                        ),
                        key: const Key('rhythm_draft_label'),
                        warn: true,
                      ),
                    if (c.retentionCheck)
                      ExerciseChip(
                        tr('Tek dinleme', 'Single listen'),
                        key: const Key('rhythm_retention_label'),
                        warn: true,
                      ),
                    if (c.isGuided)
                      ExerciseChip(
                        tr('Hedefli tekrar', 'Targeted repeat'),
                        key: const Key('rhythm_guided_label'),
                        warn: true,
                      ),
                  ],
                ),
                Expanded(
                  child: _body(
                    fill: !finished,
                    // The whole blue stage takes taps, so while a rhythm is
                    // being tapped a slipping finger must not scroll it.
                    locked: c.phase == RhythmImitationPhase.tapping,
                    top: [
                      if (patterns.length > 1)
                        Center(
                          child: LevelPicker(
                            keyPrefix: 'rhythm',
                            choices: [
                              for (final p in patterns)
                                LevelChoice(
                                  id: p.exercise.exercise.id,
                                  title: p.title,
                                  subtitle: p.description,
                                ),
                            ],
                            selectedId: c.pattern.exercise.exercise.id,
                            onSelected: selectable
                                ? (id) => c.selectPattern(
                                    patterns.firstWhere(
                                      (p) => p.exercise.exercise.id == id,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      const SizedBox(height: 10),
                    ],
                    stage: finished
                        ? _Stage(
                            controller: c,
                            tempo: _tempoWord(_quarterBpm(protocol)),
                            scene: SizedBox(height: 250, child: _track(c)),
                          )
                        : _TapStage(
                            controller: c,
                            onTap: (index) => _tapSound?.tap(_noteOf(index)),
                            child: _Stage(
                              controller: c,
                              tempo: _tempoWord(_quarterBpm(protocol)),
                              scene: Expanded(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: 250,
                                  ),
                                  child: _TapArea(
                                    active: c.acceptsTaps,
                                    child: _track(c),
                                  ),
                                ),
                              ),
                            ),
                          ),
                    below: [
                      if (o != null && finished) ...[
                        const SizedBox(height: 14),
                        _Result(
                          outcome: o,
                          clean: c.isLadder ? c.passed : _clean(o),
                          passPercent: c.isLadder && !c.isGuided
                              ? c.passPercent
                              : null,
                        ),
                        if (!c.isGuided) ..._resultActions(c, o),
                      ],
                    ],
                  ),
                ),
                // Like the lesson result: the one primary action is pinned
                // under the scroll, everything else is a quiet option above.
                if (o != null && finished)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                    child: stepDone
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              BigButton(
                                key: const Key('rhythm_step_done'),
                                onPressed: saved
                                    ? () => Navigator.of(context).pop(true)
                                    : null,
                                icon: Ic.arrowRight,
                                label: tr('Devam et', 'Continue'),
                              ),
                              if (!widget.inCheck)
                                TextLink(
                                  tr(
                                    'Tekrar dinle ve dene',
                                    'Listen and try again',
                                  ),
                                  key: const Key('rhythm_retry'),
                                  onTap: c.retry,
                                ),
                            ],
                          )
                        : c.isGuided
                        ? _GuidedActions(controller: c)
                        : c.passed && c.followingPattern != null
                        ? BigButton(
                            key: const Key('rhythm_next_level'),
                            onPressed: c.advanceAndListen,
                            icon: Ic.arrowRight,
                            label: tr(
                              'Sonraki seviye: ${c.followingPattern!.title}',
                              'Next level: ${c.followingPattern!.title}',
                            ),
                          )
                        : !widget.packageStep &&
                              c.nextStep != null &&
                              nextStepText(c.nextStep!).$3.isNotEmpty
                        ? BigButton(
                            key: const Key('rhythm_apply_next'),
                            onPressed: c.applyNextStep,
                            icon: Ic.arrowRight,
                            label: nextStepText(c.nextStep!).$3,
                          )
                        : BigButton(
                            key: const Key('rhythm_retry'),
                            onPressed: c.retry,
                            icon: Ic.rotateCcw,
                            label: tr(
                              'Tekrar dinle ve dene',
                              'Listen and try again',
                            ),
                          ),
                  ),
                if (!finished)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                    child: Column(
                      children: [
                        if (c.phase == RhythmImitationPhase.tapping)
                          BigButton(
                            key: const Key('rhythm_finish'),
                            onPressed: c.finish,
                            icon: Ic.check,
                            label: tr('Bitirdim', 'I am done'),
                          )
                        else
                          BigButton(
                            key: const Key('rhythm_listen'),
                            onPressed: c.canListen ? c.listen : null,
                            icon: Ic.volume2,
                            color: c.referencePlays == 0 ? TC.sun : TC.card,
                            label: c.referencePlays == 0
                                ? tr(
                                    'Dinle (0/${c.maxReferencePlays})',
                                    'Listen (0/${c.maxReferencePlays})',
                                  )
                                : tr(
                                    'Tekrar dinle (${c.referencePlays}/${c.maxReferencePlays})',
                                    'Listen again (${c.referencePlays}/${c.maxReferencePlays})',
                                  ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// One scrolling page. While a round is on, [stage] fills what the rest
  /// leaves free; a small screen or large text scrolls instead.
  Widget _body({
    required bool fill,
    required bool locked,
    required List<Widget> top,
    required Widget stage,
    required List<Widget> below,
  }) => LayoutBuilder(
    builder: (context, box) {
      final column = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...top,
          if (fill) Expanded(child: stage) else stage,
          ...below,
        ],
      );
      return SingleChildScrollView(
        controller: _page,
        padding: EdgeInsets.fromLTRB(16, 2, 16, fill ? 0 : 16),
        physics: locked ? const NeverScrollableScrollPhysics() : null,
        child: fill
            ? ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(0, box.maxHeight - 2),
                ),
                child: IntrinsicHeight(child: column),
              )
            : column,
      );
    },
  );

  Widget _track(RhythmImitationController c) {
    final o = c.outcome;
    final judged =
        o != null &&
        c.phase == RhythmImitationPhase.finished &&
        o.isMeasured &&
        o.referenceOnsetsMs.isNotEmpty;
    // Upper levels: nothing to read the rhythm from until it is judged.
    final hidden = !c.pattern.showsBeats && !c.isGuided && !judged;
    final onsets = judged ? o.referenceOnsetsMs : c.referenceOnsetsMs;
    final verdicts = List.filled(onsets.length, JellyVerdict.missed);
    final extras = <int>[];
    if (judged) {
      for (final e in o.timeline) {
        final beat = e.referenceIndex, tap = e.userIndex;
        switch (e.verdict) {
          case BeatVerdict.anchor || BeatVerdict.onTime when beat != null:
            verdicts[beat] = JellyVerdict.caught;
          case BeatVerdict.early || BeatVerdict.late when beat != null:
            verdicts[beat] = JellyVerdict.shifted;
          case BeatVerdict.extra when tap != null:
            extras.add(o.userOnsetsMs[tap]);
          default:
        }
      }
    }
    return KeyedSubtree(
      key: Key(hidden ? 'rhythm_blind' : 'rhythm_track'),
      child: JellyScene(
        key: _scene,
        onsetsMs: onsets,
        lastBeatMs: 60000 / _quarterBpm(c.pattern.exercise.protocol),
        mode: switch (c.phase) {
          RhythmImitationPhase.idle ||
          RhythmImitationPhase.closed => JellyMode.idle,
          RhythmImitationPhase.listening => JellyMode.listening,
          RhythmImitationPhase.awaitingTaps ||
          RhythmImitationPhase.tapping ||
          RhythmImitationPhase.evaluating => JellyMode.answering,
          RhythmImitationPhase.finished => JellyMode.finished,
        },
        started: c.referenceStarted,
        taps: c.liveTapsMs.length,
        hidden: hidden,
        verdicts: judged ? verdicts : null,
        extrasMs: extras,
        passed: judged && _caught(c, o),
      ),
    );
  }

  List<Widget> _resultActions(
    RhythmImitationController c,
    RhythmImitationOutcome o,
  ) => [
    // Inside a package the package decides what comes next.
    if (!widget.packageStep && c.nextStep != null) ...[
      const SizedBox(height: 10),
      _NextStepCard(controller: c),
    ],
    if (c.isLadder && c.passed && c.followingPattern == null) ...[
      const SizedBox(height: 10),
      Text(
        tr(
          'Tüm seviyeleri geçtin. İstediğin seviyeyi yukarıdan seçip tekrar edebilirsin.',
          'You passed every level. Pick any level above to play it again.',
        ),
        key: const Key('rhythm_ladder_done'),
        textAlign: TextAlign.center,
        style: TT.small,
      ),
    ],
    // The other ways on, one quiet list instead of stacked buttons/links.
    if ((!widget.inCheck && c.suggestedGuidedSegment != null) ||
        (c.nextStep == null && c.followingPattern != null) ||
        o.isMeasured) ...[
      const SizedBox(height: 10),
      AppCard(
        radius: 18,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _divided([
            if (!widget.inCheck && c.suggestedGuidedSegment != null)
              _OptionRow(
                key: const Key('rhythm_start_guided'),
                icon: Ic.crosshair,
                label: tr('Zor bölümü çalış', 'Practise the hard part'),
                onTap: c.startGuidedSegment,
              ),
            if (c.nextStep == null && c.followingPattern != null && !c.passed)
              _OptionRow(
                key: const Key('rhythm_next_pattern'),
                icon: Ic.skipForward,
                label: tr(
                  'Sonraki desene geç: ${c.followingPattern!.title}',
                  'Next pattern: ${c.followingPattern!.title}',
                ),
                onTap: c.advancePattern,
              ),
            if (!widget.inCheck && c.suggestedGuidedSegment != null)
              _OptionRow(
                key: const Key('rhythm_concept_review'),
                icon: Ic.bookOpen,
                label: tr(
                  'Puls kavramı (isteğe bağlı taslak metin)',
                  'The idea of pulse (optional draft text)',
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MicroLessonScreen(
                      lesson: draftMicroLessons.forSkill('pulse-tap').single,
                    ),
                  ),
                ),
              ),
            if (o.isMeasured)
              _OptionRow(
                key: const Key('rhythm_details'),
                icon: Ic.info,
                label: _details
                    ? tr('Ayrıntıyı gizle', 'Hide details')
                    : tr('Ölçüm ayrıntısı', 'Measurement details'),
                trailing: _details ? Ic.chevronUp : Ic.chevronDown,
                onTap: () => setState(() => _details = !_details),
              ),
          ]),
        ),
      ),
    ],
    if (_details && o.isMeasured) _Details(outcome: o),
    const SizedBox(height: 8),
    if (_saveText(c) case final saved?)
      Text(
        saved,
        key: const Key('rhythm_saved'),
        textAlign: TextAlign.center,
        style: TT.small.copyWith(fontSize: 11.5, color: TC.muted),
      ),
  ];
}

/// The draft "clean echo" criterion, read off one outcome: every beat
/// answered, nothing extra, mean offset within the mastery limit.
bool _clean(RhythmImitationOutcome o) {
  final a = o.analysis;
  return o.isMeasured &&
      a != null &&
      a.missedCount == 0 &&
      a.extraCount == 0 &&
      (a.averageAbsoluteOffsetMs ?? 0) <=
          RhythmNextStepPolicy.maxMeanAbsOffsetMs;
}

/// The round counts as caught: the ladder's pass mark, else a clean echo.
bool _caught(RhythmImitationController c, RhythmImitationOutcome o) =>
    c.isLadder && !c.isGuided ? c.passed : _clean(o);

String _headline(RhythmImitationController c) {
  switch (c.phase) {
    case RhythmImitationPhase.idle:
      return c.isGuided
          ? tr(
              'Zor bölümü dinle, sonra tekrar et',
              'Hear the hard part, then repeat it',
            )
          : tr('Dinle, sonra aynı ritme dokun', 'Listen, then tap it back');
    case RhythmImitationPhase.listening:
      return tr('Dinle', 'Listen');
    case RhythmImitationPhase.awaitingTaps:
      return tr('Sıra sende', 'Your turn');
    case RhythmImitationPhase.tapping:
      // The live count now sits on the tap pad itself.
      return tr('Sıra sende', 'Your turn');
    case RhythmImitationPhase.evaluating:
      return tr('Karşılaştırılıyor…', 'Comparing…');
    case RhythmImitationPhase.finished:
      final o = c.outcome;
      if (o == null || !o.isMeasured) {
        return tr('Ölçüm alınamadı', 'No measurement');
      }
      if (_caught(c, o)) {
        return tr('Ritmi yakaladın', 'You caught the rhythm');
      }
      final a = o.analysis!;
      return a.missedCount + a.extraCount == 0
          ? tr('Çok yakın', 'Very close')
          : tr('Henüz tam değil', 'Not quite yet');
    case RhythmImitationPhase.closed:
      return '';
  }
}

/// Last tap against its nearest beat, as you play.
class _LiveOffset extends StatelessWidget {
  const _LiveOffset({required this.controller});
  final RhythmImitationController controller;
  @override
  Widget build(BuildContext context) {
    final taps = controller.liveTapsMs;
    if (taps.length < 2) {
      return const SizedBox(height: 38);
    }
    final off = RhythmTrack.liveOffsets(
      controller.referenceOnsetsMs,
      taps,
    ).last;
    final tone = RhythmTrack.toneOf(
      off,
      good: RhythmImitationOutcome.onTimeToleranceMs,
      window: RhythmImitationOutcome.matchToleranceMs,
    );
    final label = switch (tone) {
      RhythmTone.good || RhythmTone.anchor => tr('Tam zamanında', 'On time'),
      RhythmTone.near =>
        off > 0
            ? tr('$off ms geç', '$off ms late')
            : tr('${-off} ms erken', '${-off} ms early'),
      RhythmTone.off => tr('Vuruşu kaçırdın', 'Off the beat'),
    };
    final colour = RhythmTrack.colorOf(tone);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Center(
        child: Container(
          key: const Key('rhythm_live_offset'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: soft(colour),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: colour,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: TT.small.copyWith(
                    color: TC.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String? _saveText(RhythmImitationController c) {
  if (c.historyFailed) {
    return tr(
      'Sonuç geçmişe kaydedilemedi; bu deneme yine de geçerli.',
      'The result could not be saved to history; this attempt still counts.',
    );
  }
  return switch (c.recordOutcome) {
    null => null,
    RecordOutcome.recorded || RecordOutcome.duplicate => tr(
      'Sonuç bu cihazdaki geçmişine kaydedildi.',
      'The result was saved to your history on this device.',
    ),
    RecordOutcome.conflict => tr(
      'Bu deneme geçmişte farklı kayıtlı; üzerine yazılmadı.',
      'This attempt is stored differently in history; it was not overwritten.',
    ),
    RecordOutcome.storageFull => tr(
      'Geçmiş dolu. Yeni sonuçlar için Geçmiş ekranından eski kayıtları sil.',
      'History is full. Delete old entries in History to keep new results.',
    ),
  };
}

String _tappingStatus(int taps, int of) => tr(
  '$taps/$of vuruş. Bitince “Bitirdim”e bas ya da kısa bir süre bekle.',
  '$taps/$of taps. Then press “I am done” or wait a moment.',
);

String _status(RhythmImitationController c) => switch (c.phase) {
  RhythmImitationPhase.idle => tr(
    'Önce ritmi dinle.',
    'Listen to the rhythm first.',
  ),
  RhythmImitationPhase.listening => tr(
    'Dinle… (dokunuşlar değerlendirilmez)',
    'Listen… (taps are not assessed)',
  ),
  RhythmImitationPhase.awaitingTaps => tr(
    'Hazır olunca mavi alanın her yerine dokunabilirsin.',
    'When you are ready, tap anywhere on the blue area.',
  ),
  RhythmImitationPhase.tapping => _tappingStatus(c.tapCount, c.expectedTaps),
  RhythmImitationPhase.evaluating => tr('Karşılaştırılıyor…', 'Comparing…'),
  RhythmImitationPhase.finished =>
    c.isGuided
        ? tr(
            'Hedefli tekrar bitti — puanlanmadı.',
            'Targeted repeat finished — not scored.',
          )
        : tr('Deneme bitti.', 'Attempt finished.'),
  RhythmImitationPhase.closed => tr('Kapandı.', 'Closed.'),
};

/// The blue stage: what to do in white, the jelly scene under it.
class _Stage extends StatelessWidget {
  const _Stage({
    required this.controller,
    required this.tempo,
    required this.scene,
  });
  final RhythmImitationController controller;
  final String tempo;
  final Widget scene;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final finished = c.phase == RhythmImitationPhase.finished;
    final small = TT.small.copyWith(color: JellyColors.ice);
    Text line(String text, {Key? key, TextStyle? style}) => Text(
      text,
      key: key,
      textAlign: TextAlign.center,
      style: style ?? small,
    );
    return Container(
      key: const Key('rhythm_stage'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: JellyColors.field,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                line(
                  _headline(c),
                  key: const Key('rhythm_headline'),
                  style: TT.h2.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                // Room for the longest line and the live chip from the start
                // of the answer, so the jellies do not jump away from the
                // finger with the first tap.
                Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    if (c.acceptsTaps)
                      ExcludeSemantics(
                        child: Opacity(
                          opacity: 0,
                          child: line(
                            _tappingStatus(c.expectedTaps, c.expectedTaps),
                          ),
                        ),
                      ),
                    Semantics(
                      liveRegion: true,
                      child: line(_status(c), key: const Key('rhythm_status')),
                    ),
                  ],
                ),
                if (c.acceptsTaps && (c.pattern.showsBeats || c.isGuided))
                  _LiveOffset(controller: c)
                else ...[
                  const SizedBox(height: 6),
                  // Tempo in words; BPM is jargon for a beginner (UX
                  // benchmark).
                  line(
                    tr(
                      '${c.expectedTaps} vuruş · $tempo',
                      '${c.expectedTaps} beats · $tempo',
                    ),
                    style: small.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (c.pattern.description.isNotEmpty && !finished)
                    line(
                      c.pattern.description,
                      key: const Key('rhythm_description'),
                    ),
                ],
                if (c.tapsDuringReference > 0 && !finished)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: line(
                      tr(
                        'Referans çalarken ${c.tapsDuringReference} dokunuş oldu; bunlar değerlendirilmedi.',
                        '${c.tapsDuringReference} taps came while the reference played; they were not assessed.',
                      ),
                    ),
                  ),
                if (c.playbackFailed)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: line(
                      tr(
                        'Referans çalınamadı. Yeniden deneyebilirsin.',
                        'The reference could not play. You can try again.',
                      ),
                      key: const Key('rhythm_playback_error'),
                      style: small.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          scene,
        ],
      ),
    );
  }
}

/// Takes taps anywhere on the stage. Timing comes from the pointer-down
/// engine timestamp; sound and haptic are feedback only and never delay the
/// measurement.
class _TapStage extends StatelessWidget {
  const _TapStage({
    required this.controller,
    required this.onTap,
    required this.child,
  });
  final RhythmImitationController controller;

  /// Called with the index of the tap just taken.
  final void Function(int index) onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Listener(
    key: const Key('rhythm_tap_pad'),
    behavior: HitTestBehavior.opaque,
    // Engine timestamp of the pointer-down: monotonic, frame-independent.
    onPointerDown: (event) {
      final active = controller.acceptsTaps;
      controller.registerTap(event.timeStamp);
      if (!active) return;
      onTap(controller.tapCount - 1);
      if (ResoniaHapticsScope.enabled(context)) HapticFeedback.lightImpact();
    },
    child: child,
  );
}

class _TapArea extends StatelessWidget {
  const _TapArea({required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: active,
    label: tr('Vuruş alanı', 'Tap area'),
    hint: tr(
      'Ekran okuyucu açıkken dokunma zamanlaması değişebilir.',
      'Tap timing may change while a screen reader is on.',
    ),
    child: child,
  );
}

class _Result extends StatelessWidget {
  const _Result({required this.outcome, required this.clean, this.passPercent});
  final RhythmImitationOutcome outcome;
  final bool clean;

  /// Ladder mode: the bar this level needs; null hides the percent line.
  final int? passPercent;
  @override
  Widget build(BuildContext context) {
    if (!outcome.isMeasured) {
      return AppCard(
        key: const Key('rhythm_result'),
        child: Text(
          outcome.status == RhythmImitationStatus.tooFewTaps
              ? tr(
                  'Ölçüm alınamadı — puanlanmadı. Ritmi karşılaştırmak için en az iki vuruş gerekli.',
                  'No measurement — not scored. At least two taps are needed to compare the rhythm.',
                )
              : tr(
                  'Ölçüm alınamadı — puanlanmadı. Yeniden dene.',
                  'No measurement — not scored. Try again.',
                ),
          key: const Key('rhythm_result_summary'),
          style: TT.body,
        ),
      );
    }
    final a = outcome.analysis!;
    // The anchor is the first reference beat, produced but never timed.
    final referenceBeats = a.matchedCount + a.missedCount + 1;
    final summary = StringBuffer(
      tr(
        '$referenceBeats vuruşun ${a.matchedCount + 1} tanesi eşleşti (ilki başlangıç)',
        '${a.matchedCount + 1} of $referenceBeats beats matched (the first is the start)',
      ),
    );
    if (a.missedCount > 0) {
      summary.write(
        tr(', ${a.missedCount} eksik', ', ${a.missedCount} missed'),
      );
    }
    if (a.extraCount > 0) {
      summary.write(tr(', ${a.extraCount} fazla', ', ${a.extraCount} extra'));
    }
    if (a.earlyCount > 0) {
      summary.write(tr(', ${a.earlyCount} erken', ', ${a.earlyCount} early'));
    }
    if (a.lateCount > 0) {
      summary.write(tr(', ${a.lateCount} geç', ', ${a.lateCount} late'));
    }
    summary.write('.');
    final onTime = outcome.timeline
        .where((e) => e.verdict == BeatVerdict.onTime)
        .length;
    return AppCard(
      key: const Key('rhythm_result'),
      color: clean ? TC.limeSoft : TC.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final (n, label, colour, mark) in [
                (onTime, tr('zamanında', 'on time'), TC.teal, _Mark.dot),
                (
                  a.earlyCount + a.lateCount,
                  tr('kaymış', 'off a bit'),
                  TC.amber,
                  _Mark.diamond,
                ),
                (
                  a.missedCount + a.extraCount,
                  tr('eksik/fazla', 'missed/extra'),
                  TC.coral,
                  _Mark.ring,
                ),
              ])
                Expanded(
                  child: _Count(n: n, label: label, colour: colour, mark: mark),
                ),
            ],
          ),
          if (_BeatList.hasRows(outcome)) ...[
            const SizedBox(height: 12),
            _BeatList(outcome: outcome),
          ],
          if (passPercent != null) ...[
            const SizedBox(height: 10),
            Text(
              tr(
                'Ritmin %${(outcome.caughtRatio! * 100).round()} kadarını yakaladın · geçmek için %$passPercent',
                'You caught ${(outcome.caughtRatio! * 100).round()}% of the rhythm · $passPercent% to pass',
              ),
              key: const Key('rhythm_caught_percent'),
              style: TT.title.copyWith(fontSize: 14.5),
            ),
          ],
          const SizedBox(height: 10),
          // The status line already says a targeted repeat is not scored.
          Text(
            summary.toString(),
            key: const Key('rhythm_result_summary'),
            style: TT.body.copyWith(color: TC.ink),
          ),
          if (outcome.tempoDiffers)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                outcome.spanRatio! > 1
                    ? tr(
                        'Genel olarak referanstan yavaş çaldın; vuruşlar giderek geç kaldı.',
                        'Overall you played slower than the reference; the taps fell further behind.',
                      )
                    : tr(
                        'Genel olarak referanstan hızlı çaldın; vuruşlar giderek erken geldi.',
                        'Overall you played faster than the reference; the taps came earlier and earlier.',
                      ),
                key: const Key('rhythm_tempo_hint'),
                style: TT.small.copyWith(color: TC.warn),
              ),
            ),
        ],
      ),
    );
  }
}

/// Shape next to a count, so the three groups differ by more than colour.
enum _Mark { dot, diamond, ring }

class _MarkIcon extends StatelessWidget {
  const _MarkIcon({required this.mark, required this.colour});
  final _Mark mark;
  final Color colour;
  @override
  Widget build(BuildContext context) => switch (mark) {
    _Mark.dot => Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
    ),
    _Mark.diamond => Transform.rotate(
      angle: 0.785398,
      child: Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          color: colour,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    ),
    _Mark.ring => Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colour, width: 2.4),
      ),
    ),
  };
}

/// "Beat by beat": the beats that were not on time, one row each, with
/// the verdict the analyser already gave. On-time beats collapse into one
/// line. Display only — thresholds come from the outcome.
class _BeatList extends StatelessWidget {
  const _BeatList({required this.outcome});
  final RhythmImitationOutcome outcome;

  static bool _off(BeatTimelineEntry e) =>
      e.verdict != BeatVerdict.onTime && e.verdict != BeatVerdict.anchor;

  static bool hasRows(RhythmImitationOutcome o) => o.timeline.any(_off);

  @override
  Widget build(BuildContext context) {
    final off = outcome.timeline.where(_off).toList();
    final onTime = [
      for (final e in outcome.timeline)
        if (e.verdict == BeatVerdict.onTime && e.referenceIndex != null)
          e.referenceIndex! + 1,
    ];
    return Container(
      key: const Key('rhythm_beat_list'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: TC.canvas,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            tr('Vuruş vuruş', 'Beat by beat'),
            style: TT.small.copyWith(
              fontWeight: FontWeight.w700,
              color: TC.muted,
            ),
          ),
          for (final e in off)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  _MarkIcon(
                    mark: switch (e.verdict) {
                      BeatVerdict.early || BeatVerdict.late => _Mark.diamond,
                      _ => _Mark.ring,
                    },
                    colour: switch (e.verdict) {
                      BeatVerdict.early || BeatVerdict.late => TC.amber,
                      _ => TC.coral,
                    },
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      e.referenceIndex == null
                          ? tr('Fazladan vuruş', 'Extra tap')
                          : tr(
                              '${e.referenceIndex! + 1}. vuruş',
                              'Beat ${e.referenceIndex! + 1}',
                            ),
                      style: TT.body.copyWith(color: TC.ink),
                    ),
                  ),
                  Text(
                    switch (e.verdict) {
                      BeatVerdict.early => tr(
                        '${e.offsetMs!.abs()} ms erken',
                        '${e.offsetMs!.abs()} ms early',
                      ),
                      BeatVerdict.late => tr(
                        '${e.offsetMs} ms geç',
                        '${e.offsetMs} ms late',
                      ),
                      BeatVerdict.missed => tr('eksik', 'missed'),
                      _ => tr('fazla', 'extra'),
                    },
                    style: TT.title.copyWith(
                      fontSize: 14,
                      color: switch (e.verdict) {
                        BeatVerdict.early || BeatVerdict.late => TC.warn,
                        _ => TC.coralDeep,
                      },
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          if (onTime.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  _MarkIcon(mark: _Mark.dot, colour: TC.teal),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      tr(
                        '${onTime.join(', ')}. vuruş zamanında',
                        'Beat ${onTime.join(', ')} on time',
                      ),
                      style: TT.small,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({
    required this.n,
    required this.label,
    required this.colour,
    required this.mark,
  });
  final int n;
  final String label;
  final Color colour;
  final _Mark mark;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MarkIcon(mark: mark, colour: colour),
          const SizedBox(width: 6),
          Text('$n', style: TT.h2),
        ],
      ),
      Text(
        label,
        textAlign: TextAlign.center,
        style: TT.small.copyWith(fontSize: 11.5),
      ),
    ],
  );
}

class _BeatChips extends StatelessWidget {
  const _BeatChips({required this.outcome});
  final RhythmImitationOutcome outcome;
  @override
  Widget build(BuildContext context) {
    final colors = context.resultColors;
    return Wrap(
      key: const Key('rhythm_beat_chips'),
      spacing: ResoniaSpacing.xs,
      runSpacing: ResoniaSpacing.xs,
      children: [
        for (final (i, e) in outcome.timeline.indexed)
          _BeatChip(entry: e, index: i, colors: colors),
      ],
    );
  }
}

/// After a targeted repeat: one primary way on (the full, scored pattern)
/// and one quiet way past it. Nothing here is scored or recorded.
class _GuidedActions extends StatelessWidget {
  const _GuidedActions({required this.controller});
  final RhythmImitationController controller;
  @override
  Widget build(BuildContext context) {
    final next = controller.followingPattern;
    return Padding(
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BigButton(
            key: const Key('rhythm_exit_guided'),
            onPressed: controller.exitGuidedSegment,
            icon: Ic.arrowRight,
            label: tr(
              'Devam: tam deseni çal',
              'Continue: play the full pattern',
            ),
          ),
          TextLink(
            tr('Bu bölümü tekrar et', 'Repeat this part'),
            key: const Key('rhythm_retry'),
            onTap: controller.retry,
          ),
          if (next != null)
            TextLink(
              tr(
                'Sonraki desene geç: ${next.title}',
                'Skip to the next pattern: ${next.title}',
              ),
              key: const Key('rhythm_next_pattern'),
              onTap: controller.advancePattern,
            ),
        ],
      ),
    );
  }
}

class _BeatChip extends StatelessWidget {
  const _BeatChip({
    required this.entry,
    required this.index,
    required this.colors,
  });
  final BeatTimelineEntry entry;
  final int index;
  final ResoniaResultColors colors;
  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (entry.verdict) {
      BeatVerdict.anchor => (
        tr('Başlangıç', 'Start'),
        Ic.flag,
        colors.notMeasured,
      ),
      BeatVerdict.onTime => (
        tr('Zamanında', 'On time'),
        Ic.check,
        colors.correct,
      ),
      BeatVerdict.early => (
        tr(
          '${entry.offsetMs!.abs()} ms erken',
          '${entry.offsetMs!.abs()} ms early',
        ),
        Ic.rewind,
        colors.nearMiss,
      ),
      BeatVerdict.late => (
        tr('${entry.offsetMs} ms geç', '${entry.offsetMs} ms late'),
        Ic.fastForward,
        colors.nearMiss,
      ),
      BeatVerdict.missed => (tr('Eksik', 'Missed'), Ic.x, colors.incorrect),
      BeatVerdict.extra => (tr('Fazla', 'Extra'), Ic.plus, colors.incorrect),
    };
    return Semantics(
      label: '${index + 1}. $label',
      excludeSemantics: true,
      child: Chip(
        avatar: Icon(icon, color: color, size: 18),
        label: Text(label),
        side: BorderSide(color: color),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.outcome});
  final RhythmImitationOutcome outcome;
  @override
  Widget build(BuildContext context) {
    final a = outcome.analysis!;
    return Padding(
      key: const Key('rhythm_details_panel'),
      padding: const EdgeInsets.symmetric(vertical: ResoniaSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (TransientAlignmentData.fromOutcome(outcome) case final data?)
            Padding(
              padding: const EdgeInsets.only(bottom: ResoniaSpacing.sm),
              child: TransientAlignmentView(
                key: ObjectKey(outcome),
                data: data,
                showSnapToggle: !outcome.guided,
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: ResoniaSpacing.sm),
            child: _BeatChips(outcome: outcome),
          ),
          Text(
            tr(
              'Deneysel zamanlama puanı: ${a.timingAccuracy.value?.toStringAsFixed(0) ?? "Ölçülmedi"}',
              'Experimental timing score: ${a.timingAccuracy.value?.toStringAsFixed(0) ?? "Not measured"}',
            ),
          ),
          Text(
            tr(
              'Ortalama mutlak sapma: ${a.averageAbsoluteOffsetMs?.toStringAsFixed(0) ?? "Ölçülmedi"}${a.averageAbsoluteOffsetMs == null ? "" : " ms"}',
              'Mean absolute offset: ${a.averageAbsoluteOffsetMs?.toStringAsFixed(0) ?? "Not measured"}${a.averageAbsoluteOffsetMs == null ? "" : " ms"}',
            ),
          ),
          Text(
            tr(
              'Referans dinleme: ${outcome.referencePlays}',
              'Reference plays: ${outcome.referencePlays}',
            ),
          ),
          Text(
            tr(
              'Puan formülü ilk deterministik sürümdür; sınav rubriği değildir ve eğitimci kalibrasyonu bekliyor. İlk vuruş başlangıç kabul edildiği için puana katılmaz.',
              'The score formula is a first deterministic version; it is not an exam rubric and awaits educator calibration. The first tap is the start, so it is left out of the score.',
            ),
          ),
        ],
      ),
    );
  }
}

class _NextStepCard extends StatelessWidget {
  const _NextStepCard({required this.controller});
  final RhythmImitationController controller;
  @override
  Widget build(BuildContext context) {
    // The action itself is the pinned primary button under the scroll.
    final (title, reason, _) = nextStepText(controller.nextStep!);
    return Container(
      key: const Key('rhythm_next_step'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: TC.primarySoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Ic.sparkles, color: TC.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('SONRAKİ ADIM', 'NEXT STEP'),
                  style: TT.caps.copyWith(fontSize: 10),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: TT.title.copyWith(color: TC.primary, fontSize: 14.5),
                ),
                const SizedBox(height: 2),
                Text(reason, style: TT.small),
                const SizedBox(height: 6),
                Text(
                  draftCriterionNote,
                  style: TT.small.copyWith(fontSize: 11, color: TC.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One quiet option under the result: icon, label, chevron; full-row tap.
class _OptionRow extends StatelessWidget {
  const _OptionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing = Ic.chevronRight,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final IconData trailing;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 13, 10, 13),
        child: Row(
          children: [
            Icon(icon, color: TC.koro, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, style: TT.title.copyWith(fontSize: 14)),
            ),
            Icon(trailing, color: TC.muted, size: 18),
          ],
        ),
      ),
    ),
  );
}

List<Widget> _divided(List<Widget> rows) => [
  for (var i = 0; i < rows.length; i++) ...[
    if (i > 0) Divider(height: 1, color: TC.line),
    rows[i],
  ],
];

/// A tempo a beginner can read: slow / medium / fast.
/// The tempo in quarter notes per minute: eighth-note patterns (6/8 and
/// the aksak groupings) count eighths, so 220 eighths is a medium 110.
double _quarterBpm(ExerciseProtocol p) => p.tempoBpm * 4 / p.meterDenominator;

String _tempoWord(double bpm) => bpm <= 84
    ? tr('yavaş tempo', 'slow tempo')
    : bpm <= 112
    ? tr('orta tempo', 'medium tempo')
    : tr('hızlı tempo', 'fast tempo');
