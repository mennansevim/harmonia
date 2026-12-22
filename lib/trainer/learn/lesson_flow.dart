import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import '../../application/single_tone_session.dart';
import '../../domain/audio/pitch_deviation.dart';
import '../../domain/models/measurement_provenance.dart';
import '../app/scope.dart';
import '../domain/curriculum.dart';
import '../domain/music.dart';
import '../domain/placement.dart';
import '../domain/trainers.dart';
import '../quiz/quiz.dart';
import '../quiz/quiz_view.dart';
import '../sing/trainer_pitch_sing_mobile.dart';
import '../sing/trainer_pitch_sing_session.dart';
import '../ui/interval_keyboard.dart';
import '../ui/kit.dart';
import '../ui/mascot_catalog.dart';
import 'pitch_sing_card.dart';
import 'pro_lock_screen.dart';
import 'session_end.dart';
import '../../domain/lang.dart';
import '../home/today_steps.dart';

/// Resonia lesson: Dinle (meet each new sound) → Söyle (sing it back,
/// self-paced and unmeasured) → Ayırt et (scored listening practice).
/// Gates skip straight to the scored part; the intro only reads.
class LessonFlow extends StatefulWidget {
  const LessonFlow({
    super.key,
    required this.node,
    this.random,
    this.pitchSingSessionFactory,
  });
  final LessonNode node;
  final math.Random? random;
  final TrainerPitchSingSession Function(TrainerPitchSingTarget target)?
  pitchSingSessionFactory;

  @override
  State<LessonFlow> createState() => _LessonFlowState();
}

enum _Step { overview, listen, sing, practice, result }

class _LessonFlowState extends State<LessonFlow> with WidgetsBindingObserver {
  late final math.Random _random = widget.random ?? math.Random();
  late final QuizGenerator _gen = QuizGenerator(
    QuizConfig.forNode(
      widget.node,
      voice: TrainerScope.read(context).store.part,
      // Lessons are short and sized to the stated level; gates keep theirs.
      length: widget.node.isGate
          ? null
          : lessonRoundLength(
              ExperienceLevelInfo.fromId(
                TrainerScope.read(context).store.answers['level'],
              ),
            ),
    ),
    random: _random,
  );

  /// Built once: build() re-runs on every rebuild, and fresh questions would
  /// reshuffle the options under the learner's tap.
  late final List<QuizQuestion> _practiceQuestions = widget.node.isGate
      ? _gen.session()
      : _gen.lessonPractice(widget.node);

  /// Read once when the lesson opens: finishing a lesson must not swap the
  /// result screen for the lock.
  late final bool _proLocked = TrainerScope.read(
    context,
  ).store.isProLocked(widget.node);
  _Step _step = _Step.overview;
  int _page = 0;
  int _root = 0;
  QuizSummary? _summary;
  bool _passed = false;
  TrainerPitchSingSession? _singSession;
  String? _singItem;
  int _singGeneration = 0;
  bool _singUnavailable = false;

  LessonNode get node => widget.node;
  TrainerKind get kind => node.trainer;
  Color get color => trainerColor(kind);
  TrainerPath get path => trainerPaths[kind]!;
  bool get _intro => node.kind == NodeKind.intro;

