import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../application/listen_choice_controller.dart';
import '../../application/result_history.dart';
import '../../domain/audio/audio_capture.dart';
import '../../domain/lang.dart';
import '../../domain/models/exercise_result.dart';
import '../../domain/perception/melodic_contour.dart';
import '../../app/ui/stage_tone.dart';
import '../app/scope.dart';
import '../home/today_steps.dart';
import '../ranking/rank_result_card.dart';
import '../ui/exercise_header.dart';
import '../ui/exercise_page.dart';
import '../ui/jelly_stage.dart';
import '../ui/kit.dart';
import '../ui/shrink_or_scroll.dart' show HeldRoom;
import 'compare_buttons.dart';
import 'contour_glyph.dart';
import 'listen_result.dart';
import 'listen_stage.dart';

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
/// pairs, motif shapes, intervals, degrees, scales, metre. Answering opens once the sound was heard; leaving
/// before the last answer records nothing. Pops true from "Bitti".
class ListenChoiceScreen extends StatefulWidget {
  const ListenChoiceScreen({
    super.key,
    required this.title,
    required this.prompt,
    required this.options,
    required this.newRound,
    required this.player,
    this.ownsPlayer = false,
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
    this.category,
    this.stage = const ListenStage.direction(),
    this.stageFor,
  });

  /// Small line over the title.
  final String? category;

  /// What the stage draws; [stageFor] when it differs per item.
  final ListenStage stage;
  final ListenStage Function(int item)? stageFor;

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

