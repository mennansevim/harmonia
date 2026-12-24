import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/resonia_theme.dart';
import '../../app/ui/jelly.dart';
import '../../application/koro_round_history.dart';
import '../../domain/audio/audio_capture.dart';
import '../../domain/audio/rhythm_analyzer.dart';
import '../../domain/lang.dart';
import '../../domain/models/koro_round_result.dart';
import '../../features/common/ui/resonia_ui.dart' show LevelChoice, LevelPicker;
import '../../features/rhythm_imitation/jelly_scene.dart';
import '../app/scope.dart';
import '../domain/skill_axes.dart';
import '../ui/beat_counts.dart';
import '../ui/exercise_header.dart';
import '../ui/jelly_stage.dart';
import '../ui/kit.dart';
import '../ui/motion.dart';
import '../ui/round_streak.dart';
import 'clap_ladder.dart';
import 'clap_listener.dart';
import 'clap_round.dart';
import 'clap_sound.dart';

export 'clap_ladder.dart';
export 'clap_listener.dart';
export 'clap_sound.dart';

/// Clap-back training on the jelly stage: hear a rhythm with the ball
/// bouncing over it, then clap it back while the microphone listens; the
/// first clap starts the clock ([ClapRoundController]). A clean echo opens
/// the next, harder rhythm. It never reaches XP or mastery; eligible
/// microphone rounds enter shared history as device-unverified indicators
/// with no overall score.
class ClapRhythmScreen extends StatefulWidget {
  const ClapRhythmScreen({
    super.key,
    this.player,
    this.listener,
    this.onRoundFinished,
    this.lessonRhythmId,
  });

  /// A phrase lesson's step: this one rhythm; the clap level does not move.
  final String? lessonRhythmId;

  /// Called once when a round ends with claps heard (a round was done, not
  /// necessarily passed). Used by the exam route's echo step.
  final VoidCallback? onRoundFinished;
  final ReferenceClipPlayer? player;
  final ClapListener? listener;
  @override
  State<ClapRhythmScreen> createState() => _ClapRhythmScreenState();
}

