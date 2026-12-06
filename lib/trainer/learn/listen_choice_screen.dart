import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../application/listen_choice_controller.dart';
import '../../application/result_history.dart';
import '../../domain/audio/audio_capture.dart';
import '../../domain/lang.dart';
import '../../domain/models/exercise_result.dart';
import '../../domain/perception/melodic_contour.dart';
import '../app/scope.dart';
import '../home/today_steps.dart';
import '../quiz/listen_disc.dart';
import '../ranking/rank_result_card.dart';
import '../ui/kit.dart';
import 'contour_glyph.dart';

/// One answer button: its words and icon. A melody answer also carries its
/// [shape], drawn in place of the icon.
typedef ListenOption = ({String label, IconData icon, ContourShape? shape});

/// One unscored example in the "listen first" panel: what it shows and
/// the sound. Never counted and never part of the result.
typedef ListenExample = ({
  String label,
  IconData icon,
  ContourShape? shape,
  List<int> Function() wav,
});

/// "Listen, then pick" round in the trainer look (PKG-01): pitch direction
/// pairs and motif shapes. Answering opens once the sound was heard; leaving
/// before the last answer records nothing. Pops true from "Bitti".
class ListenChoiceScreen extends StatefulWidget {
  const ListenChoiceScreen({
    super.key,
    required this.title,
    required this.prompt,
    required this.options,
    required this.newRound,
    required this.player,
    required this.isClean,
    required this.criterion,
    this.history,
    this.stepLabel,
    this.allowRestart = true,
    this.random,
    this.examples = const [],
    this.optionsFor,
    this.promptFor,
    this.challengeId,
  });

  /// The daily challenge this round is: it is compared, not graded, so the
  /// result shows no pass/fail line; null for every other round.
  final String? challengeId;

  /// Per-item answers (the Seviye 17 mixed round: each item has its own
  /// kind's options); null = [options] for every item.
  final List<ListenOption> Function(int item)? optionsFor;

  /// Per-item prompt; null = [prompt].
  final String Function(int item)? promptFor;

  /// Played before the first answer to show what each answer sounds like
  /// (teach, then ask). Empty = no panel.
  final List<ListenExample> examples;

  final String title;
  final String prompt;
  final List<ListenOption> options;
  final ListenChoiceRound Function(Random rng) newRound;
  final ReferenceClipPlayer player;
  final ResultHistoryRepository? history;

  /// The exercise's existing "clean round" rule, shown on the result.
  final bool Function(ExerciseResult) isClean;

  /// That rule in words ("En az 7/8 doğru").
  final String criterion;

  /// Small label above the prompt ("KONTROL 1/2 · SESİN YÖNÜ").
  final String? stepLabel;

  /// False inside a level check: one round per part.
  final bool allowRestart;
  final Random? random;

  @override
  State<ListenChoiceScreen> createState() => _ListenChoiceScreenState();
}

