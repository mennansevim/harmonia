import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../app/theme/resonia_theme.dart';
import '../../domain/audio/audio_session_port.dart';
import '../../domain/lang.dart';
import '../app/scope.dart';
import '../audio/trainer_audio.dart';
import '../domain/trainers.dart';
import '../home/today_steps.dart';
import '../koro/melody_echo_levels.dart' show echoRange;
import '../ui/exercise_header.dart';
import '../ui/kit.dart';
import '../ui/mascot_catalog.dart';

/// One guided warm-up pattern: a short note shape sung on a syllable, then
/// moved up a semitone for each repeat.
class WarmUpPattern {
  const WarmUpPattern({
    required this.id,
    required this.titleTr,
    required this.titleEn,
    required this.howTr,
    required this.howEn,
    required this.syllable,
    required this.steps,
    this.noteSeconds = 0.55,
    this.repeats = 3,
  });
  final String id;
  final String titleTr, titleEn, howTr, howEn;

  /// What is sung, shown large on the step page ("mmm", "brrr").
  final String syllable;

  /// Semitones above the starting note, in order.
  final List<int> steps;
  final double noteSeconds;
  final int repeats;

  String get title => tr(titleTr, titleEn);
  String get how => tr(howTr, howEn);
  int get span => steps.reduce((a, b) => a > b ? a : b);
}

/// Draft warm-up set (developer proposal; EDU-01 educator review pending).
/// Common gentle shapes only: no range-stretching, no technique diagnosis.
const warmUpPatterns = [
  WarmUpPattern(
    id: 'hum-down',
    titleTr: 'Mırıldanma',
    titleEn: 'Humming',
    howTr:
        'Dudaklar kapalı, "mmm" diye yukarıdan aşağı in. Rahat bir sesle, '
        'bağırmadan.',
    howEn:
        'Lips closed, hum "mmm" from the top note down. Easy volume, no '
        'pushing.',
    syllable: 'mmm',
    steps: [7, 5, 4, 2, 0],
  ),
  WarmUpPattern(
    id: 'lip-trill',
    titleTr: 'Dudak titretme',
    titleEn: 'Lip trill',
    howTr:
        'Dudakları gevşek bırakıp "brrr" diye titret; çıkıp geri in. Zor '
        'gelirse "vvv" de olur.',
    howEn:
        'Let your lips flutter on "brrr", up and back down. If it is hard, '
        '"vvv" works too.',
    syllable: 'brrr',
    steps: [0, 4, 7, 4, 0],
  ),
  WarmUpPattern(
    id: 'five-note',
    titleTr: 'Beş nota "mi-a"',
    titleEn: 'Five notes on "mee-ah"',
    howTr: '"Mi" ile çık, "a" ile in. Çene serbest, ağız rahat açık.',
    howEn: 'Go up on "mee", come down on "ah". Loose jaw, mouth easily open.',
    syllable: 'mi · a',
    steps: [0, 2, 4, 5, 7, 5, 4, 2, 0],
    noteSeconds: 0.45,
  ),
];

/// Gap between notes and between repeats, in seconds.
const _noteGap = 0.08, _repeatGap = 1.2;

/// How many rising repeats fit inside [range] with two semitones spare at
/// each edge: at most [WarmUpPattern.repeats], at least one.
int warmUpRepeats(WarmUpPattern p, (int, int) range) {
  final (low, high) = range;
  final room = (high - 2) - (low + 2) - p.span + 1;
  return room.clamp(1, p.repeats);
}

/// First note of a pattern in the learner's practice range: two semitones
/// above the bottom when every repeat fits, else centred so a narrow range
/// is shared evenly above and below.
int warmUpStart(WarmUpPattern p, (int, int) range) {
  final (low, high) = range;
  final repeats = warmUpRepeats(p, range);
  final top = high - 2 - p.span - (repeats - 1);
  final start = low + 2;
  return start <= top
      ? start
      : ((low + high) / 2 - (p.span + repeats - 1) / 2).round();
}

