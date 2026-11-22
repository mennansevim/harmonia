import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

export 'listen_disc.dart';

import '../app/scope.dart';
import '../domain/music.dart';
import '../domain/trainers.dart';
import '../ui/interval_keyboard.dart';
import '../ui/kit.dart';
import '../ui/mascot_catalog.dart';
import '../ui/motion.dart';
import '../ui/round_streak.dart';
import '../../app/theme/resonia_theme.dart';
import 'listen_disc.dart';
import 'quiz.dart';
import '../../domain/lang.dart';
import '../../domain/turkish_suffix.dart';

enum _Phase { answering, review, done }

/// Resonia question runner: one listening disc, only the question's own
/// options, a per-question evidence strip and an inline comparison panel
/// after a miss. First attempts are scored; retries only teach.
class QuizView extends StatefulWidget {
  const QuizView({
    super.key,
    required this.title,
    required this.questions,
    required this.onFinished,
    this.color,
    this.record = true,
    this.timeLimitSeconds,
    this.allowRetry = true,
    this.showCounter = true,
    this.onExit,
    this.forceHints = false,
    this.stopWhen,
    this.lead,
  });

  /// Shown under the header, above the question (a lesson's chips); built
  /// per question, so a "which one" question can leave the sound chips out.
  final Widget Function(QuizQuestion question)? lead;

  final String title;
  final List<QuizQuestion> questions;
  final ValueChanged<QuizSummary> onFinished;
  final Color? color;

  /// Writes answers into the local practice evidence.
  final bool record;
  final int? timeLimitSeconds;
  final bool allowRetry;
  final bool showCounter;
  final VoidCallback? onExit;

  /// Lessons always explain a miss, regardless of the hints preference.
  final bool forceHints;

  /// Ends the round early once the answers so far settle the result
  /// (placement gates, PLACE-01). Null = every question is asked.
  final bool Function(List<AnswerRecord> records)? stopWhen;

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  int _index = 0;
  _Phase _phase = _Phase.answering;
  String _status = '';
  final _records = <AnswerRecord>[];
  final List<bool?> _strip = [];
  bool _firstAttempt = true;
  final Set<String> _wrongPicks = {};
  final Set<int> _wrongSounds = {};
  String? _correctPick;
  String? _reviewChoice;
  bool? _yesChoice;
  int? _selectedSound;
  Timer? _countdown;
  int? _secondsLeft;
  bool _disposed = false;

  /// First-try right answers in a row on this screen; in memory only, like
  /// the exercise screens (DESIGN-23). Never feeds XP or the daily streak.
  final RoundStreak _streak = RoundStreak();

  /// First-try misses in a row; in memory only, like [_streak].
  int _missRun = 0;

  /// DESIGN-27: from the second first-try miss in a row, a lesson's
  /// "Farkı dinle" card carries the encouraging helper. Lessons only
  /// ([QuizView.forceHints]); gates, placement and free practice stay bare.
  bool get _encourage => widget.forceHints && _missRun >= 2;

  /// True while the current question was just answered right.
  bool get _won => _phase == _Phase.done && _strip[_index] == true;

  QuizQuestion get _q => widget.questions[_index];
  Color get _color => widget.color ?? trainerColor(_q.trainer);
  TrainerScope get _scope => TrainerScope.of(context);
  bool get _last => _index == widget.questions.length - 1;

  @override
  void initState() {
    super.initState();
    _strip.addAll(List<bool?>.filled(widget.questions.length, null));
    WidgetsBinding.instance.addPostFrameCallback((_) => _startQuestion());
  }

  @override
  void dispose() {
    _disposed = true;
    _countdown?.cancel();
    super.dispose();
  }

  void _startQuestion() {
    if (_disposed) return;
    setState(() {
      _phase = _Phase.answering;
      _firstAttempt = true;
      _wrongPicks.clear();
      _wrongSounds.clear();
      _correctPick = null;
      _reviewChoice = null;
      _yesChoice = null;
      _selectedSound = null;
      _status = _defaultPrompt;
    });
    if (_q.type != QuestionType.find) _scope.audio.play(_q.sound);
    _startTimer();
  }

  String get _defaultPrompt => switch (_q.type) {
    QuestionType.identify => _q.trainer.question,
    QuestionType.yesNo => tr('Duyduğun bu mu?', 'Is this what you heard?'),
    QuestionType.find => tr(
      'Hangisi ${_label(_q.target, long: true)}?',
      'Which one is ${_label(_q.target, long: true)}?',
    ),
  };

  /// "Do'yu dinle" on the reference pill; names that take no clean
  /// Turkish ending ("Büyük 2'li") read "Dinle: Büyük 2'li".
  String get _referenceLabel {
    final name = _label(_q.target, long: true);
    final acc = turkishAccusative(name);
    return tr(acc == null ? 'Dinle: $name' : '$acc dinle', 'Hear $name');
  }

  /// "B'yi seç" once a key is chosen, a nudge before.
  String get _submitLabel {
    final i = _selectedSound;
    if (i == null) return tr('Bir tuş seç', 'Pick a key');
    final letter = String.fromCharCode(65 + i);
    return tr('${turkishAccusative(letter)} seç', 'Choose $letter');
  }