  /// Listen pages: intro slides, one page per new item, or one comparison.
  int get _pageCount => _intro
      ? path.introSlides.length
      : node.newItems.isEmpty
      ? 1
      : node.newItems.length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // A lesson opens on its first question: listening and singing are
    // optional chips above it, not screens to click through first.
    if (_intro) {
      _step = _Step.listen;
    } else if (!node.isGate) {
      _step = _Step.practice;
    }
  }

  /// A lesson's Listen or Sing page shown over the running round.
  bool get _aside =>
      !_intro && !node.isGate && (_step == _Step.listen || _step == _Step.sing);

  void _openAside(_Step step) {
    unawaited(TrainerScope.of(context).audio.stop());
    setState(() {
      _page = 0;
      _step = step;
    });
  }

  void _closeAside() {
    _releaseSingSession();
    setState(() => _step = _Step.practice);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      final session = _singSession;
      if (session != null) unawaited(session.cancel());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final session = _singSession;
    session?.removeListener(_singChanged);
    if (session != null) unawaited(_closeAndDispose(session));
    super.dispose();
  }

  void _finishNode(double accuracy, {QuizSummary? summary}) {
    final store = TrainerScope.of(context).store;
    _passed = store.completeNode(
      node,
      accuracy,
      correct: summary?.correct,
      total: summary?.total,
    );
    // Reading the intro alone is not a finished practice session.
    if (!_intro) store.recordSession();
  }

  /// PATH-01 "Devam et": the skill's next node replaces this lesson, so
  /// Back returns to wherever the first lesson was opened from.
  void _continue() {
    final next = TrainerScope.of(context).store.nextNode(kind);
    if (next == null) return;
    _replaceWith(next, result: _passed);
  }

  /// A failed gate: the lesson right before it, or the gate again.
  LessonNode? get _previousLesson {
    final i = path.indexOf(node.id);
    if (i <= 0) return null;
    final prev = path.nodes[i - 1];
    return prev.kind == NodeKind.lesson ? prev : null;
  }

  void _openReplacing(LessonNode target) => _replaceWith(target, result: false);

  /// Inside today's walk the page is swapped in place, so the walk keeps
  /// its step; elsewhere the route is replaced as before.
  void _replaceWith(LessonNode target, {required bool result}) {
    final page = LessonFlow(
      node: target,
      random: widget.random,
      pitchSingSessionFactory: widget.pitchSingSessionFactory,
    );
    final frame = TodayStepFrame.maybeOf(context);
    if (frame != null) {
      frame.swap(page);
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<bool>(builder: (_) => page),
      result: result,
    );
  }

  void _forward() {
    switch (_step) {
      case _Step.overview:
        setState(() => _step = _Step.practice);
      case _Step.listen:
        if (_page < _pageCount - 1) {
          setState(() => _page++);
        } else if (_intro) {
          _finishNode(1);
          Navigator.of(context).pop(true);
        } else {
          _closeAside();
        }
      case _Step.sing:
        _closeAside();
      case _Step.practice || _Step.result:
        break;
    }
  }

  String _label(String id, {bool long = true}) {
    final store = TrainerScope.of(context).store;
    return itemLabel(kind, id, notation: store.notation, long: long);
  }

  SoundSpec _demo(String item) {
    final f = SoundFactory(_random);
    final requested = node.registers.first;
    final base =
        (TrainerScope.of(context).store.part?.fit(requested) ?? requested)
            .rootC;
    final r = base + _root;
    return switch (kind) {
      TrainerKind.pitch => f.note(base + int.parse(item)),
      TrainerKind.interval => f.interval(item, rootMidi: r, learn: true),
      TrainerKind.chord => f.chord(item, rootMidi: r, arpeggiate: true),
      TrainerKind.scale => f.scale(item, root: r),
      TrainerKind.progression => f.progression(item, keyRoot: r - 12),
    };
  }

  void _play(String item) {
    final scope = TrainerScope.of(context);
    final observe =
        scope.store.canOfferReviewPilotObservation &&
        node.newItems.contains(item);
    // Consent obtained while a demo is already playing must not backdate it.
    final requestedAt = observe ? scope.store.now : null;
    scope.audio.play(
      _demo(item),
      onPresented: requestedAt != null
          ? () {
              if (mounted && ModalRoute.of(context)?.isCurrent == true) {
                scope.store.observeReviewPilotIntroduction(
                  kind,
                  item,
                  requestedAt: requestedAt,
                );
              }
            }
          : null,
    );
  }

  void _singChanged() {
    if (mounted) setState(() {});
  }

  TrainerPitchSingTarget _singTarget(String item) {
    final store = TrainerScope.read(context).store;
    return TrainerPitchSingTarget.forNode(
      node: node,
      itemId: item,
      register: node.registers.first,
      voice: store.part,
      measuredRange: measuredRange(store.koroRange),
      timbre: store.timbre,
    );
  }

  Future<TrainerPitchSingSession?> _sessionFor(String item) async {
    final current = _singSession;
    if (current != null && _singItem == item) return current;
    final generation = ++_singGeneration;
    current?.removeListener(_singChanged);
    if (mounted) {
      setState(() {
        _singSession = null;
        _singItem = item;
        _singUnavailable = false;
      });
    }
    if (current != null) await _closeAndDispose(current);
    if (!mounted || generation != _singGeneration) return null;
    final factory =
        widget.pitchSingSessionFactory ?? createMobileTrainerPitchSingSession;
    late final TrainerPitchSingSession session;
    try {
      session = factory(_singTarget(item));
    } catch (_) {
      if (mounted && generation == _singGeneration) {
        setState(() => _singUnavailable = true);
      }
      return null;
    }
    session.addListener(_singChanged);
    setState(() => _singSession = session);
    return session;
  }

  Future<void> _calibrateSing(String item) async {
    final session = await _sessionFor(item);
    if (session != null) await session.calibrate();
  }

  Future<void> _startSing(String item) async {
    final session = await _sessionFor(item);
    if (session != null) await session.startAttempt();
  }

  void _releaseSingSession() {
    ++_singGeneration;
    final session = _singSession;
    session?.removeListener(_singChanged);
    _singSession = null;
    _singItem = null;
    _singUnavailable = false;
    if (session != null) unawaited(_closeAndDispose(session));
  }

  Future<void> _closeAndDispose(TrainerPitchSingSession session) async {
    try {
      await session.close();
    } finally {
      session.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => switch (_step) {
    // Every way into a lesson except placement passes here, so the
    // Premium lock lives here.
    _ when _proLocked => ProLockScreen(node: node),
    _Step.result => _result(),
    _ when _intro || (node.isGate && _step == _Step.overview) => _frame(),
    // The round stays alive under an open Listen/Sing page.
    _ => Stack(
      children: [
        Offstage(offstage: _aside, child: _quiz()),
        if (_aside) _frame(),
      ],
    ),
  };

  Widget _quiz() => QuizView(
    key: const ValueKey('practice'),
    // DESIGN-27: the crumb says where the learner is, skill and lesson.
    title: node.isGate ? node.title : '${kind.shortTitle} · ${node.title}',
    color: color,
    questions: _practiceQuestions,
    showCounter: true,
    forceHints: !node.isGate,
    lead: node.isGate ? null : _lead,
    onExit: () => Navigator.of(context).pop(false),
    onFinished: (summary) {
      _summary = summary;
      _finishNode(summary.accuracy, summary: summary);
      setState(() => _step = _Step.result);
    },
  );

  Widget _result() => SessionEnd(
    node: node,
    summary: _summary!,
    passed: _passed,
    retryConfig: _gen.config,
    onDone: () => Navigator.of(context).pop(_passed),
    onContinue: _continue,
    onReviewPrevious: _previousLesson == null
        ? null
        : () => _openReplacing(_previousLesson!),
    onRetryGate: node.isGate ? () => _openReplacing(node) : null,
  );

  /// Above the question, centred: the lesson's sounds to tap and hear,
  /// then the optional explanation and sing-back pages. A "which one"
  /// question leaves the sound chips out: its own reference pill plays
  /// the sought sound (DESIGN-20).
  Widget _lead(QuizQuestion q) {
    final focus = node.newItems.isEmpty ? node.items : node.newItems;
    // Find and yes/no questions offer their own reference in the body, so
    // the lead stays Anlat/Söyle there (DESIGN-21).
    final sounds = q.type == QuestionType.identify ? focus : const <String>[];
    return Padding(
      key: const Key('lesson_lead'),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (sounds.isNotEmpty) ...[
            if (sounds.length == 1)
              LeadChip(
                key: Key('lead_play_${sounds.single}'),
                icon: Ic.volume2,
                label: _label(sounds.single, long: false),
                color: color,
                onTap: () => _play(sounds.single),
              )
            else
              LeadSounds(
                items: [
                  for (final item in sounds)
                    (
                      key: Key('lead_play_$item'),
                      label: _label(item, long: false),
                      onTap: () => _play(item),
                    ),
                ],
                color: color,
              ),
            const SizedBox(height: 2),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              LeadChip(
                key: const Key('lead_learn'),
                icon: Ic.bookOpen,
                label: tr('Anlat', 'Explain'),
                color: color,
                quiet: true,
                onTap: () => _openAside(_Step.listen),
              ),
              Container(
                width: 1,
                height: 18,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                color: TC.line,
              ),
              LeadChip(
                key: const Key('lead_sing'),
                icon: Ic.mic,
                label: tr('Söyle', 'Sing'),
                color: color,
                quiet: true,
                onTap: () => _openAside(_Step.sing),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _frame() {
    final (body, button) = switch (_step) {
      _Step.overview => (_overview(), tr('Teste başla', 'Start the test')),
      _Step.listen => (
        _intro
            ? _introPage(path.introSlides[_page])
            : node.newItems.isEmpty
            ? _comparePage()
            : _meetPage(node.newItems[_page]),
        _page < _pageCount - 1
            ? tr('İleri', 'Next')
            : _intro
            ? tr('Tamam', 'OK')
            : tr('Sorulara dön', 'Back to the questions'),
      ),
      _ => (_singPage(), tr('Sorulara dön', 'Back to the questions')),
    };
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 16, 0),
              child: Row(
                children: [
                  BackSquare(
                    icon: _aside ? Ic.arrowLeft : Ic.x,
                    onTap: _aside
                        ? _closeAside
                        : () => Navigator.of(context).pop(false),
                  ),
                  Expanded(
                    child: Text(
                      trCaps(kind.title),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TT.crumb,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: ResoniaMotion.quick,
                child: KeyedSubtree(
                  key: ValueKey('$_step-$_page'),
                  child: body,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
              child: BigButton(
                key: const Key('lesson_next'),
                label: button,
                onPressed: _forward,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _overview() {
    final stage = path.stageOf(node.id);
    final steps = [
      (
        Ic.clipboardCheck,
        tr('Ayırt et', 'Tell apart'),
        node.kind == NodeKind.finalExam
            ? tr(
                '20 soru · %80 ile tamamlanır',
                '20 questions · complete with 80%',
              )
            : tr(
                '12 soru · %80 ile önceki dersler de tamamlanır',
                '12 questions · 80% also completes the lessons before',
              ),
      ),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      children: [
        LessonHero(
          eyebrow: switch (node.kind) {
            NodeKind.checkpoint => tr('ARA DURAK', 'CHECKPOINT'),
            NodeKind.finalExam => tr('KONSER PROVASI', 'DRESS REHEARSAL'),
            _ => tr('BASAMAK $stage', 'STAGE $stage'),
          },
          title: node.title,
          body: node.subtitle,
          mascot: node.kind == NodeKind.finalExam
              ? MascotState.examStart
              : MascotState.lessonStart,
        ),
        const SizedBox(height: 18),
        for (final (icon, title, body) in steps)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              child: Row(
                children: [
                  Icon(icon, color: color),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: TT.title),
                        Text(body, style: TT.small),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// DESIGN-20 intro page: page dots, a hero card with the mascot reading
  /// beside the title, then each point as a card with a tinted icon (the
  /// first pitch page numbers its three steps), then one tip.
  Widget _introPage(IntroSlide s) {
    final steps = s.notes != null;
    const stepIcons = [Ic.headphones, Ic.mic, Ic.target];
    const pointIcons = [Ic.lightbulb, Ic.ear, Ic.sparkles, Ic.route];
    // DESIGN-40: an open page, not a stack of cards. Dots say where the
    // learner is, the helper and a large title lead, the points follow as
    // one grouped list (numbered only when they are steps in order).
    final bird = mascotEnabled(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
      children: [
        PageDots(count: _pageCount, index: _page),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: Text(s.title, style: TT.serifTitle)),
            if (bird) ...[
              const SizedBox(width: 12),
              MascotView(
                _page == 0 ? MascotState.reading : MascotState.listening,
                size: 80,
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Text(
          s.body,
          style: TT.body.copyWith(color: TC.body, fontSize: 16, height: 1.5),
        ),
        const SizedBox(height: 24),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              for (final (i, text) in s.bullets.indexed) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: TC.line),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (steps)
                        ExcludeSemantics(
                          child: Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: TC.canvas,
                              ),
                            ),
                          ),
                        )
                      else
                        Icon(
                          pointIcons[i % pointIcons.length],
                          size: 22,
                          color: color,
                        ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            highlighted(
                              text,
                              s.highlight,
                              color,
                              style: steps
                                  ? TT.title.copyWith(fontSize: 16)
                                  : TextStyle(
                                      fontSize: 15,
                                      color: TC.ink,
                                      height: 1.45,
                                    ),
                            ),
                            if (steps && i < s.notes!.length) ...[
                              const SizedBox(height: 3),
                              Text(s.notes![i], style: TT.small),
                            ],
                          ],
                        ),
                      ),
                      if (steps) ...[
                        const SizedBox(width: 8),
                        Icon(
                          stepIcons[i % stepIcons.length],
                          size: 18,
                          color: TC.faint,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (steps) ...[
          const SizedBox(height: 14),
          TipRow(
            tr(
              'Bildiğin notaları ara duraklarda atlayabilirsin.',
              'Use checkpoints to skip notes you already know.',
            ),
          ),
        ],
      ],
    );
  }

  List<(String, String)> _facts(String item) => switch (kind) {
    TrainerKind.pitch => [
      (
        tr('Yeri', 'Place'),
        tr(
          '${_label('0')} sesinden ${int.parse(item)} yarım ses yukarıda',
          '${int.parse(item)} semitones above ${_label('0')}',
        ),
      ),
    ],
    TrainerKind.interval => [
      (
        tr('Genişlik', 'Size'),
        tr(
          '${Intervals.byId(item).semitones} yarım ses',
          '${Intervals.byId(item).semitones} semitones',
        ),
      ),
      (tr('Örnek', 'Example'), Intervals.byId(item).anchor),
      // The short form seen on answer buttons, tied to the full name here.
      (tr('Kısa adı', 'Short name'), item),
    ],
    TrainerKind.chord => [
      (tr('Ses sayısı', 'Notes'), '${Chords.byId(item).tones.length}'),
      // The short form seen on answer buttons.
      (tr('Kısa adı', 'Short name'), Chords.byId(item).label),
    ],
    TrainerKind.scale => [
      (tr('Nota sayısı', 'Notes'), '${Scales.byId(item).steps.length}'),
    ],
    TrainerKind.progression => [
      (tr('Akor sayısı', 'Chords'), '${Progressions.byId(item).chords.length}'),
    ],
  };

  Widget _meetPage(String item) {
    final store = TrainerScope.of(context).store;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      children: [
        LessonHero(
          eyebrow: tr(
            'DİNLE · ${_page + 1} / $_pageCount',
            'LISTEN · ${_page + 1} / $_pageCount',
          ),
          title: _label(item),
          body: itemFeel(kind, item),
          mascot: MascotState.listening,
        ),
        const SizedBox(height: 18),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (k, v) in _facts(item))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(width: 110, child: Text(k, style: TT.small)),
                      Expanded(child: Text(v, style: TT.title)),
                    ],
                  ),
                ),
              if (kind == TrainerKind.interval) ...[
                const SizedBox(height: 6),
                IntervalKeyboard(
                  key: const Key('interval_keyboard'),
                  interval: Intervals.byId(item),
                  color: color,
                ),
              ],
              if (kind == TrainerKind.chord) ...[
                const SizedBox(height: 6),
                NotesKeyboard.chord(Chords.byId(item), color: color),
              ],
              if (kind == TrainerKind.scale) ...[
                const SizedBox(height: 6),
                ScaleLadder(scale: Scales.byId(item), color: color),
                const SizedBox(height: 12),
                NotesKeyboard.scale(Scales.byId(item), color: color),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const Key('lesson_play'),
                style: FilledButton.styleFrom(
                  backgroundColor: color,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => _play(item),
                icon: const Icon(Ic.play),
                label: Text(tr('Çal', 'Play')),
              ),
            ),
            if (kind != TrainerKind.pitch) ...[
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: color,
                    minimumSize: const Size.fromHeight(50),
                    side: BorderSide(color: color),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    setState(() => _root = _random.nextInt(12) - 5);
                    _play(item);
                  },
                  icon: const Icon(Ic.shuffle),
                  label: Text(tr('Başka yerden', 'From elsewhere')),
                ),
              ),
            ],
          ],
        ),
        if (store.part != null) ...[
          const SizedBox(height: 10),
          Text(
            tr(
              '${store.part!.title} aralığında çalınıyor.',
              'Playing in the ${store.part!.title.toLowerCase()} range.',
            ),
            textAlign: TextAlign.center,
            style: TT.small,
          ),
        ],
      ],
    );
  }

  Widget _comparePage() => ListView(
    padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
    children: [
      LessonHero(
        eyebrow: tr('DİNLE · YAN YANA', 'LISTEN · SIDE BY SIDE'),
        title: node.title.replaceFirst(RegExp(r'^\d+\. '), ''),
        body: tr(
          'Her birini çal; aradaki farkı tek cümleyle kendine söyle.',
          'Play each one; tell yourself the difference in one sentence.',
        ),
        mascot: MascotState.listening,
      ),
      const SizedBox(height: 18),
      for (final item in node.items)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            onTap: () => _play(item),
            child: Row(
              children: [
                Icon(Ic.circlePlay, color: color, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_label(item), style: TT.title),
                      Text(itemFeel(kind, item), style: TT.small),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );

  Widget _pitchDiagnostic(String item) {
    final session = _singItem == item ? _singSession : null;
    final active = session != null && singAttemptActive(session);
    final calibrated = session?.calibration?.isUsable == true;
    final outcome = session?.diagnosticOutcome;
    final String status;
    final String statusSemantics;
    if (session != null) {
      status = statusSemantics = singPhaseLabel(session);
    } else if (_singUnavailable) {
      status = tr(
        'Ses kontrolü bu cihazda başlatılamadı · istersen adımı geç',
        'The voice check could not start on this device · skip the step if you like',
      );
      statusSemantics = tr(
        'İsteğe bağlı ses kontrolü kullanılamıyor',
        'Optional voice check unavailable',
      );
    } else {
      status = tr(
        'Mikrofon yalnız sen başlatırsan açılır. Bu kontrol ders sonucunu değiştirmez.',
        'The microphone opens only if you start it. This check does not change the lesson result.',
      );
      statusSemantics = tr(
        'İsteğe bağlı ses kontrolü hazır',
        'Optional voice check ready',
      );
    }
    return PitchSingCard(
      targetLabel: _label(item, long: false),
      color: color,
      session: session,
      octaveShift: (session?.target ?? _singTarget(item)).octaveShift,
      onListenBack: session != null && !active && session.canListenBack
          ? () => unawaited(session.listenBack())
          : null,
      status: status,
      statusSemantics: statusSemantics,
      result: outcome != null && !active
          ? outcome.needsRetry || outcome.deviation == null
                ? const SingNotCounted()
                : singResultView(outcome, session!.target.frequencyHz, color)
          : null,
      source: outcome?.evidence == null
          ? null
          : tr(
              'Kaynak: ${singSourceLabel(outcome!.evidence!.provenance.source)}',
              'Source: ${singSourceLabel(outcome.evidence!.provenance.source)}',
            ),
      action: SingRingAction.forState(
        active: active,
        calibrated: calibrated,
        tried: outcome != null,
        blocked: outcome?.retryReason == SessionRetryReason.cleanupFailed,
        onCancel: () => session!.cancel(),
        onCalibrate: () => _calibrateSing(item),
        onStart: () => _startSing(item),
      ),
    );
  }

  /// Singing back stays optional and unscored. Only pitch lessons may expose
  /// the calibrated diagnostic; every other trainer remains self-guided.
  Widget _singPage() {
    final focus = node.newItems.isEmpty ? node.items : node.newItems;
    final diagnosticItem = _singItem ?? focus.first;
    final diagnosticAvailable =
        kind == TrainerKind.pitch && TrainerScope.of(context).liveAudio;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      children: [
        Text(tr('SÖYLE', 'SING'), style: TT.caps.copyWith(color: color)),
        const SizedBox(height: 4),
        Text(
          tr(
            'Duy, sonra kendi sesinle tekrar et',
            'Hear it, then sing it back',
          ),
          style: TT.serifTitle,
        ),
        const SizedBox(height: 6),
        Text(switch (kind) {
          TrainerKind.interval => tr(
            'İki notayı sırayla, la-la diye söyle.',
            'Sing the two notes in turn, on la-la.',
          ),
          TrainerKind.chord || TrainerKind.progression => tr(
            'Akorun en pes sesini mırıldan.',
            'Hum the lowest note of the chord.',
          ),
          TrainerKind.scale => tr(
            'Diziyi notaların adlarıyla yukarı çık.',
            'Sing up the scale with the note names.',
          ),
          TrainerKind.pitch => tr(
            'Notayı adıyla birlikte uzatarak söyle.',
            'Hold the note while singing its name.',
          ),
        }, style: TT.body),
        const SizedBox(height: 18),
        for (final item in focus)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              onTap: () => _play(item),
              child: Row(
                children: [
                  Icon(Ic.volume2, color: color),
                  const SizedBox(width: 12),
                  Expanded(child: Text(_label(item), style: TT.title)),
                  Text(tr('Çal', 'Play'), style: TT.small),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        if (diagnosticAvailable) ...[
          if (focus.length > 1)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in focus)
                  ChoiceChip(
                    key: Key('sing_item_$item'),
                    selected: diagnosticItem == item,
                    label: Text(_label(item, long: false)),
                    onSelected: (_) {
                      if (item == diagnosticItem) return;
                      _releaseSingSession();
                      setState(() => _singItem = item);
                    },
                  ),
              ],
            ),
          if (focus.length > 1) const SizedBox(height: 12),
          _pitchDiagnostic(diagnosticItem),
          const SizedBox(height: 12),
        ],
        Text(
          tr(
            'Bu adım puanlanmaz ve ilerlemeye yazılmaz; kulak ile ses arasında bağ kurmak içindir.',
            'This step is not scored or added to progress; it links your ear and your voice.',
          ),
          style: TT.small,
        ),
      ],
    );
  }
}

/// Dots on a 12-step ladder; the colour note is highlighted.
class ScaleLadder extends StatelessWidget {
  const ScaleLadder({super.key, required this.scale, required this.color});
  final ScaleType scale;
  final Color color;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: LayoutBuilder(
      builder: (context, c) {
        final step = c.maxWidth / 12;
        return Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 12,
              child: Container(
                height: 1.5,
                color: color.withValues(alpha: 0.4),
              ),
            ),
            for (var i = 0; i < scale.steps.length; i++)
              Positioned(
                left: scale.steps[i] * step - (scale.color == i ? 7 : 4),
                top: scale.color == i ? 5 : 8,
                child: Container(
                  width: scale.color == i ? 14 : 8,
                  height: scale.color == i ? 14 : 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scale.color == i ? TC.magenta : color,
                  ),
                ),
              ),
            Positioned(
              left: 0,
              bottom: 0,
              child: Text(tr('KÖK', 'ROOT'), style: TT.caps),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Text(tr('OKTAV', 'OCTAVE'), style: TT.caps),
            ),
          ],
        );
      },
    ),
  );
}