/// The whole guided pattern: each repeat a semitone higher than the last.
SoundSpec warmUpSpec(WarmUpPattern p, int startMidi, {int? repeats}) {
  final events = <ToneEvent>[];
  var t = 0.0;
  for (var r = 0; r < (repeats ?? p.repeats); r++) {
    for (final s in p.steps) {
      events.add(ToneEvent(t, p.noteSeconds, [startMidi + r + s]));
      t += p.noteSeconds + _noteGap;
    }
    t += _repeatGap;
  }
  return SoundSpec(events);
}

/// Index of the note sounding at [seconds] into [spec], counting the gap
/// after a note as part of it; null before the first and after the last.
int? warmUpNoteAt(SoundSpec spec, double seconds) {
  if (seconds < 0) return null;
  for (var i = spec.events.length - 1; i >= 0; i--) {
    final e = spec.events[i];
    if (seconds >= e.startSeconds) {
      return seconds < e.startSeconds + e.durationSeconds + _noteGap ? i : null;
    }
  }
  return null;
}

/// Guided vocal warm-up (redesign 2026-12-01): an overview of the steps,
/// then one focused page per pattern with its note shape lighting up as the
/// guide plays in the learner's own range, then a short finish page.
///
/// The microphone stays off; nothing is measured, scored or stored. Draft
/// content until an educator reviews it.
class WarmUpScreen extends StatefulWidget {
  const WarmUpScreen({super.key, this.onFinished, this.interruptions});

  /// Called once when the finish page is reached with at least one pattern
  /// played through (today's optional route step); skipping every pattern
  /// does not count.
  final VoidCallback? onFinished;

  /// Optional replacement for the platform audio interruption signals.
  final Stream<void>? interruptions;

  @override
  State<WarmUpScreen> createState() => _WarmUpScreenState();
}

/// -1 is the overview, 0…n-1 the patterns, n the finish page.
const _intro = -1;
final _done = warmUpPatterns.length;