  /// A screen-owned player is closed on exit; borrowed players are only stopped.
  final bool ownsPlayer;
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
    ownsPlayer: widget.ownsPlayer,
    newRound: widget.newRound,
    history: widget.history,
    random: widget.random,
  );

  final _page = ScrollController();
  int _shownItem = 0;
  ListenChoicePhase _shownPhase = ListenChoicePhase.idle;

  /// A new question starts at its top; while it sounds the answers come in.
  void _follow() {
    final item = c.index, phase = c.phase;
    if (item == _shownItem && phase == _shownPhase) return;
    final next = item != _shownItem;
    _shownItem = item;
    _shownPhase = phase;
    if (next && _page.hasClients) _page.jumpTo(0);
    if (phase != ListenChoicePhase.playing) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showUnderStage(context, _page);
    });
  }

  /// The example asked for last (its pill shows that it sounds).
  int? _example;

  /// The "Otomatik çal" switch, kept in the store when there is one.
  late bool _autoPlay =
      TrainerScope.maybeRead(context)?.store.listenAutoPlay ?? false;

  void _setAutoPlay(bool value) {
    setState(() => _autoPlay = value);
    TrainerScope.maybeRead(context)?.store
      ?..listenAutoPlay = value
      ..save();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    c.addListener(_follow);
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null) didChangeAppLifecycleState(state);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    c.setAudioActive(state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    c.removeListener(_follow);
    unawaited(c.close());
    c.dispose();
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      final finished = c.phase == ListenChoicePhase.finished;
      final total = c.round.length;
      return ExercisePage(
        tone: _stage.tone,
        header: ExerciseHeader(
          title: widget.title,
          category: widget.category,
          progress: finished ? 1 : (c.index + (_feedback ? 1 : 0)) / total,
          onInfo: finished ? null : () => _showInfo(context),
          counter: finished ? null : '${c.index + 1}/$total',
          chips: [
            if (widget.stepLabel case final label? when !finished)
              ExerciseChip(label),
          ],
        ),
        body: finished
            ? SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: _result(context),
              )
            // A Builder: sizes are measured with the text style in effect
            // under the Scaffold.
            : Builder(
                builder: (context) => StagePage(
                  controller: _page,
                  stage: _question(context),
                  below: _below(context),
                ),
              ),
        pinned: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
            child: finished ? _resultActions(context) : _actions(),
          ),
        ],
      );
    },
  );

  bool get _feedback => c.phase == ListenChoicePhase.feedback;
  ListenStage get _stage => widget.stageFor?.call(c.index) ?? widget.stage;

  void _showInfo(BuildContext context) => showExerciseInfoSheet(
    context,
    title: tr('Bu egzersiz hakkında', 'About this exercise'),
    paragraphs: [
      tr(
        'Önce soruyu dinle; ses bitince cevaplar açılır. İstediğin kadar '
            'yeniden dinleyebilirsin.',
        'Listen to the question first; the answers open when the sound ends. '
            'You can listen as often as you like.',
      ),
      tr(
        'Cevaptan sonra dinlediklerin sayılmaz.',
        'What you hear after answering is not counted.',
      ),
      widget.criterion,
    ],
    footer: StatefulBuilder(
      builder: (context, setSheet) => _AutoPlayTick(
        value: _autoPlay,
        color: _stage.tone.of(dark: TC.isDark).ink,
        onChanged: (value) {
          _setAutoPlay(value);
          setSheet(() {});
        },
      ),
    ),
  );

  List<ListenOption> _optionsOf(int item) =>
      widget.optionsFor?.call(item) ?? widget.options;
  List<ListenOption> get _options => _optionsOf(c.index);

  String get _prompt => widget.promptFor?.call(c.index) ?? widget.prompt;

  /// The headline: the question, then how it went.
  (String, Key) get _title {
    if (!_feedback) return (_prompt, const Key('listen_prompt'));
    final answer = _options[c.round.correctOf(c.index)].label;
    return c.timedOut[c.index]
        ? (
            tr(
              'Süre doldu. Doğrusu: $answer',
              "Time's up. The answer: $answer",
            ),
            const Key('listen_timeout'),
          )
        : (
            c.lastCorrect
                ? tr('Doğru!', 'Right!')
                : tr('Doğrusu: $answer', 'The answer: $answer'),
            const Key('listen_feedback'),
          );
  }

  /// Every headline this item can show: their room is held, so nothing
  /// under it moves when the answer comes.
  List<String> get _titles => [
    _prompt,
    for (final o in _options) ...[
      tr('Doğrusu: ${o.label}', 'The answer: ${o.label}'),
      if (c.round.answerTime != null)
        tr(
          'Süre doldu. Doğrusu: ${o.label}',
          "Time's up. The answer: ${o.label}",
        ),
    ],
  ];

  static String get _failedLine => tr(
    'Ses çalınamadı. Yeniden dene.',
    'The sound could not play. Try again.',
  );
  static String get _volumeHint => tr(
    'Sesin açık olsun; dinleyince cevaplar açılır.',
    'Turn the sound up; the answers open once you listen.',
  );
  static String get _lockedHint => tr(
    'Soruyu dinleyince cevaplar açılır.',
    'The answers open once you have listened.',
  );
  static String get _againHint => tr(
    'Yeniden dinleyebilirsin, sayılmaz.',
    'You can listen again; it is not counted.',
  );

  /// Told once, after the learner's first answer ever.
  static String get _tipLine => tr(
    'İpucu: otomatik çalma bilgi düğmesinde.',
    'Tip: auto-play is behind the info button.',
  );
  bool get _tips {
    final store = TrainerScope.maybeRead(context)?.store;
    return store != null && !store.listenAutoPlayTold && !_autoPlay;
  }

  void _next() {
    if (_tips) {
      TrainerScope.maybeRead(context)?.store
        ?..listenAutoPlayTold = true
        ..save();
    }
    c.next(autoPlay: _autoPlay);
  }

  /// The one short line under the headline: what to do, how the sound is
  /// built, then what the item was.
  (String, Key) get _line {
    final (text, key) = _feedback && _tips
        ? (_tipLine, 'listen_autoplay_tip')
        : _feedback
        ? switch (_stage.explain(c.round, c.index)) {
            final told? => (told, 'listen_explained'),
            null => (_againHint, 'listen_again_hint'),
          }
        : c.playbackFailed
        ? (_failedLine, 'listen_failed')
        // Before the very first sound: a muted phone is the most common
        // reason a listening task "does not work".
        : c.phase == ListenChoicePhase.idle && c.index == 0
        ? (_volumeHint, 'listen_volume_hint')
        : _stage.line != null
        ? (_stage.line!, 'listen_line')
        : c.canAnswer
        ? ('', 'listen_line')
        : (_lockedHint, 'listen_answers_locked');
    return (text, Key(key));
  }

  /// A short phone keeps more of its height for the scene and the answers.
  static bool _compact(BuildContext context) =>
      MediaQuery.sizeOf(context).height < 720;

  /// The headline's size: smaller only where its longest word would break.
  double _titleSize(BuildContext context) {
    final size = _compact(context) ? 21.0 : 25.0;
    final style = DefaultTextStyle.of(
      context,
    ).style.merge(TT.h2).copyWith(fontSize: size);
    final widest = _wordWidth(context, _titles, style);
    final room = MediaQuery.sizeOf(context).width - 2 * 16 - 2 * 18 - 1;
    return widest <= room ? size : size * room / widest;
  }

  Widget _question(BuildContext context) {
    final (title, titleKey) = _title;
    final (line, lineKey) = _line;
    final compact = _compact(context);
    final style = (compact ? TT.small : TT.body).copyWith(color: Colors.white);
    return JellyStage(
      caps: _stage.caps,
      title: title,
      titleKey: titleKey,
      titleRoom: _titles,
      titleSize: _titleSize(context),
      minScene: compact ? 98 : 170,
      details: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            for (final other in {
              _failedLine,
              _volumeHint,
              _lockedHint,
              _againHint,
              if (_tips) _tipLine,
              ?_stage.line,
              ?_stage.explain(c.round, c.index),
            })
              HeldRoom(
                visible: false,
                child: RichText(
                  textAlign: TextAlign.center,
                  textScaler: MediaQuery.textScalerOf(context),
                  text: TextSpan(
                    text: other,
                    style: DefaultTextStyle.of(context).style.merge(style),
                  ),
                ),
              ),
            Semantics(
              liveRegion: c.playbackFailed,
              child: Text(
                line,
                key: lineKey,
                textAlign: TextAlign.center,
                style: style,
              ),
            ),
          ],
        ),
      ),
      scene: ListenStageScene(
        stage: _stage,
        round: c.round,
        item: c.index,
        options: [for (final o in _options) o.label],
        answered: _feedback,
        chosen: c.answers[c.index],
        sounding: c.sounding,
        soundsStarted: c.soundsStarted,
      ),
      band: _band(context),
    );
  }

  /// On the ground the objects stand on: the examples until the first
  /// answer, the two sides to compare after a wrong one. The room is held
  /// on every item, so the scene never jumps.
  Widget _band(BuildContext context) {
    final examples = widget.examples;
    final width = MediaQuery.sizeOf(context).width - 2 * 16 - 2 * 12;
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        SizedBox(
          width: double.infinity,
          height: CompareButtons.heightFor(context, width),
        ),
        if (examples.isNotEmpty)
          HeldRoom(
            visible: c.index == 0 && !_feedback,
            child: _Examples(
              examples: examples,
              playing: c.sounding == ListenSound.example ? _example : null,
              busy: c.extraPlaying || c.phase == ListenChoicePhase.playing,
              onPlay: (i) {
                _example = i;
                c.playExample(examples[i].wav());
              },
            ),
          ),
        if (c.canCompare)
          CompareButtons(
            width: width,
            playing: c.comparing,
            onPlay: c.compare,
            chosenName: _options[c.answers[c.index]!].label,
            correctName: _options[c.round.correctOf(c.index)].label,
          ),
      ],
    );
  }

  List<Widget> _below(BuildContext context) => [
    const SizedBox(height: 10),
    if (c.round.answerTime != null) ...[
      _AnswerClock(
        key: ValueKey(c.deadline),
        running: c.deadline != null && !_feedback,
        limit: c.round.answerTime!,
      ),
      const SizedBox(height: 8),
    ],
    _Answers(
      options: _options,
      icons: _stage.icons,
      compact: _compact(context),
      stateOf: (i) => !_feedback
          ? (c.canAnswer ? _Opt.open : _Opt.closed)
          : i == c.round.correctOf(c.index)
          ? _Opt.correct
          : i == c.answers[c.index]
          ? _Opt.wrong
          : _Opt.closed,
      onTap: c.answer,
    ),
  ];

  /// The one main button: listen, playing, listen again, next. After the
  /// answer a small square beside it plays the item again (not counted).
  Widget _actions() {
    if (_feedback) {
      return Row(
        children: [
          ListenAgainButton(
            key: const Key('listen_play'),
            label: tr('Yeniden dinle', 'Hear it again'),
            onPressed: c.extraPlaying ? null : c.replayAfterAnswer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: BigButton(
              key: const Key('listen_next'),
              label: c.index == c.round.length - 1
                  ? tr('Sonucu gör', 'See the result')
                  : tr('Sonraki', 'Next'),
              icon: Ic.arrowRight,
              onPressed: _next,
            ),
          ),
        ],
      );
    }
    final sounds = c.phase == ListenChoicePhase.playing || c.extraPlaying;
    final again = c.plays[c.index] > 0;
    return BigButton(
      key: const Key('listen_play'),
      label: sounds
          ? tr('Çalıyor…', 'Playing…')
          : again
          ? tr('Tekrar dinle', 'Listen again')
          : tr('Dinle', 'Listen'),
      icon: Ic.volume2,
      // Once heard the answers lead; the button steps back.
      color: again ? TC.card : null,
      onPressed: c.canPlay ? c.play : null,
    );
  }

  bool _cleanRound(ExerciseResult r) =>
      widget.challengeId != null || widget.isClean(r);

  Widget _result(BuildContext context) {
    final r = c.result!;
    final failed =
        c.historyFailed || c.recordOutcome == RecordOutcome.storageFull;
    final saved =
        c.recordOutcome == RecordOutcome.recorded ||
        c.recordOutcome == RecordOutcome.duplicate;
    final clean = _cleanRound(r);
    return ListenRoundResult(
      correct: c.correctCount,
      marks: [
        for (var i = 0; i < c.round.length; i++)
          c.timedOut[i]
              ? ListenMark.timeout
              : c.answers[i] == c.round.correctOf(i)
              ? ListenMark.right
              : ListenMark.wrong,
      ],
      grade: widget.challengeId != null
          ? null
          : clean
          ? ListenGrade.clean
          : ListenGrade.below,
      canRestart: widget.allowRestart,
      criterion: widget.criterion,
      saveFailed: failed,
      // Only a round the programme really took: a check or a challenge has
      // no step days, a round that was not kept adds none.
      cleanDays: clean && saved && !failed
          ? StepDays.maybeOf(context)?.cleanDays()
          : null,
      misses: [
        for (final i in c.missedItems)
          ListenMiss(
            item: i,
            notes: c.round.notesOf(i),
            correct: _optionsOf(i)[c.round.correctOf(i)].label,
            chosen: switch (c.answers[i]) {
              final a? => _optionsOf(i)[a].label,
              null => null,
            },
          ),
      ],
      playing: c.comparing,
      onPlay: c.compareMiss,
      onLeaveMiss: c.stopCompare,
      // Accuracy and answer time beside the criterion (never instead of
      // it): the learner's best and, once joined, their place.
      rank: RankResultCard(
        key: ValueKey(r.sessionId),
        result: r,
        dailyChallengeId: widget.challengeId,
        compact: widget.challengeId == null,
      ),
    );
  }

  /// The result's ways on, always on screen. Below the criterion the step
  /// is not passed yet, so one more round is the main action; leaving stays
  /// possible.
  Widget _resultActions(BuildContext context) {
    final clean = _cleanRound(c.result!);
    final next = TodayStepFrame.maybeOf(context)?.nextStep;
    final again = tr('Bir tur daha', 'One more round');
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: !clean && widget.allowRestart
          ? [
              BigButton(
                key: const Key('listen_again'),
                label: again,
                icon: Ic.repeat,
                onPressed: c.restart,
              ),
              const SizedBox(height: 10),
              SoftButton(
                key: const Key('listen_done'),
                label: tr('Şimdilik bitir', 'Stop for now'),
                onPressed: () => stopForNow(context),
              ),
            ]
          : [
              BigButton(
                key: const Key('listen_done'),
                label: !clean
                    ? tr('Bitti', 'Done')
                    : next != null
                    ? tr('Sıradaki: $next', 'Next: $next')
                    : tr('Devam et', 'Continue'),
                onPressed: () => Navigator.of(context).pop(true),
              ),
              if (widget.allowRestart) ...[
                const SizedBox(height: 10),
                SoftButton(
                  key: const Key('listen_again'),
                  label: again,
                  onPressed: c.restart,
                ),
              ],
            ],
    );
  }
}