/// Shared by the lesson "Söyle" step and the mock exam single-note station.
String singPhaseLabel(TrainerPitchSingSession session) =>
    switch (session.phase) {
      SingleToneSessionPhase.idle =>
        session.calibration?.isUsable == true
            ? tr(
                'Hazır · referansı dinleyip söyleyebilirsin',
                'Ready · listen to the reference, then sing',
              )
            : tr(
                'Önce birkaç saniye sessiz kalıp ortamı ölç',
                'First stay quiet for a few seconds to measure the room',
              ),
      SingleToneSessionPhase.calibrating => tr(
        'Ortam sesi ölçülüyor…',
        'Measuring the room…',
      ),
      SingleToneSessionPhase.preparing => tr(
        'Mikrofon hazırlanıyor…',
        'Preparing the microphone…',
      ),
      SingleToneSessionPhase.referencePlaying => tr(
        'Dinle · henüz söyleme',
        'Listen · do not sing yet',
      ),
      SingleToneSessionPhase.waiting => tr('Hazırlan…', 'Get ready…'),
      SingleToneSessionPhase.responding => tr('Şimdi söyle', 'Sing now'),
      SingleToneSessionPhase.assessing => tr(
        'Kayıt kalitesi kontrol ediliyor…',
        'Checking the recording quality…',
      ),
      SingleToneSessionPhase.analyzing => tr(
        'Ses adayı inceleniyor…',
        'Examining the pitch candidate…',
      ),
      SingleToneSessionPhase.finished => singOutcomeLabel(session),
      SingleToneSessionPhase.closed => tr('Oturum kapandı', 'Session closed'),
    };

