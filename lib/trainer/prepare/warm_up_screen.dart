import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/resonia_theme.dart';
import '../../app/ui/stage_tone.dart';
import '../../domain/lang.dart';
import '../app/scope.dart';
import '../domain/music.dart' show VoicePart;
import '../home/today_steps.dart';
import '../koro/melody_echo_levels.dart' show echoRange;
import '../ui/exercise_header.dart';
import '../ui/exercise_page.dart';
import '../ui/jelly_stage.dart';
import '../ui/kit.dart';
import '../ui/mascot_catalog.dart';
import '../ui/shrink_or_scroll.dart' show HeldRoom;
import 'pattern_contour.dart';
import 'pattern_guide.dart';
import 'stair_scene.dart';
import 'sung_pattern.dart';
import 'voice_scene.dart' show StandingScene;

export 'sung_pattern.dart';

/// Guided vocal warm-up (redesign 2026-12-01): an overview of the steps,
/// then one stage per pattern with a ball hopping over its jellies as the
/// guide plays in the learner's own range (TEMA-01 T5, the choir's stairs),
/// then a short finish page.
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
      child: ExercisePage(
        tone: StageTone.voice,
        header: ExerciseHeader(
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
          progress: inStep
              ? (_stage +
                        (_played.contains(warmUpPatterns[_stage].id) ? 1 : 0)) /
                    n
              : null,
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
        body: AnimatedSwitcher(
          duration: ResoniaMotion.of(context, ResoniaMotion.step),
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
                ? const _Overview()
                : _stage == _done
                ? _Finished(completedPatterns: _played.length, totalPatterns: n)
                : _stepPage(warmUpPatterns[_stage]),
          ),
        ),
        pinned: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: _stage == _intro
                ? BigButton(
                    key: const Key('warmup_start'),
                    label: tr('Isınmaya başla', 'Start warm-up'),
                    icon: Ic.play,
                    onPressed: () => _go(0),
                  )
                : _stage == _done
                ? Column(
                    children: [
                      BigButton(
                        key: const Key('warmup_finish'),
                        label: tr('Bitir', 'Finish'),
                        icon: Ic.check,
                        onPressed: _finish,
                      ),
                      TextLink(
                        tr('Baştan tekrar et', 'Do it again'),
                        key: const Key('warmup_again'),
                        onTap: () => _go(0),
                      ),
                    ],
                  )
                : _stepActions(warmUpPatterns[_stage]),
          ),
        ],
      ),
    );
  }

  Widget _stepPage(SungPattern p) {
    final (repeat, seconds) = _within(p);
    final played = _played.contains(p.id);
    final total = guidePlaying ? _repeats : p.repeats;
    final waiting = tr(
      '$total tekrar · her biri yarım ses yukarı',
      '$total repeats · each a semitone up',
    );
    final failed = tr(
      'Ses tamamlanmadı. Yeniden dene.',
      'Audio did not finish. Try again.',
    );
    final first = tr(
      'Önce dinle, sonra birlikte söyle',
      'Listen, then sing along',
    );
    final again = tr('Güzel! İstersen bir kez daha', 'Nice! Again if you like');
    return StagePage(
      stage: JellyStage(
        key: Key('warmup_${p.id}'),
        title: guidePlaying
            ? tr('Birlikte söyle', 'Sing along')
            : played && !guideFailed
            ? again
            : first,
        titleRoom: heldWords(context, [first, again]),
        titleSize: stageTitleSize(context, [first, again], most: 22),
        minScene: compactStage(context) ? 176 : 200,
        text: guideFailed
            ? failed
            : repeat == null
            ? waiting
            : tr(
                'Tekrar ${repeat + 1} / $total',
                'Repeat ${repeat + 1} / $total',
              ),
        textRoom: heldWords(context, [waiting, failed]),
        scene: SungScene(
          key: const Key('warmup_syllable'),
          pattern: p,
          mode: guidePlaying ? StairMode.listen : StairMode.idle,
          seconds: seconds,
        ),
      ),
      below: [
        const SizedBox(height: 12),
        Text(p.how, textAlign: TextAlign.center, style: TT.body),
        const SizedBox(height: 4),
      ],
    );
  }

  /// Which repeat the guide is on and the seconds into its notes; no
  /// seconds in the pause before the next one.
  (int?, double?) _within(SungPattern p) {
    final spec = guideSpec, at = guideSeconds;
    if (spec == null || at == null) return (null, null);
    final n = p.steps.length;
    var repeat = 0;
    while ((repeat + 1) * n < spec.events.length &&
        spec.events[(repeat + 1) * n].startSeconds <= at) {
      repeat++;
    }
    return (
      repeat,
      warmUpNoteAt(spec, at) == null
          ? null
          : at - spec.events[repeat * n].startSeconds,
    );
  }

  Widget _stepActions(SungPattern p) {
    final played = _played.contains(p.id);
    final last = _stage == warmUpPatterns.length - 1;
    // The skip line keeps its room in every state so the page never jumps
    // when the guide starts or ends.
    final skip = !guidePlaying && !played;
    return Column(
      children: [
        if (guidePlaying)
          BigButton(
            key: Key('warmup_stop_${p.id}'),
            label: tr('Durdur', 'Stop'),
            icon: Ic.square,
            onPressed: stopGuide,
          )
        else if (played)
          Row(
            children: [
              ListenAgainButton(
                key: Key('warmup_play_${p.id}'),
                label: tr('Tekrar çal', 'Play again'),
                onPressed: () => _play(p),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BigButton(
                  key: const Key('warmup_next'),
                  label: last
                      ? tr('Bitir', 'Finish')
                      : tr('Sonraki adım', 'Next step'),
                  icon: last ? Ic.check : Ic.arrowRight,
                  onPressed: () => _go(_stage + 1),
                ),
              ),
            ],
          )
        else
          BigButton(
            key: Key('warmup_play_${p.id}'),
            label: tr('Çal ve söyle', 'Play and sing'),
            icon: Ic.play,
            onPressed: () => _play(p),
          ),
        HeldRoom(
          visible: skip,
          child: TextLink(
            last
                ? tr('Bu adımı atla, bitir', 'Skip this step, finish')
                : tr('Bu adımı atla', 'Skip this step'),
            key: skip ? const Key('warmup_skip') : null,
            onTap: () => _go(_stage + 1),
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

/// First page: what is coming and how long.
class _Overview extends StatelessWidget {
  const _Overview();

  @override
  Widget build(BuildContext context) {
    final total = warmUpPatterns.fold(0, (s, p) => s + _approxSeconds(p) + 15);
    final minutes = (total / 60).ceil();
    return StagePage(
      stage: JellyStage(
        title: tr('Sesini nazikçe uyandır', 'Wake your voice gently'),
        titleSize: stageTitleSize(context, [
          tr('Sesini nazikçe uyandır', 'Wake your voice gently'),
        ]),
        text: tr(
          '${warmUpPatterns.length} kısa kalıp, yaklaşık $minutes dakika. '
              'Her kalıp senin aralığında çalınır; dinle ve birlikte söyle.',
          '${warmUpPatterns.length} short patterns, about $minutes '
              '${minutes == 1 ? 'minute' : 'minutes'}. Each plays in '
              'your range; listen and sing along.',
        ),
        scene: SungScene(pattern: warmUpPatterns.last),
        minScene: 170,
      ),
      below: [
        const SizedBox(height: 12),
        AppCard(
          radius: 24,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < warmUpPatterns.length; i++) ...[
                if (i > 0) Divider(height: 1, color: TC.line),
                _OverviewRow(index: i, pattern: warmUpPatterns[i]),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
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
    );
  }
}

class _OverviewRow extends StatelessWidget {
  const _OverviewRow({required this.index, required this.pattern});
  final int index;
  final SungPattern pattern;

  @override
  Widget build(BuildContext context) {
    final stage = StageTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: stage.soft,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: TextStyle(
                color: stage.ink,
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
                idle: stage.ink,
                lit: stage.ink,
                glow: stage.soft,
                dot: 2.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Last page: a quiet "done", never a trophy (nothing was measured).
class _Finished extends StatelessWidget {
  const _Finished({
    required this.completedPatterns,
    required this.totalPatterns,
  });
  final int completedPatterns, totalPatterns;

  @override
  Widget build(BuildContext context) {
    final playedGuide = completedPatterns > 0;
    return StagePage(
      stage: JellyStage(
        titleKey: const Key('warmup_finished'),
        title: playedGuide
            ? tr('Rehber çalındı', 'Guide played')
            : tr('Isınma atlandı', 'Warm-up skipped'),
        text: playedGuide
            ? tr(
                '$completedPatterns/$totalPatterns rehber kalıp sona ulaştı. Sesin ölçülmedi.',
                '$completedPatterns/$totalPatterns guide patterns played to the end. Your voice was not measured.',
              )
            : tr(
                'Hiçbir rehber kalıp sona ulaşmadı. Günlük ısınma adımı sayılmadı.',
                'No guide pattern played to the end. The daily warm-up step did not count.',
              ),
        scene: playedGuide && mascotEnabled(context)
            ? const StandingScene(
                child: MascotView(MascotState.progress, size: 130),
              )
            : SungScene(pattern: warmUpPatterns.last),
      ),
    );
  }
}