  void _startTimer() {
    _countdown?.cancel();
    final limit = widget.timeLimitSeconds;
    if (limit == null) {
      _secondsLeft = null;
      return;
    }
    _secondsLeft = limit;
    _tick();
  }

  /// Counts down from the current [_secondsLeft]; also resumes after a pause.
  void _tick() {
    _countdown?.cancel();
    _countdown = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_disposed || _phase != _Phase.answering) return;
      setState(() => _secondsLeft = _secondsLeft! - 1);
      if (_secondsLeft! <= 0) {
        t.cancel();
        _timeout();
      }
    });
  }

  void _timeout() {
    _record(false, null);
    setState(() {
      _status = tr('Süre doldu', 'Time is up');
      _correctPick = _q.answer;
      _phase = _Phase.done;
    });
    _advanceSoon();
  }

  void _record(bool correct, String? chosen) {
    if (!_firstAttempt) return;
    _firstAttempt = false;
    _records.add(AnswerRecord(_q, correct, chosen: chosen));
    _strip[_index] = correct;
    _streak.record(correct);
    _missRun = correct ? 0 : _missRun + 1;
    if (widget.record) {
      final key = _q.type == QuestionType.yesNo ? _q.target : _q.answer;
      _scope.store.recordAnswer(_q.trainer, key, correct);
    }
  }

  bool get _hintsOn => widget.forceHints || _scope.store.hints;

  void _wrong(String? chosen) {
    final wasFirst = _firstAttempt;
    _record(false, chosen);
    if (chosen != null) _wrongPicks.add(chosen);
    if (_hintsOn && wasFirst) {
      _countdown?.cancel();
      setState(() {
        _phase = _Phase.review;
        _reviewChoice = chosen;
        _correctPick = _q.type == QuestionType.find ? _q.answer : null;
        _status = tr('Karşılaştır', 'Compare');
      });
      return;
    }
    if (widget.allowRetry && wasFirst && _q.type == QuestionType.identify) {
      setState(() => _status = tr('Bir daha dinle', 'Listen once more'));
      return;
    }
    _countdown?.cancel();
    setState(() {
      _status = tr('Olmadı', 'Not quite');
      _correctPick = _q.answer;
      _phase = _Phase.done;
    });
    _advanceSoon();
  }

  void _right(String? chosen) {
    _record(true, chosen);
    _countdown?.cancel();
    setState(() {
      _correctPick = chosen ?? _q.answer;
      _phase = _Phase.done;
      _status = _records.last.correct
          ? tr('Tam isabet!', 'Spot on!')
          : tr('Doğru!', 'Right!');
    });
    _advanceSoon();
  }

  void _advanceSoon() {
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!_disposed) _next();
    });
  }

  void _next() {
    if (_last || (widget.stopWhen?.call(_records) ?? false)) {
      widget.onFinished(QuizSummary(List.of(_records)));
      return;
    }
    setState(() => _index++);
    _startQuestion();
  }

  static final _rand = math.Random();

  void _pick(String item) {
    if (_phase != _Phase.answering || _wrongPicks.contains(item)) return;
    item == _q.answer ? _right(item) : _wrong(item);
  }

  void _yesNo(bool yes) {
    if (_phase != _Phase.answering) return;
    setState(() => _yesChoice = yes);
    yes == _q.isMatch ? _right(null) : _wrong(yes ? _q.target : null);
  }

  void _playSound(int i) {
    setState(() => _selectedSound = _wrongSounds.contains(i) ? null : i);
    _scope.audio.play(_q.sounds[i]);
  }

  void _submitFind() {
    final i = _selectedSound;
    if (i == null || _phase != _Phase.answering) return;
    if (i == _q.correctIndex) {
      _right(_q.options[i]);
    } else {
      _wrongSounds.add(i);
      _selectedSound = null;
      _wrong(_q.options[i]);
    }
  }

  String _label(String id, {bool long = false}) {
    if (_q.tonal) return degreeLabel(int.parse(id));
    final store = _scope.store;
    return itemLabel(
      _q.trainer,
      id,
      notation: store.notation,
      transposition: store.transposition,
      long: long,
    );
  }

  Future<void> _exit() async {
    // The question clock pauses while the learner decides.
    final paused = _countdown?.isActive ?? false;
    _countdown?.cancel();
    final ok = await confirmDialog(
      context,
      title: tr('Pratik bitsin mi?', 'End practice?'),
      message: tr(
        'Bu turdaki cevaplar sonuç olarak sayılmaz.',
        'Answers from this round will not count as results.',
      ),
      cancel: tr('Devam et', 'Keep going'),
      confirm: tr('Oturumu bitir', 'End session'),
    );
    if (!mounted) return;
    if (!ok) {
      if (paused && _phase == _Phase.answering && _secondsLeft != null) _tick();
      return;
    }
    await _scope.audio.stop();
    if (widget.onExit != null) {
      widget.onExit!();
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _exit();
    },
    child: Scaffold(
      backgroundColor: TC.canvas,
      body: ColoredBox(
        color: TC.canvas,
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _header(),
                  ?widget.lead?.call(_q),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: KeyedSubtree(
                        key: ValueKey(_index),
                        child: switch (_q.type) {
                          QuestionType.identify => _identify(),
                          QuestionType.yesNo => _yesNoBody(),
                          QuestionType.find => _findBody(),
                        },
                      ),
                    ),
                  ),
                ],
              ),
              if (_won && !ResoniaMotion.reduced(context))
                _PlusOne(
                  key: ValueKey('quiz_plus_$_index'),
                  index: _index,
                  count: widget.questions.length,
                ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 16, 4),
    child: Row(
      children: [
        BackSquare(icon: Ic.x, onTap: _exit),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      trCaps(widget.title),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TT.crumb,
                    ),
                  ),
                  if (_streak.active)
                    PopIn(
                      key: ValueKey('quiz_streak_${_streak.count}'),
                      child: StreakChip(
                        key: const Key('quiz_streak'),
                        count: _streak.count,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              _EvidenceStrip(
                results: _strip,
                current: _index,
                color: _color,
                shine: _won,
              ),
            ],
          ),
        ),
        if (widget.showCounter) ...[
          const SizedBox(width: 12),
          Text(
            '${_index + 1} / ${widget.questions.length}',
            style: TT.small.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ],
    ),
  );

  /// Every question type shares the centred title (DESIGN-21).
  Widget _statusText() => _findTitle();

  Widget _disc() => ListenDisc(
    color: _color,
    playing: _scope.audio.playing,
    playLength: () => _scope.audio.playLength,
    timeFraction: _secondsLeft == null || widget.timeLimitSeconds == null
        ? null
        : _secondsLeft! / widget.timeLimitSeconds!,
    secondsLeft: _phase == _Phase.answering ? _secondsLeft : null,
    onTap: _phase == _Phase.answering
        ? () => _scope.audio.play(_q.sound)
        : null,
    celebrate: _won,
  );

  Widget _identify() {
    final store = _scope.store;
    final usePiano =
        _q.trainer == TrainerKind.pitch &&
        !_q.tonal &&
        store.keyboard &&
        store.transposition == 0;
    return Column(
      children: [
        const SizedBox(height: 18),
        _statusText(),
        if (_explainable)
          TextButton.icon(
            key: const Key('quiz_names_help'),
            style: TextButton.styleFrom(foregroundColor: _color),
            onPressed: () => _explain(_q.options),
            icon: const Icon(Ic.circleHelp, size: 18),
            label: Text(tr('Bu adlar ne demek?', 'What do these names mean?')),
          ),
        _withSlot(
          aboveRoom: _discRoom,
          above: [const Spacer(), _disc(), const Spacer()],
          slot: (cap) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: _answerSlot(
              cap: cap - 20,
              target: _q.answer,
              heard: _reviewChoice,
              answer: usePiano
                  ? PianoAnswer(
                      enabled: {for (final o in _q.options) int.parse(o)},
                      correct: _correctPick == null
                          ? null
                          : int.parse(_correctPick!),
                      wrong: {for (final w in _wrongPicks) int.parse(w)},
                      notation: store.notation,
                      onTap: _phase == _Phase.answering
                          ? (pc) => _pick('$pc')
                          : null,
                    )
                  : _Options(
                      options: _q.options,
                      correct: _correctPick,
                      wrong: _wrongPicks,
                      color: _color,
                      label: _label,
                      onTap: _phase == _Phase.answering ? _pick : null,
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _targetChip() {
    // In a lesson the named sound can be heard for comparison, like the
    // "Do'yu dinle" pill of the find question (DESIGN-21).
    final playable = widget.forceHints && _q.type == QuestionType.yesNo;
    final name = Text(
      _label(_q.target, long: true),
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: _color,
      ),
    );
    Widget chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: soft(_color),
        borderRadius: BorderRadius.circular(30),
      ),
      child: playable
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Ic.volume2, size: 20, color: _color),
                const SizedBox(width: 8),
                Flexible(child: name),
              ],
            )
          : name,
    );
    if (playable) {
      chip = Semantics(
        button: true,
        label: _referenceLabel,
        excludeSemantics: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: const Key('quiz_target_play'),
            borderRadius: BorderRadius.circular(30),
            onTap: () {
              tapHaptic();
              _scope.audio.play(
                SoundFactory(_rand).item(_q.trainer, _q.target),
              );
            },
            child: chip,
          ),
        ),
      );
    }
    if (!_explainable) return chip;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: chip),
        IconButton(
          key: const Key('quiz_what_is'),
          tooltip: tr('Bu ne demek?', 'What does this mean?'),
          color: _color,
          icon: const Icon(Ic.circleHelp),
          onPressed: () => _explain([_q.target]),
        ),
      ],
    );
  }

  /// Interval, chord and scale names (m2, dom7, Dorian…) are explained on
  /// request (QA-INT-01/02).
  bool get _explainable => const {
    TrainerKind.interval,
    TrainerKind.chord,
    TrainerKind.scale,
  }.contains(_q.trainer);

  List<String> get _namingRules => switch (_q.trainer) {
    TrainerKind.chord => chordNamingRules(),
    TrainerKind.scale => scaleNamingRules(),
    _ => intervalNamingRules(),
  };

  /// "m2 · Küçük 2'li", or the name alone when it has no short form.
  String _helpTitle(String id) {
    final short = _label(id);
    final full = _label(id, long: true);
    return short == full ? full : '$short · $full';
  }

  Widget _diagram(String id) => switch (_q.trainer) {
    TrainerKind.chord => NotesKeyboard.chord(Chords.byId(id), color: _color),
    TrainerKind.scale => NotesKeyboard.scale(Scales.byId(id), color: _color),
    _ => IntervalKeyboard(interval: Intervals.byId(id), color: _color),
  };

  /// What [ids] mean, with the naming rules; the clock pauses meanwhile.
  /// Text and a silent keyboard only: nothing plays, so the answer is not
  /// given away.
  Future<void> _explain(List<String> ids) async {
    final paused = _countdown?.isActive ?? false;
    _countdown?.cancel();
    await showTrainerSheet<void>(
      context,
      (context) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: SingleChildScrollView(
          key: const Key('quiz_explain'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ids.length == 1
                    ? _label(ids.single, long: true)
                    : tr('Bu adlar ne demek?', 'What do these names mean?'),
                style: TT.h2,
              ),
              const SizedBox(height: 12),
              for (final id in ids) ...[
                Text(_helpTitle(id), style: TT.title.copyWith(color: _color)),
                const SizedBox(height: 2),
                Text(itemFeel(_q.trainer, id), style: TT.body),
                const SizedBox(height: 12),
              ],
              if (ids.length == 1) ...[
                _diagram(ids.single),
                const SizedBox(height: 16),
              ],
              Text(tr('ADLAR NASIL OKUNUR', 'HOW NAMES READ'), style: TT.caps),
              const SizedBox(height: 6),
              for (final rule in _namingRules)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('• $rule', style: TT.small),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (paused && _phase == _Phase.answering && _secondsLeft != null) _tick();
  }

  /// After the answer the correct button turns green with a tick, a wrong
  /// pick turns coral with a cross; before it both stay neutral and bare.
  bool get _yesNoShown => _phase == _Phase.done && _yesChoice != null;
  Color _yesNoColor(bool yes) {
    if (!_yesNoShown) return TC.card;
    if (yes == _q.isMatch) return TC.green;
    return yes == _yesChoice ? TC.coral : TC.card;
  }

  IconData? _yesNoIcon(bool yes) {
    if (!_yesNoShown) return null;
    if (yes == _q.isMatch) return Ic.check;
    return yes == _yesChoice ? Ic.x : null;
  }

  Widget _yesNoBody() => Column(
    children: [
      const SizedBox(height: 18),
      _statusText(),
      const SizedBox(height: 12),
      _targetChip(),
      _withSlot(
        aboveRoom: _discRoom,
        above: [const Spacer(), _disc(), const Spacer()],
        slot: (cap) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: _answerSlot(
            cap: cap - 20,
            target: _q.target,
            heard: _q.answer,
            answer: Row(
              children: [
                Expanded(
                  child: Semantics(
                    label: tr('Evet', 'Yes'),
                    button: true,
                    excludeSemantics: true,
                    // Neutral until answered: a green "yes" read as the
                    // right answer even when "no" was correct.
                    child: BigButton(
                      label: tr('Evet, bu', 'Yes, this one'),
                      color: _yesNoColor(true),
                      icon: _yesNoIcon(true),
                      onPressed: _phase == _Phase.answering
                          ? () => _yesNo(true)
                          : _yesNoShown
                          ? () {} // keep the result colours lit
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    label: tr('Hayır', 'No'),
                    button: true,
                    excludeSemantics: true,
                    child: BigButton(
                      label: tr('Hayır, değil', 'No, it isn\'t'),
                      color: _yesNoColor(false),
                      icon: _yesNoIcon(false),
                      onPressed: _phase == _Phase.answering
                          ? () => _yesNo(false)
                          : _yesNoShown
                          ? () {} // keep the result colours lit
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  /// The disc's own height (orb, gap, caption) with a little air: the
  /// answer slot never reserves into it.
  static const _discRoom = 200.0;

  /// The encouraging helper in the "Farkı dinle" card (DESIGN-27).
  static const _helperSize = 44.0;

  /// [above] takes what the answer slot leaves. The slot's reserved height
  /// is capped so that [aboveRoom] stays free: on a short or landscape
  /// screen it shrinks instead of overflowing.
  Widget _withSlot({
    required List<Widget> above,
    required double aboveRoom,
    required Widget Function(double cap) slot,
  }) => Expanded(
    child: LayoutBuilder(
      builder: (context, c) => Column(
        children: [...above, slot(math.max(0, c.maxHeight - aboveRoom))],
      ),
    ),
  );

  /// The answer controls and the "Farkı dinle" card share one slot that is
  /// always as tall as the taller of them, so the disc above never moves
  /// when the card comes in or goes (user report 2026-11-22). A hidden copy
  /// of the card holds the height: sized with the item whose explanation is
  /// longest and the longest other name, so questions over the same items
  /// keep the disc on the same spot too.
  Widget _answerSlot({
    required Widget answer,
    required double cap,
    required String target,
    String? heard,
  }) {
    final reviewing = _phase == _Phase.review;
    Widget hidden(Widget child) => Visibility(
      visible: false,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: child,
    );
    final items = {..._q.options, _q.answer, _q.target}.toList();
    final tallest = _longest(items, (id) => itemFeel(_q.trainer, id));
    final other = _longest(
      items.where((id) => id != tallest),
      (id) => _label(id, long: true),
    );
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        reviewing ? hidden(answer) : answer,
        // Reserves at most [cap]; what does not fit is simply not held.
        _CappedHeight(
          cap: math.max(0, cap),
          child: hidden(
            _review(
              target: tallest,
              heard: other.isEmpty ? null : other,
              sizing: true,
            ),
          ),
        ),
        if (reviewing) _review(target: target, heard: heard),
      ],
    );
  }

  static String _longest(Iterable<String> ids, String Function(String) text) {
    String? best;
    for (final id in ids) {
      if (best == null || text(id).length > text(best).length) best = id;
    }
    return best ?? '';
  }

  /// Figma DESIGN-20 "Hangisi Do?": the target sits in the question, a
  /// reference pill plays it (lessons only, where the lead chips already
  /// did), and the sounds are ivory piano keys A, B, C in one panel.
  Widget _findBody() {
    final n = _q.sounds.length;
    return Column(
      children: [
        const SizedBox(height: 14),
        _findTitle(),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            if (widget.forceHints)
              _ReferencePill(
                key: const Key('quiz_find_reference'),
                label: _referenceLabel,
                onTap: () => _scope.audio.play(
                  SoundFactory(_rand).item(_q.trainer, _q.target),
                ),
              ),
            if (_explainable)
              IconButton(
                key: const Key('quiz_what_is'),
                tooltip: tr('Bu ne demek?', 'What does this mean?'),
                color: TC.sunInk,
                icon: const Icon(Ic.circleHelp),
                onPressed: () => _explain([_q.target]),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            _phase == _Phase.answering
                ? tr(
                    'Tuşlara dokun, sesleri karşılaştır.',
                    'Tap the keys and compare the sounds.',
                  )
                : '',
            key: const Key('quiz_find_hint'),
            textAlign: TextAlign.center,
            style: TT.body.copyWith(fontSize: 15),
          ),
        ),
        _withSlot(
          aboveRoom: 152,
          above: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) {
                  final h = math.max(120.0, math.min(260.0, c.maxHeight - 32));
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      // DESIGN-24: a real keyboard. Lacquered case, a red felt
                      // strip the keys hang from, white keys parted by dark
                      // gaps and decorative black keys between them.
                      child: _PianoCase(
                        height: h,
                        keys: n,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < n; i++)
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    left: i == 0 ? 0 : _PianoCase.gap / 2,
                                    right: i == n - 1 ? 0 : _PianoCase.gap / 2,
                                  ),
                                  child: _SoundKey(
                                    letter: String.fromCharCode(65 + i),
                                    selected: _selectedSound == i,
                                    wrong: _wrongSounds.contains(i),
                                    correct:
                                        _correctPick != null &&
                                        i == _q.correctIndex &&
                                        _phase != _Phase.answering,
                                    onTap: _phase == _Phase.answering
                                        ? () => _playSound(i)
                                        : null,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          slot: (cap) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: _answerSlot(
              cap: cap - 20,
              target: _q.answer,
              heard: _reviewChoice,
              answer: BigButton(
                key: const Key('quiz_find_submit'),
                label: _submitLabel,
                onPressed: _selectedSound != null && _phase == _Phase.answering
                    ? _submitFind
                    : null,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The question title, centred. No mascot beside it (user decision
  /// 2026-11-19): the answer feedback carries the reaction.
  Widget _findTitle() {
    final good = _phase == _Phase.done && _strip[_index] == true;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Text(
          _status,
          key: const Key('quiz_status'),
          textAlign: TextAlign.center,
          style: TT.display.copyWith(
            fontSize: 32,
            color: good ? TC.green : TC.ink,
          ),
        ),
      ),
    );
  }

  /// Inline comparison after a first miss: play both, then move on.
  /// [sizing]: the hidden copy that only holds the slot's height; no key
  /// and no button, so finders and taps meet the real card alone.
  Widget _review({required String target, String? heard, bool sizing = false}) {
    final showHeard = heard != null && heard != target;
    void play(String id) =>
        _scope.audio.play(SoundFactory(_rand).item(_q.trainer, id));
    // In a lesson the head row is always helper-tall, so the hidden sizing
    // copy and the real card match whether or not the helper shows.
    final helperRoom = widget.forceHints && mascotEnabled(context);
    final cheer = helperRoom && _encourage && !sizing;
    return Container(
      key: sizing ? null : const Key('quiz_review'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: TC.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: TC.cardShadow, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: helperRoom ? _helperSize : null,
            child: Row(
              children: [
                if (cheer)
                  MascotView(
                    MascotState.encourage,
                    key: const Key('quiz_review_cheer'),
                    size: _helperSize,
                  )
                else
                  Icon(Ic.sparkles, size: 18, color: _color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    cheer
                        ? tr(
                            'Sorun değil, farkı dinle',
                            'No worries, hear the difference',
                          )
                        : tr('Farkı dinle', 'Hear the difference'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TT.title.copyWith(fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (showHeard) ...[
                Expanded(
                  child: _PlayPill(
                    caption: tr('SENİN CEVABIN', 'YOUR ANSWER'),
                    text: _label(heard, long: true),
                    color: TC.coral,
                    onTap: () => play(heard),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: _PlayPill(
                  caption: tr('DOĞRUSU', 'CORRECT'),
                  text: _label(target, long: true),
                  color: TC.green,
                  onTap: () => play(target),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(itemFeel(_q.trainer, target), style: TT.small),
          const SizedBox(height: 12),
          // BigButton is 56 high; the sizing copy holds that without a
          // second button for taps and finders to meet.
          if (sizing)
            const SizedBox(height: 56)
          else
            BigButton(
              label: _last
                  ? tr('Devam', 'Continue')
                  : tr('Sonraki soru', 'Next question'),
              onPressed: _next,
            ),
        ],
      ),
    );
  }
}

/// One dot per question: grey = to come, outlined = now, green/coral = result.
class _EvidenceStrip extends StatelessWidget {
  const _EvidenceStrip({
    required this.results,
    required this.current,
    required this.color,
    this.shine = false,
  });
  final List<bool?> results;
  final int current;
  final Color color;

  /// A light sweeps across the current segment once it turns green.
  final bool shine;
  @override
  Widget build(BuildContext context) {
    final sweep = shine && !ResoniaMotion.reduced(context);
    return Row(
      children: [
        for (var i = 0; i < results.length; i++)
          Expanded(
            child: Container(
              height: 10,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: switch (results[i]) {
                  true => TC.green,
                  false => TC.coral,
                  null => i == current ? TC.sun : TC.orangeTrack,
                },
                borderRadius: BorderRadius.circular(5),
              ),
              child: sweep && i == current
                  ? TweenAnimationBuilder<double>(
                      key: ValueKey('quiz_shine_$i'),
                      tween: Tween(begin: -0.4, end: 1.4),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeInOut,
                      builder: (context, x, _) => FractionallySizedBox(
                        alignment: Alignment(x * 2 - 1, 0),
                        widthFactor: 0.35,
                        child: ColoredBox(
                          color: Colors.white.withValues(alpha: 0.55),
                        ),
                      ),
                    )
                  : null,
            ),
          ),
      ],
    );
  }
}

/// "+1" rising from the answer to the progress strip after a right answer.
class _PlusOne extends StatelessWidget {
  const _PlusOne({super.key, required this.index, required this.count});

  /// The segment that just turned green and how many there are; the "+1"
  /// lands on that segment of the strip.
  final int index;
  final int count;

  /// Where the strip sits across the screen (after the close button,
  /// before the counter), as fractions of the width.
  static const _stripStart = 0.17;
  static const _stripEnd = 0.86;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, t, child) => Align(
          alignment: Alignment.lerp(
            const Alignment(0, 0.45),
            Alignment(
              (_stripStart +
                          (_stripEnd - _stripStart) *
                              (index + 0.5) /
                              math.max(1, count)) *
                      2 -
                  1,
              -0.96,
            ),
            t,
          )!,
          child: Opacity(
            opacity: (1 - t * t).clamp(0.0, 1.0),
            child: Transform.scale(scale: 1 - 0.35 * t, child: child),
          ),
        ),
        child: Text(
          '+1',
          style: TextStyle(
            color: TC.green,
            fontSize: 26,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    ),
  );
}

/// Only the question's options, as chunky two-column buttons.
class _Options extends StatelessWidget {
  const _Options({
    required this.options,
    required this.correct,
    required this.wrong,
    required this.color,
    required this.label,
    required this.onTap,
  });
  final List<String> options;
  final String? correct;
  final Set<String> wrong;
  final Color color;
  final String Function(String) label;
  final ValueChanged<String>? onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      const gap = 10.0;
      final n = options.length;
      // Three options share one row when their names fit; otherwise two
      // columns, with an odd last button centred rather than left alone.
      final cols = n > 6
          ? 3
          : n == 3 && _fits(context, (c.maxWidth - gap * 2) / 3)
          ? 3
          : n == 1
          ? 1
          : 2;
      final w = (c.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final id in options)
            SizedBox(
              width: w,
              child: _OptionButton(
                text: label(id),
                color: color,
                state: correct == id
                    ? true
                    : wrong.contains(id)
                    ? false
                    : null,
                onTap: onTap == null || wrong.contains(id)
                    ? null
                    : () => onTap!(id),
              ),
            ),
        ],
      );
    },
  );

  /// Whether every label fits a [width] button at full size.
  bool _fits(BuildContext context, double width) {
    for (final id in options) {
      final tp = TextPainter(
        text: TextSpan(text: label(id), style: _OptionButton.textStyle),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final w = tp.width;
      tp.dispose();
      if (w > width - 16) return false;
    }
    return true;
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.text,
    required this.color,
    required this.state,
    required this.onTap,
  });
  final String text;
  final Color color;
  final bool? state;
  final VoidCallback? onTap;

  static const textStyle = TextStyle(
    fontFamily: 'Manrope',
    fontSize: 19,
    fontWeight: FontWeight.w800,
  );

  @override
  Widget build(BuildContext context) {
    final fill = switch (state) {
      true => TC.green,
      false => TC.coralSoft,
      null => TC.card,
    };
    final edge = switch (state) {
      true => const Color(0xFF3FA88F),
      false => TC.coral,
      null => TC.cardShadow,
    };
    final fg = switch (state) {
      true => TC.onSun,
      false => TC.coral,
      null => TC.ink,
    };
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: text,
      excludeSemantics: true,
      // Motion only: no interface note between reference sounds, which
      // would disturb the pitch the learner is holding (UX-MOTION-01).
      child: Shake(
        trigger: state == false ? text : null,
        child: Bump(
          trigger: state == true ? text : null,
          child: GestureDetector(
            onTap: onTap == null
                ? null
                : () {
                    tapHaptic();
                    onTap!();
                  },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 56,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(20),
                border: Border(
                  left: BorderSide(color: edge),
                  top: BorderSide(color: edge),
                  right: BorderSide(color: edge),
                  bottom: BorderSide(color: edge, width: 4),
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(text, style: textStyle.copyWith(color: fg)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The keyboard around the sound keys (DESIGN-24): a lacquered case, the
/// red felt strip the keys hang from, and decorative black keys over each
/// gap. The black keys take no taps: a touch on one reaches the white key
/// under it. Its colours are a drawing (a real piano), the same in both
/// palettes.
class _PianoCase extends StatelessWidget {
  const _PianoCase({
    required this.height,
    required this.keys,
    required this.child,
  });
  final double height;
  final int keys;
  final Widget child;

  /// Dark gap between two white keys.
  static const gap = 3.0;
  static const _felt = 7.0;
  static const _caseTop = Color(0xFF2A2630);
  static const _caseBottom = Color(0xFF16141A);
  static const _feltColor = Color(0xFF9B1C2C);
  static const _ebony = Color(0xFF15131A);
  static const _ebonyTop = Color(0xFF3A3640);

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_caseTop, _caseBottom],
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          offset: Offset(0, 10),
          blurRadius: 24,
          spreadRadius: -6,
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
      child: Stack(
        children: [
          Positioned.fill(top: _felt - 2, child: child),
          // Black keys over the gaps, about 60 % of the white key's length.
          Positioned.fill(
            child: IgnorePointer(
              child: LayoutBuilder(
                builder: (context, c) {
                  final w = c.maxWidth / keys;
                  final bw = w * 0.42;
                  final bh = (c.maxHeight - _felt) * 0.56;
                  return Stack(
                    children: [
                      for (var i = 1; i < keys; i++)
                        Positioned(
                          left: w * i - bw / 2,
                          top: _felt - 2,
                          width: bw,
                          height: bh,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(5),
                              ),
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: [0, 0.82, 0.9, 1],
                                colors: [_ebony, _ebony, _ebonyTop, _ebony],
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x55000000),
                                  offset: Offset(2, 3),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          // The felt strip the keys disappear under.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: _felt,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _feltColor,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66000000),
                    offset: Offset(0, 2),
                    blurRadius: 3,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// One sound of a "which one" question as an ivory piano key: tap to hear
/// it and choose it. Chosen, it sinks onto its ledge with a gold line
/// underneath; after the answer it turns green or coral.
class _SoundKey extends StatelessWidget {
  const _SoundKey({
    required this.letter,
    required this.selected,
    required this.wrong,
    required this.correct,
    required this.onTap,
  });
  final String letter;
  final bool selected;
  final bool wrong;
  final bool correct;
  final VoidCallback? onTap;

  static const _ledge = 6.0;

  @override
  Widget build(BuildContext context) {
    final fill = correct
        ? TC.green
        : wrong
        ? Color.lerp(TC.ivory, TC.coral, 0.45)!
        : TC.ivory;
    final edge = correct
        ? TC.greenSoft
        : wrong
        ? TC.coralShadow
        : TC.ivoryEdge;
    final down = selected || correct;
    // Letters keep 4.5:1 on every state: dark on ivory and light fills,
    // white on a deep green.
    final ink = fill.computeLuminance() > 0.4 ? TC.onIvory : Colors.white;
    return Semantics(
      button: true,
      label: tr('Ses $letter', 'Sound $letter'),
      selected: selected,
      enabled: onTap != null,
      excludeSemantics: true,
      child: Shake(
        trigger: wrong ? letter : null,
        child: Bump(
          trigger: correct ? letter : null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap == null
                ? null
                : () {
                    tapHaptic();
                    onTap!();
                  },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      // The key's front lip, seen under it.
                      Positioned.fill(
                        top: _ledge,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: edge,
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(7),
                            ),
                          ),
                        ),
                      ),
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 120),
                        curve: Curves.easeOut,
                        left: 0,
                        right: 0,
                        top: down ? _ledge - 2 : 0,
                        bottom: down ? 0 : _ledge,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          alignment: Alignment.bottomCenter,
                          padding: const EdgeInsets.only(bottom: 18),
                          // Ivory under the fallboard's shadow at the top,
                          // brightest towards the player, a cool shade
                          // down the right edge like a real key.
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(7),
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0, 0.14, 0.85, 1],
                              colors: [
                                Color.lerp(
                                  fill,
                                  Colors.black,
                                  down ? 0.22 : 0.16,
                                )!,
                                Color.lerp(
                                  fill,
                                  Colors.black,
                                  down ? 0.06 : 0.02,
                                )!,
                                fill,
                                Color.lerp(
                                  fill,
                                  Colors.white,
                                  correct || wrong ? 0.06 : 0.35,
                                )!,
                              ],
                            ),
                            border: Border(
                              right: BorderSide(
                                color: Color.lerp(fill, Colors.black, 0.12)!,
                                width: 1.5,
                              ),
                            ),
                          ),
                          // Large system text must not burst a short key.
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.bottomCenter,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedOpacity(
                                  duration: const Duration(milliseconds: 150),
                                  opacity: selected || correct || wrong ? 1 : 0,
                                  child: Icon(
                                    correct
                                        ? Ic.check
                                        : wrong
                                        ? Ic.x
                                        : Ic.volume2,
                                    size: 20,
                                    color: ink,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  letter,
                                  style: TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: 28,
                                    fontWeight: FontWeight.w600,
                                    color: ink,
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
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  height: 4,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: selected ? TC.sun : Colors.transparent,
                    borderRadius: BorderRadius.circular(2),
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

/// The outlined "Do'yu dinle" pill: plays the sought sound for reference.
class _ReferencePill extends StatelessWidget {
  const _ReferencePill({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: Material(
      color: Colors.transparent,
      shape: StadiumBorder(side: BorderSide(color: TC.pillLine, width: 1.5)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () {
          tapHaptic();
          onTap();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Ic.volume2, size: 20, color: TC.sunInk),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TT.title.copyWith(fontSize: 17),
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

class _PlayPill extends StatelessWidget {
  const _PlayPill({
    required this.caption,
    required this.text,
    required this.color,
    required this.onTap,
  });
  final String caption;
  final String text;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: soft(color),
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Icon(Ic.play, color: color),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // One line: at large text "DOĞRUSU" broke mid-word.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      caption,
                      maxLines: 1,
                      softWrap: false,
                      style: TT.caps.copyWith(color: color, fontSize: 10),
                    ),
                  ),
                  Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TT.title,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// One-octave piano for answering single notes (Keyboard preference).
class PianoAnswer extends StatelessWidget {
  const PianoAnswer({
    super.key,
    required this.enabled,
    required this.correct,
    required this.wrong,
    required this.notation,
    required this.onTap,
  });
  final Set<int> enabled;
  final int? correct;
  final Set<int> wrong;
  final NoteNotation notation;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final whiteW = c.maxWidth / 7;
      Color fill(int pc, bool black) => correct == pc
          ? TC.green
          : wrong.contains(pc)
          ? TC.red
          : black
          ? (enabled.contains(pc) ? TC.ink : const Color(0xFF9AA3B2))
          : (enabled.contains(pc) ? Colors.white : const Color(0xFFF0EFF8));
      Widget key(
        int pc,
        bool black,
        double left,
        double width,
        double height,
      ) => Positioned(
        left: left,
        top: 0,
        width: width,
        height: height,
        child: Semantics(
          button: true,
          label: PitchClass.name(pc, notation),
          child: GestureDetector(
            onTap: onTap != null && enabled.contains(pc)
                ? () => onTap!(pc)
                : null,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 1),
              alignment: Alignment.bottomCenter,
              padding: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: fill(pc, black),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(8),
                ),
                border: Border.all(color: TC.line),
              ),
              child: black
                  ? null
                  : Text(
                      PitchClass.name(pc, notation),
                      style: TextStyle(fontSize: 11, color: TC.muted),
                    ),
            ),
          ),
        ),
      );
      const blacks = {1: 1, 3: 2, 6: 4, 8: 5, 10: 6};
      return SizedBox(
        height: 170,
        child: Stack(
          children: [
            for (var i = 0; i < 7; i++)
              key(PitchClass.whiteKeys[i], false, i * whiteW, whiteW, 170),
            for (final e in blacks.entries)
              key(
                e.key,
                true,
                e.value * whiteW - whiteW * 0.3,
                whiteW * 0.6,
                105,
              ),
          ],
        ),
      );
    },
  );
}

/// Lays its child out at full height but takes at most [cap] of it, so a
/// hidden sizing copy holds what room there is and never overflows.
class _CappedHeight extends SingleChildRenderObjectWidget {
  const _CappedHeight({required this.cap, super.child});
  final double cap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCappedHeight(cap);

  @override
  void updateRenderObject(BuildContext context, _RenderCappedHeight r) =>
      r.cap = cap;
}

class _RenderCappedHeight extends RenderProxyBox {
  _RenderCappedHeight(this._cap);
  double _cap;
  set cap(double v) {
    if (v == _cap) return;
    _cap = v;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    c.layout(
      BoxConstraints(
        minWidth: constraints.minWidth,
        maxWidth: constraints.maxWidth,
      ),
      parentUsesSize: true,
    );
    size = constraints.constrain(
      Size(c.size.width, math.min(c.size.height, _cap)),
    );
  }

  // Never painted or hit: the child is the invisible sizing copy.
  @override
  void paint(PaintingContext context, Offset offset) {}

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      false;
}