class _ClapRhythmScreenState extends State<ClapRhythmScreen>
    with WidgetsBindingObserver {
  late final List<ClapRhythm> _ladder = clapLadder;
  int _level = 0;
  ClapRoundController? _controller;
  ClapRoundController get _round => _controller!;
  ClapStep _seen = ClapStep.ready;

  /// The scene keeps its state when the playing page turns into the result.
  final _scene = GlobalKey();
  final _page = ScrollController();
  final RoundStreak _streak = RoundStreak();

  /// Missed rounds in a row on this rhythm; from two on a step back is
  /// offered.
  int _misses = 0;
  bool _details = false;

  bool get _lesson => widget.lessonRhythmId != null;

  /// Upper levels: nothing to read the rhythm from until it is judged.
  bool get _dots => _level < clapDotsHiddenFrom(_ladder.length);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final scope = TrainerScope.read(context);
    final lesson = _ladder.indexWhere((r) => r.id == widget.lessonRhythmId);
    _level = lesson >= 0
        ? lesson
        : scope.store.clapLevel.clamp(0, _ladder.length - 1);
    _controller = ClapRoundController(
      rhythm: _ladder[_level],
      player: widget.player,
      listener: widget.listener,
      audible: () => scope.liveAudio || widget.player != null,
      onJudged: _onJudged,
    )..addListener(_onStep);
    if (WidgetsBinding.instance.lifecycleState case final state?) {
      _round.lifecycle(state);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      _controller?.lifecycle(state);

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _page.dispose();
    super.dispose();
  }

  void _onStep() {
    final step = _round.step;
    if (step == _seen) return;
    _seen = step;
    // Felt before the microphone opens, never while it listens.
    if (step == ClapStep.handover && ResoniaHapticsScope.enabled(context)) {
      HapticFeedback.heavyImpact();
    }
    if (step == ClapStep.listening) _details = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow(step));
  }

  /// On a small screen or with large text the page scrolls: bring the
  /// jellies in while they matter and the verdict once it is there.
  void _follow(ClapStep step) {
    if (!mounted || _round.step != step || !_page.hasClients) return;
    final to = switch (step) {
      ClapStep.listening || ClapStep.yourTurn => _page.position.maxScrollExtent,
      ClapStep.result => 0.0,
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

  /// The learner's success bar (Settings). At 100 % every clap must match,
  /// none missing, none extra.
  bool _passed(RhythmAnalysisResult? r) => meetsPassBar(
    clapRatio(_round.rhythm, r),
    TrainerScope.read(context).store.passPercent,
  );

  void _onJudged(RhythmAnalysisResult? result) {
    if (result == null) return;
    final passed = _passed(result);
    _misses = passed ? 0 : _misses + 1;
    _round.playResult(passed: passed);
    if (!_round.progressEligible) return;
    widget.onRoundFinished?.call();
    final scope = TrainerScope.read(context);
    final store = scope.store;
    final rhythm = _round.rhythm;
    final id = newKoroRoundId();
    unawaited(
      recordKoroRound(
        scope.history,
        KoroRoundResult.clap(
          sessionId: id,
          exerciseId: 'clap-${rhythm.id}',
          contentVersion: 'clap-1',
          difficulty: _level + 1,
          expectedOnsetsMs: rhythm.onsetsMs,
          tempoBpm: rhythm.bpm,
          referencePlays: _round.plays,
          analysis: result,
          source: _round.source,
          createdAt: DateTime.now().toUtc(),
        ),
        attemptId: id,
      ),
    );
    // ADR-049: the learner's own microphone round feeds the Ritim axis.
    if (clapRatio(rhythm, result) case final ratio?) {
      store.recordMicRound(SkillAxis.rhythm, ratio);
    }
    _streak.record(passed);
    if (passed &&
        !_lesson &&
        _level + 1 > store.clapLevel &&
        _level + 1 < _ladder.length) {
      store.clapLevel = _level + 1;
      store.save();
    }
  }

  void _moveTo(int level, {bool play = true}) {
    _level = level.clamp(0, _ladder.length - 1);
    _misses = 0;
    _round.select(_ladder[_level]);
    if (play) _round.listen();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _round,
    builder: (context, _) {
      final step = _round.step;
      final result = _round.result;
      final finished = step == ClapStep.result;
      return Scaffold(
        backgroundColor: TC.canvas,
        body: SafeArea(
          child: Column(
            children: [
              _header(),
              Expanded(
                child: StagePage(
                  controller: _page,
                  stage: _stage(),
                  below: [
                    if (finished && result != null) ...[
                      const SizedBox(height: 12),
                      _ClapResult(
                        round: _round,
                        result: result,
                        passed: _passed(result),
                        passPercent: TrainerScope.of(context).store.passPercent,
                        details: _details,
                        onDetails: () => setState(() => _details = !_details),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
                child: _actions(),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _header() {
    final step = _round.step;
    final result = _round.result;
    final unlocked = math.max(
      _level,
      TrainerScope.of(context).store.clapLevel.clamp(0, _ladder.length - 1),
    );
    final waiting =
        step == ClapStep.ready ||
        step == ClapStep.result ||
        step == ClapStep.denied;
    return ExerciseHeader(
      title: tr('Alkışla ritim', 'Clap the rhythm'),
      category: tr('Ritim, mikrofonla', 'Rhythm, with the microphone'),
      progress: _lesson ? null : (_level + 1) / _ladder.length,
      progressColor: TC.koro,
      onInfo: () => showExerciseInfoSheet(
        context,
        title: tr('Bu egzersiz hakkında', 'About this exercise'),
        paragraphs: [
          tr(
            'Önce ritmi dinlersin, sonra aynısını alkışlarsın. Her jöle bir alkıştır; jöle ne kadar genişse sonraki alkış o kadar geç gelir. İleri seviyelerde jöleler gizlenir.',
            'You hear the rhythm first, then clap it back. Each jelly is one clap; the wider the jelly, the later the next clap comes. Upper levels hide the jellies.',
          ),
          tr(
            'Mikrofon yalnız sıra sendeyken açılır. İlk alkışın zamanlamayı başlatır; alkışların ritimle vuruş vuruş karşılaştırılır.',
            'The microphone opens only on your turn. Your first clap starts the timing; your claps are compared with the rhythm beat by beat.',
          ),
          tr(
            'Taslak içerik: ritimler ve geçme ölçütü eğitimci onayı bekliyor.',
            'Draft content: the rhythms and the pass criterion await educator approval.',
          ),
          tr(
            'Bu tur XP vermez. Telefonda alkış zamanlamasının doğruluğu henüz doğrulanmadı.',
            'This round gives no XP. Clap timing accuracy on phones is not verified yet.',
          ),
        ],
      ),
      chips: [
        ExerciseChip(
          _round.rhythm.family == RhythmFamily.turkish
              ? tr('Türk müziği', 'Turkish')
              : tr('Batı müziği', 'Western'),
        ),
        ExerciseChip(
          tr('Taslak', 'Draft'),
          key: const Key('clap_draft_label'),
          warn: true,
        ),
        // DESIGN-23: the compact streak pill, as in the quiz, instead of a
        // banner in the result.
        if (step == ClapStep.result &&
            result != null &&
            _streak.active &&
            _passed(result))
          PopIn(
            key: ValueKey('clap_streak_${_streak.count}'),
            child: StreakChip(
              key: const Key('clap_streak'),
              count: _streak.count,
              percent: ratioPercent(clapRatio(_round.rhythm, result)!),
            ),
          ),
      ],
      // Every rhythm opened so far; a step back needs no missed round. Also
      // there with one level, so the first pass does not move the page.
      trailingChip: _lesson
          ? null
          : Align(
              alignment: Alignment.centerRight,
              heightFactor: 1,
              child: LevelPicker(
                keyPrefix: 'clap',
                choices: [
                  for (final (i, r) in _ladder.take(unlocked + 1).indexed)
                    LevelChoice(
                      id: r.id,
                      title: tr('Seviye ${i + 1}', 'Level ${i + 1}'),
                      subtitle: r.title,
                    ),
                ],
                selectedId: _round.rhythm.id,
                onSelected: waiting
                    ? (id) => _moveTo(
                        _ladder.indexWhere((r) => r.id == id),
                        play: false,
                      )
                    : null,
              ),
            ),
    );
  }

  Widget _stage() {
    final step = _round.step;
    final rhythm = _round.rhythm;
    final result = _round.result;
    final finished = step == ClapStep.result;
    final judged = finished && result != null;
    final hidden = !_dots && !judged;
    final (title, text) = _words();
    final turn = _turnText(0);
    return JellyStage(
      key: const Key('clap_stage'),
      caps:
          '${rhythm.title} · ${tr('${rhythm.beats.length} alkış', '${rhythm.beats.length} claps')} · ${tempoWord(rhythm.quarterBpm)}',
      capsKey: const Key('clap_title'),
      title: title,
      titleKey: const Key('clap_status'),
      text: text,
      textKey: Key(
        step == ClapStep.ready && hidden ? 'clap_ears_only' : 'clap_hint',
      ),
      // Nothing jumps between listening and the learner's turn.
      textRoom: finished || step == ClapStep.denied ? const [] : [turn],
      scene: Stack(
        fit: StackFit.expand,
        children: [
          KeyedSubtree(
            key: Key(hidden ? 'clap_blind' : 'clap_track'),
            child: JellyScene(
              key: _scene,
              onsetsMs: rhythm.onsetsMs,
              lastBeatMs: rhythm.lastBeatMs,
              leadInMs: clapLeadInMs,
              mode: switch (step) {
                ClapStep.ready || ClapStep.denied => JellyMode.idle,
                ClapStep.listening || ClapStep.handover => JellyMode.listening,
                ClapStep.yourTurn => JellyMode.answering,
                ClapStep.result => JellyMode.finished,
              },
              started: _round.started,
              taps: _round.clapCount,
              hidden: hidden,
              verdicts: judged ? clapVerdicts(rhythm, result) : null,
              extrasMs: judged ? _round.extrasMs : const [],
              passed: judged && _passed(result),
            ),
          ),
          if (!finished && step != ClapStep.denied)
            Positioned(
              left: 16,
              right: 16,
              bottom: 0,
              height: 62,
              child: Center(child: _MicNote(step: step)),
            ),
        ],
      ),
    );
  }

  String _turnText(int claps) => claps == 0
      ? tr(
          'Duyduğun gibi alkışla. Süre ilk alkışınla başlar.',
          'Clap what you heard. Timing starts with your first clap.',
        )
      : tr(
          '$claps/${_round.rhythm.beats.length} alkış',
          '$claps/${_round.rhythm.beats.length} claps',
        );

  /// Headline and the line under it.
  (String, String) _words() {
    final result = _round.result;
    return switch (_round.step) {
      ClapStep.ready => (
        tr('Dinle, sonra aynısını alkışla', 'Listen, then clap it back'),
        _round.cleanupFailed
            ? tr(
                'Ses kaynakları kapatılamadı. Bu ekranı kapatıp yeniden aç.',
                'Audio cleanup failed. Close and reopen this screen.',
              )
            : _round.playbackFailed
            ? tr(
                'Ses tamamlanmadı. Yeniden dinle ve dene.',
                'Playback did not finish. Listen and try again.',
              )
            : _dots
            ? tr(
                'Geniş jöle, sonraki alkışa uzun bekleyiş demek.',
                'A wide jelly means a long wait until the next clap.',
              )
            : tr(
                'İleri seviye: jöleler gizli, yalnız kulağınla.',
                'Advanced level: the jellies are hidden, ears only.',
              ),
      ),
      ClapStep.listening => (
        tr('Dinle', 'Listen'),
        tr(
          'Alkışları say, aralıkları hisset.',
          'Count the claps, feel the gaps.',
        ),
      ),
      ClapStep.handover => (
        tr('Hazırlan', 'Get ready'),
        tr('Mikrofon açılıyor.', 'The microphone is opening.'),
      ),
      ClapStep.yourTurn => (
        tr('Sıra sende!', 'Your turn!'),
        _turnText(_round.clapCount),
      ),
      ClapStep.denied => (
        tr('Mikrofon gerekli', 'Microphone needed'),
        tr(
          'Alkışlarını duymak için mikrofon izni ver: Ayarlar > Vocalart > Mikrofon.',
          'Allow the microphone to hear your claps: Settings > Vocalart > Microphone.',
        ),
      ),
      ClapStep.result when result == null => (
        tr('Alkış duyamadım', 'No claps heard'),
        tr(
          'Telefonu yakına koy ve net alkışla. Gürültülü yerde alkışlar seçilemeyebilir.',
          'Keep the phone close and clap clearly. In a noisy room claps may be missed.',
        ),
      ),
      ClapStep.result when _passed(result) => (
        tr('Ritmi yakaladın', 'You caught the rhythm'),
        _passedText(),
      ),
      ClapStep.result => (
        tr('Henüz tam değil', 'Not quite yet'),
        _missedText(result!),
      ),
    };
  }

  String _passedText() {
    if (_lesson) return '';
    final open = TrainerScope.of(context).store.clapLevel;
    if (open == _level + 1) {
      return tr('Seviye ${open + 1} açık.', 'Level ${open + 1} is open.');
    }
    return _level + 1 < _ladder.length
        ? ''
        : tr(
            'Son seviyedesin; istediğin ritme dönebilirsin.',
            'Top level; go back to any rhythm you like.',
          );
  }

  /// What went wrong, in one sentence. A turn ends with the rhythm's last
  /// clap, so there are never more claps than beats.
  String _missedText(RhythmAnalysisResult result) {
    final beats = _round.rhythm.beats.length;
    final heard = _round.clapCount;
    final again = tr('Bir kez daha dinle.', 'Listen once more.');
    if (heard != beats) {
      return tr(
        'Ritimde $beats alkış var, $heard alkış duydum. $again',
        'The rhythm has $beats claps, I heard $heard. $again',
      );
    }
    final off = [
      for (final m in result.alignment)
        if (m.isMissed) m.referenceIndex! + 1,
    ];
    if (off.length > 2) {
      return tr(
        '${off.length} alkış yerinde değildi. $again',
        '${off.length} claps were out of place. $again',
      );
    }
    return tr(
      '${off.join('. ve ')}. alkış yerinde değildi. $again',
      'Clap ${off.join(' and ')} was out of place. $again',
    );
  }

  Widget _actions() {
    final result = _round.result;
    Widget stack(Widget primary, [Widget? secondary]) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [primary, ?secondary],
    );
    switch (_round.step) {
      case ClapStep.ready:
        return BigButton(
          key: const Key('clap_start'),
          label: tr('Dinle ve başla', 'Listen and start'),
          icon: Ic.volume2,
          onPressed: _round.cleanupFailed ? null : _round.listen,
        );
      case ClapStep.listening:
      case ClapStep.handover:
        // Holds the button's room, so the stage keeps its size.
        return BigButton(
          key: const Key('clap_wait'),
          label: _round.step == ClapStep.listening
              ? tr('Çalıyor…', 'Playing…')
              : tr('Hazırlan…', 'Get ready…'),
          icon: Ic.volume2,
          onPressed: null,
        );
      case ClapStep.yourTurn:
        return Row(
          children: [
            ListenAgainButton(
              key: const Key('clap_relisten'),
              label: tr('Bir kez daha dinle', 'Listen once more'),
              onPressed: _round.relisten,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BigButton(
                key: const Key('clap_done'),
                label: tr('Bitirdim', 'I am done'),
                icon: Ic.check,
                onPressed: _round.finish,
              ),
            ),
          ],
        );
      case ClapStep.denied:
        return BigButton(
          key: const Key('clap_retry'),
          label: tr('Tekrar dene', 'Try again'),
          onPressed: _round.listen,
        );
      case ClapStep.result:
        if (result != null && _passed(result)) {
          final last = _level + 1 >= _ladder.length;
          return stack(
            _lesson
                ? BigButton(
                    key: const Key('clap_continue'),
                    label: tr('Devam et', 'Continue'),
                    icon: Ic.arrowRight,
                    onPressed: () => Navigator.of(context).maybePop(),
                  )
                : BigButton(
                    key: const Key('clap_next'),
                    label: last
                        ? tr('Baştan başla', 'Start over')
                        : tr('Sonraki ritim', 'Next rhythm'),
                    icon: Ic.arrowRight,
                    onPressed: () => _moveTo(last ? 0 : _level + 1),
                  ),
            TextLink(
              tr('Bunu tekrar alkışla', 'Clap this again'),
              key: const Key('clap_again'),
              onTap: _round.listen,
            ),
          );
        }
        return stack(
          BigButton(
            key: const Key('clap_again'),
            label: tr('Tekrar dinle ve alkışla', 'Listen and clap again'),
            icon: Ic.rotateCcw,
            onPressed: _round.listen,
          ),
          _lesson || _level == 0 || _misses < 2
              ? null
              : TextLink(
                  tr('Bir önceki ritme dön', 'Back to the previous rhythm'),
                  key: const Key('clap_easier'),
                  onTap: () => _moveTo(_level - 1),
                ),
        );
    }
  }
}

/// On the stage's dark band, for the whole round: is the microphone on?
class _MicNote extends StatelessWidget {
  const _MicNote({required this.step});
  final ClapStep step;

  @override
  Widget build(BuildContext context) {
    final on = step == ClapStep.yourTurn;
    final color = on ? JellyColors.face : JellyColors.ice;
    return Semantics(
      container: true,
      liveRegion: on,
      child: Container(
        key: Key(on ? 'clap_mic_on' : 'clap_mic_note'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: on ? Colors.white : null,
          borderRadius: BorderRadius.circular(99),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(on ? Ic.mic : Ic.micOff, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                on
                    ? tr('Mikrofon açık', 'Microphone on')
                    : step == ClapStep.ready
                    ? tr(
                        'Mikrofon yalnız sıra sendeyken açılır',
                        'The microphone opens only on your turn',
                      )
                    : tr('Mikrofon kapalı', 'Microphone off'),
                style: TT.small.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The judged round: three counts with the scene's shapes, the share caught
/// against the pass bar and, on request, the measurement behind them.
/// Offsets are after the first-clap anchor and tempo normalisation; nothing
/// unmeasured is shown as a number.
class _ClapResult extends StatelessWidget {
  const _ClapResult({
    required this.round,
    required this.result,
    required this.passed,
    required this.passPercent,
    required this.details,
    required this.onDetails,
  });
  final ClapRoundController round;
  final RhythmAnalysisResult result;
  final bool passed, details;
  final int passPercent;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final a = result;
    final beats = round.rhythm.beats.length;
    final caught = ratioPercent(clapRatio(round.rhythm, a)!);
    final verdicts = clapVerdicts(round.rhythm, a);
    int count(JellyVerdict v) => verdicts.where((e) => e == v).length;
    final summary = [
      tr(
        '$beats alkışın ${a.matchedCount} tanesi eşleşti',
        '${a.matchedCount} of $beats claps matched',
      ),
      if (a.missedCount > 0)
        tr('${a.missedCount} eksik', '${a.missedCount} missed'),
      if (a.extraCount > 0)
        tr('${a.extraCount} fazla', '${a.extraCount} extra'),
    ].join(', ');
    final tempo = clapTempoNote(round.spanRatio);
    return AppCard(
      key: const Key('clap_metrics'),
      color: passed ? TC.limeSoft : TC.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BeatCounts(
            onTime: count(JellyVerdict.caught),
            shifted: count(JellyVerdict.shifted),
            missedOrExtra: a.missedCount + a.extraCount,
          ),
          const SizedBox(height: 10),
          Text(
            tr(
              'Ritmin %$caught kadarını yakaladın · geçmek için %$passPercent',
              'You caught $caught% of the rhythm · $passPercent% to pass',
            ),
            key: const Key('clap_caught_percent'),
            style: TT.title.copyWith(fontSize: 14.5),
          ),
          const SizedBox(height: 6),
          Text(
            '$summary.',
            key: const Key('clap_result_summary'),
            style: TT.body.copyWith(color: TC.ink),
          ),
          if (tempo != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '$tempo.',
                key: const Key('clap_tempo_note'),
                style: TT.small.copyWith(color: TC.warn),
              ),
            ),
          Center(
            child: TextLink(
              details
                  ? tr('Ayrıntıyı gizle', 'Hide details')
                  : tr('Ölçüm ayrıntısı', 'Measurement details'),
              key: const Key('clap_details'),
              onTap: onDetails,
            ),
          ),
          if (details) _ClapDetails(result: a, plays: round.plays),
        ],
      ),
    );
  }
}

class _ClapDetails extends StatelessWidget {
  const _ClapDetails({required this.result, required this.plays});
  final RhythmAnalysisResult result;
  final int plays;

  static (String, Color) _of(RhythmEventMatch m) {
    if (m.isExtra) return (tr('Fazla', 'Extra'), TC.coral);
    final n = m.referenceIndex! + 1;
    if (m.isMissed) return ('$n. ${tr('eksik', 'missed')}', TC.coral);
    final off = m.offsetMs!;
    return (
      off == 0
          ? '$n. ${tr('tam yerinde', 'exact')}'
          : off < 0
          ? '$n. ${tr('${-off} ms erken', '${-off} ms early')}'
          : '$n. ${tr('$off ms geç', '$off ms late')}',
      off.abs() <= clapGoodMs ? TC.teal : TC.amber,
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = result;
    final none = tr('Ölçülmedi', 'Not measured');
    String ms(double? v) => v == null ? none : '${v.toStringAsFixed(0)} ms';
    final mean = a.averageOffsetMs;
    final score = a.timingAccuracy.value?.toStringAsFixed(0) ?? none;
    return Column(
      key: const Key('clap_details_panel'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final m in a.alignment)
              if (_of(m) case (final label, final colour))
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: colour),
                  ),
                  child: Text(label, style: TT.small.copyWith(fontSize: 11.5)),
                ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          tr(
            'Deneysel zamanlama puanı: $score',
            'Experimental timing score: $score',
          ),
          style: TT.small,
        ),
        Text(
          tr(
            'Ortalama mutlak sapma: ${ms(a.averageAbsoluteOffsetMs)}',
            'Mean absolute offset: ${ms(a.averageAbsoluteOffsetMs)}',
          ),
          style: TT.small,
        ),
        Text(
          mean == null
              ? tr('Ortalama eğilim: Ölçülmedi', 'Average lean: Not measured')
              : mean < 0
              ? tr(
                  'Ortalama eğilim: ${ms(-mean)} erken',
                  'Average lean: ${ms(-mean)} early',
                )
              : tr(
                  'Ortalama eğilim: ${ms(mean)} geç',
                  'Average lean: ${ms(mean)} late',
                ),
          style: TT.small,
        ),
        Text(
          tr('Referans dinleme: $plays', 'Reference plays: $plays'),
          key: const Key('clap_plays'),
          style: TT.small,
        ),
        Text(
          tr(
            'İlk alkış başlangıç kabul edilir; tempo farkı sapmadan önce düzeltilir. Puan formülü taslaktır, sınav rubriği değildir ve eğitimci kalibrasyonu bekliyor.',
            'The first clap is the start; a tempo difference is corrected before offsets. The score formula is a draft, not an exam rubric, and awaits educator calibration.',
          ),
          style: TT.small.copyWith(fontSize: 11.5, color: TC.muted),
        ),
      ],
    );
  }
}