class _ListenChoiceScreenState extends State<ListenChoiceScreen>
    with WidgetsBindingObserver {
  late final ListenChoiceController c = ListenChoiceController(
    player: widget.player,
    newRound: widget.newRound,
    history: widget.history,
    random: widget.random,
  );

  /// Drives the listen disc's ring (a counted listen or an extra one).
  final _playing = ValueNotifier<bool>(false);

  /// The "Otomatik çal" tick, kept in the store when there is one.
  late bool _autoPlay =
      TrainerScope.maybeRead(context)?.store.listenAutoPlay ?? false;

  void _setAutoPlay(bool value) {
    setState(() => _autoPlay = value);
    TrainerScope.maybeRead(context)?.store
      ?..listenAutoPlay = value
      ..save();
  }

  void _syncPlaying() =>
      _playing.value = c.phase == ListenChoicePhase.playing || c.extraPlaying;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    c.addListener(_syncPlaying);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) unawaited(widget.player.stop());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    c.removeListener(_syncPlaying);
    unawaited(c.close());
    c.dispose();
    _playing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      final finished = c.phase == ListenChoicePhase.finished;
      final feedback = c.phase == ListenChoicePhase.feedback;
      final total = c.round.length;
      return Scaffold(
        backgroundColor: TC.canvas,
        body: SafeArea(
          child: Column(
            children: [
              TopBar(
                title: widget.title,
                progress: finished ? 1 : (c.index + (feedback ? 1 : 0)) / total,
                counter: finished ? null : '${c.index + 1}/$total',
              ),
              Expanded(
                child: finished
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        child: _result(context),
                      )
                    // The question fills the screen like a lesson question:
                    // prompt on top, the listen disc in the middle, the
                    // answers in the thumb zone (DESIGN-21 language).
                    : FitOrScroll(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                          child: _question(context),
                        ),
                      ),
              ),
            ],
          ),
        ),
      );
    },
  );

  /// One line under the prompt that says what to do now, or how it went.
  Widget _status() {
    final feedback = c.phase == ListenChoicePhase.feedback;
    if (feedback) {
      final right = c.lastCorrect;
      final answer = _options[c.round.correctOf(c.index)].label;
      if (c.timedOut[c.index]) {
        return Semantics(
          liveRegion: true,
          child: Text(
            tr(
              'Süre doldu. Doğrusu: $answer',
              "Time's up. The answer: $answer",
            ),
            key: const Key('listen_timeout'),
            textAlign: TextAlign.center,
            style: TT.title.copyWith(color: TC.coralDeep),
          ),
        );
      }
      return Semantics(
        liveRegion: true,
        child: Text(
          right
              ? tr('Doğru!', 'Right!')
              : tr('Doğrusu: $answer', 'The answer: $answer'),
          key: const Key('listen_feedback'),
          textAlign: TextAlign.center,
          style: TT.title.copyWith(color: right ? TC.green : TC.coralDeep),
        ),
      );
    }
    if (c.playbackFailed) {
      return Semantics(
        liveRegion: true,
        child: Text(
          tr(
            'Ses çalınamadı. Yeniden dene.',
            'The sound could not play. Try again.',
          ),
          textAlign: TextAlign.center,
          style: TT.small.copyWith(color: TC.red),
        ),
      );
    }
    // Under the question only the title (user decision 2026-12-06): the
    // line speaks only for feedback and errors; the how-to sits by the
    // answers.
    return const SizedBox.shrink();
  }

  List<ListenOption> get _options =>
      widget.optionsFor?.call(c.index) ?? widget.options;

  String _longestLabel() => _options
      .map((o) => o.label)
      .reduce((a, b) => b.length > a.length ? b : a);

  Widget _question(BuildContext context) {
    final feedback = c.phase == ListenChoicePhase.feedback;
    final showExamples =
        widget.examples.isNotEmpty && c.index == 0 && c.answers[0] == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.stepLabel != null) ...[
          Center(child: Tag(widget.stepLabel!, color: TC.primary)),
          const SizedBox(height: 12),
        ],
        Semantics(
          header: true,
          child: Text(
            widget.promptFor?.call(c.index) ?? widget.prompt,
            textAlign: TextAlign.center,
            style: TT.h2,
          ),
        ),
        const SizedBox(height: 8),
        // The status line changes size between states ("Dinle…" in small
        // type, "Doğrusu: …" in title type, maybe two lines). An invisible
        // copy of the longest feedback line reserves its room for the whole
        // round, so the disc and answers never shift when it changes.
        Stack(
          alignment: Alignment.topCenter,
          children: [
            ExcludeSemantics(
              child: Visibility(
                visible: false,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: Text(
                  tr(
                    'Doğrusu: ${_longestLabel()}',
                    'The answer: ${_longestLabel()}',
                  ),
                  textAlign: TextAlign.center,
                  style: TT.title,
                ),
              ),
            ),
            _status(),
          ],
        ),
        // Examples sit up here, away from the answers they resemble
        // (usability review 2026-12-06). Their room is kept for the whole
        // round, so the disc does not move when they go.
        if (widget.examples.isNotEmpty) ...[
          const SizedBox(height: 12),
          Visibility(
            visible: showExamples,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: _Examples(
              examples: widget.examples,
              busy: c.extraPlaying || c.phase == ListenChoicePhase.playing,
              onPlay: (e) => c.playExample(e.wav()),
            ),
          ),
        ],
        const Spacer(),
        const SizedBox(height: 16),
        Center(
          child: ListenDisc(
            key: const Key('listen_play'),
            color: TC.primary,
            playing: _playing,
            playLength: () => c.lastSoundLength,
            celebrate: feedback && c.lastCorrect,
            // After answering the item can be heard again (not counted):
            // the moment the answer makes sense.
            onTap: feedback
                ? (c.extraPlaying ? null : c.replayAfterAnswer)
                : (c.canPlay ? c.play : null),
          ),
        ),
        const SizedBox(height: 12),
        if (feedback) ...[
          // The item's shape, drawn: what the ear just heard, seen.
          Center(
            child: _Shape(
              key: const Key('listen_shape'),
              notes: c.round.notesOf(c.index),
              color: c.lastCorrect ? TC.green : TC.coralDeep,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tr(
              'Diske dokun, bir daha dinle (sayılmaz)',
              'Tap the disc to hear it again (not counted)',
            ),
            textAlign: TextAlign.center,
            style: TT.small,
          ),
        ],
        const Spacer(),
        const SizedBox(height: 16),
        if (c.round.answerTime != null) ...[
          _AnswerClock(
            key: ValueKey(c.deadline),
            running: c.deadline != null && !feedback,
            limit: c.round.answerTime!,
          ),
          const SizedBox(height: 8),
        ],
        // Closed answers say why, instead of ignoring the tap. The line's
        // room is kept so the tiles do not jump when it goes.
        Visibility(
          visible: !feedback && !c.canAnswer,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 6),
            // Before the very first sound: a muted phone is the most common
            // reason a listening task "does not work".
            child: c.index == 0 && c.plays[0] == 0
                ? Text(
                    tr(
                      'Sesin açık olsun · dinleyince cevaplar açılır',
                      'Turn the sound up · the answers open once you listen',
                    ),
                    key: const Key('listen_volume_hint'),
                    textAlign: TextAlign.center,
                    style: TT.small,
                  )
                : Text(
                    tr(
                      'Soruyu dinleyince cevaplar açılır',
                      'The answers open once you have listened',
                    ),
                    key: const Key('listen_answers_locked'),
                    textAlign: TextAlign.center,
                    style: TT.small,
                  ),
          ),
        ),
        _Answers(
          options: _options,
          stateOf: (i) => !feedback
              ? (c.canAnswer ? _Opt.open : _Opt.closed)
              : i == c.round.correctOf(c.index)
              ? _Opt.correct
              : i == c.answers[c.index]
              ? _Opt.wrong
              : _Opt.closed,
          onTap: c.answer,
        ),
        const SizedBox(height: 12),
        // Same height before and after answering, so nothing jumps.
        SizedBox(
          height: 56,
          child: feedback
              ? BigButton(
                  key: const Key('listen_next'),
                  label: c.index == c.round.length - 1
                      ? tr('Sonucu gör', 'See the result')
                      : tr('Sonraki', 'Next'),
                  onPressed: () => c.next(autoPlay: _autoPlay),
                )
              : null,
        ),
        const SizedBox(height: 4),
        Center(
          child: _AutoPlayTick(value: _autoPlay, onChanged: _setAutoPlay),
        ),
        const SizedBox(height: 4),
        // Honest, but out of the way: a footnote, not a badge on every
        // question (UX benchmark 2026-12-02).
        Text(
          tr(
            'Taslak içerik: sorular ve ölçüt eğitimci onayı bekliyor.',
            'Draft content: questions and criterion await educator review.',
          ),
          key: const Key('listen_draft_note'),
          style: TT.small.copyWith(fontSize: 11.5),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _result(BuildContext context) {
    final r = c.result!;
    final challenge = widget.challengeId != null;
    final clean = challenge || widget.isClean(r);
    final total = c.round.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        AppCard(
          color: clean ? TC.greenSoft : TC.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(
                  '$total sorudan ${c.correctCount} doğru',
                  '${c.correctCount} of $total correct',
                ),
                key: const Key('listen_score'),
                style: TT.h2,
              ),
              const SizedBox(height: 6),
              if (!challenge)
                Text(
                  clean
                      ? tr(
                          'Temiz tur: ölçüt karşılandı.',
                          'Clean round: the criterion is met.',
                        )
                      : tr(
                          'Bu turda ölçüte ulaşmadın. İlk turlarda bu çok '
                              'olağan; kulak tekrarla alışır.',
                          'Not at the criterion this round. That is common '
                              'early on; the ear gets there with practice.',
                        ),
                  style: TT.body,
                ),
              const SizedBox(height: 4),
              Text(widget.criterion, style: TT.small),
            ],
          ),
        ),
        // Accuracy and answer time beside the criterion (never instead of
        // it): the learner's best and, once joined, their place.
        RankResultCard(
          key: ValueKey(r.sessionId),
          result: r,
          dailyChallengeId: widget.challengeId,
        ),
        if (c.historyFailed || c.recordOutcome == RecordOutcome.storageFull)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              tr(
                'Sonuç cihaza kaydedilemedi; bu tur ilerlemeye sayılmadı.',
                'The result could not be saved; this round did not count.',
              ),
              style: TT.small.copyWith(color: TC.red),
            ),
          ),
        const SizedBox(height: 18),
        // Below the criterion the step is not passed yet, so one more round
        // is the main action; leaving stays possible.
        if (!clean && widget.allowRestart) ...[
          Text(
            tr(
              'Bu adımı geçmek için bir turda ölçüte ulaşman yeterli. '
                  'İstersen şimdi bir tur daha dene, istersen yarın devam et.',
              'To pass this step, meet the criterion in one round. Try '
                  'another round now, or carry on tomorrow.',
            ),
            style: TT.body,
          ),
          const SizedBox(height: 12),
          BigButton(
            key: const Key('listen_again'),
            label: tr('Bir tur daha', 'One more round'),
            icon: Ic.repeat,
            onPressed: c.restart,
          ),
          const SizedBox(height: 10),
          SoftButton(
            key: const Key('listen_done'),
            label: tr('Şimdilik bitir', 'Stop for now'),
            onPressed: () => stopForNow(context),
          ),
        ] else ...[
          BigButton(
            key: const Key('listen_done'),
            label: clean ? tr('Devam et', 'Continue') : tr('Bitti', 'Done'),
            onPressed: () => Navigator.of(context).pop(true),
          ),
          if (widget.allowRestart) ...[
            const SizedBox(height: 10),
            SoftButton(
              key: const Key('listen_again'),
              label: tr('Bir tur daha', 'One more round'),
              onPressed: c.restart,
            ),
          ],
        ],
      ],
    );
  }
}