String singOutcomeLabel(TrainerPitchSingSession session) {
  final outcome = session.diagnosticOutcome;
  if (outcome == null) {
    return tr('Yeni bir deneme yapabilirsin', 'You can try again');
  }
  if (outcome.needsRetry) {
    return switch (outcome.retryReason!) {
      SessionRetryReason.calibrationRequired => tr(
        'Ortam ölçümünü yenile',
        'Measure the room again',
      ),
      SessionRetryReason.permissionDenied => tr(
        'Mikrofon izni verilmedi · istersen bu adımı geç',
        'Microphone permission not given · skip this step if you like',
      ),
      SessionRetryReason.routeUnsupported => tr(
        'Bu ses yolu ölçüm için uygun değil · kulaklıkla tekrar dene',
        'This audio route cannot be measured · try again with headphones',
      ),
      SessionRetryReason.interrupted => tr(
        'Deneme kesildi · sonuç sayılmadı',
        'The attempt was interrupted · not counted',
      ),
      SessionRetryReason.captureFailed => tr(
        'Kayıt alınamadı · sonuç sayılmadı',
        'Nothing was recorded · not counted',
      ),
      SessionRetryReason.cleanupFailed => tr(
        'Ses kaynakları kapatılamadı · çalışmayı kapatıp yeniden aç',
        'Audio resources could not be closed · close and reopen the exercise',
      ),
      SessionRetryReason.quality => tr(
        'Ses yeterince ayrışmadı · sonuç sayılmadı',
        'The voice was not clear enough · not counted',
      ),
      SessionRetryReason.analysisFailed => tr(
        'Ses analizi tamamlanamadı · sonuç sayılmadı',
        'The analysis could not finish · not counted',
      ),
    };
  }
  final deviation = outcome.deviation;
  if (deviation == null) {
    return tr(
      'Kararlı bir ses adayı bulunamadı',
      'No steady pitch candidate was found',
    );
  }
  final cents = deviation.absoluteCents.round();
  final sign = cents > 0 ? '+' : '';
  // A wrong octave is never shown as near the target.
  if (deviation.octaveOffset != 0) {
    final up = deviation.octaveOffset > 0;
    return tr(
      'Tanısal fark: $sign$cents sent · ${up ? 'oktav tiz' : 'oktav pes'}, '
          'hedef perde değil · puan değil',
      'Diagnostic difference: $sign$cents cents · ${up ? 'octave high' : 'octave low'}, '
          'not the target pitch · not a score',
    );
  }
  return tr(
    'Tanısal fark: $sign$cents sent · puan değil',
    'Diagnostic difference: $sign$cents cents · not a score',
  );
}

