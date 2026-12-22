import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/resonia_theme.dart';
import '../../domain/lang.dart';
import '../app/scope.dart';
import '../domain/music.dart' show VoicePart;
import '../home/today_steps.dart';
import '../koro/melody_echo_levels.dart' show echoRange;
import '../ui/exercise_header.dart';
import '../ui/kit.dart';
import '../ui/mascot_catalog.dart';
import 'pattern_contour.dart';
import 'pattern_guide.dart';
import 'sung_pattern.dart';

export 'sung_pattern.dart';

/// Guided vocal warm-up (redesign 2026-12-01): an overview of the steps,
/// then one focused page per pattern with its note shape lighting up as the
/// guide plays in the learner's own range, then a short finish page.
///
/// The microphone stays off; nothing is measured, scored or stored. Draft
/// content until an educator reviews it.
class WarmUpScreen extends StatefulWidget {
  const WarmUpScreen({
    super.key,
    this.onFinished,
    this.interruptions,
    this.part,
  });

  /// The part sung in the choir this was opened from; the personal choice
  /// otherwise. A measured range goes before either.
  final VoicePart? part;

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
    with WidgetsBindingObserver, SingleTickerProviderStateMixin, PatternGuide {
  int _stage = _intro;

  /// Patterns played through at least once (unlocks "next" as the main act).
  final _played = <String>{};

  int _repeats = 1;

  @override
  Stream<void>? get guideInterruptions => widget.interruptions;

  Future<void> _play(SungPattern p) async {
    final store = TrainerScope.read(context).store;
    final range = echoRange(store.koroRange, widget.part ?? store.part);
    final repeats = warmUpRepeats(p, range);
    _repeats = repeats;
    final end = await playGuide(
      warmUpSpec(p, warmUpStart(p, range), repeats: repeats),
    );
    if (!mounted || end != GuideEnd.completed) return;
    setState(() => _played.add(p.id));
    HapticFeedback.lightImpact();
  }

  bool _reported = false;

  void _go(int stage) {
    stopGuide();
    setState(() {
      _stage = stage;
      guideFailed = false;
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
    stopGuide();
    Navigator.of(context).pop(result);
  }

  void _finish() {
    // Finishing this optional exercise is not the same as ending the
    // daily walk, even if the learner skipped every pattern.
    _leave(result: TodayStepFrame.maybeOf(context) == null ? null : todayNext);
  }

  void _showInfo() {
    // A modal must never leave guide tones playing behind instructions.
    stopGuide();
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

  Widget _stepPage(SungPattern p) {
    final spec = guideSpec;
    final index = spec == null
        ? null
        : warmUpNoteAt(spec, guideElapsed.inMicroseconds / 1e6);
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
                      color: guidePlaying ? TC.primary : TC.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  AnimatedSwitcher(
                    duration: ResoniaMotion.quick,
                    child: Text(
                      guidePlaying
                          ? tr('Birlikte söyle', 'Sing along')
                          : guideFailed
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
                      key: ValueKey('$guidePlaying$played$guideFailed'),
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
                            painter: PatternContourPainter(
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
                          total: guidePlaying ? _repeats : p.repeats,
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
              guidePlaying
                  ? BigButton(
                      key: Key('warmup_stop_${p.id}'),
                      label: tr('Durdur', 'Stop'),
                      icon: Ic.square,
                      onPressed: stopGuide,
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
                visible: !guidePlaying && !played,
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
int _approxSeconds(SungPattern p) {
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
  final SungPattern pattern;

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
            painter: PatternContourPainter(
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