/// Small tick under "Sonraki": whether it also starts the next sound.
/// The answer time of a timed item: full before the item was heard, then
/// running down; the controller's timer decides, this only shows it.
class _AnswerClock extends StatelessWidget {
  const _AnswerClock({super.key, required this.running, required this.limit});
  final bool running;
  final Duration limit;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 1, end: running ? 0 : 1),
    duration: running ? limit : Duration.zero,
    builder: (context, v, _) => Semantics(
      label: tr(
        'Süre: ${(v * limit.inSeconds).ceil()} saniye',
        'Time: ${(v * limit.inSeconds).ceil()} seconds',
      ),
      child: Row(
        children: [
          Icon(Ic.clock, size: 16, color: TC.muted),
          const SizedBox(width: 6),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                key: const Key('listen_clock'),
                value: v,
                minHeight: 6,
                backgroundColor: TC.line,
                color: v < 0.25 ? TC.coralDeep : TC.primary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            tr(
              '${(v * limit.inSeconds).ceil()} sn',
              '${(v * limit.inSeconds).ceil()} s',
            ),
            style: TT.small,
          ),
        ],
      ),
    ),
  );
}

class _AutoPlayTick extends StatelessWidget {
  const _AutoPlayTick({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      checked: value,
      child: InkWell(
        key: const Key('listen_autoplay'),
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          tapHaptic(context);
          onChanged(!value);
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  value ? Ic.circleCheck : Ic.circle,
                  size: MediaQuery.textScalerOf(context).scale(20),
                  color: value ? TC.primary : TC.muted,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    tr('Otomatik çal', 'Auto-play'),
                    style: TT.small.copyWith(
                      color: value ? TC.ink : TC.body,
                      fontWeight: FontWeight.w700,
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

/// "Önce dinle": one small pill per answer that plays an example of it.
class _Examples extends StatelessWidget {
  const _Examples({
    required this.examples,
    required this.busy,
    required this.onPlay,
  });
  final List<ListenExample> examples;
  final bool busy;
  final void Function(ListenExample) onPlay;

  @override
  Widget build(BuildContext context) {
    // A shape is read from its glyph (the same one on the answer tiles
    // below), so shape examples are glyph-only; others keep a short text.
    final glyphOnly = examples.every((e) => e.shape != null);
    return Column(
      key: const Key('listen_examples'),
      children: [
        Row(
          children: [
            for (final (i, e) in examples.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _ExampleTile(
                  key: Key('listen_example_$i'),
                  example: e,
                  // With no caption above, the pill keeps its "Örnek:" so
                  // it never reads as an answer.
                  text: glyphOnly ? null : e.label,
                  onTap: busy ? null : () => onPlay(e),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// One example: a small play mark and the example's glyph (or short text).
class _ExampleTile extends StatelessWidget {
  const _ExampleTile({
    super.key,
    required this.example,
    required this.text,
    required this.onTap,
  });
  final ListenExample example;
  final String? text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context);
    final ink = onTap == null ? TC.muted : TC.primary;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: example.label,
      excludeSemantics: true,
      // A tinted pill, not a white card: it must not read as an answer.
      child: Material(
        color: TC.primarySoft,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Ic.play, size: scale.scale(14), color: ink),
                  const SizedBox(width: 6),
                  if (text == null)
                    ContourGlyph(
                      example.shape!,
                      color: ink,
                      size: scale.scale(20),
                    )
                  else
                    Flexible(
                      child: Text(
                        text!,
                        textAlign: TextAlign.center,
                        style: TT.small.copyWith(
                          color: TC.ink,
                          fontWeight: FontWeight.w600,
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
}

enum _Opt { open, closed, correct, wrong }

/// The answers as big tiles: two side by side, four in a 2×2 grid.
class _Answers extends StatelessWidget {
  const _Answers({
    required this.options,
    required this.stateOf,
    required this.onTap,
  });
  final List<ListenOption> options;
  final _Opt Function(int) stateOf;
  final void Function(int) onTap;

  @override
  Widget build(BuildContext context) {
    final rows = <List<int>>[
      for (var i = 0; i < options.length; i += 2)
        [i, if (i + 1 < options.length) i + 1],
    ];
    return Column(
      children: [
        for (final (r, row) in rows.indexed) ...[
          if (r > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (k, i) in row.indexed) ...[
                  if (k > 0) const SizedBox(width: 10),
                  Expanded(
                    child: _AnswerTile(
                      key: Key('listen_option_$i'),
                      option: options[i],
                      state: stateOf(i),
                      onTap: () => onTap(i),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    super.key,
    required this.option,
    required this.state,
    required this.onTap,
  });
  final ListenOption option;
  final _Opt state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (fill, ink, edge) = switch (state) {
      _Opt.correct => (TC.greenSoft, TC.green, TC.green),
      _Opt.wrong => (TC.coralSoft, TC.coralDeep, TC.coralDeep),
      _Opt.open => (TC.card, TC.ink, TC.primary),
      _Opt.closed => (TC.card, TC.muted, TC.line),
    };
    final scale = MediaQuery.textScalerOf(context);
    return Semantics(
      button: true,
      enabled: state == _Opt.open,
      selected: state == _Opt.correct || state == _Opt.wrong,
      label: option.label,
      excludeSemantics: true,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: edge, width: state == _Opt.open ? 1.5 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: state == _Opt.open
              ? () {
                  tapHaptic(context);
                  onTap();
                }
              : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 96),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (option.shape != null &&
                      state != _Opt.correct &&
                      state != _Opt.wrong)
                    ContourGlyph(
                      option.shape!,
                      color: ink,
                      size: scale.scale(30),
                    )
                  else
                    Icon(
                      state == _Opt.correct
                          ? Ic.circleCheck
                          : state == _Opt.wrong
                          ? Ic.circleX
                          : option.icon,
                      color: ink,
                      size: scale.scale(30),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    option.label,
                    textAlign: TextAlign.center,
                    style: TT.title.copyWith(color: ink),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The answered item's tones as dots at their relative heights, joined:
/// up, down, a peak or a dip, made visible.
class _Shape extends StatelessWidget {
  const _Shape({super.key, required this.notes, required this.color});
  final List<double> notes;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 40.0 + 36 * notes.length,
      height: 44,
      child: CustomPaint(painter: _ShapePainter(notes, color)),
    ),
  );
}

class _ShapePainter extends CustomPainter {
  _ShapePainter(this.notes, this.color);
  final List<double> notes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (notes.length < 2) return;
    // Semitone-like scale: log of the frequency.
    final ys = [for (final n in notes) log(n)];
    final lo = ys.reduce(min), hi = ys.reduce(max);
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    const r = 6.0;
    final points = [
      for (var i = 0; i < notes.length; i++)
        Offset(
          r + (size.width - 2 * r) * i / (notes.length - 1),
          size.height - r - (size.height - 2 * r) * (ys[i] - lo) / span,
        ),
    ];
    final line = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(Path()..addPolygon(points, false), line);
    final dot = Paint()..color = color;
    for (final p in points) {
      canvas.drawCircle(p, r, dot);
    }
  }

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.color != color || old.notes != notes;
}