String singSourceLabel(MeasurementSource source) => switch (source) {
  MeasurementSource.microphone => tr('Mikrofon kaydı', 'Microphone recording'),
  MeasurementSource.mock => tr('Test kaynağı', 'Test source'),
  MeasurementSource.synthetic => tr('Sentetik kaynak', 'Synthetic source'),
  MeasurementSource.touch => tr('Dokunma', 'Touch'),
  MeasurementSource.unverified => tr(
    'Doğrulanmamış kaynak',
    'Unverified source',
  ),
};

bool singAttemptActive(TrainerPitchSingSession session) => const {
  SingleToneSessionPhase.calibrating,
  SingleToneSessionPhase.preparing,
  SingleToneSessionPhase.referencePlaying,
  SingleToneSessionPhase.waiting,
  SingleToneSessionPhase.responding,
  SingleToneSessionPhase.assessing,
  SingleToneSessionPhase.analyzing,
}.contains(session.phase);

/// Deviation scale plus, when there are enough pitched frames, the pitch
/// trace against the target line. Display only; nothing is stored.
Widget singResultView(
  SingleToneSessionOutcome outcome,
  double targetHz,
  Color color,
) {
  final evidence = outcome.evidence;
  final points = evidence == null
      ? const <SingTracePoint>[]
      : singTracePoints(evidence, targetHz);
  final scale = SingDeviationScale(deviation: outcome.deviation!);
  if (points.length < 2) return scale;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      scale,
      const SizedBox(height: 10),
      SingTraceChart(points: points, color: color),
    ],
  );
}