/// The widest single word of [texts] in [style], with the learner's text
/// size.
double _wordWidth(
  BuildContext context,
  Iterable<String> texts,
  TextStyle style,
) {
  var widest = 0.0;
  for (final word in {for (final t in texts) ...t.split(' ')}) {
    final painter = TextPainter(
      text: TextSpan(text: word, style: style),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
    )..layout();
    widest = max(widest, painter.width);
    painter.dispose();
  }
  return widest;
}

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
                color: v < 0.25 ? TC.coralDeep : StageTheme.of(context).ink,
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

/// On the info sheet: whether "Sonraki" also starts the next sound.
class _AutoPlayTick extends StatelessWidget {
  const _AutoPlayTick({
    required this.value,
    required this.color,
    required this.onChanged,
  });
  final bool value;

  /// The sheet is its own route, outside the page's stage colours.
  final Color color;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      // iOS reads a checked node as a switch; without this it is disabled.
      enabled: true,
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
                  color: value ? color : TC.muted,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    tr(
                      'Otomatik çal: sıradaki soru kendiliğinden başlar',
                      'Auto-play: the next question starts by itself',
                    ),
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
    required this.playing,
    required this.busy,
    required this.onPlay,
  });
  final List<ListenExample> examples;

  /// The one that sounds now.
  final int? playing;
  final bool busy;
  final ValueChanged<int> onPlay;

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
                  playing: i == playing,
                  onTap: busy ? null : () => onPlay(i),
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
    required this.playing,
    required this.onTap,
  });
  final ListenExample example;
  final String? text;
  final bool playing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context);
    // Dimmed by its fill, not its words: they still have to be read.
    const ink = Colors.white;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: example.label,
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: onTap,
      // A pale pill on the dark band, not a white card: it must not read as
      // an answer.
      child: Material(
        color: Colors.white.withValues(
          alpha: onTap == null && !playing ? 0.06 : 0.16,
        ),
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
                  Icon(
                    playing ? Ic.audioLines : Ic.play,
                    size: scale.scale(14),
                    color: ink,
                  ),
                  const SizedBox(width: 6),
                  if (text == null)
                    // Shrinks rather than overflow four pills in a row
                    // with large text on a narrow phone.
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: ContourGlyph(
                          example.shape!,
                          color: ink,
                          size: scale.scale(20),
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: Text(
                        text!,
                        textAlign: TextAlign.center,
                        style: TT.small.copyWith(
                          color: ink,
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

/// The answers as tiles in as many columns as their words allow: short
/// degree names stand five in a row, long scale names two.
class _Answers extends StatelessWidget {
  const _Answers({
    required this.options,
    required this.icons,
    required this.compact,
    required this.stateOf,
    required this.onTap,
  });
  final List<ListenOption> options;
  final bool icons, compact;
  final _Opt Function(int) stateOf;
  final void Function(int) onTap;

  static const _gap = 8.0;

  /// The most columns in which no word breaks, no answer needs more than
  /// two lines and no row holds a single leftover.
  int _columns(BuildContext context, double width) {
    final n = options.length;
    final style = DefaultTextStyle.of(context).style.merge(TT.title);
    final words = [for (final o in options) _AnswerTile.words(o)];
    for (var c = min(5, n); c > 1; c--) {
      if (c > 2 && n % c == 1) continue;
      final room =
          (width - (c - 1) * _gap) / c -
          2 * _AnswerTile.side -
          (_AnswerTile.glyph(context, options.first, icons)) -
          1;
      if (_wordWidth(context, words, style) > room) continue;
      final fits = words.every((label) {
        final painter = TextPainter(
          text: TextSpan(text: label, style: style),
          textScaler: MediaQuery.textScalerOf(context),
          textDirection: Directionality.of(context),
          maxLines: 2,
        )..layout(maxWidth: room);
        final ok = !painter.didExceedMaxLines;
        painter.dispose();
        return ok;
      });
      if (!fits) continue;
      // The same number of rows with fewer columns fills them better.
      final rows = (n / c).ceil();
      var best = c;
      while (best > 2 &&
          (n / (best - 1)).ceil() == rows &&
          (best == 3 || n % (best - 1) != 1)) {
        best--;
      }
      return best;
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final columns = _columns(context, MediaQuery.sizeOf(context).width - 32);
    final rows = (options.length / columns).ceil();
    return Column(
      children: [
        for (var r = 0; r < rows; r++) ...[
          if (r > 0) const SizedBox(height: _gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var k = 0; k < columns; k++) ...[
                  if (k > 0) const SizedBox(width: _gap),
                  Expanded(
                    child: r * columns + k < options.length
                        ? _tile(r * columns + k, rows)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _tile(int i, int rows) => _AnswerTile(
    key: Key('listen_option_$i'),
    option: options[i],
    icon: icons,
    height: rows > 2
        ? 48
        : compact
        ? 52
        : 60,
    state: stateOf(i),
    onTap: () => onTap(i),
  );
}

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    super.key,
    required this.option,
    required this.icon,
    required this.height,
    required this.state,
    required this.onTap,
  });
  final ListenOption option;

  /// Shows the option's icon; a melody shape is always drawn.
  final bool icon;
  final double height;
  final _Opt state;
  final VoidCallback onTap;

  static const side = 8.0, _glyphSize = 22.0;

  /// The label as the tile shows it: "♭3 · Me" without the dot, which
  /// would hang at the end of a line.
  static String words(ListenOption option) =>
      option.label.replaceAll(' · ', ' ');

  /// Width the drawing takes beside the words.
  static double glyph(BuildContext context, ListenOption option, bool icon) {
    final size = MediaQuery.textScalerOf(context).scale(_glyphSize);
    return option.shape != null
        ? size * 1.35 + 8
        : icon
        ? size + 8
        : 0;
  }

  @override
  Widget build(BuildContext context) {
    final (fill, ink, edge) = switch (state) {
      _Opt.correct => (TC.greenSoft, TC.green, TC.green),
      _Opt.wrong => (TC.coralSoft, TC.coralDeep, TC.coralDeep),
      _Opt.open => (TC.card, TC.ink, StageTheme.of(context).ink),
      _Opt.closed => (TC.card, TC.muted, TC.line),
    };
    final size = MediaQuery.textScalerOf(context).scale(_glyphSize);
    final judged = state == _Opt.correct || state == _Opt.wrong;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: edge, width: state == _Opt.open ? 1.5 : 1),
    );
    return Semantics(
      button: true,
      enabled: state == _Opt.open,
      selected: judged,
      label: option.label,
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: state == _Opt.open ? onTap : null,
      child: Material(
        color: fill,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: state == _Opt.open
              ? () {
                  tapHaptic(context);
                  onTap();
                }
              : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: side,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (option.shape case final shape?) ...[
                        ContourGlyph(shape, color: ink, size: size),
                        const SizedBox(width: 8),
                      ] else if (icon) ...[
                        Icon(option.icon, color: ink, size: size),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          words(option),
                          textAlign: TextAlign.center,
                          style: TT.title.copyWith(color: ink),
                        ),
                      ),
                    ],
                  ),
                ),
                // On the tile's corner: it takes no room and covers no
                // word, so nothing moves when the answer comes.
                if (judged)
                  Positioned(
                    top: -5,
                    right: -4,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: ink,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        state == _Opt.correct ? Ic.check : Ic.x,
                        color: TC.contrastOn(ink),
                        size: 14,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