class _WarmUpScreenState extends State<WarmUpScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  TrainerAudio? _audio;
  int _stage = _intro;

  /// Patterns played through at least once (unlocks "next" as the main act).
  final _played = <String>{};

  /// What is sounding now, and since when.
  SoundSpec? _spec;
  int _repeats = 1;
  late final Ticker _ticker;
  Duration _elapsed = Duration.zero;
  bool _playFailed = false;
  int _playEpoch = 0;
  final _focusSubscriptions = <StreamSubscription<dynamic>>[];
  bool _focusReady = false;

  bool get _playing => _spec != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_tick);
    if (widget.interruptions case final events?) {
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

  void _watch<T>(Stream<T> stream) {
    _focusSubscriptions.add(
      stream.listen(
        (_) => _interruptGuide(),
        onError: (Object _) => _focusUnavailable(),
        onDone: _focusUnavailable,
      ),
    );
  }

  void _focusUnavailable() {
    _focusReady = false;
    _interruptGuide();
  }

  void _interruptGuide() {
    if (!mounted || !_playing) return;
    _stop();
    setState(() => _playFailed = true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final subscription in _focusSubscriptions) {
      unawaited(subscription.cancel());
    }
    _ticker.dispose();
    // Never leave guide tones sounding into a screen that opens the mic.
    final audio = _audio;
    if (audio != null) unawaited(audio.stop());
    super.dispose();
  }

  void _tick(Duration elapsed) {
    final spec = _spec;
    if (spec == null) return;
    if (elapsed.inMilliseconds / 1000 >= spec.durationSeconds) {
      _ticker.stop();
      setState(() => _elapsed = elapsed);
      return;
    }
    setState(() => _elapsed = elapsed);
  }

  void _stop() {
    _playEpoch++;
    final audio = _audio;
    if (audio != null) unawaited(audio.stop());
    if (_ticker.isActive) _ticker.stop();
    if (mounted && _spec != null) setState(() => _spec = null);
  }

  Future<void> _play(WarmUpPattern p) async {
    if (!_focusReady) {
      setState(() => _playFailed = true);
      return;
    }
    final scope = TrainerScope.read(context);
    final audio = _audio = scope.audio;
    final range = echoRange(scope.store.koroRange, scope.store.part);
    final repeats = warmUpRepeats(p, range);
    final spec = warmUpSpec(p, warmUpStart(p, range), repeats: repeats);
    final epoch = ++_playEpoch;
    if (_ticker.isActive) _ticker.stop();
    setState(() {
      _spec = spec;
      _repeats = repeats;
      _elapsed = Duration.zero;
      _playFailed = false;
    });
    _ticker.start();
    var completed = false;
    await audio.play(spec, onPresented: () => completed = true);
    if (!mounted || epoch != _playEpoch) return;
    if (_ticker.isActive) _ticker.stop();
    setState(() {
      _spec = null;
      _playFailed = !completed;
      if (completed) _played.add(p.id);
    });
    if (completed) HapticFeedback.lightImpact();
  }

  bool _reported = false;

  void _go(int stage) {
    _stop();
    setState(() {
      _stage = stage;
      _playFailed = false;
    });
    if (stage == _done && _played.isNotEmpty && !_reported) {
      _reported = true;
      widget.onFinished?.call();
    }
  }

  /// Back walks the flow one page at a time; from the overview or the
  /// finish page it leaves.
  void _back() {
    if (_stage == _intro || _stage == _done) {
      _leave();
    } else {
      _go(_stage - 1);
    }
  }

  void _leave({Object? result}) {
    _stop();
    Navigator.of(context).pop(result);
  }

  void _finish() {
    // Finishing this optional exercise is not the same as ending the
    // daily walk, even if the learner skipped every pattern.
    _leave(result: TodayStepFrame.maybeOf(context) == null ? null : todayNext);
  }

  void _showInfo() {
    // A modal must never leave guide tones playing behind instructions.
    _stop();
    unawaited(
      showExerciseInfoSheet(
        context,
        title: tr('Bu egzersiz hakkında', 'About this exercise'),
        paragraphs: [
          tr(
            'Taslak içerik: kalıplar ve söyleme yönergeleri eğitimci onayı bekliyor.',
            'Draft content: the patterns and singing instructions await educator approval.',
          ),
          tr(
            'Notalar senin çalışma aralığında çalınır. Birlikte söyle; her tekrar yarım ses yukarıdan başlar.',
            'The notes play in your practice range. Sing along; each repeat starts a semitone higher.',
          ),
          tr(
            'Mikrofon kapalıdır; kayıt, ölçüm, puan, XP veya ustalık üretmez.',
            'The microphone is off; this creates no recording, measurement, score, XP, or mastery.',
          ),
          tr(
            'Zorlanma, ağrı ya da kısıklık hissedersen dur. Bu bir tıbbi değerlendirme değildir.',
            'Stop if you feel strain, pain, or hoarseness. This is not a medical assessment.',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = warmUpPatterns.length;
    final inStep = _stage >= 0 && _stage < n;
    return PopScope(
      canPop: !inStep,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: TC.canvas,
        body: SafeArea(
          child: Column(
            children: [
              ExerciseHeader(
                category: inStep
                    ? tr(
                        'ISINMA · ADIM ${_stage + 1} / $n',
                        'WARM-UP · STEP ${_stage + 1} / $n',
                      )
                    : tr('Hazırla · Ses', 'Prepare · Voice'),
                title: inStep
                    ? warmUpPatterns[_stage].title
                    : tr('Ses ısınması', 'Vocal warm-up'),
                onBack: _back,
                onInfo: _showInfo,
                progress: _stage == _intro || _stage == _done
                    ? null
                    : (_stage +
                              (_played.contains(warmUpPatterns[_stage].id)
                                  ? 1
                                  : 0)) /
                          n,
                chips: _stage == _intro
                    ? [
                        ExerciseChip(
                          tr('Taslak, ölçüm yok', 'Draft, not measured'),
                          key: const Key('warmup_draft_label'),
                          warn: true,
                        ),
                        ExerciseChip(tr('Mikrofon kapalı', 'Microphone off')),
                      ]
                    : const [],
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: ResoniaMotion.step,
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0.06, 0),
                        end: Offset.zero,
                      ).animate(a),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(_stage),
                    child: _stage == _intro
                        ? _Overview(onStart: () => _go(0))
                        : _stage == _done
                        ? _Finished(
                            completedPatterns: _played.length,
                            totalPatterns: n,
                            onFinish: _finish,
                            onAgain: () => _go(0),
                          )
                        : _stepPage(warmUpPatterns[_stage]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepPage(WarmUpPattern p) {
    final spec = _spec;
    final index = spec == null
        ? null
        : warmUpNoteAt(spec, _elapsed.inMicroseconds / 1e6);
    final repeat = index == null ? null : index ~/ p.steps.length;
    final note = index == null ? null : index % p.steps.length;
    final played = _played.contains(p.id);
    final last = _stage == warmUpPatterns.length - 1;
    final next = last ? tr('Bitir', 'Finish') : tr('Sonraki adım', 'Next step');
    return Column(
      children: [
        Expanded(
          child: FitOrScroll(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                children: [
                  const Spacer(),
                  Text(
                    p.syllable,
                    key: const Key('warmup_syllable'),
                    textAlign: TextAlign.center,
                    style: TT.display.copyWith(
                      fontSize: 56,
                      height: 1.05,
                      letterSpacing: -1,
                      color: _playing ? TC.primary : TC.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  AnimatedSwitcher(
                    duration: ResoniaMotion.quick,
                    child: Text(
                      _playing
                          ? tr('Birlikte söyle', 'Sing along')
                          : _playFailed
                          ? tr(
                              'Ses tamamlanmadı. Yeniden dene.',
                              'Audio did not finish. Try again.',
                            )
                          : played
                          ? tr(
                              'Güzel! İstersen bir kez daha',
                              'Nice! Again if you like',
                            )
                          : tr(
                              'Önce dinle, sonra birlikte söyle',
                              'Listen, then sing along',
                            ),
                      key: ValueKey('$_playing$played$_playFailed'),
                      textAlign: TextAlign.center,
                      style: TT.small.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppCard(
                    key: Key('warmup_${p.id}'),
                    radius: 24,
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 190,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _ContourPainter(
                              steps: p.steps,
                              current: note,
                              line: TC.line,
                              idle: TC.faint,
                              lit: TC.primary,
                              glow: TC.primarySoft,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _RepeatDots(
                          total: _playing ? _repeats : p.repeats,
                          current: repeat,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(Ic.lightbulb, size: 18, color: TC.primary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          p.how,
                          style: TT.body.copyWith(color: TC.body),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(flex: 2),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            children: [
              _playing
                  ? BigButton(
                      key: Key('warmup_stop_${p.id}'),
                      label: tr('Durdur', 'Stop'),
                      icon: Ic.square,
                      onPressed: _stop,
                    )
                  : played
                  ? Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 56,
                            child: SoftButton(
                              key: Key('warmup_play_${p.id}'),
                              label: tr('Tekrar çal', 'Play again'),
                              onPressed: () => _play(p),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 3,
                          child: BigButton(
                            key: const Key('warmup_next'),
                            label: next,
                            icon: last ? Ic.check : Ic.arrowRight,
                            onPressed: () => _go(_stage + 1),
                          ),
                        ),
                      ],
                    )
                  : BigButton(
                      key: Key('warmup_play_${p.id}'),
                      label: tr('Çal ve söyle', 'Play and sing'),
                      icon: Ic.play,
                      onPressed: () => _play(p),
                    ),
              // The skip line keeps its room in every state so the page
              // never jumps when the guide starts or ends.
              Visibility(
                visible: !_playing && !played,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: TextLink(
                  last
                      ? tr('Bu adımı atla, bitir', 'Skip this step, finish')
                      : tr('Bu adımı atla', 'Skip this step'),
                  key: const Key('warmup_skip'),
                  onTap: () => _go(_stage + 1),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Seconds a pattern takes with every repeat, rounded up to five.
int _approxSeconds(WarmUpPattern p) {
  final s = warmUpSpec(p, 60).durationSeconds;
  return ((s / 5).ceil() * 5).toInt();
}

/// First page: what is coming, how long, and one clear start.
class _Overview extends StatelessWidget {
  const _Overview({required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final total = warmUpPatterns.fold(0, (s, p) => s + _approxSeconds(p) + 15);
    final minutes = (total / 60).ceil();
    final mascot = mascotEnabled(context);
    return Column(
      children: [
        Expanded(
          child: FitOrScroll(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (mascot) ...[
                    const Center(
                      child: MascotView(MascotState.lessonStart, size: 96),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    tr('Sesini nazikçe uyandır', 'Wake your voice gently'),
                    style: TT.h1,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      '${warmUpPatterns.length} kısa kalıp, yaklaşık $minutes dakika. '
                          'Her kalıp senin aralığında çalınır; dinle ve birlikte söyle.',
                      '${warmUpPatterns.length} short patterns, about $minutes '
                          '${minutes == 1 ? 'minute' : 'minutes'}. Each plays in '
                          'your range; listen and sing along.',
                    ),
                    style: TT.body.copyWith(color: TC.body),
                  ),
                  const SizedBox(height: 20),
                  AppCard(
                    radius: 24,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < warmUpPatterns.length; i++) ...[
                          if (i > 0) Divider(height: 1, color: TC.line),
                          _OverviewRow(index: i, pattern: warmUpPatterns[i]),
                        ],
                      ],
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Ic.heart, size: 16, color: TC.muted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tr(
                            'Rahat söyle; zorlanma, ağrı ya da kısıklık hissedersen dur.',
                            'Sing easily; stop if you feel strain, pain, or hoarseness.',
                          ),
                          key: const Key('warmup_disclaimer'),
                          style: TT.small,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: BigButton(
            key: const Key('warmup_start'),
            label: tr('Isınmaya başla', 'Start warm-up'),
            icon: Ic.play,
            onPressed: onStart,
          ),
        ),
      ],
    );
  }
}

class _OverviewRow extends StatelessWidget {
  const _OverviewRow({required this.index, required this.pattern});
  final int index;
  final WarmUpPattern pattern;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: TC.primarySoft,
            shape: BoxShape.circle,
          ),
          child: Text(
            '${index + 1}',
            style: TextStyle(
              color: TC.primaryDeep,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pattern.title, style: TT.title),
              Text(
                tr(
                  '"${pattern.syllable}" · ~${_approxSeconds(pattern)} sn',
                  '"${pattern.syllable}" · ~${_approxSeconds(pattern)} s',
                ),
                style: TT.small,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 56,
          height: 28,
          child: CustomPaint(
            painter: _ContourPainter(
              steps: pattern.steps,
              line: TC.line,
              idle: TC.primary,
              lit: TC.primary,
              glow: TC.primarySoft,
              dot: 2.2,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Last page: a quiet "done", never a trophy (nothing was measured).
class _Finished extends StatelessWidget {
  const _Finished({
    required this.completedPatterns,
    required this.totalPatterns,
    required this.onFinish,
    required this.onAgain,
  });
  final int completedPatterns, totalPatterns;
  final VoidCallback onFinish, onAgain;
  bool get playedGuide => completedPatterns > 0;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: FitOrScroll(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                playedGuide && mascotEnabled(context)
                    ? const MascotView(MascotState.progress, size: 120)
                    : Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: playedGuide ? TC.greenSoft : TC.primarySoft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          playedGuide ? Ic.check : Ic.music2,
                          size: 48,
                          color: playedGuide ? TC.green : TC.primary,
                        ),
                      ),
                const SizedBox(height: 20),
                Text(
                  playedGuide
                      ? tr('Rehber çalındı', 'Guide played')
                      : tr('Isınma atlandı', 'Warm-up skipped'),
                  key: const Key('warmup_finished'),
                  textAlign: TextAlign.center,
                  style: TT.h1,
                ),
                const SizedBox(height: 8),
                Text(
                  playedGuide
                      ? tr(
                          '$completedPatterns/$totalPatterns rehber kalıp sona ulaştı. Sesin ölçülmedi.',
                          '$completedPatterns/$totalPatterns guide patterns played to the end. Your voice was not measured.',
                        )
                      : tr(
                          'Hiçbir rehber kalıp sona ulaşmadı. Günlük ısınma adımı sayılmadı.',
                          'No guide pattern played to the end. The daily warm-up step did not count.',
                        ),
                  textAlign: TextAlign.center,
                  style: TT.body.copyWith(color: TC.body),
                ),
              ],
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Column(
          children: [
            BigButton(
              key: const Key('warmup_finish'),
              label: tr('Bitir', 'Finish'),
              icon: Ic.check,
              onPressed: onFinish,
            ),
            TextLink(
              tr('Baştan tekrar et', 'Do it again'),
              key: const Key('warmup_again'),
              onTap: onAgain,
            ),
          ],
        ),
      ),
    ],
  );
}

/// One dot per repeat; the current one stretches into a pill.
class _RepeatDots extends StatelessWidget {
  const _RepeatDots({required this.total, required this.current});
  final int total;
  final int? current;

  @override
  Widget build(BuildContext context) => Semantics(
    label: current == null
        ? tr('$total tekrar', '$total repeats')
        : tr(
            'Tekrar ${current! + 1} / $total',
            'Repeat ${current! + 1} of $total',
          ),
    excludeSemantics: true,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          current == null
              ? tr(
                  '$total tekrar · her biri yarım ses yukarı',
                  '$total repeats · each a semitone up',
                )
              : tr(
                  'Tekrar ${current! + 1} / $total',
                  'Repeat ${current! + 1} / $total',
                ),
          style: TT.small.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        if (current != null) ...[
          const SizedBox(width: 10),
          for (var i = 0; i < total; i++)
            AnimatedContainer(
              duration: ResoniaMotion.quick,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == current ? 20 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i <= current! ? TC.primary : TC.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ],
    ),
  );
}

/// The pattern's note shape: one dot per note at its height, joined by a
/// line. Notes already sung in this repeat fill, the sounding one glows.
class _ContourPainter extends CustomPainter {
  _ContourPainter({
    required this.steps,
    required this.line,
    required this.idle,
    required this.lit,
    required this.glow,
    this.current,
    this.dot = 7,
  });
  final List<int> steps;
  final int? current;
  final Color line, idle, lit, glow;
  final double dot;

  @override
  void paint(Canvas canvas, Size size) {
    final lo = steps.reduce(math.min), hi = steps.reduce(math.max);
    final pad = dot * 2.2;
    Offset at(int i) {
      final x = steps.length == 1
          ? size.width / 2
          : pad + (size.width - 2 * pad) * i / (steps.length - 1);
      final f = hi == lo ? 0.5 : (steps[i] - lo) / (hi - lo);
      return Offset(x, size.height - pad - (size.height - 2 * pad) * f);
    }

    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < steps.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = current == null && dot < 4
            ? idle.withValues(alpha: 0.5)
            : line
        ..style = PaintingStyle.stroke
        ..strokeWidth = dot < 4 ? 1.5 : 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    if (current != null && current! > 0) {
      final sung = Path()..moveTo(at(0).dx, at(0).dy);
      for (var i = 1; i <= current!; i++) {
        sung.lineTo(at(i).dx, at(i).dy);
      }
      canvas.drawPath(
        sung,
        Paint()
          ..color = lit
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
    for (var i = 0; i < steps.length; i++) {
      final c = at(i);
      if (i == current) {
        canvas.drawCircle(c, dot * 2.2, Paint()..color = glow);
        canvas.drawCircle(c, dot * 1.4, Paint()..color = lit);
      } else if (current != null && i < current!) {
        canvas.drawCircle(c, dot, Paint()..color = lit);
      } else if (dot < 4) {
        canvas.drawCircle(c, dot, Paint()..color = idle);
      } else {
        canvas.drawCircle(c, dot, Paint()..color = TC.card);
        canvas.drawCircle(
          c,
          dot,
          Paint()
            ..color = idle
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ContourPainter old) =>
      old.current != current ||
      old.steps != steps ||
      old.lit != lit ||
      old.line != line;
}