/// Neutral state for an attempt that produced no usable pitch: no colour,
/// no marker, nothing that reads as a result.
class SingNotCounted extends StatelessWidget {
  const SingNotCounted({super.key});
  @override
  Widget build(BuildContext context) => Container(
    key: const Key('sing_not_counted'),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: TC.canvas,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Icon(Ic.micOff, color: TC.muted, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            tr(
              'Ses ölçülemedi · bu deneme sayılmadı',
              'No pitch measured · this attempt does not count',
            ),
            style: TT.small.copyWith(color: TC.body),
          ),
        ),
      ],
    ),
  );
}

/// Diagnostic only: where the sung pitch sat against the target, higher
/// notes up. Same octave within ±100 cents gets a neutral marker; a wrong
/// octave gets none, so it can never look close to the target.
class SingDeviationScale extends StatelessWidget {
  const SingDeviationScale({super.key, required this.deviation});
  final PitchDeviation deviation;

  @override
  Widget build(BuildContext context) {
    final octave = deviation.octaveOffset;
    final cents = deviation.absoluteCents.clamp(-100.0, 100.0);
    return ExcludeSemantics(
      child: Container(
        key: const Key('sing_scale'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: TC.canvas,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              height: 96,
              child: LayoutBuilder(
                builder: (context, c) {
                  final mid = c.maxHeight / 2;
                  // Higher pitch → smaller y (up).
                  final y = mid - cents / 100 * (mid - 6);
                  return Stack(
                    children: [
                      Positioned(
                        left: 20,
                        top: 0,
                        bottom: 0,
                        child: Container(width: 4, color: TC.line),
                      ),
                      Positioned(
                        left: 8,
                        right: 8,
                        top: mid - 1,
                        child: Container(height: 2, color: TC.muted),
                      ),
                      if (octave == 0)
                        Positioned(
                          left: 14,
                          top: y - 8,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: TC.ink,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('↑ Tiz', '↑ Higher'), style: TT.small),
                  const SizedBox(height: 8),
                  Text(
                    octave == 0
                        ? tr('— Hedef perde', '— Target pitch')
                        : tr(
                            octave > 0
                                ? 'Bir oktav tiz söylendi'
                                : 'Bir oktav pes söylendi',
                            octave > 0
                                ? 'Sung an octave higher'
                                : 'Sung an octave lower',
                          ),
                    style: TT.title,
                  ),
                  const SizedBox(height: 8),
                  Text(tr('↓ Pes', '↓ Lower'), style: TT.small),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// DESIGN-20 the head of every lesson info page (intro, listen, compare,
/// checkpoint): eyebrow, title and explanation on the hero card with the
/// mascot beside them, so all of them read as one family.
class LessonHero extends StatelessWidget {
  const LessonHero({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.mascot,
  });
  final String eyebrow;
  final String title;
  final String body;
  final MascotState mascot;
  @override
  Widget build(BuildContext context) {
    final show = mascotEnabled(context);
    // DESIGN-40: open type on the page, as the intro slides; the card
    // frame around the lesson's name read as one more box among boxes.
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(eyebrow, style: TT.caps.copyWith(color: TC.eyebrow)),
                    const SizedBox(height: 8),
                    Text(title, style: TT.serifTitle),
                  ],
                ),
              ),
              // The gap goes with the bird: switched off, the text gets the
              // width.
              if (show) ...[
                const SizedBox(width: 12),
                MascotView(mascot, size: 80),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            body,
            style: TT.body.copyWith(color: TC.body, fontSize: 16, height: 1.5),
          ),
        ],
      ),
    );
  }
}

/// The lesson's sounds above the question as one tinted strip of equal
/// segments (speaker over name, up to two lines), so two to four sounds
/// always sit in a single even row instead of wrapping unevenly.
class LeadSounds extends StatelessWidget {
  const LeadSounds({super.key, required this.items, required this.color});
  final List<({Key key, String label, VoidCallback onTap})> items;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: soft(color),
        borderRadius: radius,
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: VerticalDivider(
                    width: 4,
                    thickness: 1,
                    color: color.withValues(alpha: 0.25),
                  ),
                ),
              Expanded(
                child: _SoundSegment(
                  key: items[i].key,
                  stacked: items.length > 2,
                  label: items[i].label,
                  color: color,
                  onTap: items[i].onTap,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SoundSegment extends StatelessWidget {
  const _SoundSegment({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
    this.stacked = false,
  });
  final String label;
  final Color color;
  final VoidCallback onTap;

  /// Speaker over the name: three or four segments are too narrow to
  /// share a line with the icon.
  final bool stacked;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    // A screen reader activates the node itself: excludeSemantics drops
    // the inner tap (dogfood 2026-12-07).
    onTap: onTap,
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          tapHaptic(context);
          onTap();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Flex(
              direction: stacked ? Axis.vertical : Axis.horizontal,
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Ic.volume2, size: 16, color: color),
                SizedBox(width: stacked ? 0 : 6, height: stacked ? 2 : 0),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TT.title.copyWith(
                      fontSize: stacked ? 13 : 14,
                      height: 1.15,
                      color: TC.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A pill above the question: tap to hear a sound, or open a side page.
class LeadChip extends StatelessWidget {
  const LeadChip({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.quiet = false,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  /// Outlined instead of tinted: a way out of the round, not a sound.
  final bool quiet;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    // A screen reader activates the node itself: excludeSemantics drops
    // the inner tap (dogfood 2026-12-07).
    onTap: onTap,
    child: InkWell(
      onTap: () {
        tapHaptic(context);
        onTap();
      },
      customBorder: const StadiumBorder(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: quiet ? 40 : 48),
        child: Center(
          widthFactor: 1,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: quiet ? 12 : 18,
              vertical: quiet ? 6 : 9,
            ),
            // Quiet: a borderless link, secondary to the sounds.
            decoration: quiet
                ? null
                : BoxDecoration(
                    color: soft(color),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: color.withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                  ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: quiet ? TC.body : color),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TT.title.copyWith(
                    fontSize: 15,
                    color: quiet ? TC.body : TC.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
